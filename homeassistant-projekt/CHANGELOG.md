# Changelist – Home Assistant Konfiguration (`VM 103`)

Chronologisches Protokoll aller Konfigurationsänderungen in umgekehrt chronologischer Reihenfolge – inklusive **Wann**, **Was** und **Warum**.

> **Vorlage für neue Einträge:**
> ```markdown
> ## YYYY-MM-DD
>
> ### <Bereich / Thema>
> - **Was:** Kurze Beschreibung der Anpassung (Integration, Automation, Add-on, YAML, Dashboard …)
>   - **Warum:** Grund / Ziel der Änderung
>   - **Details / Auswirkungen:** *(optional)* Betroffene Entitäten, Dateien oder Hinweise für Rollback
> ```

---

## 2026-12-11

### Matter / Thread & Eve-Geräte
- **Was:** Apple-Thread-Netzwerk (HomePod Minis) mit Home Assistant verknüpft und **Eve Weather (`20EBS9901`)** nach Matter-Upgrade per Multi-Admin eingebunden (20 Entitäten: Temperatur, Luftfeuchtigkeit, Luftdruck, Wettertrend, Batterie `85 %`, aktuell Bereich `Wohnzimmer`).
  - **Warum:** Erstes erfolgreiches Matter-over-Thread-Gerät im parallelen Betrieb mit Apple Home – Nachweis, dass Eve-Geräte ohne zusätzliche Hardware lokal über Thread in Home Assistant funktionieren.

### Dashboards & Energie-Echtzeit
- **Was:** Frontend-Karte **`Power Flow Card Plus`** (`flixlix/power-flow-card-plus`) unter `/config/www/power-flow-card-plus.js` installiert, als Lovelace-Modul-Ressource registriert und ganz oben im Dashboard **`Sonne & Solar`** (`/sonne-solar`) mit allen Live-Sensoren des Sungrow `SH10RT-20` verknüpft (Solar, Speicher inkl. SoC, Netzbezug/-einspeisung, Hausverbrauch) – plus Hinweistext, dass `/energy` erst ~12 Min. nach der vollen Stunde aktualisiert.
  - **Warum:** Animiertes Live-Energiefluss-Diagramm im 15-Sekunden-Takt wie in der iSolarCloud-App, als Echtzeit-Ergänzung zum stündlichen HA-Energie-Dashboard.

### Proxmox-Monitoring
- **Was:** **Proxmox-VE-Integration** (`proxmoxve_custom`) um `LXC 104` (`pihole`) erweitert (`binary_sensor.pve_lxc_104_pihole_status` = `on`) und die iPhone-Push-Automation **„Proxmox: Alarm bei Ausfall oder Neustart“** auf alle 5 Container (`104`, `105`, `106`, `107`, `108`) ausgeweitet.
  - **Warum:** Vollständige Überwachung inkl. sofortiger Ausfallmeldung nun auch für den DNS-Server Pi-hole auf `pve1`.

---

## 2026-12-10

### Dashboards & Solar-Vorschau
- **Was:** **Proxmox-VE-Integration** (`proxmoxve_custom`) um `LXC 105` (`paperless`) und `LXC 107` (`immich`) erweitert (Status `on`, alle 4 Container `105`/`106`/`107`/`108` aktiv) sowie iPhone-Push-Automation **„Proxmox: Alarm bei Ausfall oder Neustart“** auf alle 4 Container ausgeweitet.
  - **Warum:** Lückenlose Ausfall- und Wiederherstellungs-Überwachung aller aktuell laufenden Produktiv-Container auf `pve1`.
- **Was:** Add-on **`go2rtc`** (`AlexxIT/hassio-addons`, Ports `1984` & `8554`) aktiviert, Eufy-P2P-Livestream erfolgreich verifiziert (`camera.wall_light_cam` → `streaming` in ~2 Sek.) und im Dashboard **`Kameras`** (`/dashboard-kameras`) unter jeder der 5 Eufy-Kameras **„▶️ Live starten“** / **„⏹️ Stoppen“**-Buttons ergänzt (`camera_view: live`).
  - **Warum:** Zuverlässiges Live-Video-Streaming aller Eufy-Kameras direkt im HA-Dashboard auf Knopfdruck, ohne Akku-Kameras (`Veranda`, `Vordertür`) im Leerlauf leerzusaugen.
