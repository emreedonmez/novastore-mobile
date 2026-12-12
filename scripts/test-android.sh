#!/usr/bin/env bash
set -euo pipefail

mkdir -p android-evidence
serial=$(adb -e get-serialno)
log() {
  adb -s "$serial" logcat -d -s flutter AndroidRuntime >android-evidence/android-logcat.log || true
}
trap log EXIT

adb -s "$serial" logcat -c
adb -s "$serial" shell cmd connectivity airplane-mode enable
adb -s "$serial" shell svc wifi disable
adb -s "$serial" shell svc data disable
[[ $(adb -s "$serial" shell settings get global airplane_mode_on | tr -d '\r') == 1 ]]
flutter test integration_test -d "$serial" --reporter expanded 2>&1 | tee android-evidence/integration-test.log

if [[ ${1:-} == --capture ]]; then
  adb -s "$serial" shell wm size >android-evidence/display.log
  adb -s "$serial" shell wm density >>android-evidence/display.log
  adb -s "$serial" shell getprop ro.product.model >>android-evidence/display.log
  adb -s "$serial" shell getprop ro.build.version.sdk >>android-evidence/display.log
  flutter drive --no-pub -d "$serial" --driver=scripts/screenshot_driver.dart \
    --target=integration_test/novastore_flow_test.dart --dart-define=CAPTURE_SCREENS=true \
    2>&1 | tee android-evidence/screenshot-capture.log
fi
