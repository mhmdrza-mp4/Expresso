#!/usr/bin/env bash
# Adds "Expresso" to the application menu, using the ExpressVPN icon when it can be found.
# Run it once from the Expresso folder:  bash install-linux.sh
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APPS="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
TARGET="$APPS/expresso.desktop"

# 1) find the ExpressVPN icon (prefer svg, then the largest png)
ICON=""
mapfile -t FOUND < <(find /usr/share/icons /usr/share/pixmaps /opt/expressvpn \
    "$HOME/.local/share/icons" -iname '*expressvpn*' \( -name '*.svg' -o -name '*.png' \) 2>/dev/null)
for f in "${FOUND[@]}"; do
    case "$f" in *.svg) ICON="$f"; break ;; esac
done
if [ -z "$ICON" ] && [ "${#FOUND[@]}" -gt 0 ]; then
    ICON="$(ls -S "${FOUND[@]}" | head -n 1)"
fi
[ -z "$ICON" ] && ICON="network-vpn" && echo "ExpressVPN icon not found, using a generic VPN icon."

# 2) write the launcher
mkdir -p "$APPS"
cat > "$TARGET" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Expresso
Comment=Connect ExpressVPN to the first working server
Exec=sh -c 'cd "$DIR" && exec python3 launch.py'
Terminal=true
Icon=$ICON
Categories=Network;
StartupNotify=false
DESKTOP
chmod +x "$TARGET"
command -v update-desktop-database >/dev/null && update-desktop-database "$APPS" || true

echo "Installed: $TARGET"
echo "Icon:      $ICON"
