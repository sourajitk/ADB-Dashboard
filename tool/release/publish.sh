#!/usr/bin/env bash
# Publishes what build.sh made as a GitHub release: pushes the commit to main,
# tags it and uploads the files.
#   tool/release/publish.sh <version>
# gh runs in the release container. Sign in once with:
#   tool/release/publish.sh login
set -euo pipefail
cd "$(dirname "$0")/../.."

github() {
  docker run --rm "${@:2}" -v adb-dashboard-gh:/root/.config/gh \
    adb-dashboard-release:arm64 bash -c "$1"
}

version=${1:?version or login}
if [[ $version == login ]]; then
  github 'gh auth login --hostname github.com --git-protocol https --web' -it
  exit
fi

repo=sourajitk/ADB-Dashboard
tag="v$version"
files="$PWD/dist/$version"
commit=$(cat "$files.commit")

for file in linux-arm64.tar.gz linux-x64.tar.gz macos-arm64.zip \
  macos-x86_64.zip windows-arm64.zip windows-arm64-setup.exe \
  windows-x64.zip windows-x64-setup.exe; do
  if [[ ! -s $files/adb-dashboard-$version-$file ]]; then
    echo "$files has no $file." >&2
    exit 1
  fi
done
(cd "$files" && shasum -a 256 --check --quiet SHA256SUMS.txt)

# Everything that can fail is checked before anything is pushed.
github 'gh auth status' > /dev/null
if github "gh release view $tag --repo $repo" > /dev/null 2>&1; then
  echo "$tag is already published." >&2
  exit 1
fi
if ! git rev-parse --quiet --verify "refs/tags/$tag" > /dev/null; then
  git tag "$tag" "$commit"
fi
if [[ $(git rev-parse "$tag^{commit}") != "$commit" ]]; then
  echo "$tag is on another commit than the one that was built." >&2
  exit 1
fi

git push origin "$commit:refs/heads/main" "refs/tags/$tag"
github "gh release create $tag /dist/* --repo $repo --verify-tag \
  --title 'ADB Dashboard $version' --notes-file /notes.md --generate-notes" \
  -v "$files:/dist:ro" -v "$PWD/tool/release/notes.md:/notes.md:ro"
