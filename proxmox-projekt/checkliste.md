# Checkliste – Homelab-Migration auf Proxmox VE (`pve`)

> Aktueller Fortschritt & Cutover-Schritte. Architektur-Details stehen in [CONTEXT.md](./CONTEXT.md).
> **ID- & IP-Schema (`10x` = `.x`):** `pve` `.2` · VM 103 HAOS `.3` · LXC 104 Pi-hole `.4` · LXC 105 Paperless `.5` · LXC 106 Jellyfin `.6` · LXC 107 Immich `.7` · LXC 108 Audiobookshelf `.8`

## 0. Vorbereitung & Grundsetup
- [x] Proxmox VE (`8.4.21`, Kernel `6.8.12-43-pve`, Microcode `0xfa`) auf Austauschgerät `pve1` (`192.168.178.2`) installiert, aktualisiert & 21h-Stabilitätstest bestanden (`0` Resets, `0` Hardwarefehler)
- [x] SSH-Key nach `~/.ssh/id_ed25519_proxmox` umgezogen & `ssh pve` + Tabby-Profil konfiguriert
- [x] Bestandsaufnahme auf `pve1` (Storage, `lsblk`, Netzwerkkonfiguration, iGPU, Templates) & Monitoring (`rasdaemon`, `lm-sensors`, 30s-Health-Logger) aktiv
- [ ] Bestandsaufnahme auf `raspi5` (`192.168.178.11`) und Pi-hole-Raspi (feste IPs, Compose-Dateien, Volumes)

---

## Phase 1: Sofort umsetzbar (8 GB RAM + 256 GB NVMe + 5 TB USB)

### 1.1 VM 103 – Home Assistant OS (HAOS) (`192.168.178.3`)
- [x] VM 103 (`homeassistant`, HAOS `18.4`) angelegt, auf ID `103` umgezogen & gestartet (OVMF/q35, **2 GB RAM**, 2 Cores, 32 GB Disk auf `local-lvm`, MAC `BC:24:11:2E:63:1C`)
- [x] Feste IP im Router vergeben & übernommen (`192.168.178.3`)
- [x] Home Assistant im Browser öffnen (`http://homeassistant.local` / `http://192.168.178.3`) und Grundkonfiguration durchführen *(ausgelagert nach `../homeassistant-projekt/`)*

### 1.2 LXC 104 – Pi-hole (`192.168.178.4`)
- [ ] LXC 104 (Debian, **512 MB RAM**, 8 GB Disk auf `local-lvm`, feste IP `192.168.178.4`) anlegen
- [ ] DNS-Fallback planen
- [ ] Pi-hole installieren und Teleporter-Backup vom zweiten Raspberry Pi einspielen
- [ ] DNS im Router/Heimnetz auf `192.168.178.4` umstellen und testen

### 1.3 LXC 105 – Paperless-ngx + Samba-Share (`192.168.178.5`) *(erledigt am `10.12.2026`)*
- [x] LXC 105 (Debian 12 + Docker, **4 GB RAM**, 4 Cores, 24 GB Disk auf `local-lvm`, feste IP `192.168.178.5`) angelegt
- [x] Backup/Export auf `raspi5` erstellt (`pg_dump` ARM64 → AMD64, `112` Dokumente)
- [x] Exakte Pfade konfiguriert (`/home/markus/paperless-data`, `/home/markus/paperless-ngx/export`, `/home/markus/samba-share`)
- [x] Volumes (`paperless_data`), Daten & PostgreSQL-18-Dump migriert (`http://192.168.178.5:28226`)
- [x] Samba-Server (`[SCANNER]`, `min protocol = NT1`) eingerichtet, Epson ES-580W umgestellt & Test-Scan verifiziert (`113` Dokumente)
- [x] Cutover Paperless-ngx & alte Container auf `raspi5` gestoppt (`--restart=no`); tägliches Mac-mini-Backup (`03:45` Uhr) aktiv

### 1.4 LXC 106 – Jellyfin + 5-TB-USB-Festplatte (`192.168.178.6`)
- [x] 5-TB-USB-Platte per UUID (`67f25a8c-6d24-4757-9ed5-155f15ab18ea`) in `/etc/fstab` am Host nach `/mnt/usb5tb` gemountet & `/mnt/usb5tb/jellyfin` (`filme/`, `serien/`) angelegt (`config/proxmox/fstab.example`)
- [x] LXC 106 (Debian 12 + Docker, **1 GB RAM**, 2 Cores, 16 GB Disk, feste IP `192.168.178.6`) angelegt & `/mnt/usb5tb/jellyfin` mit `backup=0` bind-gemountet
- [x] Intel iGPU (`/dev/dri/renderD128` + `card1`) durchgereicht & im Jellyfin-Container per `vainfo` (Intel iHD Driver) verifiziert; Transcode-Cache auf Disk (`/opt/stacks/jellyfin/cache`)
- [x] `compose/jellyfin/docker-compose.yml` auf LXC 106 deployed & Container gestartet (`http://192.168.178.6:8096`)
- [x] Samba-Medienfreigabe (`smb://192.168.178.6/jellyfin`, User `markus`) in LXC 106 für macOS Finder eingerichtet
- [x] Jellyfin-Ersteinrichtung im Browser abgeschlossen & Bibliotheken (`/media/filme`, `/media/serien`, `/media/musik`) eingerichtet
- [x] Alte Jellyfin-Bibliothek „Hörbücher“ im Jellyfin-Dashboard entfernt (Ordner wurde nach Audiobookshelf verschoben)

