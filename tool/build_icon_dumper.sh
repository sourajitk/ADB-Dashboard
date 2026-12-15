#!/bin/sh
# Rebuilds assets/icon_dumper.jar from tool/icon_dumper/IconDumper.java.
# Needs a JDK and an Android SDK; set ANDROID_HOME to the SDK folder.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
sdk=${ANDROID_HOME:?Set ANDROID_HOME to the Android SDK folder}
android_jar=$(ls -d "$sdk"/platforms/*/android.jar | sort -V | tail -1)
d8=$(ls -d "$sdk"/build-tools/*/d8 | sort -V | tail -1)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

javac --release 8 -Xlint:-options -classpath "$android_jar" \
  -d "$work/classes" "$root/tool/icon_dumper/IconDumper.java"
"$d8" --min-api 24 --lib "$android_jar" \
  --output "$root/assets/icon_dumper.jar" \
  "$work/classes/io/github/sourajitk/adbdashboard/"*.class
echo "Built assets/icon_dumper.jar"
