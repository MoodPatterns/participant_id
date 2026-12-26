#!/usr/bin/env bash
# Capture -> frame -> sync store screenshots for Participant Id (iOS + Android foldables).
#
# Usage:
#   tool/run_screenshots.sh [options] [locale ...]
#   locales default to: en de es
#
# Options:
#   --frame-only               Skip capture; re-frame existing iOS screenshots & sync
#   --no-sync                  Skip syncing outputs to fastlane / play_foldable folders
#   --iphone-only              Capture & frame iPhone simulator screenshots only
#   --ipad-only                Capture & frame iPad simulator screenshots only
#   --foldable-only            Capture Android foldable screenshots only (1:1, 4:3, 10:16)
#   --foldable-1-1-only        Capture Android 1:1 unfolded foldable screenshots only
#   --foldable-4-3-only        Capture Android 4:3 unfolded + 10:16 folded screenshots only
#   --foldable-4-3-folded-only Capture Android 10:16 folded outer-display screenshots only
#   --with-foldables           Capture iPhone + iPad + Android foldable screenshots
#   -h, --help                 Show this help text
#
# Prerequisites:
#   iOS:     booted-capable iOS simulators, fastlane, ImageMagick,
#            `fastlane frameit download_frames` (once).
#   Android: Android Emulator >= 37.3.10 with Google Play foldable AVDs:
#              android emulator create foldable_1_1
#              android emulator create foldable_4_3
#
# Environment overrides:
#   IPHONE_DEVICE_ID=<udid>        IPAD_DEVICE_ID=<udid>
#   FOLDABLE_1_1_AVD=<avd_name>    FOLDABLE_4_3_AVD=<avd_name>
#   ANDROID_FOLDABLE_SERIAL=<emulator-serial>  (reuse an already-booted emulator)
#   THEME_MODE=light|dark|system   (defaults to light)
set -euo pipefail

cd "$(dirname "$0")/.."

IPHONE_DEVICE_ID="${IPHONE_DEVICE_ID:-C08EB66D-3E79-418C-BAF0-545462F011C7}" # iPhone 15 Pro Max (6.7")
IPAD_DEVICE_ID="${IPAD_DEVICE_ID:-B38339E8-2F65-43F2-8C46-AD94401FC1FA}"     # iPad Pro 12.9"
FOLDABLE_1_1_AVD="${FOLDABLE_1_1_AVD:-foldable_1_1}"
FOLDABLE_4_3_AVD="${FOLDABLE_4_3_AVD:-foldable_4_3}"
ANDROID_FOLDABLE_SERIAL="${ANDROID_FOLDABLE_SERIAL:-}"
THEME_MODE="${THEME_MODE:-light}"

FRAME_ONLY=0
SYNC=1
DO_IPHONE=1
DO_IPAD=1
DO_FOLDABLE_1_1=0
DO_FOLDABLE_4_3=0
DO_FOLDABLE_4_3_FOLDED=0
LOCALES=()

for arg in "$@"; do
  case "$arg" in
    --frame-only) FRAME_ONLY=1 ;;
    --no-sync) SYNC=0 ;;
    --iphone-only)
      DO_IPHONE=1
      DO_IPAD=0
      DO_FOLDABLE_1_1=0
      DO_FOLDABLE_4_3=0
      DO_FOLDABLE_4_3_FOLDED=0
      ;;
    --ipad-only)
      DO_IPHONE=0
      DO_IPAD=1
      DO_FOLDABLE_1_1=0
      DO_FOLDABLE_4_3=0
      DO_FOLDABLE_4_3_FOLDED=0
      ;;
    --foldable-only)
      DO_IPHONE=0
      DO_IPAD=0
      DO_FOLDABLE_1_1=1
      DO_FOLDABLE_4_3=1
      DO_FOLDABLE_4_3_FOLDED=1
      ;;
    --foldable-1-1-only)
      DO_IPHONE=0
      DO_IPAD=0
      DO_FOLDABLE_1_1=1
      DO_FOLDABLE_4_3=0
      DO_FOLDABLE_4_3_FOLDED=0
      ;;
    --foldable-4-3-only)
      DO_IPHONE=0
      DO_IPAD=0
      DO_FOLDABLE_1_1=0
      DO_FOLDABLE_4_3=1
      DO_FOLDABLE_4_3_FOLDED=1
      ;;
    --foldable-4-3-folded-only)
      DO_IPHONE=0
      DO_IPAD=0
      DO_FOLDABLE_1_1=0
      DO_FOLDABLE_4_3=0
      DO_FOLDABLE_4_3_FOLDED=1
      ;;
    --with-foldables)
      DO_FOLDABLE_1_1=1
      DO_FOLDABLE_4_3=1
      DO_FOLDABLE_4_3_FOLDED=1
      ;;
    -h|--help)
      sed -n '2,31p' "$0"
      exit 0
      ;;
    -*)
      echo "Unknown flag: $arg" >&2
      exit 1
      ;;
    *)
      LOCALES+=("$arg")
      ;;
  esac
