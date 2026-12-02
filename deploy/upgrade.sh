#!/bin/bash
# Update program files on a hub that is already installed.
# Usage, as root on the hub:  chmod +x deploy/upgrade.sh && ./deploy/upgrade.sh
# The release archive does not mark this script executable. /opt/petchatz-hub/upgrade.sh is installed executable.
# Downloads release 1.2.1 from GitHub with wget. Leaves settings, the database,
# certificates, TURN config, the tunnel token, the logo, and idle pictures alone.
# PETCHATZ_VERSION overrides 1.2.1. PETCHATZ_ARCHIVE overrides the download URL.
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run as root on the hub machine." >&2
  exit 1
fi

DEST=/opt/petchatz-hub
if [[ ! -f "$DEST/config.json" ]]; then
  echo "No hub is installed at $DEST. Run deploy/setup.sh first." >&2
  exit 1
fi

VERSION="${PETCHATZ_VERSION:-1.2.1}"
ARCHIVE="${PETCHATZ_ARCHIVE:-https://github.com/hiway65n/petchatzOpenServer/archive/refs/tags/v${VERSION}.tar.gz}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

if ! command -v wget >/dev/null 2>&1; then
  apt-get update -qq
  apt-get install -y -qq wget
fi
wget -O "$WORK/src.tar.gz" "$ARCHIVE"

tar -xzf "$WORK/src.tar.gz" -C "$WORK"
SRC="$(echo "$WORK"/petchatzOpenServer-*)"
if [[ ! -f "$SRC/hub/server.py" ]]; then
  echo "The download did not include the hub program." >&2
  exit 1
fi

install -d -m 755 "$DEST"
install -m 644 \
  "$SRC/hub/server.py" \
  "$SRC/hub/device.html" \
  "$SRC/hub/login.html" \
  "$SRC/hub/calls.html" \
  "$SRC/hub/users.html" \
  "$SRC/hub/devices.html" \
  "$SRC/hub/settings.html" \
  "$SRC/hub/schedule.html" \
  "$SRC/hub/audit.html" \
  "$SRC/hub/diag.html" \
  "$SRC/hub/help.html" \
  "$SRC/hub/app.css" \
  "$SRC/hub/common.js" \
  "$DEST/"

if [[ -f "$SRC/hub/petchatz-hub.service" ]]; then
  install -m 644 "$SRC/hub/petchatz-hub.service" /etc/systemd/system/petchatz-hub.service
  systemctl daemon-reload
fi

install -m 755 "$SRC/deploy/upgrade.sh" "$DEST/upgrade.sh"

systemctl restart petchatz-hub
sleep 2
systemctl is-active petchatz-hub

echo
echo "Updated the hub program from release ${VERSION} and restarted petchatz-hub."
echo "Left config.json, hub.db, certificates, turn.conf, the tunnel token, the logo, and idle pictures in place."
echo "Restarting the hub drops live calls. It does not reboot a camera."
echo "If the camera page changed, reload each kiosk. See docs/device.md."
echo "Refresh any open hub page."
