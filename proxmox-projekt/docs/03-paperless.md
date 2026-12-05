# Handbuch: Paperless-ngx + Scanner-Samba (`LXC 105`)

> **Status:** Geplant (Phase 1 – Migration von `raspi5`)  
> **CTID / Hostname:** `LXC 105` (`paperless`)  
> **Geplante IP:** `192.168.178.5/24` (Gateway `192.168.178.1`)  
> **Quellsystem:** Raspberry Pi 5 (`192.168.178.11` / `raspi5`)  
> **Repo-Referenzen:** [`compose/paperless/docker-compose.yml`](../compose/paperless/docker-compose.yml), [`compose/paperless/.env.example`](../compose/paperless/.env.example), [`config/samba/smb.conf`](../config/samba/smb.conf), [`scripts/backup-paperless.sh`](../scripts/backup-paperless.sh)

---

## 1. Ist-Stand (`raspi5`) & Ziel-Konfiguration (`LXC 105`)

### Bestehende Daten & Pfade auf `raspi5` (~0,44 GiB gesamt)
> **Wichtig (Arbeitsregel):** Alle Pfade unter `/home/markus/...` werden im Ziel-LXC exakt beibehalten!

| Komponente | Pfad / Volume auf `raspi5` | Größe (Ist) |
| :--- | :--- | :--- |
| **Dokumente / Media** | `/home/markus/paperless-data` | `123 MiB` |
| **Exports** | `/home/markus/paperless-ngx/export` | `156 MiB` |
| **Scanner-Consume (SMB-Share)** | `/home/markus/samba-share` | `4 KiB` |
| **PostgreSQL-Datenbank** | Docker-Volume `paperless_pgdata` | `88,8 MB` |
| **Paperless-Daten / Suchindex** | Docker-Volume `paperless_data` | `78 MiB` |
| **Redis** | Docker-Volume `paperless_redisdata` | `4 KiB` |

### Geplante Proxmox-Konfiguration (`LXC 105`)

| Parameter | Phase 1 (8 GB Host-RAM) | Phase 2 (nach RAM + 1-TB-NVMe) |
| :--- | :--- | :--- |
| **Typ / OS** | Unprivileged LXC, Debian 12 + Docker (`nesting=1,keyctl=1`) | unverändert |
| **CPU** | 2 Kerne | 2–4 Kerne |
| **RAM / Swap** | **2560 MB** (`2,5 GB`) / 512 MB | **4096 MB** (`4 GB`) / 512 MB |
| **Speicher** | `local-lvm` (`256 GB NVMe`) für System, DB & Daten | System/DB auf `256 GB NVMe`, Daten optional auf `1 TB NVMe` (`/mnt/pve/data-1tb`) |
| **Netzwerk** | `vmbr0`, feste IP `192.168.178.5/24`, GW `192.168.178.1` | unverändert |
| **Samba-Server** | Freigabe auf `/home/markus/samba-share` für den Netzwerkscanner | unverändert |

---

## 2. Geplanter Migrations- & Betriebsablauf

1. **Bestandsaufnahme auf `raspi5`:** Bestehende `docker-compose.yml`, `.env` (inkl. `PAPERLESS_SECRET_KEY`) und `smb.conf` auslesen und ins Repo übernehmen (ohne Secrets in Git).
2. **Sicherung / Export auf `raspi5`:** Über [`scripts/backup-paperless.sh`](../scripts/backup-paperless.sh) (zuerst im `--dry-run`-Modus) sowohl `document_exporter` als auch PostgreSQL-Dump / Volumes sichern.
3. **Aufbau `LXC 105`:** Debian 12 + Docker + Samba einrichten, Verzeichnisse `/home/markus/paperless-data`, `/home/markus/paperless-ngx/export`, `/home/markus/samba-share` anlegen.
4. **Daten-Transfer & Start:** Volumes/Daten einspielen, Stack starten, Dokumente/OCR/Suche prüfen.
5. **Scanner-Test:** Ziel-IP am Netzwerkscanner auf `192.168.178.5` umstellen, Test-Scan in `/home/markus/samba-share` ablegen und automatischen Paperless-Import verifizieren.
6. **Cutover:** Paperless-Container auf `raspi5` stoppen (`raspi5`-Daten als Fallback behalten).

