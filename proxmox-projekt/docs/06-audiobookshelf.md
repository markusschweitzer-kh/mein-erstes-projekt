# Handbuch: Audiobookshelf + Hörbuch-Samba (`LXC 108`)

> **Status:** Produktiv / Aktiv  
> **CTID / Hostname:** `LXC 108` (`audiobookshelf`)  
> **IP-Adresse:** `192.168.178.8/24` (Gateway `192.168.178.1`)  
> **Web-UI:** `http://192.168.178.8:13378`  
> **macOS Finder Share:** `smb://192.168.178.8/audiobookshelf` (User `markus`, Passwort im macOS-Schlüsselbund)  
> **Compose-Referenz im Repo:** [`compose/audiobookshelf/docker-compose.yml`](../compose/audiobookshelf/docker-compose.yml)

---

## 1. Architektur & Proxmox-Konfiguration

| Parameter | Aktueller Wert (Phase 1) | Zielwert (Phase 2) |
| :--- | :--- | :--- |
| **Typ / OS** | Unprivileged LXC, Debian 12 (`debian-12-standard_12.12-1_amd64.tar.zst`) | unverändert |
| **Features** | `nesting=1,keyctl=1` (für Docker in unprivileged LXC) | unverändert |
| **CPU** | 2 Kerne | 2 Kerne |
| **RAM / Swap** | **768 MB** / 512 MB | **1024–2048 MB** / 512 MB |
| **System-Disk** | `local-lvm:vm-108-disk-0` (8 GB auf 256-GB-NVMe) | unverändert |
| **Netzwerk** | `vmbr0`, statisch `192.168.178.8/24`, GW `192.168.178.1`, MAC `BC:24:11:E2:01:7C` | unverändert |
| **Autostart** | `onboot: 1` | unverändert |
| **Medien-Mount (`mp0`)** | Host `/mnt/usb5tb/audiobookshelf` → LXC `/mnt/usb5tb/audiobookshelf` (`backup=0`) | unverändert |

### Docker-Stack im LXC (`/opt/stacks/audiobookshelf/docker-compose.yml`)
- **Image:** `ghcr.io/advplyr/audiobookshelf:latest`
- **Port:** `13378:80`
- **Volumes:**
  - `/mnt/usb5tb/audiobookshelf/hoerbuecher:/audiobooks` *(5-TB-USB-Platte)*
  - `/mnt/usb5tb/audiobookshelf/podcasts:/podcasts` *(5-TB-USB-Platte)*
  - `/opt/stacks/audiobookshelf/config:/config` *(SQLite-Datenbank, Benutzer, Hörfortschritt, ABS-interne Backups)*
  - `/opt/stacks/audiobookshelf/metadata:/metadata` *(Cover, Metadaten, Cache)*

### Medienordner auf der 5-TB-USB-Platte
| Host- & LXC-Pfad | Pfad in Audiobookshelf | Bibliothekstyp |
| :--- | :--- | :--- |
| `/mnt/usb5tb/audiobookshelf/hoerbuecher` | `/audiobooks` | Bücher / Hörbücher |
| `/mnt/usb5tb/audiobookshelf/podcasts` | `/podcasts` | Podcasts |

### Samba-Freigabe für macOS Finder (`/etc/samba/smb.conf` in LXC 108)
- **Adresse:** `smb://192.168.178.8/audiobookshelf`
- **Benutzer:** `markus` (Samba-Passwort über `pct exec 108 -- smbpasswd markus` änderbar)
- **Rechte-Mapping:** `force user = root`, `force group = root` innerhalb des unprivileged LXC (= Host-UID `100000:100000`) -> neu hochgeladene Hörbücher haben direkt passende Rechte.
- **macOS-Optimierung:** `vfs objects = fruit streams_xattr`, `server min protocol = SMB2`, `.DS_Store` per `veto files` blockiert.

---

## 2. Betrieb & Wartung

```bash
# Container-, Docker- & Samba-Status prüfen
ssh pve 'pct status 108 && pct exec 108 -- docker ps && pct exec 108 -- systemctl is-active smbd'

# Audiobookshelf-Image aktualisieren
ssh pve 'pct exec 108 -- bash -c "cd /opt/stacks/audiobookshelf && docker compose pull && docker compose up -d"'

# Logs prüfen
ssh pve 'pct exec 108 -- docker logs --tail 100 audiobookshelf'

# Samba-Passwort für User markus neu setzen
ssh pve 'pct exec 108 -- smbpasswd markus'

# Phase 2: RAM nach Hardware-Upgrade optional auf 1–2 GB erhöhen
ssh pve 'pct set 108 --memory 1024 && pct reboot 108'
```

