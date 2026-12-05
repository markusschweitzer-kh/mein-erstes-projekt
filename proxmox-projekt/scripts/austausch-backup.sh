#!/usr/bin/env bash
# Selbst-fortsetzendes Notfall-Backup von pve (192.168.178.2) auf den Mac
# Wartet bei spontanen Reboots automatisch auf pve und überspringt bereits verifizierte Schritte.
set -uo pipefail

BACKUP_DIR="/Users/markusschweitzer/Backups/proxmox-austausch-2026-12-02"
SSH_OPTS="-o BatchMode=yes -o ConnectTimeout=5 -o ServerAliveInterval=10 -o ServerAliveCountMax=3"
mkdir -p "$BACKUP_DIR"

log() {
  printf '[%s] %s\n' "$(date '+%H:%M:%S')" "$*"
}

wait_for_pve() {
  while ! ssh $SSH_OPTS pve true >/dev/null 2>&1; do
    log "Warte auf pve (192.168.178.2)..."
    sleep 5
  done
  log "pve ist erreichbar! ($(ssh $SSH_OPTS pve uptime 2>/dev/null || true))"
}

verify_and_cleanup() {
  local local_file="$1"
  local remote_file="$2"
  local marker="$3"

  local local_sha remote_sha
  local_sha=$(shasum -a 256 "$local_file" | awk '{print $1}')
  remote_sha=$(ssh $SSH_OPTS pve "sha256sum '$remote_file' | awk '{print \$1}'" 2>/dev/null || true)

  if [ -n "$remote_sha" ] && [ "$local_sha" = "$remote_sha" ]; then
    log "OK: SHA256 verifiziert ($local_sha)"
    printf '%s  %s\n' "$local_sha" "$(basename "$local_file")" >> "$BACKUP_DIR/SHA256SUMS.txt"
    touch "$marker"
    ssh $SSH_OPTS pve "rm -f '$remote_file'" >/dev/null 2>&1 || true
    return 0
  else
    log "WARNUNG: SHA256-Prüfung fehlgeschlagen (local=$local_sha remote=$remote_sha) – Schritt wird wiederholt."
    rm -f "$local_file"
    return 1
  fi
}

backup_host_config() {
  local marker="$BACKUP_DIR/.done-host-config"
  if [ -f "$marker" ]; then
    log "Schritt 1/4 (Host-Config) bereits verifiziert – übersprungen."
    return 0
  fi

  while [ ! -f "$marker" ]; do
    wait_for_pve
    log "Schritt 1/4: Erstelle host-config.tar.gz auf pve..."
    if ssh $SSH_OPTS pve 'tar --ignore-failed-read -czf /tmp/host-config.tar.gz \
      /etc/pve/qemu-server /etc/pve/lxc /etc/pve/storage.cfg \
      /etc/fstab /etc/network/interfaces /etc/smartd.conf \
      /usr/local/sbin/pve-health-logger.sh \
      /etc/systemd/system/pve-health-logger.service \
      /etc/logrotate.d/pve-health /var/log/pve-health.log 2>/dev/null || [ -s /tmp/host-config.tar.gz ]'; then
      log "Kopiere host-config.tar.gz auf den Mac..."
      if scp $SSH_OPTS pve:/tmp/host-config.tar.gz "$BACKUP_DIR/host-config.tar.gz"; then
        verify_and_cleanup "$BACKUP_DIR/host-config.tar.gz" "/tmp/host-config.tar.gz" "$marker" && break
      fi
    fi
    log "Unterbrochen – neuer Versuch für Schritt 1/4..."
    sleep 5
  done
}

backup_vzdump() {
  local vmid="$1"
  local label="$2"
  local mode="$3"
  local marker="$BACKUP_DIR/.done-${vmid}"

  if [ -f "$marker" ]; then
    log "Backup $label ($vmid) bereits verifiziert – übersprungen."
    return 0
  fi

  while [ ! -f "$marker" ]; do
    wait_for_pve
    log "Starte vzdump für $label (ID $vmid, Modus: $mode)..."

    # Alte unvollständige Dumps dieser ID auf pve aufräumen
    ssh $SSH_OPTS pve "rm -f /var/lib/vz/dump/vzdump-*-${vmid}-*.tmp /var/lib/vz/dump/vzdump-*-${vmid}-*.dat" >/dev/null 2>&1 || true

    # Falls schon ein fertiges Dump-Archiv dieser ID auf pve liegt, direkt herunterladen!
    local remote_archive
    remote_archive=$(ssh $SSH_OPTS pve "ls -1t /var/lib/vz/dump/vzdump-*-${vmid}-*.zst 2>/dev/null | head -n 1" || true)

    if [ -z "$remote_archive" ]; then
      if [ "$mode" = "stop" ]; then
        ssh $SSH_OPTS pve "pct stop $vmid >/dev/null 2>&1 || qm shutdown $vmid --timeout 30 >/dev/null 2>&1 || true" || true
      fi
      if ! ssh $SSH_OPTS pve "vzdump $vmid --storage local --compress zstd --mode $mode"; then
        log "vzdump für $label ($vmid) unterbrochen – warte auf pve..."
        sleep 5
        continue
      fi
      remote_archive=$(ssh $SSH_OPTS pve "ls -1t /var/lib/vz/dump/vzdump-*-${vmid}-*.zst 2>/dev/null | head -n 1" || true)
    else
      log "Vorhandenes fertiges Archiv auf pve gefunden: $remote_archive"
    fi

    if [ -z "$remote_archive" ]; then
      log "Kein Dump-Archiv gefunden – neuer Versuch..."
      sleep 5
      continue
    fi

    local base_name
    base_name=$(basename "$remote_archive")
    log "Kopiere $base_name auf den Mac..."
    if scp $SSH_OPTS "pve:$remote_archive" "$BACKUP_DIR/$base_name"; then
      scp $SSH_OPTS "pve:${remote_archive%.tar.zst}.log" "$BACKUP_DIR/" >/dev/null 2>&1 || \
      scp $SSH_OPTS "pve:${remote_archive%.vma.zst}.log" "$BACKUP_DIR/" >/dev/null 2>&1 || true
      if verify_and_cleanup "$BACKUP_DIR/$base_name" "$remote_archive" "$marker"; then
        ssh $SSH_OPTS pve "rm -f '${remote_archive%.tar.zst}.log' '${remote_archive%.vma.zst}.log'" >/dev/null 2>&1 || true
        break
      fi
    fi
    log "Transfer unterbrochen – neuer Versuch für $label ($vmid)..."
    sleep 5
  done
}

log "=== Starte Proxmox Austausch-Backup nach $BACKUP_DIR ==="
backup_host_config
backup_vzdump 108 "LXC 108 (Audiobookshelf)" "stop"
backup_vzdump 106 "LXC 106 (Jellyfin)" "stop"
backup_vzdump 103 "VM 103 (Home Assistant)" "snapshot"

log "=== ALLE 4 BACKUPS ERFOLGREICH & VERIFIZIERT! ==="
ls -lh "$BACKUP_DIR"
cat "$BACKUP_DIR/SHA256SUMS.txt"
