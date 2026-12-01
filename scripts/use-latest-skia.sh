#!/usr/bin/env bash
# For CI: installs the newest react-native-skia in the v3 demo apps. Don't commit the changes.
set -euo pipefail
cd "$(dirname "$0")/.."

version=$(npm view react-native-skia version)
echo "Using react-native-skia@$version"
# Both, since they share one hoisted node_modules.
for app in apps/app apps/app-skia3; do
  node -e '
    const fs = require("node:fs")
    const [file, version] = process.argv.slice(1)
    const manifest = JSON.parse(fs.readFileSync(file, "utf8"))
    manifest.dependencies["react-native-skia"] = version
    fs.writeFileSync(file, `${JSON.stringify(manifest, null, 2)}\n`)
  ' "$app/package.json" "$version"
done
bun install

installed=$(node -p 'require("./node_modules/react-native-skia/package.json").version')
if [ "$installed" != "$version" ]; then
  echo "Installed react-native-skia@$installed, not $version" >&2
  exit 1
fi
