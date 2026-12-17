# Handbuch: Proxmox VE Host (`pve`)

> **Status:** Produktiv / Aktiv (Austauschgerät seit `04.12.2026`)  
> **Host / IP:** `pve1` (`192.168.178.2`)  
> **Web-UI:** `https://192.168.178.2:8006`  
> **SSH-Zugang (Mac):** `ssh pve` (Alias in `~/.ssh/config`, User `root`, Key `~/.ssh/id_ed25519_proxmox`, Tabby-Profil `Proxmox (pve)`)

---

## 1. Hardware & Systemübersicht

- **Gerät:** HP EliteDesk 800 G5 Mini (BIOS `R21 Ver. 02.21.01` vom `30.08.2024`, Original-Netzteil HP `L39752-001` 65 W)
  - **BIOS-Anpassungen (Power Management):** `Runtime Power Management = Disabled`, `Extended Idle Power States = Disabled` (Stabilitäts-Fix für Proxmox/Linux)
- **CPU:** Intel Core i5-9500T (6 Kerne, Intel UHD Graphics 630 / Quick Sync)
- **RAM:** **`62 GiB` (`64 GB`)** (`2 × 32 GB` DDR4-2666 SO-DIMM Non-ECC, Dual-Channel: Micron `16ATF4G64HZ-3G2F1` + Corsair `CMSX32GX4M1A3200C22`, `2667 MT/s`) – *Upgrade am `09.12.2026` eingebaut*
- **Proxmox VE:** `pve-manager/8.4.21` (Kernel `6.8.12-43-pve`)
- **Netzwerk:** `vmbr0` über `eno1`, IP `192.168.178.2/24`, Gateway `192.168.178.1`
- **Intel iGPU (`/dev/dri`):**
  - `/dev/dri/card1` (`226:1`, Gruppe `video` = GID `44`)
  - `/dev/dri/renderD128` (`226:128`, Gruppe `render` = GID `104`)

### Speicher-Layout

| Gerät / Storage | Größe | Verwendung | Mount / Proxmox-ID |
| :--- | :--- | :--- | :--- |
| **WDC PC SN520 NVMe** (`nvme1n1`, Slot 1) | 256 GB | Proxmox OS, ISOs/Templates, VM/LXC-Disks, Datenbanken | `local` (dir, ~68 GiB), `local-lvm` (lvmthin, ~141,6 GiB) |
| **Seagate BUP Portable** (`sda1`, USB 3.0) | 4,6 TB (`ext4`, Label `usb5tb`) | Jellyfin-Mediathek (`/mnt/usb5tb/jellyfin`) & Audiobookshelf (`/mnt/usb5tb/audiobookshelf`) | `/mnt/usb5tb` per UUID `67f25a8c-6d24-4757-9ed5-155f15ab18ea` |
| **Samsung SSD 990 1TB** (`nvme0n1p1`, Slot 2) | 1 TB (`916 GiB`, `ext4`, Label `data-1tb`) | Immich (`library` + `extbilder`) & Paperless-Daten | `/mnt/pve/data-1tb` per UUID `69f2bd69-2761-4140-baf9-73d999ceb30a` |
| **Samsung Portable SSD T7** *(Phase 2)* | 1 TB | Abnehmbares Offline-Backup-Medium | Extern / manuell gemountet *(geplant)* |

### ID- & IP-Schema (`10x` = `.x`)

| ID | Dienst | Typ | IP | Status |
| :--- | :--- | :--- | :--- | :--- |
| `pve` | Proxmox VE Host | Host | `192.168.178.2` | Aktiv |
| `103` | Home Assistant OS | VM | `192.168.178.3` | Aktiv |
| `104` | Pi-hole | LXC | `192.168.178.4` | Aktiv |
| `105` | Paperless-ngx + SMB | LXC | `192.168.178.5` | Aktiv |
| `106` | Jellyfin + SMB | LXC | `192.168.178.6` | Aktiv |
| `107` | Immich | LXC | `192.168.178.7` | Aktiv |
| `108` | Audiobookshelf + SMB | LXC | `192.168.178.8` | Aktiv |

