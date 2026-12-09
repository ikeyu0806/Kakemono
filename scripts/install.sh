#!/bin/bash
# Builds Kakemono.app and puts it in /Applications, replacing an older copy.
set -euo pipefail
cd "$(dirname "$0")/.."

scripts/bundle.sh
osascript -e 'quit app id "dev.ikeyu.kakemono"' 2>/dev/null || true
rm -rf /Applications/Kakemono.app
cp -R build/Kakemono.app /Applications/Kakemono.app
open /Applications/Kakemono.app
echo "/Applications/Kakemono.app"
