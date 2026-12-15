#!/usr/bin/env bash
# Builds Vaibe Piano and installs it for the current user so it shows up in
# the desktop's app menu. Run it again after changing the code to update the
# installed copy.
#
#   ./install.sh              build and install (or update)
#   ./install.sh --uninstall  remove the app and its menu entry
set -euo pipefail

app_id=dev.bfranca.vaibe_piano
install_dir="$HOME/.local/share/vaibe_piano"
desktop_file="$HOME/.local/share/applications/$app_id.desktop"
mime_dir="$HOME/.local/share/mime"
mime_file="$mime_dir/packages/$app_id.xml"
project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

refresh_menu() {
  if command -v update-mime-database >/dev/null; then
    update-mime-database "$mime_dir" || true
  fi
  if command -v update-desktop-database >/dev/null; then
    update-desktop-database "$(dirname "$desktop_file")" || true
  fi
}

if [[ "${1:-}" == --uninstall ]]; then
  rm -rf "$install_dir"
  rm -f "$desktop_file" "$mime_file"
  refresh_menu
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
cp -a "$project_dir/build/linux/x64/release/bundle/." "$staging/"
cp "$project_dir/linux/runner/resources/app_icon.png" "$staging/app_icon.png"
rm -rf "$install_dir"
mv "$staging" "$install_dir"

# MusicXML's types, so file managers offer the app under "Open with".
mkdir -p "$(dirname "$mime_file")"
cp "$project_dir/linux/packaging/$app_id.mime.xml" "$mime_file"

mkdir -p "$(dirname "$desktop_file")"
cat >"$desktop_file" <<EOF
[Desktop Entry]
Type=Application
Name=Vaibe Piano
Comment=A virtual piano with MIDI keyboard support
Exec=$install_dir/vaibe_piano %F
MimeType=application/vnd.recordare.musicxml;application/vnd.recordare.musicxml+xml;audio/x-soundfont;
Icon=$install_dir/app_icon.png
Categories=AudioVideo;Audio;Music;
Keywords=piano;midi;keyboard;metronome;music;
StartupWMClass=$app_id
Terminal=false
EOF
refresh_menu

echo "Vaibe Piano installed to $install_dir"
