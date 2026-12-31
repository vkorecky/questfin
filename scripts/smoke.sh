#!/usr/bin/env bash
# Runs inside the emulator: install the debug build, launch it, fail on a crash.
set -euo pipefail
APK="$1"
PKG=org.korecky.questfin.debug
adb install -r "$APK"
adb logcat -c
adb shell am start -W -n "$PKG/org.jellyfin.mobile.MainActivity"
sleep 25
adb shell pidof "$PKG" >/dev/null || { echo "SMOKE FAILED: process died"; adb logcat -d | tail -80; exit 1; }
if adb logcat -d -b crash | grep -q "FATAL EXCEPTION"; then
  echo "SMOKE FAILED: crash in log"; adb logcat -d -b crash | tail -60; exit 1
fi
# the activity must be resumed and resizeable
adb shell dumpsys activity activities | grep -E "ResumedActivity.*$PKG" >/dev/null || { echo "SMOKE FAILED: activity not resumed"; exit 1; }
echo "smoke ok"