---

## 2. Wichtige Host-Konfigurationen

- **`/etc/fstab`:** Referenzdatei im Repo unter [`config/proxmox/fstab.example`](../config/proxmox/fstab.example).
  - Aktive Einträge für 5-TB-USB & 1-TB-NVMe:
    ```fstab
    UUID=67f25a8c-6d24-4757-9ed5-155f15ab18ea /mnt/usb5tb ext4 defaults,nofail,noatime,x-systemd.device-timeout=10 0 2
    UUID=69f2bd69-2761-4140-baf9-73d999ceb30a /mnt/pve/data-1tb ext4 defaults,noatime 0 2
    ```
  - Vor jeder Änderung an `/etc/fstab` immer ein Backup ziehen: `cp -a /etc/fstab /etc/fstab.bak.$(date +%Y%m%d-%H%M%S)`.
- **Container-Template:** `local:vztmpl/debian-12-standard_12.12-1_amd64.tar.zst`

---

## 3. Wartung, Monitoring & Diagnose-Befehle

### Installierte Hardware- & Stabilitäts-Überwachung
- **Kernel-Parameter (`/etc/default/grub`):** `quiet` *(Test mit `intel_idle.max_cstate=1 pcie_aspm=off` am `01.12.2026` wegen Hard-Freeze & erhöhter Idle-Temp wieder zurückgenommen, siehe [`incident-history.md`](./incident-history.md)).*
- **`intel-microcode`** (`3.20251111.1~deb12u1` via `non-free-firmware`) – aktiv (`0xfa`).
- **`rasdaemon`** – protokolliert CPU-, RAM- (EDAC) und PCIe-AER-Hardwarefehler dauerhaft in SQLite.
- **`lm-sensors`** – Temperaturen für alle 6 CPU-Kerne, Chipsatz und NVMe.
- **`pve-health-logger.service`** (`/usr/local/sbin/pve-health-logger.sh`, Vorlage in [`scripts/pve-health-logger.sh`](../scripts/pve-health-logger.sh)) – schreibt alle 30 Sek. Host-Metriken (Load, RAM, Swap, CPU-Temp, `/mnt/usb5tb` & `/mnt/pve/data-1tb`, Top-Prozess), Status/RAM/HTTP von **VM 103 (`homeassistant`)** sowie automatisch RAM/Swap **aller laufenden LXCs** (via `/sys/fs/cgroup/lxc/*`) mit `sync` nach `/var/log/pve-health.log` (7 Tage Logrotate in `/etc/logrotate.d/pve-health`).
- **Home-Assistant-API-Monitoring:** Read-Only-Benutzer `hass@pve` (Rolle `PVEAuditor` auf `/`) mit API-Token `hass@pve!homeassistant` (Secret im Passwortmanager / in HA hinterlegt, nicht im Repo) – angebunden in `VM 103` über `dougiteixeira/proxmoxve` inkl. iPhone-Push-Alarm (`notify.mobile_app_ms_16pro`).
- **Beszel Agent (`beszel-agent.service`):** `v0.21.2` auf Port `45876` (dedizierter System-User `beszel`), sendet Live- & Verlaufs-Metriken (CPU, RAM, NVMe, Temp, Netzwerk, Journal) an den **Beszel Hub** auf dem Mac mini (`http://192.168.178.116:8090`, LaunchAgent `de.homelab.beszel`) inkl. `ntfy`-Ausfall-Alarm.
- **Externes Uptime-Monitoring (Mac mini):** **Uptime Kuma** (`v2.5.12`, `http://192.168.178.116:3001`, LaunchAgent `de.homelab.uptime-kuma`) prüft unabhängig von `pve1` alle 60 s alle 7 Dienste (`pve1:8006`, `VM 103 :80`, `LXC 104 :80`, `LXC 105 :28226`, `LXC 106 :8096`, `LXC 107 :2283`, `LXC 108 :13378`) mit `ntfy`-Push-Alarm aufs iPhone.

