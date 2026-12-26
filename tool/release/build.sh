#!/usr/bin/env bash
# Builds every release file on this Mac, into dist/<version>:
#   tool/release/build.sh [commit]
# Linux is built in containers and Windows in a Parallels VM, always from a
# clean copy of the commit. See "Releasing" in README.md.
set -euo pipefail
cd "$(dirname "$0")/../.."

vm=${WINDOWS_VM:-Windows 11 IoT Enterprise LTSC}
vm_root='C:\adb-dashboard-release'
image=adb-dashboard-release

commit=$(git rev-parse --verify "${1:-HEAD}^{commit}")
version=$(git show "$commit:pubspec.yaml" |
  sed -n 's/^version: *\([^+]*\).*/\1/p')
flutter_version=$(git show "$commit:.github/workflows/release.yml" |
  sed -n 's/^ *FLUTTER_VERSION: *//p')
name="adb-dashboard-$version"
out="$PWD/dist/$version"
logs="$PWD/dist/logs"
work=$(mktemp -d)
vm_was_started=

cleanup() {
  rm -rf "$work"
  # Only if it was not in use before.
  if [[ -n $vm_was_started ]]; then
    prlctl suspend "$vm" > /dev/null || true
  fi
}
trap cleanup EXIT

if [[ $(flutter --version) != "Flutter $flutter_version "* ]]; then
  echo "This Mac's Flutter is not $flutter_version, which CI uses." >&2
  exit 1
fi

# Runs a script in a container. It gets the source as a clean folder, and what
# it writes to file descriptor 3 comes out as this function's output.
in_container() {
  local cpu=$1 script=$2
  git archive "$commit" | docker run --rm -i --platform "linux/$cpu" \
    --cpus 6 -v "$image-pub-$cpu:/pub-cache" "$image:$cpu" \
    bash -euo pipefail -c "exec 3>&1 1>&2; tar -xf -
      flutter pub get --enforce-lockfile
      $script"
}

build_image() {
  docker build --platform "linux/$1" -t "$image:$1" \
    --build-arg "FLUTTER_VERSION=$flutter_version" - < tool/release/Dockerfile
}

check() {
  in_container arm64 'dart format --output=none --set-exit-if-changed lib test
    flutter analyze --fatal-infos --fatal-warnings
    flutter test'
}

# Takes Docker's name for the CPU type and the one used in file names.
linux() {
  local folder="$name-linux-$2"
  in_container "$1" "flutter build linux --release
    mv build/linux/$2/release/bundle $folder
    tar -cz --owner=0 --group=0 $folder >&3" > "$work/dist/$folder.tar.gz"
}

macos() {
  mkdir "$work/macos"
  git archive "$commit" | tar -x -C "$work/macos"
  cd "$work/macos"
  flutter pub get --enforce-lockfile
  flutter build macos --release
  local identity=${CODESIGN_IDENTITY:-}
  if [[ -z $identity && $(security find-identity -p codesigning) == \
    *'"ADB Dashboard Self-Signed"'* ]]; then
    identity='ADB Dashboard Self-Signed'
  fi
  CODESIGN_IDENTITY=$identity tool/package_macos.sh "$version" "$work/dist"
}

# Runs a command in the VM, with $vm_input as its input if that is set. Now and
# then prlctl 27 fails with this error before the command has started. Only
# that is tried again.
in_vm() {
  local errors="$work/vm-errors" code tries=0
  while true; do
    code=0
    prlctl exec "$vm" "$@" < "${vm_input:-/dev/null}" 2> "$errors" || code=$?
    cat "$errors" >&2
    if ((code != 255 || ++tries >= 6)) || ! grep -q '^PrlJob_Get' "$errors"
    then
      return "$code"
    fi
    sleep 1
  done
}

# The files go in and out through the VM's input and output, so it needs no
# access to this Mac's folders.
windows() {
  local source="$vm_root\\src" scripts="$vm_root\\src\\tool\\release" arch file
  in_vm cmd /c \
    "(if exist $source rmdir /s /q $source) & mkdir $source"
  git archive --output "$work/source.tar" "$commit"
  vm_input="$work/source.tar" in_vm tar -xf - -C "$source"
  in_vm powershell -NoProfile -ExecutionPolicy Bypass \
    -File "$scripts\\windows_tools.ps1" \
    -Root "$vm_root" -FlutterVersion "$flutter_version"
  for arch in arm64 x64; do
    in_vm "$vm_root\\pwsh\\pwsh.exe" -NoProfile \
      -ExecutionPolicy Bypass -File "$scripts\\windows_build.ps1" \
      -Root "$vm_root" -Architecture "$arch" -Version "$version"
    for file in "$name-windows-$arch.zip" "$name-windows-$arch-setup.exe"; do
      in_vm cmd /c "type $source\\dist\\$file" > "$work/dist/$file"
    done
    in_vm cmd /c "type $source\\build\\$arch.sha256" |
      tr -d '\r' > "$work/$arch.sha256"
    [[ $(wc -l < "$work/$arch.sha256") -eq 2 ]]
    (cd "$work/dist" && shasum -a 256 --check "$work/$arch.sha256")
  done
  in_vm cmd /c "rmdir /s /q $source"
}

start_vm() {
  if [[ $(prlctl list "$vm") != *running* ]]; then
    prlctl start "$vm"
    vm_was_started=1
  fi
  local tries=0
  until prlctl exec "$vm" cmd /c ver > /dev/null 2>&1; do
    if ((++tries > 60)); then
      echo "The VM \"$vm\" does not answer." >&2
      exit 1
    fi
    sleep 2
  done
}

# Runs the given jobs at once, each with its own log, and fails if any did.
jobs_pids=()
jobs_names=()
start() {
  local label=$1
  shift
  (
    set -e
    SECONDS=0
    "$@"
    echo "Finished in ${SECONDS}s."
  ) > "$logs/$label.log" 2>&1 < /dev/null &
  jobs_pids+=("$!")
  jobs_names+=("$label")
}
finish() {
  local i failed=
  for i in "${!jobs_pids[@]}"; do
    if wait "${jobs_pids[$i]}"; then
      echo "  ${jobs_names[$i]}: $(tail -n 1 "$logs/${jobs_names[$i]}.log")"
    else
      failed=1
      echo "  ${jobs_names[$i]}: FAILED, see $logs/${jobs_names[$i]}.log" >&2
      tail -n 15 "$logs/${jobs_names[$i]}.log" >&2
    fi
  done
  jobs_pids=()
  jobs_names=()
  [[ -z $failed ]]
}

mkdir -p "$logs" "$work/dist"
echo "Building $version from ${commit:0:7}"
start image-arm64 build_image arm64
start image-amd64 build_image amd64
start_vm
finish

start check check
start linux-arm64 linux arm64 arm64
start linux-x64 linux amd64 x64
start macos macos
start windows windows
finish

(cd "$work/dist" && shasum -a 256 -- * > SHA256SUMS.txt)
rm -rf "$out"
mv "$work/dist" "$out"
# publish.sh tags this commit.
echo "$commit" > "$out.commit"
ls -lh "$out"
