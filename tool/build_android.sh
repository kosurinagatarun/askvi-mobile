#!/usr/bin/env bash
# The only way to make Android files for people: builds against the live server, then
# refuses to hand anything over unless both files pass check_release.py.
#   tool/build_android.sh <folder for the finished files>
set -euo pipefail
cd "$(dirname "$0")/.."
out=${1:?folder for the finished files}
version=$(sed -n 's/^version: *//p' pubspec.yaml)
name=${version%+*}
code=${version#*+}
apk="$out/AskVi-$name-code$code.apk"
aab="$out/AskVi-$name-code$code.aab"
for f in "$apk" "$aab"; do [ ! -e "$f" ] || { echo "$f is already there: raise the version first"; exit 1; }; done
flutter build apk --release --dart-define=API_BASE=https://api.askvi.ae
flutter build appbundle --release --dart-define=API_BASE=https://api.askvi.ae
python3 tool/check_release.py build/app/outputs/flutter-apk/app-release.apk build/app/outputs/bundle/release/app-release.aab
mkdir -p "$out"
cp build/app/outputs/flutter-apk/app-release.apk "$apk"
cp build/app/outputs/bundle/release/app-release.aab "$aab"
echo "READY $apk"
echo "READY $aab"
