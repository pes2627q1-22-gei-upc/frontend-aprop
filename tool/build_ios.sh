#!/bin/sh
# TODO(DP-109): confirm the team's signing/export method before distributing.
set -eu

usage() {
  echo 'Usage: sh tool/build_ios.sh check | archive | ipa /absolute/path/ExportOptions.plist'
}
fail() { echo "Error: $*" >&2; exit 1; }

mode=${1:-check}
case "$mode" in
  check|archive) [ "$#" -le 1 ] || { usage >&2; exit 2; } ;;
  ipa) [ "$#" -eq 2 ] || { usage >&2; exit 2; } ;;
  *) usage >&2; exit 2 ;;
esac

[ "$(uname -s)" = Darwin ] || fail 'iOS builds require macOS and full Xcode.'
xcodebuild -version >/dev/null 2>&1 || fail 'Install and open full Xcode, then select its developer tools. See docs/ios-build.md.'
xcrun --sdk iphoneos --show-sdk-path >/dev/null 2>&1 || fail 'Install iOS platform support in Xcode.'

flutter_bin=${FLUTTER_BIN:-flutter}
command -v "$flutter_bin" >/dev/null 2>&1 || fail 'Flutter not found. Set FLUTTER_BIN to its executable.'
# Resolve before changing directories, including relative FLUTTER_BIN paths.
flutter_bin=$(command -v "$flutter_bin")
case "$flutter_bin" in /*) ;; *) flutter_bin="$(pwd)/$flutter_bin" ;; esac

if [ "$mode" = ipa ]; then
  export_options=$2
  case "$export_options" in /*) ;; *) fail 'Use an absolute path for ExportOptions.plist.' ;; esac
  [ -f "$export_options" ] || fail 'ExportOptions.plist does not exist.'
  # An Xcode plist can request destination=upload. Packaging must never publish.
  python3 - "$export_options" <<'PY'
import plistlib
import sys

try:
    with open(sys.argv[1], 'rb') as source:
        options = plistlib.load(source)
except (OSError, ValueError, plistlib.InvalidFileException):
    sys.exit('Error: Invalid ExportOptions.plist.')
if not isinstance(options, dict) or options.get('destination', 'export') != 'export':
    sys.exit('Error: Only local export is allowed; destination must be export, never upload.')
PY
fi

cd "$(dirname "$0")/.."
echo 'Toolchain available. This does not validate Apple signing or native service configuration.'
echo 'Firebase, Google OAuth, Maps and signing require local setup and device validation. See docs/ios-build.md.'
[ "$mode" != check ] || exit 0
[ -f lib/firebase_options.dart ] || fail 'Generate the local Firebase configuration first; see docs/firebase-auth.md.'
if [ "$mode" = ipa ]; then
  python3 tool/configure_ios_firebase.py --require-maps
else
  python3 tool/configure_ios_firebase.py
fi

"$flutter_bin" pub get --enforce-lockfile
if [ "$mode" = archive ]; then
  "$flutter_bin" build ipa --release --no-codesign
  echo 'Unsigned archive only: build/ios/archive/Runner.xcarchive. No installable IPA was generated.'
  exit 0
fi

# Flutter can finish successfully even if the Xcode IPA export fails. Never
# report a previous IPA as the result of this invocation.
marker=$(mktemp "${TMPDIR:-/tmp}/aprop-ios-build.XXXXXX")
trap 'rm -f "$marker"' EXIT HUP INT TERM
"$flutter_bin" build ipa --release --export-options-plist="$export_options"
if [ ! -d build/ios/ipa ]; then
  fail 'No IPA exported. Check Xcode signing/export errors above.'
fi
fresh_ipa=$(find build/ios/ipa -type f -name '*.ipa' -newer "$marker" -print -quit)
[ -n "$fresh_ipa" ] || fail 'No new IPA exported. An old artifact is not a successful build.'
unzip -t "$fresh_ipa" >/dev/null || fail 'Exported IPA is not a valid ZIP archive.'
echo "IPA exported: $fresh_ipa"
echo 'Device installation and functional validation are still required before delivery.'
