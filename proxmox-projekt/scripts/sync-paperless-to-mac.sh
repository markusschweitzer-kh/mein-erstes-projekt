#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# sync-paperless-to-mac.sh
# Version:  1.1.0 (2026-12-15)
# Doku:     ~/Documents/git-markus/proxmox-projekt/docs/03-paperless.md
# History:  ~/Documents/git-markus/proxmox-projekt/CHANGELOG.md
#           ~/Documents/git-markus/proxmox-projekt/docs/incident-history.md
# Laufzeit: ~/Backups-Proxmox/scripts/sync-paperless-to-mac.sh
#           (Kopie außerhalb von ~/Documents/ wegen macOS-TCC für launchd)
# ==============================================================================
# Tägliches Vollbackup von Paperless-ngx (LXC 105) auf den Mac mini:
# 1. Paperless document_exporter -> /home/markus/paperless-ngx/export
# 2. PostgreSQL-18-Dump (14 Tage Aufbewahrung)
# 3. rsync von export/ und media/ (paperless-data)
# 4. Sicherung von docker-compose.yml, docker-compose.env, .env & smb.conf

SCRIPT_VERSION="1.1.0"
DEST_BASE="${HOME}/Backups-Proxmox/paperless"
TODAY="$(date '+%Y%m%d')"
mkdir -p "${DEST_BASE}/db" "${DEST_BASE}/export" "${DEST_BASE}/media" "${DEST_BASE}/config"

echo "=== [$(date '+%Y-%m-%d %H:%M:%S')] Starte Paperless-Backup von LXC 105 (v${SCRIPT_VERSION}) ==="

# 1. Paperless document_exporter im Container ausführen (mit --delete für sauberen Stand)
ssh -o BatchMode=yes pve 'pct exec 105 -- bash -c "cd /home/markus/paperless-ngx && docker compose exec -T webserver document_exporter ../export --delete"'

# 2. Konsistenter PostgreSQL-18-Dump direkt auf den Mac mini (14 Tage behalten)
ssh -o BatchMode=yes pve 'pct exec 105 -- bash -c "cd /home/markus/paperless-ngx && docker compose exec -T db pg_dump -U paperless -d paperless"' \
  | gzip > "${DEST_BASE}/db/paperless-db-${TODAY}.sql.gz"
find "${DEST_BASE}/db" -name 'paperless-db-*.sql.gz' -mtime +14 -delete

# 3. export/ und paperless-data/ per tar-stream aus LXC 105 synchronisieren
ssh -o BatchMode=yes pve 'pct exec 105 -- tar -cf - -C /home/markus/paperless-ngx/export .' \
  | tar -xf - -C "${DEST_BASE}/export"
ssh -o BatchMode=yes pve 'pct exec 105 -- tar -cf - -C /home/markus/paperless-data .' \
  | tar -xf - -C "${DEST_BASE}/media"

# 4. Konfiguration & Secrets lokal sichern (nicht im Git-Repo!)
ssh -o BatchMode=yes pve 'pct exec 105 -- cat /home/markus/paperless-ngx/docker-compose.yml' > "${DEST_BASE}/config/docker-compose.yml"
ssh -o BatchMode=yes pve 'pct exec 105 -- cat /home/markus/paperless-ngx/docker-compose.env' > "${DEST_BASE}/config/docker-compose.env"
ssh -o BatchMode=yes pve 'pct exec 105 -- cat /home/markus/paperless-ngx/.env' > "${DEST_BASE}/config/.env"
ssh -o BatchMode=yes pve 'pct exec 105 -- cat /etc/samba/smb.conf' > "${DEST_BASE}/config/smb.conf"
chmod 600 "${DEST_BASE}/config/docker-compose.env" "${DEST_BASE}/config/docker-compose.yml"

echo "=== [$(date '+%Y-%m-%d %H:%M:%S')] Fertig! ==="
du -sh "${DEST_BASE}/db" "${DEST_BASE}/export" "${DEST_BASE}/media" "${DEST_BASE}/config"
ls -lh "${DEST_BASE}/db/" | tail -n 5
