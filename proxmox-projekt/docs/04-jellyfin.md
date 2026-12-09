# Handbuch: Jellyfin + Medien-Samba (`LXC 106`)

> **Status:** Produktiv / Aktiv  
> **CTID / Hostname:** `LXC 106` (`jellyfin`)  
> **IP-Adresse:** `192.168.178.6/24` (Gateway `192.168.178.1`)  
> **Web-UI:** `http://192.168.178.6:8096`  
> **macOS Finder Share:** `smb://192.168.178.6/jellyfin` (User `markus`, Passwort im macOS-Schlüsselbund)  
> **Compose-Referenz im Repo:** [`compose/jellyfin/docker-compose.yml`](../compose/jellyfin/docker-compose.yml)

---

## 1. Architektur & Proxmox-Konfiguration

| Parameter | Aktueller Wert (Phase 1) | Zielwert (Phase 2) |
| :--- | :--- | :--- |
| **Typ / OS** | Unprivileged LXC, Debian 12 (`debian-12-standard_12.12-1_amd64.tar.zst`) | unverändert |
| **Features** | `nesting=1,keyctl=1` (für Docker in unprivileged LXC) | unverändert |
| **CPU** | 2 Kerne | 2–4 Kerne |
| **RAM / Swap** | **2048 MB** / 512 MB | **4096 MB** / 512 MB |
| **System-Disk** | `local-lvm:vm-106-disk-0` (16 GB auf 256-GB-NVMe) | unverändert |
| **Netzwerk** | `vmbr0`, statisch `192.168.178.6/24`, GW `192.168.178.1`, MAC `BC:24:11:46:E8:D9` | unverändert |
| **Autostart** | `onboot: 1` | unverändert |
| **Medien-Mount (`mp0`)** | Host `/mnt/usb5tb/jellyfin` → LXC `/mnt/usb5tb/jellyfin` (`backup=0`) | unverändert |
| **Intel iGPU (`dev0`/`dev1`)** | `/dev/dri/renderD128` (`gid=104,mode=0660`) & `/dev/dri/card1` (`gid=44,mode=0660`) | unverändert |

### Docker-Stack im LXC (`/opt/stacks/jellyfin/docker-compose.yml`)
- **Image:** `jellyfin/jellyfin:latest` (`network_mode: host`)
- **Volumes:**
  - `/opt/stacks/jellyfin/config:/config` *(Jellyfin-Datenbank, Benutzer, Bibliotheks-Konfiguration)*
  - `/opt/stacks/jellyfin/cache:/cache` *(Metadaten-Cache & Transcode-Cache auf NVMe-Disk – **nicht** `/dev/shm`!)*
  - `/mnt/usb5tb/jellyfin:/media` *(5-TB-USB-Platte)*
- **Hardware-Transcoding:** `/dev/dri/renderD128` + `/dev/dri/card1` mit `group_add: ["104", "44"]` (Intel iHD Driver / VA-API 1.24 verifiziert via `vainfo`).
  - **Dashboard-Einstellung:** *Wiedergabe → Transkodierung → Intel QuickSync (QSV)*, Gerät `/dev/dri/renderD128`, Dekodierung für `H264`, `HEVC`, `MPEG2`, `VC1`, `VP8`, `VP9`, `HEVC 10bit` *(kein AV1 auf UHD 630)*.

### Medienordner auf der 5-TB-USB-Platte
| Host- & LXC-Pfad | Pfad in Jellyfin | Bibliothekstyp |
| :--- | :--- | :--- |
| `/mnt/usb5tb/jellyfin/filme` | `/media/filme` | Filme |
| `/mnt/usb5tb/jellyfin/serien` | `/media/serien` | Serien |
| `/mnt/usb5tb/jellyfin/musik` | `/media/musik` | Musik |

*(Hinweis: Hörbücher wurden in den eigenen Stack **LXC 108 – Audiobookshelf** unter `/mnt/usb5tb/audiobookshelf/hoerbuecher` ausgelagert.)*

### Samba-Freigabe für macOS Finder (`/etc/samba/smb.conf` in LXC 106)
- **Adresse:** `smb://192.168.178.6/jellyfin`
- **Benutzer:** `markus` (Samba-Passwort über `pct exec 106 -- smbpasswd markus` änderbar)
- **Rechte-Mapping:** `force user = root`, `force group = root` innerhalb des unprivileged LXC (= Host-UID `100000:100000`) -> neu hochgeladene Dateien gehören direkt Jellyfin.
- **macOS-Optimierung:** `vfs objects = fruit streams_xattr`, `server min protocol = SMB2`, `.DS_Store` per `veto files` blockiert.

---

## 2. Betrieb & Wartung

