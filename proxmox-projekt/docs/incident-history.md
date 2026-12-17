# Ausfall- & Störungs-Historie (`pve` / Homelab)

> Chronologisches Protokoll ungeplanter Neustarts, Ausfälle, Diagnosen und Gegenmaßnahmen für den Proxmox-Host (`pve`, HP EliteDesk 800 G5 Mini) und die darauf laufenden Stacks.

---

## Incident #001 – Serie ungeplanter Hard-Resets auf `pve`

- **Datum:** `01.12.2026` (`06:59`) – `02.12.2026` (`09:38` CET)
- **Betroffenes System:** Proxmox VE Host `pve` (`192.168.178.2`, Kernel `6.8.12-43-pve`)
- **Ausmaß:** **> 145 ungeplante, harte Neustarts** (sowie 1 Hard-Freeze) – auch ohne USB-Platte und teils **0–19 Sekunden mitten im Bootvorgang**
- **Status:** **Gelöst & verifiziert** *(Defektes Gerät am `02.12.2026` bereinigt & zurückgesendet; Austauschgerät `pve1` am `04.12.2026` wiederhergestellt – am `05.12.2026` `12:07` Uhr **20 Std. 49 Min.** durchgehend stabil mit **0** ungeplanten Resets, **0** `rasdaemon`-Fehlern und `30–35 °C` CPU-Temperatur!)*

### 1. Zeitverlauf (aus `journalctl --list-boots` & `/var/log/pve-health.log`)

| Zeitraum | Dauer / Anzahl | Bewertung |
| :--- | :--- | :--- |
| `30.11.2026 11:14` – `01.12.2026 06:54` | `19 Std. 40 Min.` | Stabiler Betrieb (`VM 103` + `LXC 106`) |
| `01.12.2026 06:59` – `08:11` | **10 harte Resets** (alle ~2–8 Min.) | **Ausfall-Welle 1** |
| `01.12.2026 08:13` – `13:17` | `5 Std. 04 Min.` | Stabiler Betrieb (inkl. Setup `LXC 108` Audiobookshelf) |
| `01.12.2026 13:20` – `15:50` | **27 harte Resets** (alle ~2–6 Min.) | **Ausfall-Welle 2** |
| `01.12.2026 15:50` – `16:13` | `23 Min.` | Stabil während Diagnose & Monitoring-Setup |
| `01.12.2026 16:13` – `16:14` | **1 geplanter Reboot** | Sauberer Neustart zur Aktivierung von `intel-microcode` (`0xfa`) |
| `01.12.2026 16:14` – `17:35` | `1 Std. 21 Min.` | **Komplett stabil unter schwerer Schreiblast** (360 GB Medien/MP3 via SMB!) |
| `01.12.2026 17:35` – `17:45` | **3 harte Resets** (`17:35`, `17:38`, `17:43`) | **Ausfall-Welle 3 – alle 3 exakt im Leerlauf (`load=0.02–0.26`, `cpu=35–40 °C`, `rasdaemon=0`)!** |
| `01.12.2026 17:53` – `19:54` | `2 Std. 01 Min.` | Mit `intel_idle.max_cstate=1 pcie_aspm=off` gelaufen, Idle-Temp stieg auf `52–53 °C` |
| `01.12.2026 19:54` – `21:25` | **Hard-Freeze (91 Min.)** | **Eingefroren im Leerlauf (`19:54:19`, `load=0.02`, `cpu=52 °C`), beim manuellen Neustart um `21:25` lag CPU bei `76 °C`!** |
| `01.12.2026 22:03` – `02.12.2026 00:33` | `~2 Std. 30 Min.` | Nach HP-BIOS-Fix (`Runtime PM` & `Extended Idle` Disabled) zunächst stabil |
| `02.12.2026 00:33` – `07:50` | **103 harte Resets** (alle 2–5 Min.) | **Dauer-Reboots die ganze Nacht durch – teils schon 0–19 Sek. nach Bootstart (bevor überhaupt VM/LXC startet)!** |
| `02.12.2026 08:02` – `09:38` | **Weitere harte Resets ohne USB-Platte** (`09:28`, `09:30`, `09:32`, `09:34`, `09:35`, `09:37` – teils **0–19 Sek. nach Boot!**) | **Eindeutiger Beweis für Hardware-Defekt am EliteDesk / Netzteil (`34 °C`, `5,9 GiB` RAM frei, keine USB-Platte, keine Docker-LXCs aktiv)!** |

