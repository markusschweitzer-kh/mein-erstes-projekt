# Handbuch: Home Assistant OS (`VM 103`)

> **Status:** Produktiv / Läuft (Ersteinrichtung im Browser)  
> **VMID / Name:** `VM 103` (`homeassistant`)  
> **IP-Adresse:** `192.168.178.3` (feste Zuordnung im Router per MAC)  
> **Web-UI (Port 80):** `http://homeassistant.local` oder `http://192.168.178.3` *(Port `80`, nicht `8123`)*

---

## 1. Architektur & Proxmox-Konfiguration

| Parameter | Wert (Phase 1) | Wert (Phase 2 nach RAM-Upgrade) |
| :--- | :--- | :--- |
| **Image / Version** | Home Assistant OS `18.4` (`haos_ova-18.4.qcow2.xz`) | Laufend via HAOS-Updater |
| **Maschine / BIOS** | `q35` / `OVMF` (UEFI, `pre-enrolled-keys=0`) | unverändert |
| **CPU** | 2 Kerne (`host`) | 2–4 Kerne (`host`) |
| **RAM** | **4096 MB** (`balloon: 0`) | **4096 MB** (`balloon: 0`) |
| **System-Disk** | `local-lvm:vm-103-disk-1` (32 GB, `virtio-scsi-single`, `discard=on,ssd=1`) | unverändert |
| **EFI-Disk** | `local-lvm:vm-103-disk-0` (4 MB, `pre-enrolled-keys=0`) | unverändert |
| **Netzwerk** | `virtio` auf `vmbr0`, MAC `BC:24:11:2E:63:1C` | unverändert |
| **Guest Agent / Autostart** | `agent: enabled=1`, `onboot: 1` | unverändert |

> **Wichtige Details:**
> - **Kein Secure Boot:** `pre-enrolled-keys=0` auf `efidisk0` ist zwingend nötig, damit HAOS bootet.
> - **MAC-Adresse beibehalten:** Die feste IP `192.168.178.3` ist im Router an `BC:24:11:2E:63:1C` gebunden.
> - **Phase-1-Hinweis (2 GB RAM):** Große Kompilier-Add-ons (z. B. ESPHome-Builds) sparsam nutzen, bis auf 4 GB RAM erhöht wird.

---

## 2. Betrieb & Wartung

```bash
# Status & IP über QEMU Guest Agent prüfen
ssh pve 'qm status 103'
ssh pve 'qm guest cmd 103 network-get-interfaces | grep -E "ip-address|name"'

# Sauberer Neustart / Herunterfahren
ssh pve 'qm reboot 103'
ssh pve 'qm shutdown 103 --timeout 60'

# Phase 2: RAM nach Hardware-Upgrade auf 4 GB erhöhen
ssh pve 'qm set 103 --memory 4096 && qm reboot 103'
```

- **Updates:** Home Assistant Core, Supervisor, Operating System und Add-ons werden direkt in der HA-Weboberfläche (*Einstellungen → System → Updates*) eingespielt.
- **Vor größeren Updates:** In Proxmox optional kurz einen Snapshot erstellen (`qm snapshot 103 pre-update`).
- **SSH-Zugang vom Mac mini (`ssh ha`):** Alias `ha` in `~/.ssh/config` (`root@192.168.178.3`, Key `~/.ssh/id_ed25519_proxmox`, Port `22` im Add-on `Terminal & SSH`) – ermöglicht direkte Config-Bearbeitung unter `/homeassistant/` sowie `ha core check && ha core restart`.
- **Installierte Add-ons, Proxmox-Monitoring & Sungrow-Wallbox:**
  - Add-on **`Terminal & SSH`** installiert (Port `22` + `authorized_keys` aktiv).
  - Über den nativen **HA Marketplace** *(seit HA 2026.11 Ersatz für HACS)* das Custom-Repository `https://github.com/dougiteixeira/proxmoxve` installiert und mit Read-Only-Token `hass@pve!homeassistant` verbunden (`Extended`-Schema, Präfix `pve`; überwacht `pve1`, `VM 103`, `LXC 106`, `LXC 108`, `local`, `local-lvm`).
  - Push-Automation **„Proxmox: Alarm bei Ausfall oder Neustart“** aktiv: benachrichtigt `notify.mobile_app_ms_16pro` bei Ausfall/Wiederherstellung der überwachten Container sowie nach einem `pve1`/HA-Neustart.
  - **Sungrow PV & Wallbox (`AC011E-01`):** Modbus TCP `192.168.178.189:502` (`slave: 1` Wechselrichter + `slave: 3` Wallbox in `/homeassistant/packages/sungrow_solar.yaml`); Aufteilung Solar vs. Netz, Riemann-Integrale & Monats-/Jahres-Zähler in `/homeassistant/packages/sungrow_wallbox.yaml`; eigener Reiter **„Wallbox“** im Dashboard `Sonne / Solar` (`lovelace.sonne_solar`).