- **Was:** **Eufy Security** komplett eingebunden: Add-on `Eufy Security WS` (`bropat/hassio-eufy-security-ws`, eigenes Eufy-Zweitkonto) + Custom-Integration `fuatakgun/eufy_security` verbunden (`402f1039-eufy-security-ws:3000`, Status `loaded`, 279 Entitäten). Dashboard **`Kameras`** (`/dashboard-kameras`) auf 2 Tabs erweitert (**Eufy:** HomeBase `T8030`, `Vordertür`, `Veranda`, `Wall Light Cam`, `Arbeitszimmer`, `KiZi` + Bewegungserkennung; **Blink:** alle 7 Blink-Kameras inkl. Snapshot-Buttons).
  - **Warum:** Vollständige Integration des zweiten Kamerasystems inkl. HomeBase-Steuerung und Live-View direkt in Home Assistant, ohne Abmeldungen in der Eufy-Handy-App.
- **Was:** Skript `script.blink_foto_aktualisieren` (`blink.trigger_camera` → `5 s` Pause → `homeassistant.update_entity`) angelegt und direkt unter jeder der 7 Kameras im Dashboard **`Kameras`** (`/dashboard-kameras`) einen 1-Klick-Button **„📸 Neues Foto“** ergänzt.
  - **Warum:** Blink liefert in Home Assistant technisch bedingt keinen Live-Videostream, sondern gecachte Vorschaubilder – mit dem Button lässt sich pro Kamera jederzeit in ~5 Sekunden ein aktueller Snapshot anfordern.
- **Was:** Neues Seitenleisten-Dashboard **`Kameras`** (`/dashboard-kameras`) in Home Assistant angelegt:
  - Blink-Alarmanlagen-Steuerung (`alarm_control_panel.blink_m_y`), Bewegungserkennung-Schalter & Batteriewarnungen.
  - Übersichtskarten für alle 7 Blink-Kameras, gruppiert nach **Außen & Garten** (`Gartenhaus`, `Solar`, `Hochbeet`, `Tor`) und **Innen & Garage** (`Flur`, `Bambu 3 D`, `Wäsche`).
  - **Warum:** Schneller zentraler Blick auf alle Kameras, Batteriestatus und Scharfschaltung (vorbereitet für spätere Ergänzung um das zweite Kamera-System von Eufy).
- **Was:** **Blink Kameras** über die offizielle HA-`blink`-Integration eingebunden (Status `loaded`, 50 Entitäten): Sync-Modul `blink M+Y` (`alarm_control_panel.blink_m_y`) sowie 7 Kameras (`Gartenhaus`, `Solar`, `Hochbeet`, `Tor`, Blink Mini `Flur`, `Bambu 3 D` in `Garage`, `Wäsche`).
  - **Warum:** Zentrale Übersicht über Kameras, Scharfschaltung, Bewegungserkennung, Batteriestand und Snapshots in Home Assistant (auch als Baustein für das Wohnungs-Dashboard).
- **Was:** **Müllkalender (AWB Bad Kreuznach)** über `Waste Collection Schedule` (`mampfes/hacs_waste_collection_schedule`, Quelle `awb_bad_kreuznach_de`) eingerichtet – inkl. Kalender-Entität (`calendar.waste_collection_schedule_awb_bad_kreuznach`), 5 Tonnen-Sensoren (`Bioabfall`, `Gelber Sack/Gelbe Tonne`, `Altpapier`, `Restabfall`, `Schadstoffsammlung`) sowie iPhone-Push-Automation **„Müllkalender: Vorabend-Erinnerung (18:00)“** (`notify.mobile_app_ms_16pro`).
  - **Warum:** Automatische, jahresübergreifende Abholungstermine ohne manuellen jährlichen `.ics`-Import plus rechtzeitige zusammengefasste Erinnerung am Vorabend.
- **Was:** Stromtarif im **HA Energie-Dashboard** hinterlegt: Bezugspreis `0,356 €/kWh` (`35,6 ct`) und Einspeisevergütung `0,0786 €/kWh`.
  - **Warum:** Automatische Berechnung von täglichen, monatlichen und jährlichen Stromkosten sowie Einspeiseerlösen direkt in Home Assistant.
