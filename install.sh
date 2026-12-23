#!/usr/bin/env bash
# Builds Linux Gaming and installs it for the current user so it shows up in
# the desktop's app menu. Run it again after changing the code to update the
# installed copy.
#
#   ./install.sh              build and install (or update)
#   ./install.sh --uninstall  remove the app and its menu entry
#
# The app's data (library, icons, prefixes in ~/.local/share/linux_gaming and
# ~/.local/share/com.example.linux_gaming) is never touched, not even when
# uninstalling.
set -euo pipefail

app_id="com.example.linux_gaming"
binary_name="linux_gaming"
project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Not ~/.local/share/linux_gaming: that is the app's own data folder.
install_dir="$HOME/.local/opt/linux_gaming"
desktop_file="$HOME/.local/share/applications/$app_id.desktop"
icon_file="$HOME/.local/share/icons/hicolor/512x512/apps/$app_id.png"
# Written by Settings → Background → Start at login; points at the installed
# binary, so it goes with it.
autostart_file="$HOME/.config/autostart/linux_gaming.desktop"

refresh_menus() {
  update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
  gtk-update-icon-cache -q -t "$HOME/.local/share/icons/hicolor" 2>/dev/null || true
}

if [[ "${1:-}" == --uninstall ]]; then
  rm -rf "$install_dir"
  rm -f "$desktop_file" "$icon_file" "$autostart_file"
  refresh_menus
  echo "Linux Gaming uninstalled. Its data was kept."
  exit 0
elif [[ $# -gt 0 ]]; then
  echo "usage: $0 [--uninstall]" >&2
  exit 2
fi

if pgrep -x "$binary_name" >/dev/null; then
  echo "Linux Gaming is running; close it first so it can be replaced." >&2
  exit 1
fi

build_arguments=(build linux --release)
if [[ -f "$project_dir/.env" ]]; then
  build_arguments+=(--dart-define-from-file=.env)
fi

echo "Building..."
(cd "$project_dir" && flutter pub get && flutter "${build_arguments[@]}")

# Copy next to the old install and swap, so a failed copy never leaves a
# half-updated app behind.
staging="$install_dir.new"
rm -rf "$staging"
mkdir -p "$(dirname "$install_dir")"
cp -a "$project_dir/build/linux/x64/release/bundle/." "$staging/"
rm -rf "$install_dir"
mv "$staging" "$install_dir"

mkdir -p "$(dirname "$icon_file")" "$(dirname "$desktop_file")"
cp "$project_dir/linux/runner/resources/app_icon.png" "$icon_file"

# StartupWMClass is the application id the runner sets (g_set_prgname), so
# the dock groups the window under this entry.
cat >"$desktop_file" <<EOF
[Desktop Entry]
Type=Application
Name=Linux Gaming
Comment=Run Windows games and Android apps
Exec="$install_dir/$binary_name"
Icon=$app_id
Terminal=false
Categories=Game;
StartupWMClass=$app_id
EOF

refresh_menus

echo "Linux Gaming installed to $install_dir"
