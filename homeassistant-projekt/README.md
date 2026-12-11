# Home Assistant – Konfigurationsprojekt

Zentrale Dokumentation, Aufgabenplanung, YAML-Pakete und Änderungsprotokoll für unsere **Home Assistant OS**-Instanz (`VM 103` auf `pve1`).

---

## Systemdaten (Überblick)

| Parameter | Wert |
| :--- | :--- |
| **Host / VM** | Proxmox `pve1` (`192.168.178.2`) → `VM 103` (`homeassistant`) |
| **IP-Adresse** | `192.168.178.3` (feste Router-Zuordnung per MAC `BC:24:11:2E:63:1C`) |
| **Web-UI** | `http://homeassistant.local` bzw. `http://192.168.178.3` *(Port `80`)* |
| **Software-Stand** | Home Assistant OS `18.4` · Home Assistant Core `2026.12.0` |
| **Ressourcen** | `2` vCPUs, `4 GB` RAM *(nach RAM-Upgrade auf `pve1`)*, `32 GB` Disk |
| **Backups** | Automatisch täglich `03:00` Uhr auf `hassio.local` (Aufbewahrung `7` Kopien, verschlüsselt) |
| **Infrastruktur-Handbuch** | [`../proxmox-projekt/docs/01-homeassistant.md`](../proxmox-projekt/docs/01-homeassistant.md) |

---

## Aktive Dashboards & Kern-Komponenten

- **Dashboards:**
  - **`Sonne & Solar`** (`/sonne-solar`): Live-Daten Sungrow `SH10RT-20`, 7-Tage-Wochenkalender (Sonnenauf-/-untergang & Sonnenstunden), `Forecast.Solar` (SO/SW), Wetter & DWD-Unwetterwarnungen
  - **`Kameras`** (`/dashboard-kameras`): 2 Tabs – **Eufy** (HomeBase + 5 Kameras mit Live-Start/Stopp) & **Blink** (Sync-Modul + 7 Kameras mit 1-Klick-Snapshot-Buttons)
  - **`Energie`** (`/energy`): Netzbezug, Einspeisung, PV-Erzeugung + `Forecast.Solar`-Vergleich, Batteriespeicher inkl. Stromtarif (`0,356 €/kWh`) & Einspeisevergütung (`0,0786 €/kWh`)
- **Add-ons:** `Terminal & SSH`, `Eufy Security WS` (`bropat/hassio-eufy-security-ws`), `go2rtc` (`AlexxIT/hassio-addons`, Ports `1984`/`8554`)
- **Custom-Integrationen:** `proxmoxve_custom` (`dougiteixeira/proxmoxve`), `waste_collection_schedule` (`awb_bad_kreuznach_de`), `eufy_security` (`fuatakgun/eufy_security`)
- **Natives YAML-Paket (`/config/packages/`):** [`config/packages/sungrow_solar.yaml`](./config/packages/sungrow_solar.yaml) *(Sungrow `SH10RT-20` Modbus-TCP auf `192.168.178.189:502` + Open-Meteo 7-Tage-Wochenvorschau)*

---

## Projektdateien

- **[`TODO.md`](./TODO.md)** – Offene-Punkte-Liste, bewertet & sortiert nach Aufwand (`S` / `M` / `L` / `XL`)
- **[`CHANGELOG.md`](./CHANGELOG.md)** – Changelist aller Konfigurationsänderungen (**Wann**, **Was** und **Warum**)
- **[`config/packages/sungrow_solar.yaml`](./config/packages/sungrow_solar.yaml)** – Produktives YAML-Paket für Sungrow Modbus-TCP & Open-Meteo Wochenkalender

---

## Arbeitsweise

1. Neue Ideen, Geräte oder offene Konfigurationsschritte werden in [`TODO.md`](./TODO.md) nach Aufwand einsortiert.
2. Jede durchgeführte Änderung an Home Assistant (Integrationen, Add-ons, Automationen, YAML, Dashboards, Updates) wird zeitnah in [`CHANGELOG.md`](./CHANGELOG.md) mit Datum, Änderung und Begründung dokumentiert.
3. Vor größeren Updates oder Umbauten optional einen Proxmox-Snapshot anlegen (`ssh pve 'qm snapshot 103 pre-change'`).
4. Zugangsdaten, Tokens, Passwörter und private Adressen werden **niemals** ins Git-Repository geschrieben (abgesichert über `.gitignore`).