- **Was:** Paket `sungrow_solar.yaml` auf `VM 103` (`/config/packages/sungrow_solar.yaml`) ausgerollt, `packages: !include_dir_named packages` in `/config/configuration.yaml` aktiviert (Backup als `configuration.yaml.bak-2026-12-10`), Konfiguration validiert (`valid`), HA Core neu gestartet und alle 23 Live-Sensoren verifiziert. Anschließend das **HA Energie-Dashboard** (`/energy`) per WebSocket-API vollständig konfiguriert (Netzbezug, Einspeisung, PV-Gesamterzeugung + beide `Forecast.Solar`-Prognosen SO/SW, Batterie Ladung & Entladung).
  - **Warum:** Vollautomatischer 24/7-Betrieb der lokalen Sungrow-`SH10RT-20`-Anbindung, des stündlichen 7-Tage-Wochenkalenders sowie dauerhafter Langzeit-Auswertung und Soll-vs.-Ist-Vergleich im HA Energie-Dashboard.
- **Was:** Natives Home-Assistant-Paket [`config/packages/sungrow_solar.yaml`](./config/packages/sungrow_solar.yaml) für den **Sungrow `SH10RT-20`** (`192.168.178.189:502`, alle 19 Modbus-Register live verifiziert) + **Open-Meteo 7-Tage-Wochenkalender** erstellt und Live-Karte im Dashboard **`Sonne & Solar`** (`/sonne-solar`) ergänzt.
  - **Warum:** 100 % update-sichere, lokale Echtzeit-Anbindung (PV, Hausverbrauch, Netzbezug/Einspeisung, Batterie SoC/SoH/Temp/Laden/Entladen, Tages- & Gesamtzähler) mit aktivierten `state_class`-Attributen für dauerhafte **Langzeitstatistiken** (Jahres-/Monatsvergleiche & HA Energie-Dashboard).
- **Was:** **Forecast.Solar** für die Sungrow-PV-Anlage (`9,56 kWp`, 21 Module) mit beiden Dachflächen eingerichtet (`30°` Standard-Dachneigung):
  - **Südost** (`8` Module, `3,64 kWp`, Azimut `135°`)
  - **Südwest** (`13` Module, `5,92 kWp`, Azimut `225°`)
  - Dashboard **`Sonne & Solar`** (`/sonne-solar`) um eine Live-Prognose-Karte (Aktuell, Heute, Resttag & Morgen pro String + Gesamt in `kWh`) sowie eine `~PV (9,56 kWp)`-Spalte im 7-Tage-Wochenkalender erweitert.
  - **Warum:** Konkrete Ertragsprognose in `kWh` für beide Dachflächen statt nur reiner Sonnenstunden, direkt sichtbar im Wochenkalender und als Basis fürs spätere Energie-Dashboard.
- **Was:** Neues Seitenleisten-Dashboard **`Sonne & Solar`** (`/sonne-solar`) in Home Assistant angelegt:
  - 7-Tage-Wochenkalender (Markdown-Karte) mit **Sonnenaufgang**, **Sonnenuntergang**, **erwarteten Sonnenstunden für Solar**, **Tageslichtdauer**, **Globalstrahlung (`kWh/m²`)** sowie Wochensumme & Tagesdurchschnitt.
  - Ergänzt um `weather.home`-Tagesvorhersage, aktuellen Sonnenstand (`sun.sun`) und DWD-Warnstufen für Stadt Bad Kreuznach.
  - Sensor-Vorlage `sensor.sonne_wochenvorschau` (Open-Meteo / DWD ICON-Modell, kostenlos & ohne API-Key) unter [`config/sonne-wochenkalender.yaml`](./config/sonne-wochenkalender.yaml) abgelegt und mit aktuellen Live-Daten vorbefüllt.
  - **Warum:** Schneller 7-Tage-Überblick über Sonnenzeiten und erwartete Solar-Sonnenstunden (auch als Baustein für das spätere Wohnungs-Tablet).

---

## 2026-12-09

### Grundkonfiguration, Backups & Integrationen (Stufe S)
- **Was:** Doppelte Sonos-Bereiche `Arbeitszimmer PB` und `Arbeitszimmer 1` mit **Arbeitszimmer** zusammengelegt (Sonos Playbar, Sonos One und Brother MFC-L3740CDW jetzt gemeinsam in `Arbeitszimmer`, alte Bereiche gelöscht).
  - **Warum:** Einheitliche, aufgeräumte Raumstruktur ohne automatisch angelegte Sonos-Duplikate.
