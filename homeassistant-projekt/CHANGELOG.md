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

## 2026-12-09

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