done
if [ ${#LOCALES[@]} -eq 0 ]; then LOCALES=(en de es); fi

DO_IOS=0
if [ "$DO_IPHONE" -eq 1 ] || [ "$DO_IPAD" -eq 1 ]; then DO_IOS=1; fi
DO_FOLDABLES=0
if [ "$DO_FOLDABLE_1_1" -eq 1 ] || [ "$DO_FOLDABLE_4_3" -eq 1 ] || [ "$DO_FOLDABLE_4_3_FOLDED" -eq 1 ]; then DO_FOLDABLES=1; fi

ADB_BIN=""
EMULATOR_BIN=""
STARTED_ANDROID_SERIALS=()
CURRENT_ANDROID_SERIAL=""
CURRENT_ANDROID_STARTED=0
DID_CAPTURE=0

resolve_sdk_tool() {
  local name="$1" rel="$2"
  if command -v "$name" >/dev/null 2>&1; then
    command -v "$name"
    return
  fi
  local sdk
  for sdk in "${ANDROID_HOME:-}" "${ANDROID_SDK_ROOT:-}" "$HOME/Library/Android/sdk" "$HOME/Android/Sdk"; do
    if [ -n "$sdk" ] && [ -x "$sdk/$rel" ]; then
      echo "$sdk/$rel"
      return
    fi
  done
  echo "Error: Could not find '$name'. Ensure Android SDK is installed or on PATH." >&2
  exit 1
}

stop_started_emulator() {
  local serial="$1"
  if [ -n "$serial" ] && [ -n "$ADB_BIN" ]; then
    "$ADB_BIN" -s "$serial" emu kill >/dev/null 2>&1 || true
  fi
}

cleanup_emulators() {
  if [ ${#STARTED_ANDROID_SERIALS[@]} -gt 0 ]; then
    local serial
    for serial in "${STARTED_ANDROID_SERIALS[@]}"; do
      stop_started_emulator "$serial"
    done
  fi
}
cleanup_artifacts() {
  if [ "$DID_CAPTURE" -eq 1 ]; then
    echo "== Cleaning up temporary build artifacts =="
    rm -rf .dart_tool/flutter_build
    rm -f build/flutter_driver_commands_*.log build/integration_response_data.json
  fi
}

cleanup() {
  cleanup_emulators
  cleanup_artifacts
}
trap cleanup EXIT

list_running_emulator_serials() {
  "$ADB_BIN" devices | awk 'NR>1 && $2=="device" && $1 ~ /^emulator-/ {print $1}'
}

find_running_avd_serial() {
  local target_avd="$1"
  local serial avd_name
  for serial in $(list_running_emulator_serials); do
    avd_name="$("$ADB_BIN" -s "$serial" emu avd name 2>/dev/null | head -n 1 | tr -d '\r' || true)"
    if [ "$avd_name" = "$target_avd" ]; then
      echo "$serial"
      return 0
    fi
  done
  return 1
}

wait_for_android_boot() {
  local serial="$1"
  local elapsed=0
  "$ADB_BIN" -s "$serial" wait-for-device >/dev/null 2>&1
  while [ "$elapsed" -lt 120 ]; do
    local boot_completed
    boot_completed="$("$ADB_BIN" -s "$serial" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r' || true)"
    if [ "$boot_completed" = "1" ]; then
      sleep 3
      return 0
    fi
    sleep 2
    elapsed=$((elapsed + 2))
  done
  echo "Error: Timed out waiting for Android emulator $serial to boot." >&2
  exit 1
}

# Ensures the requested AVD is booted and sets CURRENT_ANDROID_SERIAL and
# CURRENT_ANDROID_STARTED (1 if launched by this script, 0 if reused).
ensure_android_emulator() {
  local avd_name="$1"
  CURRENT_ANDROID_SERIAL=""
  CURRENT_ANDROID_STARTED=0

  if [ -n "$ANDROID_FOLDABLE_SERIAL" ]; then
    CURRENT_ANDROID_SERIAL="$ANDROID_FOLDABLE_SERIAL"
    return 0
  fi

  local existing
  if existing="$(find_running_avd_serial "$avd_name")"; then
    CURRENT_ANDROID_SERIAL="$existing"
    return 0
  fi

  if ! "$EMULATOR_BIN" -list-avds | grep -qx "$avd_name"; then
    echo "Error: Android AVD '$avd_name' not found." >&2
    echo "Create Google Play foldable AVDs once via Android CLI:" >&2
    echo "  android emulator create foldable_1_1" >&2
    echo "  android emulator create foldable_4_3" >&2
    echo "(or override with FOLDABLE_1_1_AVD=<name> / FOLDABLE_4_3_AVD=<name>)." >&2
    exit 1
  fi

  local before_list
  before_list="$(list_running_emulator_serials | tr '\n' ' ')"
  echo "== Starting Android AVD '$avd_name' ==" >&2
  "$EMULATOR_BIN" -avd "$avd_name" -no-audio -no-snapshot-save >/dev/null 2>&1 &

  local serial="" elapsed=0
  while [ "$elapsed" -lt 120 ]; do
    if serial="$(find_running_avd_serial "$avd_name")"; then
      break
    fi
    local candidate
    for candidate in $(list_running_emulator_serials); do
      case " $before_list " in
        *" $candidate "*) ;;
        *) serial="$candidate"; break ;;
      esac
    done
    if [ -n "$serial" ]; then break; fi
    sleep 2
    elapsed=$((elapsed + 2))
  done

  if [ -z "$serial" ]; then
    echo "Error: Failed to detect booted Android emulator for AVD '$avd_name'." >&2
    exit 1
  fi

  STARTED_ANDROID_SERIALS+=("$serial")
  wait_for_android_boot "$serial"
  CURRENT_ANDROID_SERIAL="$serial"
  CURRENT_ANDROID_STARTED=1
}

ensure_android_awake() {
  local serial="$1"
  local attempt=0
  "$ADB_BIN" -s "$serial" shell svc power stayon true >/dev/null 2>&1 || true
  while [ "$attempt" -lt 8 ]; do
    "$ADB_BIN" -s "$serial" shell input keyevent KEYCODE_WAKEUP >/dev/null 2>&1 || true
    "$ADB_BIN" -s "$serial" shell wm dismiss-keyguard >/dev/null 2>&1 || true
    if "$ADB_BIN" -s "$serial" shell dumpsys power 2>/dev/null | grep -q "mWakefulness=Awake"; then
      sleep 1
      return 0
    fi
    sleep 1
    attempt=$((attempt + 1))
  done
  sleep 1
}

prepare_foldable_posture() {
  local serial="$1" posture="$2"
  # Keep the outer display awake when folding the emulator (per Google Play docs).
  "$ADB_BIN" -s "$serial" shell svc power stayon true >/dev/null 2>&1 || true
  "$ADB_BIN" -s "$serial" shell settings put system fold_lock_behavior_setting stay_awake_on_fold_key >/dev/null 2>&1 || true

  case "$posture" in
    unfolded)
      "$ADB_BIN" -s "$serial" emu unfold >/dev/null 2>&1 || true
      sleep 2
      ensure_android_awake "$serial"
      "$ADB_BIN" -s "$serial" shell wm user-rotation lock 0 >/dev/null 2>&1 || true
      sleep 1
      ;;
    folded_portrait)
      "$ADB_BIN" -s "$serial" emu fold >/dev/null 2>&1 || true
      # Wait for QEMU / SurfaceFlinger to finish switching to the outer display
      # before waking it so KEYCODE_WAKEUP doesn't race with the fold sleep event.
      sleep 3
      ensure_android_awake "$serial"
      "$ADB_BIN" -s "$serial" shell wm user-rotation lock 0 >/dev/null 2>&1 || true
      sleep 1
      ;;
    *)
      echo "Unknown foldable posture: $posture" >&2
      exit 1
      ;;
  esac
}