---

## 3. Backup-Sektion *(Platzhalter – Ausbau in Phase 1.5 & 2.3)*

> **Geplante Zwei-Stufen-Sicherung:**

1. **Proxmox `vzdump` auf NAS (VM-Vollbackup):**
   - [ ] Backup-Job auf NAS-Storage (`<TODO: Storage-ID>`) für `VM 103` einrichten
   - [ ] Modus: `snapshot` (dank `qemu-guest-agent` konsistente Dateisystem-Sicherung im laufenden Betrieb)
   - [ ] Zeitplan & Aufbewahrung: `<TODO: z. B. täglich/wöchentlich, keep-last=7>`
2. **Home-Assistant-interne Backups:**
   - [ ] In HA unter *Einstellungen → System → Backups* automatische Backups aktivieren
   - [ ] Optionales Ziel: NAS-Netzwerkspeicher (SMB/NFS) direkt in HA einbinden + Encryption-Key sicher im Passwortmanager ablegen
3. **Offline-Backup (Phase 2):**
   - [ ] Periodische Kopie der `vzdump`-Archive / HA-Backups auf die Samsung T7

---

## 4. Recovery-Sektion

### Fall A: Fehlendes/defektes HA-Update oder Fehlkonfiguration
1. **Schnellster Weg (falls Proxmox-Snapshot existiert):**
   ```bash
   ssh pve 'qm listsnapshot 103'
   ssh pve 'qm rollback 103 <SNAPSHOT_NAME>'
   ```
2. **Über HA-internes Backup:** In der HA-Weboberfläche (*Einstellungen → System → Backups*) oder über die Proxmox-Konsole (`ha backups list` / `ha backups restore <SLUG>`) wiederherstellen.

### Fall B: Vollständiger Restore von VM 103 aus Proxmox `vzdump` (NAS)
```bash
# Verfügbare Backups anzeigen
ssh pve 'pvesm list <NAS_STORAGE_ID> --content backup | grep 103'

# Bestehende defekte VM stoppen (oder auf neue ID testen)
ssh pve 'qm stop 103 || true'

# Restore auf VM 103 nach local-lvm
ssh pve 'qmrestore <NAS_STORAGE_ID>:backup/<BACKUP_DATEI>.vma.zst 103 --storage local-lvm --force'

# Prüfen, ob MAC BC:24:11:2E:63:1C und efidisk0 erhalten sind, danach starten
ssh pve 'qm config 103 && qm start 103'
```

### Fall C: Neuaufbau ohne Proxmox-Backup (nur HA-Backup `.tar` vorhanden)
1. Aktuelles HAOS-OVA-Image laden (`https://version.home-assistant.io/stable.json` → `.hassos.ova`).
2. `VM 103` neu anlegen (`--machine q35 --bios ovmf --efidisk0 local-lvm:1,efitype=4m,pre-enrolled-keys=0 --net0 virtio=BC:24:11:2E:63:1C,bridge=vmbr0 --memory 2048 --cores 2 --agent enabled=1`).
3. Disk mit `qm importdisk` auf `local-lvm` importieren, als `scsi0` anhängen, starten.
4. Im HA-Onboarding unter `http://192.168.178.3:8123` direkt **„Aus Backup wiederherstellen“** wählen und das `.tar`-Backup hochladen *(nach dem Restore wieder unter `http://homeassistant.local` bzw. `http://192.168.178.3` auf Port `80` erreichbar)*.
