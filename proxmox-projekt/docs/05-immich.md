# Handbuch: Immich (`LXC 107`)

> **Status:** Produktiv / Aktiv *(migriert von `raspi5` am `10.12.2026`)*  
> **CTID / Hostname:** `LXC 107` (`immich`)  
> **IP-Adresse:** `192.168.178.7/24` (Gateway `192.168.178.1`)  
> **Web-UI:** `http://192.168.178.7:2283` · **Power Tools:** `http://192.168.178.7:8001`  
> **Quellsystem (Fallback):** Raspberry Pi 5 (`192.168.178.11` / `raspi5`, Immich-Container gestoppt, Daten unverändert)  
> **Repo-Referenzen:** [`compose/immich/docker-compose.yml`](../compose/immich/docker-compose.yml), [`compose/immich/.env.example`](../compose/immich/.env.example), [`scripts/backup-immich-db.sh`](../scripts/backup-immich-db.sh), [`scripts/sync-immich.sh`](../scripts/sync-immich.sh)

---

## 1. Ist-Stand (`raspi5`) & Ziel-Konfiguration (`LXC 107`)

### Bestehende Daten & Pfade auf `raspi5` (~271 GiB gesamt)
> **Zwingende Regel (Pfadtreue!):** Alle Pfade unter `/home/markus/extbilder/...` und `/opt/stacks/immich/...` müssen im Ziel-LXC **exakt identisch** gemountet werden, damit die PostgreSQL-Datenbank alle Asset-Referenzen ohne Neuscan und ohne Verlust von Alben/Gesichtern/Favoriten findet!

| Komponente | Exakter Pfad / Volume | Größe (Ist) | Ziel-Speicher auf `pve` |
| :--- | :--- | :--- | :--- |
| **Externe Bibliothek Markus** | `/home/markus/extbilder/markus` | `186 GiB` | `1 TB NVMe` (`/mnt/pve/data-1tb/...`) |
| **Externe Bibliothek Yvette** | `/home/markus/extbilder/yvette` | `2,9 GiB` | `1 TB NVMe` (`/mnt/pve/data-1tb/...`) |
| **Immich-Library** (Uploads, Thumbnails, Videos) | `/opt/stacks/immich/library` | `80 GiB` | `1 TB NVMe` (`/mnt/pve/data-1tb/...`) |
| **PostgreSQL-Datenbank** | `/opt/stacks/immich/postgres` | `1,3 GiB` | `256 GB NVMe` (`local-lvm` im LXC) |
| **ML-Modell-Cache** | Docker-Volume `immich_model-cache` | `1,23 GB` | `256 GB NVMe` (lädt bei Bedarf neu) |

### Geplante Proxmox-Konfiguration (`LXC 107`, Phase 2)

| Parameter | Zielwert (Phase 2) |
| :--- | :--- |
| **Typ / OS** | Unprivileged LXC, Debian 12 + Docker (`nesting=1,keyctl=1`) |
| **CPU** | 4 Kerne |
| **RAM / Swap** | **8192–12288 MB** (`8–12 GB`) / 2048 MB *(NICHT starten bei 8 GB Host-RAM!)* |
| **System- & DB-Disk** | `local-lvm` (`256 GB NVMe`), z. B. 32 GB (OS, Docker, PostgreSQL, ML-Cache) |
| **Daten-Bind-Mounts (`1 TB NVMe`)** | Host `/mnt/pve/data-1tb/immich/extbilder` → `/home/markus/extbilder` (`backup=0`)<br>Host `/mnt/pve/data-1tb/immich/library` → `/opt/stacks/immich/library` (`backup=0`) |
| **Intel iGPU (`dev0`/`dev1`)** | `/dev/dri/renderD128` (`gid=104,mode=0660`) & `/dev/dri/card1` (`gid=44,mode=0660`) für Quick Sync Transcoding & OpenVINO ML |
| **Netzwerk** | `vmbr0`, feste IP `192.168.178.7/24`, GW `192.168.178.1` |

---

## 2. Geplanter Migrations- & Betriebsablauf (Phase 2)

1. **Voraussetzung:** RAM-Upgrade (32/64 GB) und 1-TB-NVMe eingebaut, 1-TB-NVMe als `ext4` formatiert und per UUID unter `/mnt/pve/data-1tb` gemountet.
2. **Vorab-Sync (~271 GiB, laufender Betrieb auf `raspi5`):**
   - [`scripts/sync-immich.sh`](../scripts/sync-immich.sh) **zuerst mit `--dry-run`** testen, dann Vorab-Kopie von `extbilder` und `library` per `rsync` ausführen.
3. **Cutover-Fenster (kurze Downtime):**
   - Immich auf `raspi5` stoppen (`docker compose down`), damit sich weder Dateien noch DB ändern.
   - Finalen Delta-Sync (`sync-immich.sh`) ausführen.
   - Sauberen PostgreSQL-Dump (`pg_dumpall` / `pg_dump`) auf `raspi5` über [`scripts/backup-immich-db.sh`](../scripts/backup-immich-db.sh) erstellen.
4. **Restore & Start auf `LXC 107`:**
   - Exakt gleiche Immich-Version (`IMMICH_VERSION`) wie auf `raspi5` in `.env` pinnen!
   - PostgreSQL-Container starten, Dump einspielen, danach gesamten Immich-Stack starten (`docker compose up -d`).
   - Stichproben prüfen: Fotos/Videos von Markus & Yvette, Externe Bibliotheken, Thumbnails, Alben, Gesichtserkennung, iGPU-Transcoding.
