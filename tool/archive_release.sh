#!/usr/bin/env bash
# Copies the split release APKs and the debug symbols of one version into
# release_archive/v<version>/ (ignored by git), writes SHA256SUMS and a zip,
# and makes the files read-only. Refuses to run if the version exists, so a
# later build can never overwrite an archived release.
# Usage: bash tool/archive_release.sh 1.0.0+2
set -euo pipefail
full="${1:?version like 1.0.0+2}"
name="v${full%%+*}"
dest="release_archive/$name"
symbols="symbols/$full"
apks=(build/app/outputs/flutter-apk/app-{armeabi-v7a,arm64-v8a,x86_64}-release.apk)

if [ -e "$dest" ] || [ -e "release_archive/booktrack-$name.zip" ]; then
  echo "refusing: $dest already exists" >&2
  exit 1
fi
for f in "${apks[@]}"; do [ -f "$f" ] || { echo "missing $f" >&2; exit 1; }; done
[ -d "$symbols" ] || { echo "missing $symbols" >&2; exit 1; }

mkdir -p "$dest/apk" "$dest/symbols"
for f in "${apks[@]}"; do
  cp "$f" "$dest/apk/booktrack-$name-$(basename "$f" | sed 's/^app-//')"
done
cp "$symbols"/* "$dest/symbols/"
(cd "$dest" && sha256sum apk/* symbols/* > SHA256SUMS)
(cd release_archive && python -c "import shutil,sys; shutil.make_archive(sys.argv[1], 'zip', '.', sys.argv[2])" "booktrack-$name" "$name")
chmod -R a-w "$dest" "release_archive/booktrack-$name.zip"
attrib +R "$(cygpath -w "$dest")\\*" /S >/dev/null 2>&1 || true
attrib +R "$(cygpath -w "release_archive/booktrack-$name.zip")" >/dev/null 2>&1 || true
echo "archived $dest"
