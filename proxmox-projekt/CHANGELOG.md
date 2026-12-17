# Changelog – Homelab Proxmox Migration (`pve`)

Alle relevanten Infrastruktur-, Konfigurations-, Container- und Dokumentationsänderungen in umgekehrt chronologischer Reihenfolge.

---

## 2026-12-15

### Mac-mini-Backups (`Immich` & `Paperless`): TCC-Fix (`v1.1.0`) & LaunchAgents umgestellt
- **Ursache behoben (Exit-Code `126` / `Operation not permitted` seit `11.12.2026`):** macOS-TCC blockiert `launchd`-Jobs beim Ausführen von Skripten direkt unter `~/Documents/` (siehe [`docs/incident-history.md`](./docs/incident-history.md), *Incident #002*).
- **Skripte versioniert & dokumentiert (`v1.1.0`):** [`scripts/sync-immich-db-to-mac.sh`](./scripts/sync-immich-db-to-mac.sh) und [`scripts/sync-paperless-to-mac.sh`](./scripts/sync-paperless-to-mac.sh) um Versionsnummer (`v1.1.0`, inkl. Ausgabe im Backup-Log) sowie Doku-/History-Verweise ergänzt.
- **Laufzeitkopie & LaunchAgents umgestellt:** Beide Skripte nach `~/Backups-Proxmox/scripts/` kopiert, `~/Library/LaunchAgents/de.homelab.immich-db-backup.plist` und `de.homelab.paperless-backup.plist` darauf umgestellt und per `launchctl bootstrap` neu geladen.
- **Live-Test per `launchctl kickstart` bestanden (beide Exit `0`):**
  - **Immich (`de.homelab.immich-db-backup`):** 5 fehlende Dumps (`11.12.`–`15.12.`, `1,91 GB` bei `~98 MB/s`) + Config nachgezogen.
  - **Paperless (`de.homelab.paperless-backup`):** `113/113` Dokumente exportiert, `paperless-db-20261215.sql.gz` (`2,0 MB`), `export/` (`129 MB`), `media/` (`127 MB`), `config/` (`16 KB`) in `19 s` gesichert.
- **Dokumentation aktualisiert:** [`docs/03-paperless.md`](./docs/03-paperless.md), [`docs/05-immich.md`](./docs/05-immich.md) und [`docs/incident-history.md`](./docs/incident-history.md) angepasst.

---

## 2026-12-12

### Home Assistant (`VM 103`): Neues Raum-Klima-Dashboard (`dashboard-klima`)
- Neues Seitenleisten-Dashboard **„Klima“** (`http://homeassistant.local/dashboard-klima`, `lovelace.dashboard_klima`) angelegt: dynamische Raum-Übersichtstabelle (nimmt neue Raum-Sensoren automatisch auf, inkl. Lüftungs-Bewertung), Detail-Karten für **Wohnzimmer** (`Eve Weather 20EBS9901`: Temperatur, Luftfeuchtigkeit, Luftdruck) sowie 24-Std.- und 7-Tage-Verlaufsdiagramme.

---

## 2026-12-11

### Home Assistant (`VM 103`): Direkter SSH-Zugang (`ssh ha`) & Sungrow-Wallbox-Dashboard
- **SSH-Zugang eingerichtet:** `Terminal & SSH`-Add-on auf Port `22` mit Key `~/.ssh/id_ed25519_proxmox` freigeschaltet und Alias `ssh ha` (`root@192.168.178.3`) in `~/.ssh/config` + [`docs/01-homeassistant.md`](./docs/01-homeassistant.md) hinterlegt.
- **Sungrow Wallbox (`AC011E-01`) via Modbus `slave: 3` eingebunden:** Auf `192.168.178.189:502` Register `21307` (Ladeleistung), `21299` (Gesamtenergie), `21309` (Aktuelle Ladung) & `21316` (Status) in `/homeassistant/packages/sungrow_solar.yaml` ergänzt (Backup `.bak.20261211`).
- **Solar-vs.-Netz-Aufteilung & Monats-/Jahres-Zähler:** Neues Package `/homeassistant/packages/sungrow_wallbox.yaml` (Template-Sensoren, Riemann-Integrale in `kWh`, `utility_meter` für Heute/Monat/Jahr) und neuen Reiter **„Wallbox“** (Live + Monats-Balkendiagramm) im Dashboard `lovelace.sonne_solar` ergänzt (`ha core check` bestanden).
- **Uptime Kuma erweitert:** `LXC 104` (Pi-hole), `LXC 105` (Paperless) und `LXC 107` (Immich) ergänzt – alle 7 Monitore `200 - OK`.

### Migration: Pi-hole → `LXC 104` (`192.168.178.4`)
- **`LXC 104` (`pihole`) angelegt:** Unprivileged Debian 12, `512 MB` RAM, `256 MB` Swap, 2 vCPUs, `8 GB` Disk auf `local-lvm`, feste IP `192.168.178.4/24`, `onboot=1`, `startup order=1`.
- **Pi-hole v6 (`Core v6.6`, `Web v6.6.1`, `FTL v6.9`) installiert & Teleporter-Backup eingespielt:** `pihole.toml` (inkl. Web-Passwort-Hash), 2 Gruppen (`Default` + `ungefiltert`), 4 Clients (`ipad markus`, `ipad markus pri`, `ipadmarkus 10724`, `iphone 16 pro`) & StevenBlack-Adlist (`87.680` geblockte Domains) sauber übernommen.
- **Verifiziert & Cutover abgeschlossen:** `dig @192.168.178.4 heise.de` → `193.99.144.80`, `doubleclick.net` → `0.0.0.0`, `fritz.box` → `192.168.178.1` (Conditional Forwarding `true,192.168.178.0/24,192.168.178.1,fritz.box` aktiviert); lokaler DNS-Server in der Fritz!Box auf `192.168.178.4` umgestellt und neu gestartet.

---

## 2026-12-10

### Geändert & Dokumentation
- **Health-Logger dynamisch erweitert (`pve-health-logger.service`):** [`scripts/pve-health-logger.sh`](./scripts/pve-health-logger.sh) (auf `pve1` unter `/usr/local/sbin/pve-health-logger.sh`) erkennt nun **alle laufenden LXCs automatisch** über `/sys/fs/cgroup/lxc/[0-9]*` (aktuell `105`, `106`, `107`, `108` – künftige Container wie `104`/`109` erscheinen ohne Anpassung) und prüft zusätzlich den Mount **`/mnt/pve/data-1tb`**. [`docs/00-proxmox-host.md`](./docs/00-proxmox-host.md) aktualisiert.
- **Dokumentation abgeglichen:** [`checkliste.md`](./checkliste.md), [`CONTEXT.md`](./CONTEXT.md), [`docs/00-proxmox-host.md`](./docs/00-proxmox-host.md) und `CHANGELOG.md` auf den aktuellen Produktionsstand (`64 GB RAM`, `1 TB NVMe`, `LXC 105` & `LXC 107` aktiv) gebracht.

### Migration abgeschlossen: Paperless-ngx + Scanner-Samba → `LXC 105` (`192.168.178.5`)
- **`LXC 105` (`paperless`) angelegt:** Unprivileged Debian 12 + Docker `29.10.1` + Compose `v5.8.1` + Samba, **4 GB RAM**, 4 vCPUs, 24 GB Disk auf `local-lvm`, feste IP `192.168.178.5/24`, `onboot=1`.
- **Exakte Pfade & Daten migriert:** `/home/markus/paperless-ngx/` (`docker-compose.yml`, `docker-compose.env`, `.env`, `export/`), `/home/markus/paperless-data`, `/home/markus/samba-share` sowie Docker-Volume `paperless_data` von `raspi5` übernommen.
- **Architektur-saubere DB-Migration (ARM64 → AMD64):** Konsistenter `pg_dump` (`postgres:18`, `2,0 MB` gz) auf `raspi5` erstellt und mit `ON_ERROR_STOP=1` in `LXC 105` eingespielt (`112` Dokumente).
- **Scanner-Samba (`[SCANNER]`):** `smbd` mit `min protocol = NT1` auf `/home/markus/samba-share` eingerichtet und Samba-Passwort-Hash für `markus` (UID `1000`) 1:1 von `raspi5` importiert (am Netzwerkscanner muss nur noch die Ziel-IP auf `192.168.178.5` geändert werden).
- **Cutover:** Alle 5 Paperless-Container auf `raspi5` gestoppt & auf `--restart=no` gesetzt (Daten bleiben als Fallback erhalten).
- **Scanner & Mac-mini-Backup verifiziert:** Epson ES-580W auf `\\192.168.178.5\SCANNER` umgestellt & Test-Scan erfolgreich importiert (`113` Dokumente); täglicher Backup-Job (`03:45` Uhr) auf den Mac mini per LaunchAgent `de.homelab.paperless-backup` + [`scripts/sync-paperless-to-mac.sh`](./scripts/sync-paperless-to-mac.sh) eingerichtet & live getestet (`~/Backups-Proxmox/paperless/`: `db/` 14 Tage, `export/`, `media/`, `config/` in `15 s`).

### Migration abgeschlossen: Immich → `LXC 107` (`192.168.178.7`)
- **`LXC 107` (`immich`) angelegt:** Unprivileged Debian 12 + Docker `29.10.1` + Compose `v5.8.1`, **12 GB RAM**, 4 vCPUs, 32 GB Disk auf `local-lvm`, feste IP `192.168.178.7/24`, `onboot=1`, Intel iGPU (`/dev/dri/renderD128` + `card1`, per `vainfo` verifiziert).
- **Exakte Bind-Mounts (`1 TB NVMe`, `backup=0`, UID `100000:100000`):** `/mnt/pve/data-1tb/immich/extbilder` → `/home/markus/extbilder` (`202,2 GB`, `60.189` Dateien) und `/mnt/pve/data-1tb/immich/library` → `/opt/stacks/immich/library` (`84,9 GB`, `113.158` Dateien); PostgreSQL auf `256 GB NVMe` (`/opt/stacks/immich/postgres`).
- **Vorab-Sync & Cutover:** `--dry-run` fehlerfrei → Vorab-Sync (`~287 GB` in `52 Min.` bei `90–97 MB/s`) → Immich auf `raspi5` gestoppt *(Daten als Fallback belassen)* → finaler Delta-Sync + `pg_dumpall` (`360 MB` gz) → Restore in `LXC 107` (`54.600` Assets).
- **Verifiziert:** **Immich `v3.4.2`** (`http://192.168.178.7:2283`, `/api/server/ping` → `pong`, inkl. Intel iGPU `/dev/dri:/dev/dri`) und **`immich_power_tools`** (`http://192.168.178.7:8001`, `HTTP 200`) laufen komplett `healthy`.
- **Immich-DB-Backup → Mac mini & `raspi5`-Aufräumen:**
  - Neuer täglicher Backup-Job (`03:30` Uhr) auf dem Mac mini per LaunchAgent `de.homelab.immich-db-backup` + [`scripts/sync-immich-db-to-mac.sh`](./scripts/sync-immich-db-to-mac.sh) eingerichtet & live getestet (`~/Backups-Proxmox/immich-db/dumps/` + `config/`, `5,7 GB` in `52 s` bei `116 MB/s`).
  - Auf `raspi5`: alle 5 Immich-Container dauerhaft auf `--restart=no` gesetzt (bleiben auch nach Neustart gestoppt) und alte `backup_to_mac`-Cronjobs in der Root-Crontab auskommentiert.

---

## 2026-12-09

### Hardware-Upgrade & Erweiterung (`pve1`)
- **Stabilitätsmeilenstein:** Vor dem geplanten Umbau lief `pve1` **5 Tage, 18 Min.** durchgehend stabil (`load 0,08`, `0` Hardwarefehler).
- **RAM-Vollausbau auf `64 GB` (`62 GiB` nutzbar):** `2 × 32 GB` DDR4-2666 SO-DIMM (Micron `16ATF4G64HZ-3G2F1` + Corsair `CMSX32GX4M1A3200C22`, `2667 MT/s`, Dual-Channel) verbaut & per `dmidecode`/`rasdaemon` fehlerfrei verifiziert; Wärmeleitpaste erneuert.
- **2. NVMe-SSD eingebunden (`/mnt/pve/data-1tb`):** Neue **Samsung SSD 990 1TB** (`nvme0n1p1`, GPT, `ext4`, Label `data-1tb`, UUID `69f2bd69-2761-4140-baf9-73d999ceb30a`, `916 GiB`) formatiert und per UUID (`defaults,noatime`) dauerhaft in `/etc/fstab` gemountet (Backup von `/etc/fstab` vorher erstellt, [`config/proxmox/fstab.example`](./config/proxmox/fstab.example) aktualisiert).
- **RAM-Limits auf Phase-2-Zielwerte erhöht:**
  - `VM 103` (`homeassistant`): `2048 MB` → **`4096 MB`** (neu gestartet & verifiziert)
  - `LXC 106` (`jellyfin`): `2048 MB` → **`4096 MB`**
  - `LXC 108` (`audiobookshelf`): `768 MB` → **`2048 MB`**
- **Dokumentation aktualisiert:** [`CONTEXT.md`](./CONTEXT.md), [`TODO.md`](./TODO.md), [`docs/00-proxmox-host.md`](./docs/00-proxmox-host.md), [`docs/01-homeassistant.md`](./docs/01-homeassistant.md), [`docs/04-jellyfin.md`](./docs/04-jellyfin.md) und [`docs/06-audiobookshelf.md`](./docs/06-audiobookshelf.md).

---

## 2026-12-07

### Neu eingerichtet (Monitoring & Alarme – Punkt 1 komplett)
- **Home Assistant (`VM 103`):** Custom-Repository `dougiteixeira/proxmoxve` über den nativen **HA Marketplace** (ab HA 2026.11 Ersatz für HACS) installiert, mit Read-Only-Token `hass@pve!homeassistant` verbunden (`Extended`-Schema mit Präfix `pve` für `pve1`, `VM 103`, `LXC 106`, `LXC 108`, `local`, `local-lvm`) und iPhone-Push-Automation (`notify.mobile_app_ms_16pro`) bei Container-Ausfall, Wiederherstellung sowie `pve1`/HA-Neustart erfolgreich getestet.
- **Beszel (`v0.21.2`) – Mac mini (`192.168.178.116:8090`) + Agent auf `pve1` (`:45876`):** Beszel Hub nativ per Homebrew + LaunchAgent (`de.homelab.beszel`) eingerichtet, `beszel-agent` als `systemd`-Service auf `pve1` installiert und erfolgreich verbunden (`pve1` online, Live-Metriken + `ntfy`-Ausfall-Alarm aktiv).
- **Uptime Kuma (`v2.5.12`) – Mac mini (`192.168.178.116:3001`):** Nativ per Node.js + LaunchAgent (`de.homelab.uptime-kuma`, SQLite) eingerichtet inkl. `ntfy`-Benachrichtigungskanal und 4 HTTP-Monitoren (`pve1:8006`, Home Assistant `:8123`, Jellyfin `:8096`, Audiobookshelf `:13378`) für unabhängige externe Ausfallmeldungen.

### Geändert & Diagnose
- **Health-Logger erweitert (`pve-health-logger.service`):** `/usr/local/sbin/pve-health-logger.sh` (Vorlage jetzt im Repo unter [`scripts/pve-health-logger.sh`](./scripts/pve-health-logger.sh)) protokolliert nun alle 30 Sek. zusätzlich **VM 103 (`homeassistant`: Status, Gast-RAM & HTTP-Status auf Port 80)** sowie **LXC 106 (`jellyfin`)** und **LXC 108 (`audiobookshelf`)** (RAM/Limit + Swap). Backup der Vorgängerversion auf `pve1` unter `/usr/local/sbin/pve-health-logger.sh.bak`.
- **LXC 106 (`jellyfin`) RAM-Erhöhung (`1 GB` → `2 GB`):** Nach 2 Tagen, 19 Std. stabiler Uptime (`0` Hardware-/MCE-Fehler) lief `LXC 106` am `1024 MB`-Limit (`536 MB` Swap, OOM-Kill eines `ffmpeg`-Prozesses um `09:03` Uhr, Host-Load `~33`). Per `pct set 106 -memory 2048` + `pct reboot 106` auf **2048 MB RAM** erweitert (`docs/04-jellyfin.md` & `CONTEXT.md` aktualisiert).

---

## 2026-12-05

### Verifiziert & Dokumentation
- **Subprojekt PDF-Zeitschriften (`pdf-zeitschriften/README.md`):** Neues Subprojekt für zentrale PDF-Zeitschriften auf Proxmox + NAS mit iPad-Lesezugriff angelegt (Lösungsansätze, Proxmox-Optionen, Detailvergleich Komga vs. Kavita, Verhalten bei Offline-NAS) und als Abschnitt 8 in [`TODO.md`](./TODO.md) verlinkt.
- **Offene Tasks (`TODO.md`):** Dedizierte Aufgabenliste [`TODO.md`](./TODO.md) angelegt (Monitoring-Einrichtung inkl. HACS/Proxmox-API, Pi-hole, Paperless, NAS-Backup, Hardware-Upgrade, Immich sowie geplanter PDF-Server `LXC 109` / Stirling-PDF) und in [`CONTEXT.md`](./CONTEXT.md) verlinkt.
- **Proxmox-Monitoring-API (`pve1`):** Read-Only-Benutzer `hass@pve` (Rolle `PVEAuditor` auf `/`) + API-Token `hass@pve!homeassistant` für Home Assistant (`VM 103`) angelegt und in [`docs/00-proxmox-host.md`](./docs/00-proxmox-host.md) dokumentiert.
- **Stabilitätstest Austauschgerät (`pve1`) bestanden:** `20 Std. 49 Min.` durchgehend stabil ohne einen einzigen ungeplanten Neustart (`0` `rasdaemon`-Fehler, CPU `30–35 °C`, 5-TB-USB sauber im `SLEEP mode`). Incident #001 in [`docs/incident-history.md`](./docs/incident-history.md) abgeschlossen.
- **Dokumentation abgeglichen:** [`CONTEXT.md`](./CONTEXT.md) (`pve1`, `LXC 108` in Phase 1) und [`checkliste.md`](./checkliste.md) auf den finalen Stand gebracht.

---

## 2026-12-04

### Wiederherstellung auf Austauschgerät (`pve1` / `192.168.178.2`)
- **Basis-Setup (`pve1`):** `pve-no-subscription`-Repo + `non-free-firmware` aktiviert, Proxmox VE von `8.3.0` auf **`8.4.21`** aktualisiert (`Kernel 6.8.12-43-pve` + `intel-microcode` bereit für Neustart), `rasdaemon`, `lm-sensors` und 30-Sekunden-Health-Logger (`pve-health-logger.service`) eingerichtet.
- **5-TB-USB-Platte:** Per UUID (`67f25a8c-6d24-4757-9ed5-155f15ab18ea`) dauerhaft unter `/mnt/usb5tb` in `/etc/fstab` gemountet (alle Medien unter `jellyfin/` und `audiobookshelf/` inkl. UID `100000:100000` unversehrt).
- **Vollständiger Restore aus Mac-Backups (`~5,8 GB`, `111 MB/s`):**
  - **VM 103** (`homeassistant`, `192.168.178.3`) auf `local-lvm` wiederhergestellt & gestartet (`onboot=1`).
  - **LXC 106** (`jellyfin`, `192.168.178.6`) wiederhergestellt, USB-Bind-Mount (`backup=0`) & Intel-iGPU (`/dev/dri/renderD128` GID `104`, `card1` GID `44`) gesetzt, gestartet und per `vainfo` (Intel iHD / VA-API 1.24) + `HTTP 200` verifiziert.
  - **LXC 108** (`audiobookshelf`, `192.168.178.8`) wiederhergestellt, USB-Bind-Mount (`backup=0`) gesetzt, gestartet und per `HTTP 200` verifiziert.
- **Aufräumen & Updates:** Temporäre `vzdump`-Archive auf `pve1` entfernt, Neustart auf Kernel `6.8.12-43-pve` + Microcode `0xfa` verifiziert, alle offenen Debian-Pakete (`66` in LXC 106, `64` in LXC 108) sowie Docker-Images (`jellyfin`, `audiobookshelf`) auf den neuesten Stand gebracht (`0` offene Updates, `HTTP 200`); 24-Stunden-Stabilitätstest des Austauschgeräts läuft.

---

## 2026-12-02

### Hinzugefügt
- **Datenlöschung vor Rückversand (`pve`, `11:13` Uhr):** `VM 103`, `LXC 106` & `LXC 108` inkl. aller LVM-Volumes (`--purge`) gelöscht, SSH-`authorized_keys`, Dumps, Templates, Health- & Journal-Logs entfernt, `fstrim -av` (`63 GiB` getrimmt) ausgeführt und Gerät sauber heruntergefahren (`poweroff`).
- **Austausch-Backup abgeschlossen & verifiziert (`11:01`–`11:09` Uhr):** Alle 4 Backups (`host-config.tar.gz`, `LXC 108` `797 MB`, `LXC 106` `2,6 GB`, `VM 103` `2,4 GB` – gesamt `~5,8 GB`) erfolgreich auf den Mac nach `/Users/markusschweitzer/Backups/proxmox-austausch-2026-12-02/` gesichert und alle 4 SHA256-Prüfsummen mit `OK` verifiziert. Neuaufbau-Anleitung in [`docs/austausch-backup-plan.md`](./docs/austausch-backup-plan.md) finalisiert.
- **Austausch-Backup-Plan, Skript & Agent:** [`docs/austausch-backup-plan.md`](./docs/austausch-backup-plan.md), selbst-fortsetzendes Terminal-Skript [`scripts/austausch-backup.sh`](./scripts/austausch-backup.sh) (automatisches Warten bei Reboots + SHA256-Prüfung) sowie Subagent `proxmox-backup-agent` vorbereitet.

### Geändert & Diagnose
- **USB-Ausschluss-Test (`pve`, `08:00`–`09:54` Uhr):** Nach 103 ungeplanten Hard-Resets über Nacht (`00:33`–`07:50`, dokumentiert in [`docs/incident-history.md`](./docs/incident-history.md)) `LXC 106` (`jellyfin`) & `LXC 108` (`audiobookshelf`) gestoppt, Autostart vorübergehend deaktiviert (`onboot=0`), `/mnt/usb5tb` sauber ausgehängt (`umount`) und 5-TB-USB-Platte sowie Monitor physisch entfernt. **Ergebnis (`09:54`):** Auch komplett ohne USB-Platte/Docker-LXCs bei `34 °C` erneut mehrere 0–19-Sekunden-Boot-Resets (`09:28`–`09:37`) → **Hardware-Defekt am HP EliteDesk 800 G5 Mini / Netzteil `L39752-001` eindeutig bestätigt (Reklamation / Umtausch empfohlen).**

---

## 2026-12-01

### Hinzugefügt
- **LXC 108 – Audiobookshelf (`192.168.178.8`):**
  - Unprivileged Debian-12-LXC (`2` Cores, `768 MB` RAM, `512 MB` Swap, `8 GB` Disk auf `local-lvm`, `nesting=1,keyctl=1`, `onboot=1`) angelegt.
  - Eigenes Verzeichnis `/mnt/usb5tb/audiobookshelf/{hoerbuecher,podcasts}` auf der 5-TB-USB-Platte angelegt und mit `backup=0` (`mp0`) eingebunden.
  - Docker + Docker Compose installiert, `ghcr.io/advplyr/audiobookshelf:latest` auf Port `13378` deployed und in [`compose/audiobookshelf/docker-compose.yml`](./compose/audiobookshelf/docker-compose.yml) gesichert.
  - macOS-optimierte Samba-Freigabe `smb://192.168.178.8/audiobookshelf` (User `markus`, `vfs_fruit`, `.DS_Store`-Veto) eingerichtet.
  - Handbuch [`docs/06-audiobookshelf.md`](./docs/06-audiobookshelf.md) (inkl. Backup-Platzhalter & Recovery) erstellt.
- **Host-Überwachung & Diagnose (`pve`):**
  - `rasdaemon` installiert & aktiviert (persistentes Logging von RAM-, CPU-MCE- und PCIe-AER-Fehlern).
  - `lm-sensors` installiert (Kerntemperaturen, Chipsatz, NVMe).
  - 30-Sekunden-Health-Logger `pve-health-logger.service` (`/usr/local/sbin/pve-health-logger.sh` → `/var/log/pve-health.log` mit `sync` + 7-Tage-Logrotate in `/etc/logrotate.d/pve-health`) eingerichtet.
- **macOS Auto-Mount für Proxmox-SMB-Shares (Mac):**
  - LaunchAgent `de.markus.mount-proxmox-smb` installiert (`~/Library/LaunchAgents/de.markus.mount-proxmox-smb.plist`, Vorlage in [`config/macos/de.markus.mount-proxmox-smb.plist`](./config/macos/de.markus.mount-proxmox-smb.plist)) und Skript unter `~/Library/Scripts/mount-proxmox-smb.sh` abgelegt (Vorlage in [`scripts/mount-proxmox-smb.sh`](./scripts/mount-proxmox-smb.sh)).
  - Mountet `smb://markus@192.168.178.6/jellyfin` (`/Volumes/jellyfin`) und `smb://markus@192.168.178.8/audiobookshelf` (`/Volumes/audiobookshelf`) per macOS-Schlüsselbund automatisch beim Login (`RunAtLoad`) sowie alle 60 Sekunden (`StartInterval`, Auto-Reconnect nach Proxmox-/LXC-Neustart oder Ruhezustand; prüft vorab Port `445` per `nc`).
  - **Rollback:** `launchctl bootout gui/$(id -u) ~/Library/LaunchAgents/de.markus.mount-proxmox-smb.plist && rm -f ~/Library/LaunchAgents/de.markus.mount-proxmox-smb.plist ~/Library/Scripts/mount-proxmox-smb.sh /tmp/de.markus.mount-proxmox-smb.err.log`
- **Dokumentation:**
  - [`docs/incident-history.md`](./docs/incident-history.md) angelegt (Incident #001: 40 ungeplante Hard-Resets analysiert und dokumentiert).
  - [`CHANGELOG.md`](./CHANGELOG.md) rückwirkend erstellt.

### Geändert & Behoben
- **Hörbuch-Umzug:** Bestehende Hörbücher (`1,1 GB`, 40 Dateien, `ALIEN - Die kompletten Staffeln 1-3`) verlustfrei von `/mnt/usb5tb/jellyfin/hoerbuecher` nach `/mnt/usb5tb/audiobookshelf/hoerbuecher` verschoben und alten Ordner unter Jellyfin entfernt.
- **Intel CPU Microcode (`pve`):** `non-free-firmware` aktiviert, `intel-microcode` (`3.20251111.1~deb12u1`) installiert, `initrd` neu gebaut und per sauberem Neustart aktiviert (`0xf8` → `0xfa`).
- **HP-BIOS Power-Management (`pve`):** Im BIOS (`R21 Ver. 02.21.01`) unter *Power Management Options* `Runtime Power Management` und `Extended Idle Power States` auf **Disabled** gestellt (gegen Idle-Resets unter Linux/Proxmox).
- **Stabilitäts-Fix & Hardware-Diagnose (`pve`):** `/etc/default/grub` gesichert (`/etc/default/grub.bak.*`), `intel_idle.max_cstate=1 pcie_aspm=off` getestet (17:52 Uhr); nach Hard-Freeze um 19:54 Uhr & erhöhter Idle-Temperatur um 21:34 Uhr wieder sauber auf `quiet` zurückgestellt. BIOS (`R21 Ver. 02.21.01`), Netzteil (`L39752-001` 65 W) & RAM (`2 × 4 GB` Samsung DDR4-2666) dokumentiert; `memtest86+` Pass 1 erfolgreich ohne Fehler (`0 Errors`, `64 °C`) abgeschlossen und GRUB wieder auf Standard (`GRUB_DEFAULT=0`) gesetzt.
- **USB-Standby-Prüfung (`pve`):** `/etc/smartd.conf` geprüft (`DEVICESCAN -d removable -n standby ...` bereits standardmäßig aktiv); Seagate 5-TB-USB schläft automatisch in `SLEEP mode` ein.
- **NAS-Aufräumaktion (Mac):** In `/Volumes/Multimedia/HB` 357 Verzeichnisse bereinigt (`(ungekürzt)` aus Ordnernamen entfernt; 2 Namenskonflikte sicher übersprungen).
- **Doku nachgezogen:** [`CONTEXT.md`](./CONTEXT.md), [`checkliste.md`](./checkliste.md), [`docs/00-proxmox-host.md`](./docs/00-proxmox-host.md) und [`docs/04-jellyfin.md`](./docs/04-jellyfin.md) aktualisiert.

---

## 2026-11-30

### Hinzugefügt
- **Projekt-Setup:** Projektstruktur unter `proxmox-projekt/` angelegt (`CONTEXT.md`, `checkliste.md`, `compose/`, `config/`, `scripts/`).
- **5-TB-USB-Festplatte (`pve`):** Seagate `BUP Portable` (`/dev/sda`) mit GPT + `ext4` (`Label: usb5tb`, `-m 0`, `4,6 TB` nutzbar, UUID `67f25a8c-6d24-4757-9ed5-155f15ab18ea`) formatiert, nach `/etc/fstab`-Backup dauerhaft unter `/mnt/usb5tb` (`defaults,nofail,noatime,x-systemd.device-timeout=10`) gemountet und in [`config/proxmox/fstab.example`](./config/proxmox/fstab.example) dokumentiert.
- **VM 103 – Home Assistant OS (`192.168.178.3`):**
  - HAOS `18.4` (`haos_ova-18.4.qcow2.xz`) als UEFI-VM (`q35`, `OVMF`, `pre-enrolled-keys=0`, `2` Cores `host`, `2 GB` RAM, `32 GB` Disk auf `local-lvm`, QEMU Guest Agent, `onboot=1`, MAC `BC:24:11:2E:63:1C`) eingerichtet und feste Router-IP `192.168.178.3` übernommen.
- **LXC 106 – Jellyfin (`192.168.178.6`):**
  - Debian-12-Template (`debian-12-standard_12.12-1_amd64.tar.zst`) geladen und unprivileged LXC `106` (`2` Cores, `1 GB` RAM, `512 MB` Swap, `16 GB` Disk, `nesting=1,keyctl=1`, `onboot=1`) erstellt.
  - `/mnt/usb5tb/jellyfin` (`filme/`, `serien/`, `musik/`) mit `backup=0` bind-gemountet.
  - Intel-iGPU-Passthrough (`/dev/dri/renderD128` GID `104`, `/dev/dri/card1` GID `44`) eingerichtet und im Jellyfin-Container per `vainfo` (Intel iHD / VA-API 1.24) verifiziert.
  - Docker + Compose installiert, [`compose/jellyfin/docker-compose.yml`](./compose/jellyfin/docker-compose.yml) deployed (Transcode-Cache auf Disk `/opt/stacks/jellyfin/cache`, nicht `/dev/shm`).
  - macOS-Finder-Samba-Share `smb://192.168.178.6/jellyfin` (User `markus`, `vfs_fruit`, `.DS_Store`-Veto) eingerichtet.
- **Stack-Handbücher (`docs/`):** Handbücher [`00-proxmox-host.md`](./docs/00-proxmox-host.md) bis [`05-immich.md`](./docs/05-immich.md) inkl. Wartung, Backup-Platzhalter und Recovery-Sektion erstellt.

### Geändert
- **SSH & Tabby (Mac):** Key `id_ed25519_proxmox` von `~/Downloads/` nach `~/.ssh/` umgezogen, Alias `Host pve` (`192.168.178.2`) in `~/.ssh/config` und Profil `Proxmox (pve)` in Tabby (`config.yaml`) eingetragen.
- **ID-/IP-Schema vereinheitlicht (`10x` = `.x`):** `pve` `.2`, VM `103` `.3`, LXC `104`–`108` `.4`–`.8` (`raspi5` bleibt kollisionsfrei auf `.11`). Home Assistant hierfür ohne Datenkopie per `lvrename` von `VM 100` auf `VM 103` umgezogen.
