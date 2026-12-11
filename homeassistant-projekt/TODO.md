# Offene-Punkte-Liste – Home Assistant (`VM 103`)

> Alle offenen Aufgaben bewertet und **sortiert nach Aufwand** (von schnellen Quick Wins bis zu größeren Projekten).  
> Umgesetzte Punkte werden in [`CHANGELOG.md`](./CHANGELOG.md) dokumentiert.
>
> **Aufwands-Skala:**
> - **S (Quick Win):** ~5–15 Min. – direkt in der HA-UI / Auto-Discovery
> - **M (Mittel):** ~20–60 Min. – etwas Konfiguration, Zugangsdaten oder Filterung nötig
> - **L (Groß):** ~1–3 Std. – mehrere Komponenten, Skripte, Tests oder Dashboard-Design
> - **XL (Projekt / Hardware):** mehrere Std. / mehrere Sessions – ggf. zusätzliche Hardware oder Vorarbeiten nötig

---

## Stufe S – Quick Wins *(~5–15 Min.)*

- [x] **Standort, Zeitzone, Einheiten & Bereiche (Areas)** prüfen und sauber anlegen *(System geprüft: `Europe/Berlin`, `EUR`, Metrisch; 7 fehlende Bereiche angelegt: `Bad`, `Flur`, `Büro`, `Garten`, `Arbeitszimmer`, `Estelle`, `Wäsche`)*
- [ ] **Zwei-Faktor-Authentifizierung (2FA)** für Admin-Zugang prüfen/aktivieren *(manuell im Benutzerprofil mit Authenticator-App)*
- [x] **HA-interne automatische Backups** aktiviert *(täglich `03:00` Uhr, `hassio.local`, Aufbewahrung `7` Kopien, inkl. Datenbank & aller Add-ons – Encryption-Key im Passwortmanager sichern!)*
- [ ] **Philips Hue** integrieren *(`Hue Bridge - 4087E2` ist entdeckt – bereit zum Koppeln per Knopfdruck auf der Bridge)*
- [x] **Sonos** integriert *(bereits aktiv: `Arbeitszimmer PB` Playbar, `Arbeitszimmer 1` One, `Fernsehzimmer` Beam)*
- [x] **Wetter** integriert *(`Met.no` für Vorhersage + **DWD Unwetterwarnungen** für `Stadt Bad Kreuznach` aktiv)*
- [x] **Schulferien RLP** (Rheinland-Pfalz) integriert *(über `remote_calendar` als `Schulferien RLP` mit `feiertage-deutschland.de` ICS-Feed)*
- [x] **YAML-Paket `sungrow_solar.yaml` auf HA aktiviert:** Nach `/config/packages/sungrow_solar.yaml` ausgerollt, `packages: !include_dir_named packages` in `/config/configuration.yaml` aktiviert, `check_config` (`valid`) & Neustart durchgeführt *(alle 23 Live-Sensoren aktiv)*
- [x] **Proxmox-VE-Integration vollständig erweitert** *(alle 5 Produktiv-Container überwacht inkl. iPhone-Push-Alarm: `LXC 104` Pi-hole, `LXC 105` Paperless, `LXC 106` Jellyfin, `LXC 107` Immich, `LXC 108` Audiobookshelf)*
- [x] **Brother MFC-L3740CDW Drucker** integriert *(über `brother` / SNMP als `MFC-L3740CDW` aktiv – Tonerstände, Trommel & Seitenzähler)*
- [ ] **Apple TV 4 (Wohnzimmer) & 2× HomePod Mini (Arbeitszimmer, Schlafzimmer)** integrieren *(entdeckt via `apple_tv` – Medienstatus & Steuerung)*
- [ ] **Samsung 55" OLED TV (`GQ55S90DAEXZG`)** integrieren *(entdeckt via `samsungtv` – am TV bestätigen)*
- [ ] **Einkaufsliste klären & einbinden** *(`pon` hat keine offizielle HA-API; Entscheidung zwischen: `pon` + iOS-Kurzbefehl als Einweg-Brücke, bereits installierter lokaler HA-`shopping_list` oder Wechsel auf `Bring!` mit offizieller Zwei-Wege-Sync)*

