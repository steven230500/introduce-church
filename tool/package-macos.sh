#!/bin/bash
set -euo pipefail
app=${1:?expected path to Introduce.app}
output=${2:?expected output DMG}
codesign --verify --deep --strict "$app"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
ditto "$app" "$stage/Introduce.app"
ln -s /Applications "$stage/Applications"
hdiutil create -volname Introduce -srcfolder "$stage" -fs HFS+ -format UDZO "$output"
hdiutil verify "$output"
