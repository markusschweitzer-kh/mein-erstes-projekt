#!/bin/zsh
# Automatisches Mounten der Proxmox-SMB-Shares (Jellyfin & Audiobookshelf) auf macOS.
# Läuft über ~/Library/LaunchAgents/de.markus.mount-proxmox-smb.plist beim Login
# und alle 60 Sekunden (Auto-Reconnect nach Mac-Reboot, Sleep oder Proxmox-Neustart).

set -u

SHARES=(
  "192.168.178.6|jellyfin|markus"
  "192.168.178.8|audiobookshelf|markus"
)

for entry in "${SHARES[@]}"; do
  IFS='|' read -r host share user <<< "$entry"

  # Überspringen, falls der Share bereits gemountet ist
  if /sbin/mount | /usr/bin/grep -qiE "//[^@]*@${host}/${share} on "; then
    continue
  fi

  # Nur mounten, wenn SMB-Port (445) erreichbar ist (verhindert Fehler-Popups unterwegs/beim Boot)
  if /usr/bin/nc -z -G 2 "$host" 445 >/dev/null 2>&1; then
    /usr/bin/osascript -e "mount volume \"smb://${user}@${host}/${share}\"" >/dev/null 2>&1
  fi
done
