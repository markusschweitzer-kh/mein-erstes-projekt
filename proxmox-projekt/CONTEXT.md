# Homelab-Migration: Raspberry Pi -> Proxmox VE (HP EliteDesk 800 G5 Mini)

## 1. Projektziel
Konsolidierung bestehender Dienste von zwei Raspberry Pis auf einen zentralen Proxmox-VE-Server sowie Aufbau zusätzlicher Dienste (Home Assistant, Jellyfin) mit sauberer Trennung von System-, Medien- und Backup-Speicher.

---

## 2. Ziel-Hardware: Proxmox Host (`pve1` / SSH-Alias `pve`)
- **Gerät:** HP EliteDesk 800 G5 Mini *(Austauschgerät seit `04.12.2026`, stabil verifiziert)*
- **IP / SSH:** `192.168.178.2` (SSH-Alias `ssh pve`, User `root`, Key `~/.ssh/id_ed25519_proxmox`)
- **CPU:** Intel Core i5-9500T (6 Kerne, inkl. Intel UHD Graphics 630 für Quick Sync / iGPU-Passthrough, Microcode `0xfa`)
- **RAM:** Aktuell 8 GB DDR4 SO-DIMM (Upgrade auf 32 GB / 64 GB DDR4-2666+ geplant)
- **Interner Speicher:**
  - **Slot 1 (vorhanden):** 256 GB M.2 NVMe SSD (`local-lvm` / `local`) -> Proxmox Host, VM/LXC-Systemdisks, PostgreSQL-Datenbanken
  - **Slot 2 (geplant):** 1 TB M.2 2280 NVMe SSD (PCIe 3.0/4.0, ohne Kühlkörper, TLC-NAND) -> Reiner Datenspeicher für Immich (`library` + `extbilder`) und Paperless-Daten
- **Externer Speicher:**
  - **5 TB USB-Festplatte (Seagate BUP Portable):** Reserviert für Jellyfin (`/mnt/usb5tb/jellyfin`) & Audiobookshelf (`/mnt/usb5tb/audiobookshelf`), formatiert als `ext4` (`Label: usb5tb`, UUID `67f25a8c-6d24-4757-9ed5-155f15ab18ea`), per UUID in `/etc/fstab` am Host unter `/mnt/usb5tb` gemountet (`SLEEP mode` aktiv)
- **Status:** Proxmox VE `8.4.21` (Kernel `6.8.12-43-pve`, Microcode `0xfa`) auf Austauschgerät `pve1` installiert, aktualisiert und stabil verifiziert (`rasdaemon` + 30s-Health-Logger aktiv).

---

## 3. Quellsysteme (Ist-Stand)

### A. Raspberry Pi 5 (`192.168.178.11` / `raspi5`)
- **Systemlaufwerk:** Externe Samsung Portable SSD T7 (1 TB, USB 3.0 / UASP, `917 GiB` ext4, `314 GiB` belegt)
- **Immich (~271 GiB gesamt):**
  - Externe Bibliothek Markus: `/home/markus/extbilder/markus` (`186 GiB`)
  - Externe Bibliothek Yvette: `/home/markus/extbilder/yvette` (`2,9 GiB`)
  - Immich-Library (Uploads, Thumbnails, Videos): `/opt/stacks/immich/library` (`80 GiB`)
  - PostgreSQL-Datenbank: `/opt/stacks/immich/postgres` (`1,3 GiB`)
  - ML-Modell-Cache: Docker-Volume `immich_model-cache` (`1,23 GB`)
  - *Wichtig:* Pfade für `/home/markus/extbilder/...` und `/opt/stacks/immich/...` müssen im Ziel-LXC exakt beibehalten werden, damit die PostgreSQL-Datenbank alle Referenzen ohne Neuscan findet.
- **Paperless-ngx (~0,44 GiB gesamt):**
  - Exports: `/home/markus/paperless-ngx/export` (`156 MiB`)
  - Dokumente / Media: `/home/markus/paperless-data` (`123 MiB`)
  - PostgreSQL-Datenbank: Docker-Volume `paperless_pgdata` (`88,8 MB`)
  - Paperless-Daten / Suchindex: Docker-Volume `paperless_data` (`78 MiB`)
  - Redis: Docker-Volume `paperless_redisdata` (`4 KiB`)
  - Scanner-Consume-Ordner (SMB-Share): `/home/markus/samba-share` (`4 KiB`)

