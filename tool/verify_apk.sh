#!/usr/bin/env bash
# Checks that an APK is a real BookTrack release build:
#   not debuggable, signed with the BookTrack certificate (not Android Debug),
#   INTERNET and CAMERA declared, and the env file compiled in (ENV=prod by default).
# Usage:
#   bash tool/verify_apk.sh path/to/app.apk [expected-env]
#   bash tool/verify_apk.sh --installed [device-serial] [expected-env]
# Needs JAVA_HOME for apksigner, e.g. C:/Program Files/Android/Android Studio/jbr
set -uo pipefail
CERT=a93941cf5f06d02edcc1f845f2e8e9d85015c8bf0ef22399d8c37092960b55be
SDK="${ANDROID_HOME:-$LOCALAPPDATA/Android/Sdk}"
BT=$(ls -d "$SDK"/build-tools/* | sort -V | tail -1)
ADB="$SDK/platform-tools/adb"
export JAVA_HOME="${JAVA_HOME:-C:/Program Files/Android/Android Studio/jbr}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

if [ "${1:-}" = "--installed" ]; then
  serial="${2:-emulator-5554}"; want="${3:-prod}"
  path=$("$ADB" -s "$serial" shell pm path com.bakdaulet.booktrack | tr -d '\r' | head -1 | sed 's/^package://')
  [ -n "$path" ] || { echo "FAIL not installed on $serial"; exit 1; }
  local_apk=$(cygpath -m "$tmp/app.apk" 2>/dev/null || echo "$tmp/app.apk")
  MSYS_NO_PATHCONV=1 "$ADB" -s "$serial" pull "$path" "$local_apk" >/dev/null
  apk="$tmp/app.apk"
else
  apk="${1:?apk path}"; want="${2:-prod}"
fi

fail=0
ok() { echo "ok   $*"; }
bad() { echo "FAIL $*"; fail=1; }

[ -s "$apk" ] || { echo "FAIL no APK at $apk"; exit 1; }
badging=$("$BT/aapt2" dump badging "$apk") || { echo "FAIL aapt2 cannot read $apk"; exit 1; }
echo "$badging" | grep -oE "^package: name='[^']+' versionCode='[0-9]+' versionName='[^']+'"
echo "sha256 $(sha256sum "$apk" | cut -c1-64)"
if echo "$badging" | grep -q application-debuggable; then bad "debuggable (debug build)"; else ok "not debuggable"; fi
if echo "$badging" | grep -q "name='android.permission.INTERNET'"; then ok "INTERNET"; else bad "no INTERNET"; fi
if echo "$badging" | grep -q "name='android.permission.CAMERA'"; then ok "CAMERA"; else bad "no CAMERA"; fi

certs=$("$BT/apksigner.bat" verify --print-certs "$apk" 2>/dev/null || "$BT/apksigner" verify --print-certs "$apk" 2>/dev/null)
digest=$(echo "$certs" | grep -m1 "certificate SHA-256" | awk '{print $NF}')
if [ "$digest" = "$CERT" ]; then ok "signed with the BookTrack key"; else bad "signer $digest ($(echo "$certs" | grep -m1 'DN:' | cut -d: -f2-))"; fi

python -I -c "import zipfile,sys
z=zipfile.ZipFile(sys.argv[1]); n=[x for x in z.namelist() if x.endswith('libapp.so')]
open(sys.argv[2],'wb').write(z.read(n[0]) if n else b'')" "$apk" "$tmp/libapp.so"
if [ ! -s "$tmp/libapp.so" ]; then
  bad "no AOT libapp.so (JIT debug build)"
else
  words=$(strings -n 4 "$tmp/libapp.so" | grep -xE "prod|dev|local" | sort -u | tr '\n' ' ')
  if [ "$words" = "$want " ]; then ok "ENV=$want compiled in"; else bad "ENV strings: '$words', expected '$want'"; fi
fi
exit $fail
