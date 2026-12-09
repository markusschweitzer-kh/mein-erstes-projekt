# Home Assistant – Konfigurationsprojekt

Zentrale Dokumentation, Aufgabenplanung und Änderungsprotokoll für die Konfiguration unserer **Home Assistant OS**-Instanz (`VM 103` auf `pve1`).

---

## Systemdaten (Überblick)

| Parameter | Wert |
| :--- | :--- |
| **Host / VM** | Proxmox `pve1` (`192.168.178.2`) → `VM 103` (`homeassistant`) |
| **IP-Adresse** | `192.168.178.3` (feste Router-Zuordnung per MAC `BC:24:11:2E:63:1C`) |
| **Web-UI** | `http://homeassistant.local` bzw. `http://192.168.178.3` *(Port `80`)* |
| **Basis-Image** | Home Assistant OS `18.4` (`2` vCPUs, `2 GB` RAM in Phase 1, `32 GB` Disk) |
| **Infrastruktur-Handbuch** | [`../proxmox-projekt/docs/01-homeassistant.md`](../proxmox-projekt/docs/01-homeassistant.md) |

---

## Projektdateien

- **[`TODO.md`](./TODO.md)** – Offene-Punkte-Liste (geplante Integrationen, Automationen, Dashboards, Backups & Feinschliff)
- **[`CHANGELOG.md`](./CHANGELOG.md)** – Changelist aller Konfigurationsänderungen (**Wann**, **Was** und **Warum**)

---

## Arbeitsweise

1. Neue Ideen, Probleme oder offene Konfigurationsschritte werden in [`TODO.md`](./TODO.md) erfasst.
2. Jede durchgeführte Änderung an Home Assistant (Integrationen, Add-ons, Automationen, YAML, Dashboards, Updates) wird zeitnah in [`CHANGELOG.md`](./CHANGELOG.md) mit Datum, Änderung und Begründung dokumentiert.
3. Vor größeren Updates oder Umbauten optional einen Proxmox-Snapshot anlegen (`ssh pve 'qm snapshot 103 pre-change'`).
