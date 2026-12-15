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
# The menu entry of the id the app had before; started without the file, it
# showed as a second Vaibe Piano under "Open with".
old_desktop_file="$HOME/.local/share/applications/com.example.vaibe_piano.desktop"
mime_apps="${XDG_CONFIG_HOME:-$HOME/.config}/mimeapps.list"
icon_theme="$HOME/.local/share/icons/hicolor"
# Opened by a double click. A .xml is plain XML to the desktop, whatever is
# in it, so the app is only offered for it under "Open with".
default_types=(application/vnd.recordare.musicxml application/vnd.recordare.musicxml+xml audio/x-soundfont)
offered_types=("${default_types[@]}" application/xml)

# The scores' and SoundFonts' icons (tool/make_file_icons.py draws them).
file_icons() {
  (cd "$project_dir/linux/packaging/icons" && find . -name '*.png')
}

refresh_menu() {
  if command -v gtk-update-icon-cache >/dev/null && [[ -d "$icon_theme" ]]; then
    gtk-update-icon-cache -f -t -q "$icon_theme" || true
  fi
  if command -v update-mime-database >/dev/null; then
    update-mime-database "$mime_dir" || true
  fi
  if command -v update-desktop-database >/dev/null; then
    update-desktop-database "$(dirname "$desktop_file")" || true
  fi
}

if [[ "${1:-}" == --uninstall ]]; then
  rm -rf "$install_dir"
  rm -f "$desktop_file" "$old_desktop_file" "$mime_file"
  while read -r icon; do
    rm -f "$icon_theme/${icon%/*}/mimetypes/${icon##*/}"
  done < <(file_icons)
  if [[ -f "$mime_apps" ]]; then
    sed -i "/^[^=]*=$app_id\.desktop;\?$/d" "$mime_apps"
  fi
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
mkdir -p "$(dirname "$install_dir")"
cp -a "$project_dir/build/linux/x64/release/bundle/." "$staging/"
cp "$project_dir/linux/runner/resources/app_icon.png" "$staging/app_icon.png"
rm -rf "$install_dir"
mv "$staging" "$install_dir"

# MusicXML's types, so file managers offer the app under "Open with".
mkdir -p "$(dirname "$mime_file")"
cp "$project_dir/linux/packaging/$app_id.mime.xml" "$mime_file"
while read -r icon; do
  mkdir -p "$icon_theme/${icon%/*}/mimetypes"
  cp "$project_dir/linux/packaging/icons/$icon" "$icon_theme/${icon%/*}/mimetypes/${icon##*/}"
done < <(file_icons)

mkdir -p "$(dirname "$desktop_file")"
rm -f "$old_desktop_file"
cat >"$desktop_file" <<EOF
[Desktop Entry]
Type=Application
Name=Vaibe Piano
Comment=A virtual piano with MIDI keyboard support
Exec=$install_dir/vaibe_piano %F
MimeType=$(IFS=';'; echo "${offered_types[*]}");
Icon=$install_dir/app_icon.png
Categories=AudioVideo;Audio;Music;
Keywords=piano;midi;keyboard;metronome;music;
StartupWMClass=$app_id
Terminal=false
EOF
refresh_menu
if command -v xdg-mime >/dev/null; then
  mkdir -p "$(dirname "$mime_apps")"
  touch "$mime_apps"
  xdg-mime default "$app_id.desktop" "${default_types[@]}" || true
fi

echo "Vaibe Piano installed to $install_dir"
