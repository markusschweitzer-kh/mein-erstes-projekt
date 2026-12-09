# Austausch-, Backup- & Neuaufbau-Anleitung (`pve`)

> **Status:** Alle Backups erfolgreich erstellt & per **SHA256 verifiziert** (`02.12.2026`, `11:09` Uhr).  
> **Anlass:** Hardware-Austausch des HP EliteDesk 800 G5 Mini durch den Händler (siehe [`incident-history.md`](./incident-history.md)).

---

## 1. Gesicherte & verifizierte Bestände (`02.12.2026`)

**Backup-Ordner auf dem Mac:** `/Users/markusschweitzer/Backups/proxmox-austausch-2026-12-02/`

| Datei | Größe | SHA256 | Inhalt |
| :--- | :--- | :--- | :--- |
| `host-config.tar.gz` | `32 KB` | **OK** | `/etc/pve/` (VM/LXC-Configs, `storage.cfg`), `/etc/fstab`, `/etc/network/interfaces`, `/etc/smartd.conf`, Health-Logger + Log |
| `vzdump-lxc-108-2026_12_02-11_01_56.tar.zst` | `797 MB` | **OK** | **LXC 108** (`audiobookshelf` + Docker + ABS-DB/Metadaten + Samba-User/Config) |
| `vzdump-lxc-106-2026_12_02-11_04_22.tar.zst` | `2,6 GB` | **OK** | **LXC 106** (`jellyfin` + Docker + Jellyfin-Config/DB + Samba-User/Config) |
| `vzdump-qemu-103-2026_12_02-11_06_01.vma.zst` | `2,4 GB` | **OK** | **VM 103** (`homeassistant` / HAOS 18.4 komplett inkl. Einrichtung & MAC `BC:24:11:2E:63:1C`) |
| `SHA256SUMS.txt` | `413 B` | **OK** | Prüfsummen aller 4 Archive |

**Zusätzlich sicher vorhanden:**
- **5-TB-USB-Festplatte** (`Seagate BUP Portable`, `ext4`, Label `usb5tb`, UUID `67f25a8c-6d24-4757-9ed5-155f15ab18ea`): Sauber ausgehängt, alle **~360 GB Medien** (`jellyfin/` & `audiobookshelf/`) unversehrt.
- **Git-Repo (`proxmox-projekt/`):** Alle Handbücher (`docs/`), Compose-Dateien (`compose/`), `fstab.example`, `CONTEXT.md`, `checkliste.md`, `CHANGELOG.md`.

---

## 2. Schritt-für-Schritt-Neuaufbau auf dem Austauschgerät (~20 Minuten)

### Schritt 1: HP-BIOS prüfen & Proxmox VE frisch installieren
1. Beim ersten Start des Austauschgeräts kurz **`F10`** (HP-BIOS):
   - *Advanced → System Options:* **VTx** & **VTd** = **Enabled**
   - *Advanced → Power Management Options:* **Runtime Power Management** & **Extended Idle Power States** = **Disabled**, **After Power Loss** = **Power On**
2. **Proxmox VE 8.x** per USB-Stick auf die interne 256-GB-NVMe installieren:
   - Hostname: `pve.local` (oder `pve`)
   - Feste IP: `192.168.178.2/24`, Gateway & DNS: `192.168.178.1`
   - *(Hinweis: Neue 1-TB-M.2-NVMe & RAM-Upgrade erst einbauen, nachdem das Austauschgerät 24 Std. stabil lief!)*

### Schritt 2: SSH-Zugang vom Mac einrichten
Da das Austauschgerät einen neuen SSH-Host-Key hat, zuerst den alten Eintrag in `known_hosts` entfernen und deinen bestehenden Public Key kopieren:
```bash
ssh-keygen -R 192.168.178.2
ssh-copy-id -i ~/.ssh/id_ed25519_proxmox.pub root@192.168.178.2
ssh pve 'hostname && pveversion'
```
*(Danach funktionieren `ssh pve` und dein Tabby-Profil `Proxmox (pve)` sofort wieder wie vorher.)*

### Schritt 3: Proxmox updaten, Microcode & Monitoring aktivieren
```bash
# Non-Free-Firmware + Updates + Intel Microcode + rasdaemon + lm-sensors
ssh pve 'set -euo pipefail
sed -i -E "/^deb .*bookworm.* main/ s/$/ non-free-firmware/" /etc/apt/sources.list
apt-get update && apt-get full-upgrade -y
apt-get install -y intel-microcode rasdaemon lm-sensors
systemctl enable --now rasdaemon'
```
*(Optional aus `host-config.tar.gz` direkt `/usr/local/sbin/pve-health-logger.sh`, `/etc/systemd/system/pve-health-logger.service` und `/etc/logrotate.d/pve-health` übernehmen und `systemctl enable --now pve-health-logger.service` starten.)*