```bash
# Status aller VMs, LXCs & Storage
ssh pve 'qm list; echo "---"; pct list; echo "---"; pvesm status; echo "---"; free -h'

# Platten & Mounts prüfen
ssh pve 'lsblk -f; findmnt /mnt/usb5tb; df -h / /mnt/usb5tb'

# Hardware-Überwachung, Temperaturen & Health-Log prüfen
ssh pve 'sensors; echo "---"; ras-mc-ctl --summary; echo "---"; tail -n 20 /var/log/pve-health.log'

# Boot-Historie & Microcode-Version prüfen
ssh pve 'journalctl --list-boots | tail -n 10; grep -m1 microcode /proc/cpuinfo'

# Proxmox-Updates einspielen
ssh pve 'apt update && apt full-upgrade'
```

---

## 4. Backup-Sektion *(Platzhalter – Ausbau in Phase 1.5 & 2.3)*

> **Hinweis:** Konkrete Zeitpläne, Zugangsdaten und Skripte werden nach Einbindung des NAS und der Samsung T7 ergänzt.

- **Geplantes Host-Config-Backup:**
  - [ ] Regelmäßige Sicherung von `/etc/pve/`, `/etc/fstab`, `/etc/network/interfaces` auf das NAS
- **Geplante VM/LXC-Backups (`vzdump`):**
  - [ ] NAS-Storage (SMB/CIFS oder NFS) in Proxmox einbinden (Storage-ID: `<TODO: z. B. nas-backup>`)
  - [ ] Automatisierter `vzdump`-Job für VM 103 & LXC 104–107 (Zeitplan: `<TODO>`, Retention: `<TODO>`)
  - [ ] Hinweis: 5-TB-USB-Medienplatte (`mp0` in LXC 106) bleibt via `backup=0` bewusst ausgeschlossen
- **Geplantes Offline-Backup:**
  - [ ] Samsung Portable SSD T7 (1 TB) über [`scripts/offline-backup-t7.sh`](../scripts/offline-backup-t7.sh)

---

## 5. Recovery-Sektion

### Fall A: 5-TB-USB-Platte nach Neustart nicht gemountet
```bash
ssh pve 'lsblk -f | grep usb5tb'
ssh pve 'mount -a && findmnt /mnt/usb5tb'
# Falls LXC 106 ohne Mount gestartet ist:
ssh pve 'pct reboot 106'
```

### Fall B: Defekte `/etc/fstab` (Host bootet nicht durch)
- Dank `nofail,x-systemd.device-timeout=10` blockiert eine fehlende USB-Platte den Boot nicht.
- Bei sonstigem Syntaxfehler: im Proxmox-Recovery-Shell-Modus das Backup wiederherstellen:
  ```bash
  cp -a /etc/fstab.bak.<ZEITSTEMPEL> /etc/fstab
  systemctl daemon-reload && mount -a
  ```

### Fall C: Totalausfall der 256-GB-System-NVMe (Bare-Metal-Recovery)
1. Neue NVMe einbauen und Proxmox VE 8.x frisch installieren (Hostname `pve`, IP `192.168.178.2/24`, Gateway `192.168.178.1`).
2. SSH-Public-Key `~/.ssh/id_ed25519_proxmox.pub` nach `/root/.ssh/authorized_keys` kopieren.
3. UUID-Mounts aus [`config/proxmox/fstab.example`](../config/proxmox/fstab.example) wieder in `/etc/fstab` eintragen (`mount -a` -> `/mnt/usb5tb` und `/mnt/pve/data-1tb` sind sofort wieder da, da die Datenplatten physisch getrennt sind).
4. NAS-Backup-Storage in Proxmox wieder verbinden.
5. VMs und LXCs per `qmrestore` / `pct restore` vom NAS (oder der Samsung T7) zurückspielen.
6. Bei LXCs mit Intel iGPU (`106`, `107`) prüfen, ob `/dev/dri/card*` und `renderD128` identische Pfade/GIDs haben.
