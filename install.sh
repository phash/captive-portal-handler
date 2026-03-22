#!/bin/bash
# Install captive portal handler for NetworkManager

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DISPATCHER_SCRIPT="90-captive-portal"
DEST="/etc/NetworkManager/dispatcher.d/$DISPATCHER_SCRIPT"

if [[ $EUID -ne 0 ]]; then
    echo "Bitte als root ausführen: sudo $0"
    exit 1
fi

echo "Installiere Captive Portal Handler..."

cp "$SCRIPT_DIR/$DISPATCHER_SCRIPT" "$DEST"
chown root:root "$DEST"
chmod 755 "$DEST"

echo "Installiert: $DEST"
echo ""
echo "Teste mit: sudo /etc/NetworkManager/dispatcher.d/90-captive-portal wlan0 connectivity-change"
echo "Logs:      journalctl -t captive-portal -f"
echo ""
echo "Trusted SSIDs können in $DEST angepasst werden (TRUSTED_SSIDS Array)."
echo "Fertig!"