### 1.5 LXC 108 – Audiobookshelf + Hörbuch-Samba (`192.168.178.8`)
- [x] Eigenes Hörbuchverzeichnis `/mnt/usb5tb/audiobookshelf/hoerbuecher` & `podcasts/` angelegt; bestehende Hörbücher (`1,1 GB`) sauber von Jellyfin dorthin verschoben
- [x] LXC 108 (Debian 12 + Docker, **768 MB RAM**, 2 Cores, 8 GB Disk, feste IP `192.168.178.8`) angelegt & `/mnt/usb5tb/audiobookshelf` mit `backup=0` bind-gemountet
- [x] `compose/audiobookshelf/docker-compose.yml` deployed & gestartet (`http://192.168.178.8:13378`, HTTP 200)
- [x] Samba-Freigabe (`smb://192.168.178.8/audiobookshelf`, User `markus`) für macOS Finder eingerichtet
- [x] Audiobookshelf-Ersteinrichtung im Browser (`http://192.168.178.8:13378`) abgeschlossen (`isInit: true`)

### 1.6 NAS-Backup (`vzdump`)
- [ ] NAS-Storage (SMB/CIFS oder NFS) in Proxmox einbinden
- [ ] Automatische `vzdump`-Backup-Jobs für VM 103 und LXC 104–106, 108 anlegen & einmal manuell testen

---

## Phase 2: Nach Einbau von RAM-Upgrade (32/64 GB) & 1-TB-NVMe

### 2.1 Hardware-Upgrade & Storage *(erledigt am `09.12.2026`)*
- [x] RAM-Upgrade (**64 GB** `2 × 32 GB` DDR4-2666) und **1-TB-M.2-NVMe (`Samsung SSD 990 1TB`)** (Slot 2) eingebaut *(inkl. neuer Wärmeleitpaste)*
- [x] 1-TB-NVMe formatiert (`ext4`, Label `data-1tb`, UUID `69f2bd69-2761-4140-baf9-73d999ceb30a`) und per UUID am Host unter `/mnt/pve/data-1tb` eingebunden (`config/proxmox/fstab.example`)
- [x] RAM-Limits erhöht: VM 103 (`4 GB`), LXC 105 (`4 GB`), LXC 106 (`4 GB`), LXC 108 (`2 GB`)
- [ ] Optional: Paperless-Daten auf `1 TB NVMe` verschieben

### 2.2 LXC 107 – Immich (`192.168.178.7`, ~287 GB Migration) *(erledigt am `10.12.2026`)*
- [x] LXC 107 (Debian 12 + Docker, **12 GB RAM**, 4 Cores, 32 GB Disk, feste IP `192.168.178.7`) mit Intel iGPU (`/dev/dri`) angelegt
- [x] Exakte Bind-Mounts auf `1 TB NVMe` eingerichtet (`/home/markus/extbilder`, `/opt/stacks/immich/library`, `backup=0`) und DB auf `256 GB NVMe` (`/opt/stacks/immich/postgres`)
- [x] Vorab-Sync der ~287 GB per `rsync` (`--dry-run` → `52 Min.`, `0` Fehler) abgeschlossen
- [x] Cutover-Fenster: Immich auf `raspi5` gestoppt (`--restart=no`), finalen Delta-Sync & PostgreSQL-Dump (`360 MB` gz) ausgeführt
- [x] PostgreSQL-Restore auf LXC 107 (`54.600` Assets, `Immich v3.4.2`, inkl. `immich_power_tools` auf `:8001`) verifiziert; tägliches Mac-mini-DB-Backup (`03:30` Uhr) aktiv

### 2.3 Abschluss & Offline-Backup (Samsung T7)
- [ ] `raspi5` übergangsweise als unverändertes Fallback bereithalten, bis alle Dienste stabil laufen
- [ ] Nach erfolgreichem Betrieb: Samsung Portable SSD T7 (1 TB) als Offline-Backup-Platte einrichten
- [ ] `scripts/offline-backup-t7.sh` implementieren und ersten Offline-Backup-Lauf testen