### B. Zweiter Raspberry Pi
- **Dienst:** Pi-hole (DNS / Werbeblocker im Heimnetz)

---

## 4. Ziel-Architektur auf Proxmox VE

> **ID- & IP-Schema (`10x` = `.x`):** `pve` = `.2`, VM/LXC `103`–`108` = `.3`–`.8` (`raspi5` bleibt kollisionsfrei auf `.11`).

| # | Dienst | Typ | IP | RAM (jetzt 8 GB / nach Upgrade) | Speicher-Zuordnung | Besonderheiten |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | **Home Assistant (HAOS)** | **VM 103** (OVMF/q35) | `192.168.178.3` | **2 GB** / 4 GB | `256 GB NVMe` (32 GB Disk) | `http://homeassistant.local` / `http://192.168.178.3` (Port 80), HAOS `18.4`, vollwertige VM für Add-ons (z. B. ESPHome, MQTT) |
| 2 | **Pi-hole** | **LXC 104** (Debian) | `192.168.178.4` | **512 MB** / 512 MB | `256 GB NVMe` (8 GB Disk) | Ersetzt zweiten Raspi; feste IP / DNS-Fallback beachten |
| 3 | **Paperless-ngx + SMB** | **LXC 105** (Debian + Docker) | `192.168.178.5` | **2,5 GB** / 4 GB | `256 GB NVMe` (System/DB), später Daten auf `1 TB NVMe` | Inkl. Samba-Server für Netzwerkscanner (`/home/markus/samba-share`) |
| 4 | **Jellyfin** | **LXC 106** (Debian / Docker) | `192.168.178.6` | **2 GB** / 4 GB | `256 GB NVMe` (System/Metadaten) + `5 TB USB` (Medien) | Intel Quick Sync (iGPU `/dev/dri`: `card1` + `renderD128`) durchreichen; Transcode-Cache auf Disk (nicht `/dev/shm`) |
| 5 | **Immich** | **LXC 107** (Debian + Docker) | `192.168.178.7` | *(erst nach Upgrade)* / **8–12 GB** | `256 GB NVMe` (System/DB) + `1 TB NVMe` (`library` + `extbilder`) | Intel iGPU (`/dev/dri`) für Transcoding/ML; identische Host-Pfade mounten |
| 6 | **Audiobookshelf + SMB** | **LXC 108** (Debian + Docker) | `192.168.178.8` | **768 MB** / 1–2 GB | `256 GB NVMe` (8 GB Disk) + `5 TB USB` (`/mnt/usb5tb/audiobookshelf`) | `http://192.168.178.8:13378`, eigener Hörbuch-/Podcast-Ordner & Finder-SMB (`backup=0`) |

---

## 5. Backup-Strategie
1. **Automatische Proxmox-Backups (`vzdump`):** Regelmäßige Snapshots/Dumps der VMs und LXCs auf das bestehende **NAS** (eingebunden via SMB/CIFS oder NFS in Proxmox).
2. **Abnehmbares Offline-Backup:** Die nach der Migration frei werdende **Samsung Portable SSD T7 (1 TB)** wird als externes, abnehmbares Backup-Medium für regelmäßige Offline-Sicherungen von Immich-Medien, Paperless-Dokumenten und Container-Dumps genutzt.
3. **Keine Backups auf der 5-TB-USB-Platte:** Diese bleibt rein für Jellyfin-Medien reserviert.

---

## 6. Geplante Umsetzungs-Phasen