### 2. Diagnose-Befunde
- **Art des Absturzes:** Sofortiger Hard-Reset / Stromaussetzer – keine `shutdown`-Einträge in `last -x`, abrupter Abbruch im `journalctl`, beim Folgestart `EXT4-fs warning: ext4_multi_mount_protect` auf LXC-LVM-Volumes (`dm-8`, `dm-9`).
- **NVMe-SMART (`/dev/nvme0n1`):** `Unsafe Shutdowns: 90`, `Power Cycles: 843`, **`0` Media and Data Integrity Errors**, **`0` Error Information Log Entries**, Temperatur `45 °C`.
- **Temperaturen:** Komplett unauffällig – CPU-Kerne `37–39 °C` (Package `41 °C`), Chipsatz `40 °C`, ACPI `30 °C`.
- **RAM / Swap:** Unauffällig (`3,7 GiB` frei, `0 B` Swap, keine OOM-Kills).
- **Kernel-Panic / pstore:** `/sys/fs/pstore` und `/var/lib/systemd/pstore` leer (kein Kernel-Panic).
- **CPU-Microcode:** `intel-microcode` war nicht installiert – System lief mit veralteter Microcode-Revision `0xf8`.
- **USB-Festplatte (`/dev/sda`, Seagate BUP Portable 5 TB):** Schläft per eigener Firmware-Steuerung sauber ein (`Device is in SLEEP mode`); `/etc/smartd.conf` hatte bereits `-n standby`.

### 3. Wahrscheinliche Ursachen (Hypothesen)
1. **Intel Coffee-Lake (i5-9500T) ohne aktuellen Microcode / tiefe C-States** unter Linux 6.8 + KVM (bekannter Auslöser für spontane Resets im Idle/Teillast-Wechsel).
2. **Stromversorgung / Netzteil / 5-TB-USB-Platte:** Kurzzeitiger Spannungseinbruch durch bus-powered USB-HDD beim Spin-up / Lastspitzen oder loses Netzkabel / Steckerleiste.
3. **Bestehender 8-GB-RAM-Riegel** (wird in Phase 2 beim RAM-Upgrade ohnehin ersetzt).

### 4. Umgesetzte Maßnahmen (`01.12.2026`, `16:10` – `17:53`)
- [x] `intel-microcode` (`3.20251111.1~deb12u1`) installiert, `initrd` neu gebaut und per sauberem Neustart aktiviert (`0xf8` → **`0xfa`**).
- [x] `rasdaemon` installiert & aktiviert (persistentes Logging von RAM-, CPU-MCE- und PCIe-AER-Fehlern).
- [x] `lm-sensors` installiert (Überwachung aller 6 CPU-Kerne & Chipsatz).
- [x] 30-Sekunden-Health-Logger (`pve-health-logger.service` → `/var/log/pve-health.log` mit `sync` + 7 Tage Logrotate) eingerichtet.
- [x] `/etc/smartd.conf` geprüft (`DEVICESCAN -d removable -n standby ...` bereits aktiv).
- [x] **17:52 Uhr:** `/etc/default/grub` gesichert (`/etc/default/grub.bak.*`), `intel_idle.max_cstate=1 pcie_aspm=off` gesetzt, `update-grub` ausgeführt und `pve` sauber neu gestartet (Reaktion auf Idle-Resets `17:35`, `17:38`, `17:43`).
- [x] **21:34 Uhr:** Nach 91-Min.-Hard-Freeze (`19:54`–`21:25`, CPU `76 °C` beim Neustart) `intel_idle.max_cstate=1 pcie_aspm=off` wieder aus `/etc/default/grub` entfernt (`quiet`), BIOS (`R21 Ver. 02.21.01`, `08/30/2024`), Netzteil (Original HP `L39752-001` 65 W) und RAM (`2 × 4 GB` Samsung `M471A5244CB0-CTD`) dokumentiert.
- [x] **21:37 – 21:54 Uhr:** `memtest86+` (1 voller Durchlauf / Pass 1) durchgeführt → **0 Fehler (`PASS`)**, konstante `64 °C` unter 100 % Dauerlast (RAM-Grobschäden & Kühlung als Ursache ausgeschlossen). Danach GRUB `next_entry` wieder bereinigt (`GRUB_DEFAULT=0`, `quiet`).
- [x] **22:03 Uhr:** Im HP-BIOS (`R21 Ver. 02.21.01`, *Advanced → Power Management Options*) **`Runtime Power Management = Disabled`** und **`Extended Idle Power States = Disabled`** gesetzt (beide waren zuvor aktiv). Langzeit-Beobachtung über Nacht gestartet.
- [x] **02.12.2026, 08:00 Uhr:** Nach 103 harten Resets über Nacht (`00:33–07:50`, teils 0–19 Sek. nach Boot) `LXC 106` & `LXC 108` gestoppt (`onboot=0`), `/mnt/usb5tb` sauber ausgehängt (`umount`) und 5-TB-USB-Platte für den Ausschluss-Test abgezogen (`VM 103` läuft weiter).

