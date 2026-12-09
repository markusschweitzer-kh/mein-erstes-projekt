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
- [ ] **Bestandsaufnahme:** Welche vorhandenen Smart-Home-Geräte, Bridges, Router (z. B. Fritz!Box), Medienplayer, Kalender, Wetterdienste oder Sensoren sollen eingebunden werden?
- [ ] **Funkprotokolle klären:** Werden Zigbee, Matter/Thread, Z-Wave oder Bluetooth-Proxies benötigt?
- [ ] **Proxmox-VE-Integration erweitern:** Sobald weitere Container (`LXC 104` Pi-hole, `LXC 105` Paperless, `LXC 107` Immich) migriert sind, in der Integration ergänzen

---

## 4. Automationen & Benachrichtigungen
- [ ] **Benachrichtigungs-Konzept** verfeinern (wichtige Alarme vs. Infos, Ruhezeiten, Zielgeräte)
- [ ] **Gewünschte Alltags-Automationen** sammeln und priorisieren (z. B. Licht, Heizung, Anwesenheit, Energie/Strom, Benachrichtigungen)

---

## 5. Dashboards & Bedienung
- [ ] **Übersichts-Dashboard** für Smartphone (iPhone Companion App) und ggf. Tablet/Desktop entwerfen
- [ ] **Homelab-/System-Dashboard** (Proxmox `pve1`, `VM 103`, `LXC 106` Jellyfin, `LXC 108` Audiobookshelf, Speicher & Status) erstellen

---

## Bereits erledigt (Ausgangsstand vor Projektstart)
- [x] Home Assistant OS `18.4` als `VM 103` auf `pve1` eingerichtet (`192.168.178.3`, Port `80`)
- [x] Add-on **`Terminal & SSH`** installiert
- [x] Über den nativen **HA Marketplace** das Custom-Repository `dougiteixeira/proxmoxve` installiert und per Read-Only-Token `hass@pve!homeassistant` verbunden
- [x] iPhone-Push-Automation **„Proxmox: Alarm bei Ausfall oder Neustart“** (`notify.mobile_app_ms_16pro`) eingerichtet und getestet