### Phase 1: Sofort umsetzbar (8 GB RAM + 256 GB NVMe + 5 TB USB)
- [x] **VM 103 (Home Assistant OS)** (`192.168.178.3`) auf `local-lvm` anlegen und starten
- [ ] **LXC 104 (Pi-hole)** (`192.168.178.4`) anlegen und Konfiguration vom Raspi migrieren
- [ ] **LXC 105 (Paperless-ngx + Samba-Share)** (`192.168.178.5`) anlegen, Volumes/Daten vom Raspi 5 migrieren und Scanner-Zugriff testen
- [x] **5-TB-USB-Platte** per UUID in `/etc/fstab` am Proxmox-Host mounten und **LXC 106 (Jellyfin)** (`192.168.178.6`) mit Intel iGPU einrichten
- [x] **LXC 108 (Audiobookshelf + Hörbuch-Samba)** (`192.168.178.8`) mit eigenem Verzeichnis `/mnt/usb5tb/audiobookshelf` einrichten
- [ ] **NAS-Storage** in Proxmox einbinden und automatische Backup-Jobs konfigurieren

### Phase 2: Nach Einbau von RAM-Upgrade & 1-TB-NVMe
- [ ] RAM-Upgrade (32/64 GB) und 1-TB-M.2-NVMe einbauen
- [ ] 1-TB-NVMe in Proxmox formatieren/einbinden (`/mnt/pve/data-1tb`)
- [ ] **LXC 107 (Immich)** (`192.168.178.7`) mit Intel iGPU anlegen, Pfade binden (`/home/markus/extbilder`, `/opt/stacks/immich`)
- [ ] Vorab-Sync (`rsync`) der ~271 GiB Immich-Daten, PostgreSQL-Dump & Restore durchführen
- [ ] RAM-Zuteilungen für VM 103, LXC 105, LXC 106 und LXC 107 erhöhen
- [ ] Raspi 5 als Fallback vorhalten, Samsung T7 anschließend als Offline-Backup-Platte formatieren/einrichten

---

## 7. Arbeitsregeln für den Agenten in Antigravity
- Bei allen Shell-Skripten (`rsync`, `pg_dump`, `fstab`, `qm`, `pct`) immer zuerst nicht-destruktive Varianten (`--dry-run`, Backups vor Überschreiben) vorschlagen.
- Alle Bind-Mounts für Immich und Paperless müssen die bestehenden Pfade (`/home/markus/...`, `/opt/stacks/...`) exakt abbilden.
- Solange der Host nur 8 GB RAM hat, keinen Immich-ML-Vollscan starten und RAM-Limits der Container strikt einhalten.
- Alle relevanten Infrastruktur-, Container- und Konfigurationsänderungen fortlaufend in [`CHANGELOG.md`](./CHANGELOG.md) protokollieren.

---

## 8. Stack-Handbücher & Protokolle (Betrieb, Backup, Recovery & Historie)
- [`TODO.md`](./TODO.md) – Kompakte Liste aller aktuell offenen Tasks (Monitoring, Pi-hole, Paperless, NAS-Backup, Immich)
- [`CHANGELOG.md`](./CHANGELOG.md) – Chronologisches Änderungsprotokoll aller Änderungen
- [`docs/incident-history.md`](./docs/incident-history.md) – Ausfall- & Störungs-Historie (`pve` / Homelab)
- [`docs/austausch-backup-plan.md`](./docs/austausch-backup-plan.md) – Backup- & Schnell-Restore-Plan für Hardware-Austausch (`pve`)
- [`docs/00-proxmox-host.md`](./docs/00-proxmox-host.md) – Proxmox VE Host (`pve`, `192.168.178.2`)
- [`docs/01-homeassistant.md`](./docs/01-homeassistant.md) – VM 103: Home Assistant OS (`192.168.178.3`)
- [`docs/02-pihole.md`](./docs/02-pihole.md) – LXC 104: Pi-hole (`192.168.178.4`)
- [`docs/03-paperless.md`](./docs/03-paperless.md) – LXC 105: Paperless-ngx + Scanner-Samba (`192.168.178.5`)
- [`docs/04-jellyfin.md`](./docs/04-jellyfin.md) – LXC 106: Jellyfin + Medien-Samba (`192.168.178.6`)
- [`docs/05-immich.md`](./docs/05-immich.md) – LXC 107: Immich (`192.168.178.7`)
- [`docs/06-audiobookshelf.md`](./docs/06-audiobookshelf.md) – LXC 108: Audiobookshelf + Hörbuch-Samba (`192.168.178.8`)