capture_ios() {
  local device_id="$1" device_type="$2" locale="$3"
  echo "== Capturing $device_type / $locale =="
  xcrun simctl boot "$device_id" 2>/dev/null || true
  xcrun simctl bootstatus "$device_id" -b >/dev/null
  DID_CAPTURE=1
  flutter drive \
    --driver=test_driver/integration_test.dart \
    --target=integration_test/store_screenshots_test.dart \
    -d "$device_id" \
    --dart-define=TARGET_LOCALE="$locale" \
    --dart-define=DEVICE_TYPE="$device_type" \
    --dart-define=THEME_MODE="$THEME_MODE"
}

capture_android() {
  local serial="$1" device_type="$2" locale="$3"
  echo "== Capturing $device_type ($serial) / $locale =="
  DID_CAPTURE=1
  flutter drive \
    --driver=test_driver/integration_test.dart \
    --target=integration_test/store_screenshots_test.dart \
    -d "$serial" \
    --dart-define=TARGET_LOCALE="$locale" \
    --dart-define=DEVICE_TYPE="$device_type" \
    --dart-define=THEME_MODE="$THEME_MODE"
}

if [ "$FRAME_ONLY" -eq 0 ]; then
  mkdir -p screenshots

  if [ "$DO_IOS" -eq 1 ]; then
    for locale in "${LOCALES[@]}"; do
      [ "$DO_IPHONE" -eq 1 ] && capture_ios "$IPHONE_DEVICE_ID" iphone "$locale"
      [ "$DO_IPAD" -eq 1 ] && capture_ios "$IPAD_DEVICE_ID" ipad "$locale"
    done
  fi

  if [ "$DO_FOLDABLES" -eq 1 ]; then
    ADB_BIN="$(resolve_sdk_tool adb platform-tools/adb)"
    EMULATOR_BIN="$(resolve_sdk_tool emulator emulator/emulator)"

    if [ "$DO_FOLDABLE_1_1" -eq 1 ]; then
      ensure_android_emulator "$FOLDABLE_1_1_AVD"
      serial="$CURRENT_ANDROID_SERIAL"
      started="$CURRENT_ANDROID_STARTED"
      prepare_foldable_posture "$serial" unfolded
      for locale in "${LOCALES[@]}"; do
        capture_android "$serial" foldable_1_1 "$locale"
      done
      if [ "$started" -eq 1 ]; then
        stop_started_emulator "$serial"
      fi
    fi

    if [ "$DO_FOLDABLE_4_3" -eq 1 ] || [ "$DO_FOLDABLE_4_3_FOLDED" -eq 1 ]; then
      ensure_android_emulator "$FOLDABLE_4_3_AVD"
      serial="$CURRENT_ANDROID_SERIAL"
      started="$CURRENT_ANDROID_STARTED"
      # 1) 4:3 unfolded inner display (landscape, 2688x2016)
      if [ "$DO_FOLDABLE_4_3" -eq 1 ]; then
        prepare_foldable_posture "$serial" unfolded
        for locale in "${LOCALES[@]}"; do
          capture_android "$serial" foldable_4_3 "$locale"
        done
      fi
      # 2) 10:16 folded outer display (portrait, 1260x2016)
      if [ "$DO_FOLDABLE_4_3_FOLDED" -eq 1 ]; then
        prepare_foldable_posture "$serial" folded_portrait
        for locale in "${LOCALES[@]}"; do
          capture_android "$serial" foldable_4_3_folded "$locale"
        done
      fi
      if [ "$started" -eq 1 ]; then
        stop_started_emulator "$serial"
      fi
    fi
  fi
fi

if [ "$DO_IOS" -eq 1 ]; then
  echo "== Preparing frameit input =="
  python3 tool/screenshots/frame_setup.py "${LOCALES[@]}"

  echo "== Framing =="
  if [ "$DO_IPHONE" -eq 1 ]; then (cd screenshots/iphone && fastlane frameit); fi
  if [ "$DO_IPAD" -eq 1 ]; then (cd screenshots/ipad && fastlane frameit); fi
fi

if [ "$SYNC" -eq 1 ]; then
  echo "== Syncing screenshots =="
  if [ "$DO_IOS" -eq 0 ] && [ "$DO_FOLDABLES" -eq 1 ]; then
    python3 tool/screenshots/sync_screenshots.py --foldable-only
  else
    python3 tool/screenshots/sync_screenshots.py
  fi

  if [ "$DO_IOS" -eq 1 ]; then
    echo "== Removing intermediate frameit staging directories =="
    [ "$DO_IPHONE" -eq 1 ] && rm -rf screenshots/iphone
    [ "$DO_IPAD" -eq 1 ] && rm -rf screenshots/ipad
  fi
fi

echo "Done. Review in tool/screenshots/gallery.html (foldables staged in screenshots/play_foldable/)"