---

## 3. Backup-Sektion *(Platzhalter – Ausbau in Phase 1.5 & 2.3)*

> **Wichtige Grundregel:** Der Medien-Bind-Mount (`mp0` auf die 5-TB-USB-Platte) ist mit `backup=0` eingebunden und wird **nicht** über `vzdump` gesichert.

1. **Audiobookshelf-interne Backups:**
   - [ ] In der ABS-Weboberfläche unter *Einstellungen → Backups* automatische Backups aktivieren (sichert Datenbank, Hörfortschritte & Metadaten nach `/metadata/backups`)
2. **Proxmox `vzdump` auf NAS (Konfiguration, Datenbank, Hörfortschritt, Samba-Config):**
   - [ ] `LXC 108` in automatischen NAS-Backup-Job (`<TODO: Storage-ID>`) aufnehmen
   - [ ] Durch `backup=0` auf `mp0` sichert `vzdump` nur die 8-GB-Systemdisk (OS, Docker-Compose, `/opt/stacks/audiobookshelf/config` & `metadata`, `/etc/samba/smb.conf`) -> sehr kompakt & schnell
   - [ ] Zeitplan & Aufbewahrung: `<TODO: z. B. wöchentlich, keep-last=4>`
3. **Medienbestand (5 TB USB):**
   - [ ] Hörbücher separat auf NAS/Quellmedien vorhalten oder selektiv sichern (`<TODO: falls gewünscht>`)
4. **Offline-Backup (Phase 2):**
   - [ ] `vzdump`-Archiv von `LXC 108` optional auf Samsung T7 mitnehmen

---

## 4. Recovery-Sektion

### Fall A: Defektes Update oder beschädigte ABS-Datenbank
1. **Über ABS-internes Backup:** In der Weboberfläche unter *Einstellungen → Backups* den letzten Stand direkt wiederherstellen.
2. **Image-Rollback:** In `/opt/stacks/audiobookshelf/docker-compose.yml` auf eine feste Version pinnen (z. B. `ghcr.io/advplyr/audiobookshelf:2.x.x`) und `docker compose up -d` ausführen.

### Fall B: Vollständiger Restore von LXC 108 aus Proxmox `vzdump` (NAS)
1. Sicherstellen, dass am Proxmox-Host `/mnt/usb5tb/audiobookshelf` gemountet ist (`findmnt /mnt/usb5tb`).
2. Backup einspielen:
   ```bash
   ssh pve 'pvesm list <NAS_STORAGE_ID> --content backup | grep 108'
   ssh pve 'pct stop 108 || true'
   ssh pve 'pct restore 108 <NAS_STORAGE_ID>:backup/<BACKUP_DATEI>.tar.zst --storage local-lvm --unprivileged 1 --force'
   ```
3. Prüfen, ob `mp0` und `features: nesting=1,keyctl=1` in `/etc/pve/lxc/108.conf` gesetzt sind:
   ```bash
   ssh pve 'pct set 108 --features nesting=1,keyctl=1 --mp0 /mnt/usb5tb/audiobookshelf,mp=/mnt/usb5tb/audiobookshelf,backup=0'
   ssh pve 'pct start 108'
   ```
4. Verifizieren: `http://192.168.178.8:13378` und `smb://192.168.178.8/audiobookshelf` prüfen.

### Fall C: Neuaufbau von Null (ohne `vzdump`, Hörbücher auf 5-TB-USB noch vorhanden)
1. 5-TB-USB-Platte am Host via UUID (`67f25a8c-6d24-4757-9ed5-155f15ab18ea`) unter `/mnt/usb5tb` mounten (`chown -R 100000:100000 /mnt/usb5tb/audiobookshelf`).
2. Unprivileged Debian-12-LXC `108` anlegen (`192.168.178.8/24`, `nesting=1,keyctl=1`, `mp0`).
3. Docker + Compose installieren, [`compose/audiobookshelf/docker-compose.yml`](../compose/audiobookshelf/docker-compose.yml) nach `/opt/stacks/audiobookshelf/` kopieren und `docker compose up -d` starten.
4. Samba installieren, User `markus` anlegen (`smbpasswd -a markus`), Share `[audiobookshelf]` einrichten.
5. In Audiobookshelf Admin-Konto anlegen und Bibliotheken `/audiobooks` (Hörbücher) und `/podcasts` (Podcasts) einbinden.
