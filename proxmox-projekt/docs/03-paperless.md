# Handbuch: Paperless-ngx + Scanner-Samba (`LXC 105`)

> **Status:** Produktiv / Aktiv *(migriert von `raspi5` am `10.12.2026`)*  
> **CTID / Hostname:** `LXC 105` (`paperless`)  
> **IP-Adresse:** `192.168.178.5/24` (Gateway `192.168.178.1`)  
> **Web-UI:** `http://192.168.178.5:28226` · **Samba-Share:** `//192.168.178.5/SCANNER` (User `markus`, `min protocol = NT1`)  
> **Quellsystem (Fallback):** Raspberry Pi 5 (`192.168.178.11` / `raspi5`, Paperless-Container gestoppt & `--restart=no`)  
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

### Netzwerkscanner konfigurieren (Epson WorkForce ES-580W)
> **Tools & Zugangsdaten:** Auf dem **Mac mini** ist **EpsonNet Config** installiert (damit lässt sich der Scanner direkt im LAN finden und seine Web Config öffnen). Das Admin-Passwort des Scanners sowie das Samba-Passwort für `markus` sind in **1Password** gespeichert.

**SMB-Zielpfad ändern (über Web Config / EpsonNet Config – empfohlen):**
1. Auf dem Mac mini **EpsonNet Config** starten und den `ES-580W` auswählen → Web-Oberfläche öffnen *(alternativ IP am Scanner-Display unter Einstellungen → Netzwerkeinstellungen → Netzwerkstatus → Wi-Fi-Status ablesen und `http://<SCANNER-IP>` im Browser öffnen)*.
2. Mit dem Admin-Passwort aus **1Password** anmelden.
3. Unter **Scannen / Kontakte / Netzwerkordner** den bestehenden Paperless-Eintrag öffnen → **Bearbeiten**.
4. Im Feld **Standort / Pfad** die Ziel-IP anpassen:
   - **Ziel-Pfad:** `\\192.168.178.5\SCANNER` *(vorher `\\192.168.178.11\SCANNER`)*
   - **Benutzername:** `markus` · **Passwort:** *(aus 1Password, 1:1 von `raspi5` übernommen)*
5. **Speichern / OK** klicken und einen kurzen Test-Scan ausführen → PDF landet in `/home/markus/samba-share` und wird automatisch von Paperless (`http://192.168.178.5:28226`) importiert.

*(Alternativ lässt sich der Standort auch direkt am Touchscreen des ES-580W unter Kontakte / Netzwerkordner → Bearbeiten ändern.)*

### Nützliche Betriebs-Befehle
```bash
# Status & Logs
ssh pve 'pct exec 105 -- bash -c "cd /home/markus/paperless-ngx && docker compose ps"'
ssh pve 'pct exec 105 -- bash -c "cd /home/markus/paperless-ngx && docker compose logs --tail 100 webserver"'

# Manueller document_exporter Lauf
ssh pve 'pct exec 105 -- bash -c "cd /home/markus/paperless-ngx && docker compose exec -T webserver document_exporter ../export"'

# Samba-Status & Freigabe prüfen
ssh pve 'pct exec 105 -- bash -c "systemctl status smbd --no-pager; testparm -s 2>/dev/null | grep -A 6 \"\\[SCANNER\\]\""'
```

---

## 3. Backup-Sektion *(Platzhalter – Ausbau in Phase 1.5 & 2.3)*

> **Geplante Mehrfach-Sicherung (kritische Dokumente!):**

1. **Paperless-Anwendungsexport (`document_exporter` + PostgreSQL-18-Dump → Mac mini):**
   - [x] Täglicher automatischer Backup-Job um `03:45` Uhr via LaunchAgent `de.homelab.paperless-backup` → `~/Backups-Proxmox/paperless/` (`db/` 14 Tage Retention, `export/`, `media/`, `config/` inkl. `docker-compose.env` & `smb.conf`, Log: `~/Library/Logs/paperless-backup.log`)
     - *Skript (`v1.1.0`):* Git-Quelle [`scripts/sync-paperless-to-mac.sh`](../scripts/sync-paperless-to-mac.sh), Laufzeitkopie unter `~/Backups-Proxmox/scripts/sync-paperless-to-mac.sh` (außerhalb von `~/Documents/` wegen macOS-TCC-Schutz für `launchd`; bei Änderungen erneut dorthin kopieren).
   - [x] Live-Test erfolgreich (`113/113` Dokumente, `2,0 MB` DB-Dump + `129 MB` Export + `127 MB` Media in `15 s`)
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