5. **Fallback-Phase:** `raspi5` (und die 1-TB-Samsung-T7) unverändert lassen, bis Immich auf `LXC 107` einige Tage stabil läuft. Erst danach wird die T7 als Offline-Backup-Platte umgewidmet.

### Nützliche Betriebs-Befehle *(nach Einrichtung)*
```bash
# Stack-Status & Logs
ssh pve 'pct exec 107 -- bash -c "cd /opt/stacks/immich && docker compose ps"'
ssh pve 'pct exec 107 -- bash -c "cd /opt/stacks/immich && docker compose logs --tail 100 immich-server"'

# Update (immer Release-Notes / Breaking Changes prüfen!)
ssh pve 'pct exec 107 -- bash -c "cd /opt/stacks/immich && docker compose pull && docker compose up -d"'
```

---

## 3. Backup-Sektion *(Platzhalter – Ausbau in Phase 2)*

> **Wichtige Grundregel:** Immich besteht aus **PostgreSQL-Datenbank** + **Mediendateien (~271 GiB+)**. Nur beides zusammen ergibt ein konsistentes Backup!

1. **PostgreSQL-Datenbank-Dump (täglich, automatisiert):**
   - [x] Immich-interne DB-Backups (`03:00` Uhr nach `/opt/stacks/immich/library/backups/`, letzte 15 Dumps) laufen automatisch weiter
   - [x] Täglicher Sync auf den Mac mini um `03:30` Uhr via LaunchAgent `de.homelab.immich-db-backup` → `~/Backups-Proxmox/immich-db/` (`dumps/` + `config/docker-compose.yml` & `.env`, Log: `~/Library/Logs/immich-db-backup.log`)
     - *Skript (`v1.1.0`):* Git-Quelle [`scripts/sync-immich-db-to-mac.sh`](../scripts/sync-immich-db-to-mac.sh), Laufzeitkopie unter `~/Backups-Proxmox/scripts/sync-immich-db-to-mac.sh` (außerhalb von `~/Documents/` wegen macOS-TCC-Schutz für `launchd`; bei Änderungen erneut dorthin kopieren).
   - [ ] Optional zusätzlich Kopie der DB-Dumps aufs NAS (mit Punkt 5)
2. **Proxmox `vzdump` auf NAS (LXC-System, Compose, DB):**
   - [ ] `LXC 107` in automatischen NAS-Backup-Job (`<TODO: Storage-ID>`) aufnehmen
   - [ ] Große Medien-Bind-Mounts (`mp0`/`mp1` auf 1-TB-NVMe) erhalten `backup=0` und werden dediziert per `rsync`/NAS-Sync gesichert, damit `vzdump` klein und schnell bleibt
3. **NAS-Medienspiegelung (`library` + `extbilder`):**
   - [ ] Regelmäßiger inkrementeller `rsync` von `/mnt/pve/data-1tb/immich/` auf das NAS (`<TODO: Zielpfad & Zeitplan>`)
4. **Abnehmbares Offline-Backup (Samsung Portable SSD T7, 1 TB):**
   - [ ] Periodische Offline-Sicherung von `extbilder`, `library` (ohne Cache/encoded-video falls Platz knapp) + DB-Dump via [`scripts/offline-backup-t7.sh`](../scripts/offline-backup-t7.sh)

---

## 4. Recovery-Sektion

### Fall A: Datenbank-Korruption oder fehlgeschlagenes Immich-Upgrade
1. Stack stoppen, aber Datenbank-Container für Restore bereithalten:
   ```bash
   cd /opt/stacks/immich
   docker compose down
   # Aktuellen DB-Ordner vorher wegsichern!
   mv /opt/stacks/immich/postgres /opt/stacks/immich/postgres.broken.$(date +%Y%m%d-%H%M%S)
   mkdir -p /opt/stacks/immich/postgres
   ```
2. Nur `database`-Service starten (`docker compose up -d database`) und warten, bis PostgreSQL bereit ist.
3. Letzten funktionsfähigen SQL-Dump einspielen (gemäß offizieller Immich-Restore-Prozedur):
   ```bash
   gunzip --stdout <DUMP_DATEI>.sql.gz \
     | sed "s/SELECT pg_catalog.set_config('search_path', '', false);/SELECT pg_catalog.set_config('search_path', 'public, pg_catalog', true);/g" \
     | docker compose exec -T database psql --dbname=postgres --username=postgres
   ```
4. Passende `IMMICH_VERSION` in `.env` prüfen und restlichen Stack starten (`docker compose up -d`).

### Fall B: Vollständiger Restore von LXC 107 (nach Defekt der 256-GB- oder 1-TB-NVMe)
1. **System/LXC:** `LXC 107` aus `vzdump` vom NAS wiederherstellen (`pct restore 107 ... --unprivileged 1`) und Bind-Mounts + iGPU-Devices (`dev0`/`dev1`) prüfen.
2. **Medien (falls 1-TB-NVMe defekt war):** Neue NVMe unter `/mnt/pve/data-1tb` mounten und `extbilder` + `library` vom NAS oder der Offline-Samsung-T7 per `rsync` (erst `--dry-run`) auf exakt dieselben Pfade zurückspielen:
   - `/home/markus/extbilder/markus`
   - `/home/markus/extbilder/yvette`
   - `/opt/stacks/immich/library`
3. **Datenbank:** Falls `vzdump` keinen konsistenten DB-Stand enthält, aktuellen PostgreSQL-Dump (siehe Fall A) einspielen.
4. **Verifikation:** Immich starten, Web-UI & Mobile-App prüfen, Stichprobe der Originaldateien herunterladen.
