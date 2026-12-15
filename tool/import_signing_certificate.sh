#!/usr/bin/env bash
# Puts a code-signing certificate into a temporary keychain, for CI.
# Reads the certificate (a base64-encoded .p12 file) from $CERTIFICATE and its
# password from $PASSWORD. Does nothing when no certificate is given, so that
# builds without the secrets still work. On success it sets CODESIGN_IDENTITY
# for the steps that follow, through $GITHUB_ENV.
# Usage: tool/import_signing_certificate.sh <temporary folder>
set -euo pipefail

work=${1:?temporary folder}
if [[ -z ${CERTIFICATE:-} ]]; then
  echo "No signing certificate given; the apps will be signed ad hoc."
  exit 0
fi

keychain="$work/signing.keychain-db"
keychain_password=$(openssl rand -hex 16)
security create-keychain -p "$keychain_password" "$keychain"
# Lock again after an hour; the build is far shorter.
security set-keychain-settings -lut 3600 "$keychain"
security unlock-keychain -p "$keychain_password" "$keychain"

printf '%s' "$CERTIFICATE" | base64 --decode > "$work/certificate.p12"
security import "$work/certificate.p12" -k "$keychain" \
  -P "${PASSWORD:?PASSWORD}" -T /usr/bin/codesign
rm -f "$work/certificate.p12"
# Lets codesign use the key without a prompt that nobody can answer.
security set-key-partition-list -S apple-tool:,apple:,codesign: \
  -s -k "$keychain_password" "$keychain" > /dev/null
# Keep the existing keychains searchable next to the new one.
existing=$(security list-keychains -d user | tr -d '"')
# shellcheck disable=SC2086
security list-keychains -d user -s "$keychain" $existing

identity=$(security find-identity "$keychain" | awk '/^ *1\)/ {print $2}')
if [[ -z $identity ]]; then
  echo "The certificate holds no signing identity." >&2
  exit 1
fi
echo "CODESIGN_IDENTITY=$identity" >> "${GITHUB_ENV:?GITHUB_ENV}"
echo "Signing with identity $identity."
