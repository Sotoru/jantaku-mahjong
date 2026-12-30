#!/usr/bin/env bash
# Builds the web client and zips it into the native app's assets, so a host
# can serve it to browsers on the LAN. Run before a native release build.
set -euo pipefail
cd "$(dirname "$0")/.."
# The web build must not contain the previous bundle (it is an app asset too).
rm -f assets/web/web.zip
# MSYS_NO_PATHCONV: Git Bash on Windows would turn "/" into its install path.
MSYS_NO_PATHCONV=1 flutter build web --release --base-href /
rm -rf build/web/assets/assets/web
if [ "${ZIP:-zip}" = 7z ]; then
  (cd build/web && 7z a -tzip ../../assets/web/web.zip . '-xr!*.symbols' >/dev/null)
else
  (cd build/web && zip -qr ../../assets/web/web.zip . -x '*.symbols')
fi
echo "assets/web/web.zip: $(du -h assets/web/web.zip | cut -f1)"
