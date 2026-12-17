#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# sync-immich-db-to-mac.sh
# Version:  1.1.0 (2026-12-15)
# Doku:     ~/Documents/git-markus/proxmox-projekt/docs/05-immich.md
# History:  ~/Documents/git-markus/proxmox-projekt/CHANGELOG.md
#           ~/Documents/git-markus/proxmox-projekt/docs/incident-history.md
# Laufzeit: ~/Backups-Proxmox/scripts/sync-immich-db-to-mac.sh
#           (Kopie außerhalb von ~/Documents/ wegen macOS-TCC für launchd)
# ==============================================================================
# Zieht die täglichen Immich-internen PostgreSQL-Dumps (03:00 Uhr in LXC 107)
# sowie docker-compose.yml & .env von pve1 auf den Mac mini.

SCRIPT_VERSION="1.1.0"
DEST_BASE="${HOME}/Backups-Proxmox/immich-db"
mkdir -p "${DEST_BASE}/dumps" "${DEST_BASE}/config"

echo "=== [$(date '+%Y-%m-%d %H:%M:%S')] Starte Immich-DB-Backup von pve1 (v${SCRIPT_VERSION}) ==="

# 1. Tägliche Immich-DB-Dumps (/mnt/pve/data-1tb/immich/library/backups/) synchronisieren
rsync -av --delete -e "ssh -o BatchMode=yes" \
  pve:/mnt/pve/data-1tb/immich/library/backups/ \
  "${DEST_BASE}/dumps/"

# 2. Compose & .env aus LXC 107 mitsichern (lokal auf dem Mac mini, nicht in Git!)
ssh -o BatchMode=yes pve 'pct exec 107 -- cat /opt/stacks/immich/docker-compose.yml' \
  > "${DEST_BASE}/config/docker-compose.yml"
ssh -o BatchMode=yes pve 'pct exec 107 -- cat /opt/stacks/immich/.env' \
  > "${DEST_BASE}/config/.env"
chmod 600 "${DEST_BASE}/config/.env"

echo "=== [$(date '+%Y-%m-%d %H:%M:%S')] Fertig! Aktuelle Dumps: ==="
ls -lh "${DEST_BASE}/dumps/" | tail -n 5