- **Was:** **Brother MFC-L3740CDW** Farblaserdrucker über die offizielle `brother`-Integration (SNMP, Port `161`, Typ `laser`) eingebunden (Status `loaded`).
  - **Warum:** Überwachung von Tonerständen (CMYK), Trommel-/Wartungseinheiten, Status und Druckzählern in Home Assistant.
- **Was:** Integration **DWD Unwetterwarnungen** (`dwd_weather_warnings`) für **Stadt Bad Kreuznach** (`55545`) eingerichtet (Status `loaded`), ergänzend zur bereits aktiven `Met.no`-Wettervorhersage.
  - **Warum:** Offizielle Unwetter- und Vorwarnungen des Deutschen Wetterdienstes für Dashboard-Anzeige und optionale Push-Alarme.
- **Was:** Systemkonfiguration geprüft (`HA 2026.12.0`, `Europe/Berlin`, `DE`, `EUR`, Metrisch) und 7 fehlende Bereiche angelegt (`Bad`, `Flur`, `Büro`, `Garten`, `Arbeitszimmer`, `Estelle`, `Wäsche` – zusätzlich zu `Wohnzimmer`, `Küche`, `Schlafzimmer`, `Arbeitszimmer PB`, `Arbeitszimmer 1`, `Fernsehzimmer`).
  - **Warum:** Einheitliche Raumstruktur als Grundlage für Gerätezuordnung, Automationen und Dashboards.
- **Was:** Automatische Home-Assistant-Backups aktiviert (`hassio.local`, täglich `03:00` Uhr, Aufbewahrung letzte `7` Kopien, inkl. Datenbank, aller Add-ons sowie Ordner `share`, `ssl`, `addons/local`, `media`, verschlüsselt).
  - **Warum:** Tägliche lokale Absicherung der HA-Konfiguration vor weiteren Änderungen und Updates.
- **Was:** Integration **Schulferien RLP** über den nativen `remote_calendar` eingerichtet (`https://www.feiertage-deutschland.de/kalender-download/ics/schulferien-rheinland-pfalz.ics`, Status `loaded`).
  - **Warum:** Automatische Verfügbarkeit aller rheinland-pfälzischen Schulferien für Kalender-Dashboards und ferienabhängige Automationen.
- **Was:** Bestandsaufnahme laufender & entdeckter Integrationen dokumentiert: **Sonos** (3 Lautsprecher: Playbar, One, Beam) und **Met.no Wetter** sind bereits aktiv; **Philips Hue Bridge (`4087E2`)** sowie u. a. FRITZ!Box 7590, Apple TV 4, 2× HomePod Mini, Siemens Geschirrspüler, Brother MFC-L3740CDW, Samsung 55" OLED und Withings wurden im Netz entdeckt.
  - **Warum:** Klare Übersicht, welche Punkte aus `TODO.md` bereits laufen und was direkt gekoppelt werden kann.

### Projektsetup
- **Was:** Neues Git-Projektverzeichnis `homeassistant-projekt/` mit `README.md`, `TODO.md` und `CHANGELOG.md` angelegt.
  - **Warum:** Saubere, nachvollziehbare Trennung der Home-Assistant-Konfiguration vom Proxmox-Infrastrukturprojekt (`proxmox-projekt/`) sowie lückenlose Dokumentation aller offenen Punkte und künftigen Anpassungen.

---

## 2026-12-07 *(übernommen aus `proxmox-projekt`)*

### Monitoring & Benachrichtigungen
- **Was:** Add-on `Terminal & SSH` installiert; Custom-Repository `dougiteixeira/proxmoxve` über den nativen HA Marketplace installiert und mit Read-Only-Token `hass@pve!homeassistant` verbunden (`Extended`-Schema, Präfix `pve` für `pve1`, `VM 103`, `LXC 106`, `LXC 108`, `local`, `local-lvm`).
  - **Warum:** Zentrale Überwachung des Proxmox-Hosts, der laufenden Container/VMs und des Speichers direkt in Home Assistant.
- **Was:** Push-Automation **„Proxmox: Alarm bei Ausfall oder Neustart“** für `notify.mobile_app_ms_16pro` eingerichtet und getestet.
  - **Warum:** Sofortige Benachrichtigung auf dem iPhone bei Ausfall oder Wiederherstellung von `LXC 106`/`LXC 108` sowie nach einem `pve1`- oder HA-Neustart.