### Schritt 4: 5-TB-USB-Platte anstecken & einbinden
1. 5-TB-USB-Platte an einen USB-3.0-Port des Austauschgeräts anschließen.
2. UUID-Mount in `/etc/fstab` eintragen (Backup vorher!):
   ```bash
   ssh pve 'set -euo pipefail
   cp -a /etc/fstab /etc/fstab.bak.$(date +%Y%m%d-%H%M%S)
   mkdir -p /mnt/usb5tb
   printf "\n# 5 TB USB-Festplatte (Seagate BUP Portable) - Jellyfin & Audiobookshelf\nUUID=67f25a8c-6d24-4757-9ed5-155f15ab18ea /mnt/usb5tb ext4 defaults,nofail,noatime,x-systemd.device-timeout=10 0 2\n" >> /etc/fstab
   systemctl daemon-reload && mount -a
   findmnt /mnt/usb5tb && ls -la /mnt/usb5tb/jellyfin /mnt/usb5tb/audiobookshelf'
   ```

### Schritt 5: Backups vom Mac auf `pve` kopieren & wiederherstellen
```bash
# 1. Alle 3 vzdump-Archive vom Mac nach pve:/var/lib/vz/dump/ kopieren
scp /Users/markusschweitzer/Backups/proxmox-austausch-2026-12-02/vzdump-*.zst pve:/var/lib/vz/dump/

# 2. VM 103 (Home Assistant), LXC 106 (Jellyfin) & LXC 108 (Audiobookshelf) wiederherstellen
ssh pve 'set -euo pipefail
qmrestore /var/lib/vz/dump/vzdump-qemu-103-2026_12_02-11_06_01.vma.zst 103 --storage local-lvm
pct restore 106 /var/lib/vz/dump/vzdump-lxc-106-2026_12_02-11_04_22.tar.zst --storage local-lvm --unprivileged 1
pct restore 108 /var/lib/vz/dump/vzdump-lxc-108-2026_12_02-11_01_56.tar.zst --storage local-lvm --unprivileged 1'
```

### Schritt 6: Bind-Mounts, Intel iGPU & Autostart setzen + starten
Zuerst kurz prüfen, ob die Intel-iGPU am Austauschgerät ebenfalls `card1` + `renderD128` heißt (`ssh pve 'ls -la /dev/dri'` – ggf. `card0` statt `card1` anpassen!), dann Mounts, Devices und Autostart aktivieren:
```bash
ssh pve 'set -euo pipefail
# LXC 106 (Jellyfin): USB-Mount, Intel iGPU, Autostart
pct set 106 --features nesting=1,keyctl=1 \
  --mp0 /mnt/usb5tb/jellyfin,mp=/mnt/usb5tb/jellyfin,backup=0 \
  -dev0 /dev/dri/renderD128,gid=104,mode=0660 \
  -dev1 /dev/dri/card1,gid=44,mode=0660 \
  --onboot 1

# LXC 108 (Audiobookshelf): USB-Mount, Autostart
pct set 108 --features nesting=1,keyctl=1 \
  --mp0 /mnt/usb5tb/audiobookshelf,mp=/mnt/usb5tb/audiobookshelf,backup=0 \
  --onboot 1

# VM 103 (Home Assistant): Autostart prüfen & alles starten
qm set 103 --onboot 1
qm start 103
pct start 106
pct start 108'
```

### Schritt 7: Funktionstest & 24-Stunden-Stabilitätstest
- [ ] **Home Assistant:** `http://homeassistant.local` / `http://192.168.178.3` (Port `80`) erreichbar *(MAC `BC:24:11:2E:63:1C` blieb erhalten → Fritz!Box vergibt automatisch `.3`)*
- [ ] **Jellyfin:** `http://192.168.178.6:8096` + `smb://192.168.178.6/jellyfin` + `vainfo` (Intel Quick Sync)
- [ ] **Audiobookshelf:** `http://192.168.178.8:13378` + `smb://192.168.178.8/audiobookshelf`
- [ ] **Aufräumen:** `/var/lib/vz/dump/vzdump-*.zst` auf `pve` nach erfolgreichem Test wieder löschen
- [ ] **24 Std. Stabilität prüfen** (`uptime`, `journalctl --list-boots`, `ras-mc-ctl --summary`) → danach weiter mit **LXC 104 (Pi-hole)**, **LXC 105 (Paperless)**, **NAS-Backup** und **Phase 2 (RAM + 1-TB-NVMe + Immich)**!

---

## 3. Hinweis vor Rückversand des defekten Geräts
Das defekte Gerät kann jetzt komplett ausgeschaltet und eingepackt werden. *(Falls du vor dem Versand noch persönliche Daten/Container auf der defekten 256-GB-NVMe entfernen möchtest: kurz booten und `qm destroy 103 --purge; pct destroy 106 --purge; pct destroy 108 --purge; rm -f /root/.ssh/authorized_keys` ausführen – oder die SSD per USB-Stick/BIOS Secure Erase löschen.)*