### Nützliche Betriebs-Befehle *(nach Einrichtung)*
```bash
# Status & Logs
ssh pve 'pct exec 105 -- bash -c "cd /opt/stacks/paperless && docker compose ps"'
ssh pve 'pct exec 105 -- bash -c "cd /opt/stacks/paperless && docker compose logs --tail 100 webserver"'

# Manueller document_exporter Lauf
ssh pve 'pct exec 105 -- bash -c "cd /opt/stacks/paperless && docker compose exec -T webserver document_exporter ../export"'

# Phase 2: RAM nach Upgrade auf 4 GB erhöhen
ssh pve 'pct set 105 --memory 4096 && pct reboot 105'
```

---

## 3. Backup-Sektion *(Platzhalter – Ausbau in Phase 1.5 & 2.3)*

> **Geplante Mehrfach-Sicherung (kritische Dokumente!):**

1. **Paperless-Anwendungsexport (`document_exporter` + DB-Dump):**
   - [ ] Regelmäßiger automatischer Export via [`scripts/backup-paperless.sh`](../scripts/backup-paperless.sh) nach `/home/markus/paperless-ngx/export`
   - [ ] Zeitplan & Retention: `<TODO: z. B. täglich nachts vor vzdump>`
   - [ ] `.env` inkl. `PAPERLESS_SECRET_KEY` getrennt im Passwortmanager sichern
2. **Proxmox `vzdump` auf NAS:**
   - [ ] `LXC 105` in automatischen NAS-Backup-Job (`<TODO: Storage-ID>`) aufnehmen
   - [ ] Modus: `snapshot` (oder `stop` für 100% konsistente PostgreSQL-Datenbank, ggf. nach `pg_dump`)
   - [ ] Zeitplan & Retention: `<TODO>`
3. **Offline-Backup auf Samsung T7 (Phase 2):**
   - [ ] `/home/markus/paperless-data`, `/home/markus/paperless-ngx/export` und Container-Dump über [`scripts/offline-backup-t7.sh`](../scripts/offline-backup-t7.sh) sichern

---

## 4. Recovery-Sektion

### Fall A: Restore von LXC 105 aus Proxmox `vzdump` (NAS)
```bash
ssh pve 'pvesm list <NAS_STORAGE_ID> --content backup | grep 105'
ssh pve 'pct stop 105 || true'
ssh pve 'pct restore 105 <NAS_STORAGE_ID>:backup/<BACKUP_DATEI>.tar.zst --storage local-lvm --unprivileged 1 --force'
ssh pve 'pct start 105'
# Danach Prüfen: Web-UI erreichbar, Dokumente abrufbar, Samba-Share für Scanner aktiv
```

### Fall B: Wiederherstellung aus `document_exporter`-Backup (ohne `vzdump` / auf frischem Stack)
1. Neuen Debian-12-LXC `105` (`192.168.178.5`) mit Docker und Samba anlegen.
2. `compose/paperless/docker-compose.yml` + `.env` (mit ursprünglichem `PAPERLESS_SECRET_KEY`) bereitstellen.
3. Gesichertes Export-Verzeichnis nach `/home/markus/paperless-ngx/export` kopieren.
4. Stack starten und Import ausführen:
   ```bash
   cd /opt/stacks/paperless
   docker compose up -d
   docker compose exec -T webserver document_importer ../export
   ```
5. Suchindex prüfen, Stichprobe einiger PDFs öffnen und Scanner-Upload in `/home/markus/samba-share` testen.

### Fall C: Fallback während der Migrationsphase
- Solange `raspi5` (`192.168.178.11`) nicht neu formatiert wurde, bleibt der ursprüngliche Paperless-Stand dort unverändert erhalten und kann jederzeit wieder gestartet werden.
