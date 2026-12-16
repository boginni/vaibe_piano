#!/usr/bin/env bash
# Builds Vaibe Piano for macOS and installs it for the current user, in
# ~/Applications, so it shows up in Launchpad and Spotlight. Run it again
# after changing the code to update the installed copy.
#
#   ./install_macos.sh              build and install (or update)
#   ./install_macos.sh --dmg        build a disk image to install on another Mac
#   ./install_macos.sh --uninstall  remove the app
set -euo pipefail

app_name="Vaibe Piano"
install_dir="$HOME/Applications"
app="$install_dir/$app_name.app"
project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
built_app="$project_dir/build/macos/Build/Products/Release/$app_name.app"

if [[ "$(uname)" != Darwin ]]; then
  echo "This script is for macOS; use ./install.sh on Linux." >&2
  exit 1
fi

build() {
  echo "Building..."
  (cd "$project_dir" && flutter build macos --release)
}

case "${1:-}" in
  --uninstall)
    rm -rf "$app"
    echo "$app_name uninstalled."
    exit 0
    ;;
  --dmg)
    build
    dmg="$project_dir/build/$app_name.dmg"
    staging="$(mktemp -d)"
    trap 'rm -rf "$staging"' EXIT
    cp -R "$built_app" "$staging/"
    ln -s /Applications "$staging/Applications"
    rm -f "$dmg"
    hdiutil create -volname "$app_name" -srcfolder "$staging" -ov \
      -format UDZO "$dmg" >/dev/null
    echo "Disk image: $dmg"
    exit 0
    ;;
  "") ;;
  *)
    echo "usage: $0 [--dmg | --uninstall]" >&2
    exit 2
    ;;
esac

if pgrep -xq "$app_name"; then
  echo "$app_name is running; quit it first so it can be replaced." >&2
  exit 1
fi

build

# Copy next to the old install and swap, so a failed copy never leaves a
# half-updated app behind.
mkdir -p "$install_dir"
staging="$app.new"
rm -rf "$staging"
cp -R "$built_app" "$staging"
rm -rf "$app"
mv "$staging" "$app"

# The build's copy registers itself with Launch Services too, so Spotlight,
# Launchpad and "Open With" would show two Vaibe Pianos and might open a
# file with the build's copy. Only the installed one stays registered.
lsregister=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
"$lsregister" -u "$built_app" 2>/dev/null || true
"$lsregister" -f "$app" 2>/dev/null || true

echo "$app_name installed to $app"
