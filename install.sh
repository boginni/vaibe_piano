#!/usr/bin/env bash
# Builds Vaibe Piano and installs it for the current user so it shows up in
# the desktop's app menu. Run it again after changing the code to update the
# installed copy.
#
#   ./install.sh              build and install (or update)
#   ./install.sh --uninstall  remove the app and its menu entry
set -euo pipefail

install_dir="$HOME/.local/share/vaibe_piano"
project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# The menu entry of the id the app had before; started without the file, it
# showed as a second Vaibe Piano under "Open with".
old_desktop_file="$HOME/.local/share/applications/com.example.vaibe_piano.desktop"
# The menu entry, the file types and their icons (feature_open_with, from
# pubspec.yaml's feature_open_with: section), bundled with the app.
open_with="$install_dir/data/flutter_assets/packages/app_assets/assets/open_with/open_with_linux.sh"

if [[ "${1:-}" == --uninstall ]]; then
  if [[ -f "$open_with" ]]; then
    bash "$open_with" unregister
  fi
  rm -rf "$install_dir"
  rm -f "$old_desktop_file"
  echo "Vaibe Piano uninstalled."
  exit 0
elif [[ $# -gt 0 ]]; then
  echo "usage: $0 [--uninstall]" >&2
  exit 2
fi

if pgrep -x vaibe_piano >/dev/null; then
  echo "Vaibe Piano is running; close it first so it can be replaced." >&2
  exit 1
fi

echo "Building..."
(cd "$project_dir" && flutter build linux --release)

# Copy next to the old install and swap, so a failed copy never leaves a
# half-updated app behind.
staging="$install_dir.new"
rm -rf "$staging"
mkdir -p "$(dirname "$install_dir")"
cp -a "$project_dir/build/linux/x64/release/bundle/." "$staging/"
rm -rf "$install_dir"
mv "$staging" "$install_dir"

rm -f "$old_desktop_file"
bash "$open_with" register "$install_dir/vaibe_piano"

echo "Vaibe Piano installed to $install_dir"