```bash
# Container-, Docker- & Samba-Status prüfen
ssh pve 'pct status 106 && pct exec 106 -- docker ps && pct exec 106 -- systemctl is-active smbd'

# Jellyfin-Image aktualisieren
ssh pve 'pct exec 106 -- bash -c "cd /opt/stacks/jellyfin && docker compose pull && docker compose up -d"'

# Logs prüfen
ssh pve 'pct exec 106 -- docker logs --tail 100 jellyfin'

# Intel Quick Sync / VA-API testen
ssh pve 'pct exec 106 -- docker exec jellyfin /usr/lib/jellyfin-ffmpeg/vainfo --display drm --device /dev/dri/renderD128'

# Samba-Passwort für User markus neu setzen
ssh pve 'pct exec 106 -- smbpasswd markus'

# Phase 2: RAM nach Hardware-Upgrade auf 4 GB erhöhen
ssh pve 'pct set 106 --memory 4096 && pct reboot 106'
```

---

## 3. Backup-Sektion *(Platzhalter – Ausbau in Phase 1.5 & 2.3)*

> **Wichtige Grundregel:** Die 5-TB-USB-Medienplatte (`mp0`) ist bewusst mit `backup=0` gemountet und wird **nicht** über `vzdump` gesichert (und es werden keine Backups *auf* der 5-TB-Platte gespeichert).

- **Proxmox `vzdump` auf NAS (Konfiguration, Datenbank, Metadaten, Samba-Config):**
  - [ ] `LXC 106` in automatischen NAS-Backup-Job (`<TODO: Storage-ID>`) aufnehmen
  - [ ] Durch `backup=0` auf `mp0` sichert `vzdump` ausschließlich die 16-GB-Systemdisk (OS, Docker-Compose, `/opt/stacks/jellyfin/config`, `/etc/samba/smb.conf`) -> schnell und kompakt
  - [ ] Zeitplan & Aufbewahrung: `<TODO: z. B. wöchentlich, keep-last=4>`
- **Medienbestand (5 TB USB):**
  - [ ] Medien (Filme/Serien/Musik/Hörbücher) separat auf NAS/Quellmedien vorhalten oder selektiv sichern (`<TODO: falls gewünscht>`)
- **Offline-Backup (Phase 2):**
  - [ ] `vzdump`-Archiv von `LXC 106` optional auf Samsung T7 mitnehmen

---

## 4. Recovery-Sektion

### Fall A: Jellyfin-Container startet nicht oder Update macht Probleme
```bash
# Logs ansehen
ssh pve 'pct exec 106 -- docker logs --tail 150 jellyfin'

# Auf vorherige stabile Image-Version pinnen (in /opt/stacks/jellyfin/docker-compose.yml)
# z. B. image: jellyfin/jellyfin:10.10.x und danach:
ssh pve 'pct exec 106 -- bash -c "cd /opt/stacks/jellyfin && docker compose up -d"'
```

### Fall B: Vollständiger Restore von LXC 106 aus Proxmox `vzdump` (NAS)
1. Sicherstellen, dass am Proxmox-Host `/mnt/usb5tb/jellyfin` gemountet ist (`findmnt /mnt/usb5tb`).
2. Backup einspielen:
   ```bash
   ssh pve 'pvesm list <NAS_STORAGE_ID> --content backup | grep 106'
   ssh pve 'pct stop 106 || true'
   ssh pve 'pct restore 106 <NAS_STORAGE_ID>:backup/<BACKUP_DATEI>.tar.zst --storage local-lvm --unprivileged 1 --force'
   ```
3. Prüfen, ob `mp0`, `dev0`, `dev1` und `features: nesting=1,keyctl=1` in `/etc/pve/lxc/106.conf` vorhanden sind (bei Bedarf neu setzen):
   ```bash
   ssh pve 'pct set 106 --features nesting=1,keyctl=1 --mp0 /mnt/usb5tb/jellyfin,mp=/mnt/usb5tb/jellyfin,backup=0 -dev0 /dev/dri/renderD128,gid=104,mode=0660 -dev1 /dev/dri/card1,gid=44,mode=0660'
   ssh pve 'pct start 106'
   ```
4. Verifizieren: `http://192.168.178.6:8096` öffnen, `vainfo` und `smb://192.168.178.6/jellyfin` prüfen.

### Fall C: Neuaufbau von Null (ohne `vzdump`, Medien auf 5-TB-USB noch vorhanden)
1. 5-TB-USB-Platte am Host via UUID (`67f25a8c-6d24-4757-9ed5-155f15ab18ea`) unter `/mnt/usb5tb` mounten (`chown -R 100000:100000 /mnt/usb5tb/jellyfin`).
2. Unprivileged Debian-12-LXC `106` anlegen (`192.168.178.6/24`, `nesting=1,keyctl=1`, `mp0`, `dev0`/`dev1` für `/dev/dri`).
3. Docker + Compose installieren, [`compose/jellyfin/docker-compose.yml`](../compose/jellyfin/docker-compose.yml) nach `/opt/stacks/jellyfin/` kopieren und `docker compose up -d` starten.
4. Samba installieren, User `markus` anlegen (`smbpasswd -a markus`), Share `[jellyfin]` einrichten.
5. In Jellyfin die 4 Bibliotheken (`/media/filme`, `/media/serien`, `/media/musik`, `/media/hoerbuecher`) neu einbinden und **Intel QuickSync (QSV)** aktivieren.