### 5. Eskalationsplan (falls trotz C-State/ASPM-Fix erneut ungeplante Resets auftreten)
1. Direkt nach einem Vorfall auswerten:
   ```bash
   ssh pve 'journalctl --list-boots | tail -n 10; echo "---"; ras-mc-ctl --summary; echo "---"; tail -n 25 /var/log/pve-health.log'
   ```
2. **Netzteil & USB testen:** Wattzahl/Stecker des EliteDesk-Netzteils prüfen; testweise 5-TB-USB-Platte sauber aushängen/abziehen oder über aktiven USB-Hub mit eigenem Netzteil betreiben.
3. **RAM prüfen:** `memtest86+` laufen lassen (im GRUB-Menü bereits vorhanden!) bzw. Verhalten nach Einbau des neuen RAM-Kits (Phase 2) vergleichen.
4. **BIOS-Prüfung (HP EliteDesk):** Firmware-Update prüfen, „OS Watchdog Timer“ & tiefe Energiesparoptionen (S3/Deep Sleep / Runtime Power Management) im BIOS deaktivieren.

---

## Incident #002 – Ausfall der täglichen Mac-mini-Backups (`Immich` & `Paperless`)

- **Datum:** `11.12.2026` (`03:30`) – `15.12.2026` (`23:30` CET)
- **Betroffenes System:** Mac mini LaunchAgents `de.homelab.immich-db-backup` (`03:30`) und `de.homelab.paperless-backup` (`03:45`)
- **Ausmaß:** 5 aufeinanderfolgende tägliche Sync-Läufe (`11.12.`–`15.12.`) auf dem Mac mini fehlgeschlagen; letzter lokaler Stand war der `10.12.2026`. *(Die internen Immich-DB-Dumps auf `pve1` liefen durchgängig ohne Unterbrechung weiter.)*
- **Status:** **Gelöst & verifiziert** (`15.12.2026`, `23:30` Uhr – beide LaunchAgents per `launchctl kickstart` mit Exit-Code `0` gelaufen)

### Diagnose & Logs
- `launchctl list` zeigte für beide Jobs Exit-Code **`126`**.
- `~/Library/Logs/immich-db-backup.log` und `~/Library/Logs/paperless-backup.log` meldeten an 5 Tagen in Folge:
  ```text
  bash: /Users/markusschweitzer/Documents/git-markus/proxmox-projekt/scripts/sync-immich-db-to-mac.sh: Operation not permitted
  bash: /Users/markusschweitzer/Documents/git-markus/proxmox-projekt/scripts/sync-paperless-to-mac.sh: Operation not permitted
  ```
- Die beiden `.plist`-Dateien verwiesen direkt auf die Skripte im Git-Repository unter `~/Documents/`.

### Ursache & Maßnahmen
- **Ursache:** macOS-TCC (Transparency, Consent, and Control) verweigert `launchd`-Hintergrundprozessen den Zugriff auf den geschützten Ordner `~/Documents/`.
- **Maßnahmen (`15.12.2026`):**
  - [x] [`scripts/sync-immich-db-to-mac.sh`](../scripts/sync-immich-db-to-mac.sh) und [`scripts/sync-paperless-to-mac.sh`](../scripts/sync-paperless-to-mac.sh) auf `v1.1.0` aktualisiert (inkl. Doku-/History-Verweis & Versionsausgabe im Log).
  - [x] Laufzeitkopien außerhalb von `~/Documents/` unter `~/Backups-Proxmox/scripts/` abgelegt (`chmod 755`).
  - [x] Beide LaunchAgents in `~/Library/LaunchAgents/` per `plutil` auf `~/Backups-Proxmox/scripts/...` umgestellt und via `launchctl bootout` / `bootstrap` neu geladen.
  - [x] Beide Jobs via `launchctl kickstart` erfolgreich verifiziert (Exit `0`; Immich-Dumps `11.12.`–`15.12.` nachgezogen, Paperless-Vollbackup `20261215` erstellt).
  - [x] Hinweis in [`docs/03-paperless.md`](./03-paperless.md) und [`docs/05-immich.md`](./docs/05-immich.md) ergänzt, dass bei Skript-Updates die Laufzeitkopie unter `~/Backups-Proxmox/scripts/` aktualisiert werden muss.

---

## Vorlage für weitere Einträge

```markdown
## Incident #00X – Kurztitel

- **Datum:** `TT.MM.JJJJ` (`HH:MM`)
- **Betroffenes System:** `<pve / VM / LXC>`
- **Ausmaß:** `<Beschreibung>`
- **Status:** `Offen / Unter Beobachtung / Gelöst`

### Diagnose & Logs
- ...

### Ursache & Maßnahmen
- ...
```
