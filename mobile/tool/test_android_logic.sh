#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
src=android/app/src/main/kotlin/com/armstrang/xueci
kotlinc "$src/BackupInbox.kt" test/drive/BackupInboxTest.kt "$src/TalkHypotheses.kt" "$src/DriveRotation.kt" \
  test/talk/TalkHypothesesTest.kt test/drive/DriveRotationTest.kt \
  -include-runtime -d "$work/check.jar"
java -cp "$work/check.jar" com.armstrang.xueci.TalkHypothesesTestKt
java -cp "$work/check.jar" com.armstrang.xueci.DriveRotationTestKt
java -cp "$work/check.jar" com.armstrang.xueci.BackupInboxTestKt