---

## Stufe M – Mittlerer Aufwand *(~20–60 Min.)*

- [ ] **Externes Backup-Ziel (NAS via SMB/NFS)** in Home Assistant einbinden *(NAS-Freigabe/User + Backup-Ziel in HA)*
- [ ] **Benutzer, Berechtigungen & Namenskonventionen** festlegen *(Admin vs. Alltags-/Familienkonten, Personen-Entitäten, Geräte-Tracker, einheitliche Namen für Entitäten/Helfer/Automationen)*
- [ ] **Funkprotokolle & Eve/Matter-Geräte:** Thread-Anbindung über HomePod Minis steht (`Eve Weather 20EBS9901` als erstes Matter-over-Thread-Gerät erfolgreich eingebunden); weitere Eve-Steckdosen (`Eve Energy`) & Heizungsthermostate (`Eve Thermo`) schrittweise per Matter-Upgrade oder HomeKit einbinden
- [ ] **Kalender** integrieren *(Anbieter klären, z. B. iCloud per App-Passwort/CalDAV oder Google Kalender via OAuth)*
- [x] **Müllkalender** integriert *(`Waste Collection Schedule` mit Quelle `awb_bad_kreuznach_de` – Kalender + 5 Tonnen-Sensoren inkl. Jahreswechsel 2026→2027 & `18:00`-Uhr Vorabend-Push-Automation aufs iPhone aktiv)*
- [ ] **Apple Home** einbinden *(HomeKit Bridge zum Durchreichen von HA-Geräten nach Apple Home und/oder HomeKit Device – Entitäten sauber filtern, damit Hue/Sonos nicht doppelt erscheinen)*
- [ ] **Fernzugriff-Konzept** klären & einrichten *(lokal only, VPN z. B. WireGuard über Fritz!Box, Reverse Proxy oder Nabu Casa)*
- [x] **Solaranlage (Sungrow `SH10RT-20`, `9,56 kWp` + Batteriespeicher) vollständig integriert:**
  - [x] Feste IP `192.168.178.189` (MAC `ec:62:60:ce:a7:37`) in FRITZ!Box hinterlegt
  - [x] Natives Paket [`config/packages/sungrow_solar.yaml`](./config/packages/sungrow_solar.yaml) live auf VM 103 aktiv (alle 19 Modbus-Register + 3 abgeleitete Sensoren + stündlicher Wochenkalender, inkl. Langzeitstatistiken)
  - [x] **HA Energie-Dashboard** (`/energy`) komplett eingerichtet (Netzbezug, Einspeisung, PV gesamt + beide `Forecast.Solar`-Strings, Batterie Ladung/Entladung) & Live-Ansicht im Dashboard `/sonne-solar` aktiv
- [ ] **FRITZ!Box 7590 + 3× FRITZ!Repeater (`1200 AX`, `3000`, `1200`)** integrieren *(entdeckt via `fritz` / `fritzbox` – eigenen HA-Benutzer auf der FRITZ!Box anlegen für Netzwerk-Status, Traffic, Gäste-WLAN & Anwesenheit)*
- [ ] **Siemens Geschirrspüler (`SN43ES04TE`)** integrieren *(entdeckt via `home_connect` – Home-Connect-Konto / OAuth-App einrichten, z. B. für Fertig-Benachrichtigung)*
- [ ] **Withings** integrieren *(entdeckt via `withings` – OAuth-Verknüpfung mit Withings-Konto)*
- [ ] **Velux Gateway** integrieren *(je nach Modell: Velux Active `KIX 300` lokal über `HomeKit Device` oder `KLF 200` über native `velux`-Integration – Dachfenster, Rollläden & Raumklima-Sensoren)*
- [x] **Blink Kameras** integriert *(offizielle HA-`blink`-Integration aktiv: Sync-Modul `blink M+Y` + 7 Kameras: `Gartenhaus`, `Solar`, `Hochbeet`, `Tor`, `Flur` Mini, `Bambu 3 D` Mini, `Wäsche` Mini – 50 Entitäten)*

---

## Stufe L – Größerer Aufwand *(~1–3 Std.)*

