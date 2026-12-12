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
[[ $(adb -s "$serial" shell settings get global airplane_mode_on | tr -d '\r') == 1 ]]
for attempt in {1..15}; do
  wifi=$(adb -s "$serial" shell settings get global wifi_on | tr -d '\r')
  [[ $wifi == 0 ]] && break
  sleep 1
done
[[ $wifi == 0 ]]

release=build/app/outputs/flutter-apk/app-release.apk
if [[ -f $release ]]; then
  adb -s "$serial" install -r "$release" | tee android-evidence/release-install.log
  adb -s "$serial" shell am start -W com.emreedonmez.novastore/.MainActivity | tee -a android-evidence/release-install.log
  grep -q 'Status: ok' android-evidence/release-install.log
  adb -s "$serial" shell am force-stop com.emreedonmez.novastore
fi

flutter test integration_test -d "$serial" --reporter expanded 2>&1 | tee android-evidence/integration-test.log

if [[ ${1:-} == --capture ]]; then
  adb -s "$serial" shell wm size >android-evidence/display.log
  adb -s "$serial" shell wm density >>android-evidence/display.log
  adb -s "$serial" shell getprop ro.product.model >>android-evidence/display.log
  adb -s "$serial" shell getprop ro.build.version.sdk >>android-evidence/display.log
  adb -s "$serial" shell settings get global airplane_mode_on >>android-evidence/display.log
  flutter drive --no-pub -d "$serial" --driver=scripts/screenshot_driver.dart \
    --target=integration_test/novastore_flow_test.dart --dart-define=CAPTURE_SCREENS=true \
    2>&1 | tee android-evidence/screenshot-capture.log
fi
