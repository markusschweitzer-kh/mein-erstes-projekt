# Offene-Punkte-Liste – Home Assistant (`VM 103`)

> Übersicht aller offenen Aufgaben und Ideen rund um die Konfiguration von Home Assistant.  
> Änderungen werden nach Umsetzung in [`CHANGELOG.md`](./CHANGELOG.md) dokumentiert.

---

## 1. Grundkonfiguration & System
- [ ] **Standort, Zeitzone, Einheiten & Bereiche (Areas)** prüfen und sauber anlegen (Räume / Etagen / Außenbereich)
- [ ] **Benutzer & Berechtigungen** festlegen (Admin-Konto vs. Alltags-/Familienkonten, Personen-Entitäten & Geräte-Tracker)
- [ ] **Fernzugriff-Konzept** klären (lokal only, VPN z. B. WireGuard/Fritz!Box, Reverse Proxy oder Nabu Casa)
- [ ] **Namenskonventionen** für Entitäten, Helfer und Automationen festlegen

---

## 2. Backups & Sicherheit
- [ ] **HA-interne automatische Backups** unter *Einstellungen → System → Backups* aktivieren (Zeitplan, Aufbewahrung, Verschlüsselungs-Key im Passwortmanager sichern)
- [ ] **Externes Backup-Ziel** (z. B. NAS via SMB/NFS) in Home Assistant einbinden
- [ ] **Zwei-Faktor-Authentifizierung (2FA)** für Admin-Zugang prüfen/aktivieren

---

## 3. Geräte & Integrationen

### 3.1 Smart Home, Medien & Sicherheit
- [ ] **Philips Hue** integrieren (Bridge, Lampen, Szenen & Schalter)
- [ ] **Sonos** integrieren (Lautsprecher, Gruppen, Mediensteuerung & ggf. TTS-Durchsagen)
- [ ] **Kameras** integrieren *(Modelle/Protokolle wie RTSP, ONVIF oder Hersteller-Integration klären)*
- [ ] **Apple Home** einbinden (HomeKit Bridge zum Durchreichen von HA-Geräten nach Apple Home und/oder HomeKit Device für lokale Einbindung)
- [ ] **Funkprotokolle klären:** Werden darüber hinaus Zigbee, Matter/Thread, Z-Wave oder Bluetooth-Proxies benötigt?

### 3.2 Kalender, Wetter & Infos
- [ ] **Kalender** integrieren *(Anbieter klären, z. B. iCloud / CalDAV / Google Kalender)*
- [ ] **Müllkalender** integrieren *(z. B. `Waste Collection Schedule` für den lokalen Entsorger + ggf. Push-Erinnerung am Vorabend)*
- [ ] **Schulferien RLP** (Rheinland-Pfalz) integrieren *(z. B. iCal-Feed oder Ferien-Integration für Anzeige & Automationen)*
- [ ] **Wetter** integrieren *(z. B. Deutscher Wetterdienst / DWD inkl. Unwetterwarnungen oder Met.no)*

### 3.3 Energie, Verbrauch & Solar
- [ ] **Strom-, Wasser- und Gasverbrauch** integrieren *(Hardware/Schnittstellen klären, z. B. IR-Lesekopf/Tasmota, Shelly, Impulsgeber/AI-on-the-Edge, sowie Einrichtung im HA-Energie-Dashboard)*
- [ ] **Solaranlage (PV)** integrieren *(Wechselrichter-Hersteller/API klären; Erzeugung, Eigenverbrauch, Einspeisung & ggf. Speicher ins Energie-Dashboard einbinden)*

### 3.4 Infrastruktur & Homelab
- [ ] **Proxmox-VE-Integration erweitern:** Sobald weitere Container (`LXC 104` Pi-hole, `LXC 105` Paperless, `LXC 107` Immich) migriert sind, in der Integration ergänzen
- [ ] **Erweiterte Server-Diagnose („prüfe den server“) in Home Assistant einbinden:** Werte, die die Proxmox-API nicht liefert, von `pve1` als HA-Sensoren bereitstellen:
  - **Temperaturen (`lm-sensors`):** CPU (`Package id 0`), System-NVMe (`WDC SN520`) und Daten-NVMe (`Samsung 990 1TB`)
  - **Host-Mounts & Speicher:** Füllstand & Mount-Status von `/`, `/mnt/usb5tb` (5-TB-USB) und `/mnt/pve/data-1tb` (1-TB-NVMe)
  - **Hardware-Gesundheit (`rasdaemon`):** Fehlerzähler für RAM / MCE / PCIe AER (Soll: `0`) sowie Host-`Load Average`
  - **Umsetzungsoptionen prüfen:** Entweder **Glances** auf `pve1` + offizielle HA-Glances-Integration *(Temps, Load, Mounts sofort out-of-the-box)* oder leichtgewichtiges **MQTT-Health-Skript** auf `pve1` *(erweitert `pve-health-logger.sh` inkl. `rasdaemon` per MQTT Discovery)*

---

## 4. Automationen & Benachrichtigungen
- [ ] **Benachrichtigungs-Konzept** verfeinern (wichtige Alarme vs. Infos, Ruhezeiten, Zielgeräte – inkl. Schwellwert-Alarme für `pve1`: CPU-Temp > `75 °C`, NVMe-Temp > `65 °C`, `rasdaemon`-Fehler > `0`, USB-/NVMe-Mount verloren)
- [ ] **Gewünschte Alltags-Automationen** sammeln und priorisieren (z. B. Licht, Heizung, Anwesenheit, Energie/Strom, Benachrichtigungen)

---

## 5. Dashboards & Bedienung
- [ ] **Wohnungs-Dashboard (Tablet als Interface):** Eigenes, übersichtliches Wand-/Tisch-Tablet-Dashboard entwerfen (z. B. Kiosk-Modus / Fully Kiosk oder Guided Access, Display-Steuerung/Aufwecken, Wetter, Kalender, Müll, Licht/Hue, Sonos, Kameras, Energie/Solar)
- [ ] **Smartphone-Dashboard** für die iPhone Companion App entwerfen (kompakte Alltags-Steuerung)
- [ ] **Homelab-/System-Dashboard** im Stil von „prüfe den server“ erstellen (Proxmox `pve1` Uptime/Load/RAM/Swap, `VM 103`, `LXC 106` Jellyfin, `LXC 108` Audiobookshelf, CPU- & NVMe-Temperaturen, Speicher `/` + `/mnt/usb5tb` + `/mnt/pve/data-1tb`, `rasdaemon`-Hardwarestatus)

---

## Bereits erledigt (Ausgangsstand vor Projektstart)
- [x] Home Assistant OS `18.4` als `VM 103` auf `pve1` eingerichtet (`192.168.178.3`, Port `80`)
- [x] Add-on **`Terminal & SSH`** installiert
- [x] Über den nativen **HA Marketplace** das Custom-Repository `dougiteixeira/proxmoxve` installiert und per Read-Only-Token `hass@pve!homeassistant` verbunden
- [x] iPhone-Push-Automation **„Proxmox: Alarm bei Ausfall oder Neustart“** (`notify.mobile_app_ms_16pro`) eingerichtet und getestet