- [x] **Eufy Kameras & HomeBase** integriert *(Add-on `Eufy Security WS` mit separatem Eufy-Zweitkonto + Custom-Integration `fuatakgun/eufy_security` aktiv: HomeBase `T8030` + 5 Kameras: `Vordertür`, `Veranda`, `Wall Light Cam`, `Arbeitszimmer`, `KiZi` – 279 Entitäten, im Dashboard `Kameras` (`/dashboard-kameras`) mit eigenem Tab neben Blink)*
- [ ] **Erweiterte Server-Diagnose („prüfe den server“) in Home Assistant einbinden:** Werte von `pve1`, die die Proxmox-API nicht liefert, als HA-Sensoren bereitstellen:
  - **Temperaturen (`lm-sensors`):** CPU (`Package id 0`), System-NVMe (`WDC SN520`) und Daten-NVMe (`Samsung 990 1TB`)
  - **Host-Mounts & Speicher:** Füllstand & Mount-Status von `/`, `/mnt/usb5tb` (5-TB-USB) und `/mnt/pve/data-1tb` (1-TB-NVMe)
  - **Hardware-Gesundheit (`rasdaemon`):** Fehlerzähler für RAM / MCE / PCIe AER (Soll: `0`) sowie Host-`Load Average`
  - **Umsetzungsoptionen prüfen:** **Glances** auf `pve1` + offizielle HA-Glances-Integration *(out-of-the-box für Temps/Load/Mounts)* oder leichtgewichtiges **MQTT-Health-Skript** auf `pve1` *(erweitert `pve-health-logger.sh` inkl. `rasdaemon` per MQTT Discovery)*
- [ ] **Benachrichtigungs-Konzept & Alltags-Automationen** aufbauen *(wichtige Alarme vs. Infos, Ruhezeiten, `pve1`-Schwellwerte wie CPU > `75 °C` / NVMe > `65 °C` / `rasdaemon` > `0` / Mount verloren; plus Alltags-Automationen für Licht, Heizung, Anwesenheit, Müll & Energie)*
- [ ] **Homelab-/System-Dashboard** im Stil von „prüfe den server“ erstellen *(baut auf Proxmox + Server-Diagnose auf: `pve1` Uptime/Load/RAM/Swap, `VM 103`, `LXC 106`, `LXC 108`, Temperaturen, Speicher-Mounts, `rasdaemon`)*
- [ ] **Smartphone-Dashboard** für die iPhone Companion App entwerfen *(kompakte Alltags-Steuerung – sinnvoll sobald Kern-Integrationen laufen)*

---

## Stufe XL – Projekte / Hardware-abhängig *(mehrere Std. / Sessions)*

- [ ] **Strom-, Wasser- und Gasverbrauch** integrieren *(oft Hardware-Vorarbeit nötig: z. B. IR-Lesekopf/Tasmota für Stromzähler, Reed-/Impulsgeber für Gas, AI-on-the-Edge/ESP32-CAM für Wasserzähler oder Shelly – anschließend Einrichtung & Kalibrierung im HA-Energie-Dashboard)*
- [ ] **Wohnungs-Dashboard (Tablet als Interface):** Eigenes Wand-/Tisch-Tablet-Dashboard umsetzen *(Hardware/Halterung/Strom, Kiosk-Modus via Fully Kiosk oder Guided Access, Display-Steuerung/Aufwecken, komplettes Layout für Wetter, Kalender, Müll, Hue, Sonos, Kameras & Energie/Solar – sinnvoll als Abschluss, wenn die Datenquellen stehen)*

---

## Bereits erledigt (Ausgangsstand vor Projektstart)
- [x] Home Assistant OS `18.4` als `VM 103` auf `pve1` eingerichtet (`192.168.178.3`, Port `80`)
- [x] Add-on **`Terminal & SSH`** installiert
- [x] Über den nativen **HA Marketplace** das Custom-Repository `dougiteixeira/proxmoxve` installiert und per Read-Only-Token `hass@pve!homeassistant` verbunden
- [x] iPhone-Push-Automation **„Proxmox: Alarm bei Ausfall oder Neustart“** (`notify.mobile_app_ms_16pro`) eingerichtet und getestet
