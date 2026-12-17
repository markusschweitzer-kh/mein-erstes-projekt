# Handbuch: Pi-hole (`LXC 104`)

> **Status:** Produktiv / Aktiv *(migriert von `192.168.178.20` am `11.12.2026`, Fritz!Box-DNS umgestellt, Conditional Forwarding für `fritz.box` aktiv)*  
> **CTID / Hostname:** `LXC 104` (`pihole`)  
> **IP-Adresse:** `192.168.178.4/24` (Gateway `192.168.178.1`, Boot-Priorität `order=1`)  
> **Web-UI:** `http://192.168.178.4/admin` *(Passwort 1:1 vom alten Raspi übernommen)*  
> **Quellsystem (Reserve):** Zweiter Raspberry Pi (`192.168.178.20`, Teleporter-Backup vom `11.12.2026`)

---

## 1. Geplante Proxmox-Konfiguration

| Parameter | Zielwert |
| :--- | :--- |
| **Typ / OS** | Unprivileged LXC, Debian 12 (`local:vztmpl/debian-12-standard_12.12-1_amd64.tar.zst`) |
| **CPU** | 1–2 Kerne |
| **RAM / Swap** | **512 MB** / 256 MB *(bleibt auch nach RAM-Upgrade bei 512 MB)* |
| **Disk** | `local-lvm` (`256 GB NVMe`), **8 GB** |
| **Netzwerk** | `vmbr0`, feste IP `192.168.178.4/24`, Gateway `192.168.178.1` |
| **Autostart** | `onboot: 1` *(Boot-Order priorisiert, damit DNS früh verfügbar ist)* |
| **Besonderheiten** | Unbedingt **DNS-Fallback** im Router oder zweiten DNS einplanen, damit bei `pve`-Wartung das Internet im Heimnetz erreichbar bleibt |

---

## 2. Geplante Migration & Betrieb

1. **Auf dem alten Pi-hole-Raspi:**
   - Web-UI → *Settings → Teleporter → Export* (sichert Blocklisten, Whitelists, Gruppen, lokale DNS-Einträge).
   - Aktuelle Upstream-DNS-Server & lokale DNS-Einträge dokumentieren (`<TODO: nach Bestandsaufnahme ergänzen>`).
2. **Auf Proxmox (`LXC 104`):**
   - Container mit fester IP `192.168.178.4` anlegen und Pi-hole installieren.
   - Teleporter-Archiv in `http://192.168.178.4/admin` importieren.
   - DNS-Auflösung gegen `192.168.178.4` testen (`dig @192.168.178.4 example.com`).
3. **Cutover im Router (Fritz!Box):**
   - Lokalen DNSv4-Server im DHCP auf `192.168.178.4` umstellen *(und ggf. Fallback-Konzept für Wartungsfenster dokumentieren)*.

### Nützliche Betriebs-Befehle *(nach Einrichtung)*
```bash
# Pi-hole Status & Update
ssh pve 'pct exec 104 -- pihole status'
ssh pve 'pct exec 104 -- pihole -up'

# Gravity (Blocklisten) manuell aktualisieren
ssh pve 'pct exec 104 -- pihole -g'

# Passwort für Web-UI neu setzen
ssh pve 'pct exec 104 -- pihole setpassword'
```

---

## 3. Backup-Sektion *(Platzhalter – Ausbau in Phase 1.5)*

- **Proxmox `vzdump` auf NAS:**
  - [ ] `LXC 104` in den automatischen NAS-Backup-Job (`<TODO: Storage-ID>`) aufnehmen
  - [ ] Modus: `snapshot` (kleiner Container, Sicherung dauert nur wenige Sekunden)
  - [ ] Zeitplan & Retention: `<TODO>`
- **Pi-hole Teleporter-Backup:**
  - [ ] Nach größeren Änderungen (neue lokale DNS-Einträge/Listen) ein Teleporter-Export-ZIP im Repo-Backup/NAS ablegen (`pihole-FTL --teleporter` bzw. Web-UI)
- **Offline-Backup (Phase 2):**
  - [ ] `vzdump`-Archiv / Teleporter-Export regelmäßig auf Samsung T7 mitnehmen

---

## 4. Recovery-Sektion

### Sofortmaßnahme bei Ausfall (Heimnetz wieder online bringen)
Falls `LXC 104` oder `pve` ausfällt und im Heimnetz keine Domains mehr aufgelöst werden:
1. In der **Fritz!Box** unter *Heimnetz → Netzwerk → Netzwerkeinstellungen → IPv4-Einstellungen* den **Lokalen DNS-Server** vorübergehend auf `192.168.178.1` (Fritz!Box selbst) zurückstellen.
2. Danach in Ruhe `LXC 104` reparieren oder wiederherstellen.

### Fall A: Restore aus Proxmox `vzdump` (NAS)
```bash
# Backups auflisten
ssh pve 'pvesm list <NAS_STORAGE_ID> --content backup | grep 104'

# Container stoppen & aus Backup wiederherstellen
ssh pve 'pct stop 104 || true'
ssh pve 'pct restore 104 <NAS_STORAGE_ID>:backup/<BACKUP_DATEI>.tar.zst --storage local-lvm --force'
ssh pve 'pct start 104'

# Funktionstest DNS
dig @192.168.178.4 heise.de +short
```

### Fall B: Schneller Neuaufbau ohne `vzdump` (nur Teleporter-ZIP vorhanden)
1. Neuen Debian-12-LXC `104` mit `192.168.178.4/24` und 512 MB RAM anlegen.
2. Pi-hole per offiziellem Installer installieren (`curl -sSL https://install.pi-hole.net | bash`).
3. Über `http://192.168.178.4/admin` → *Settings → Teleporter* das gesicherte ZIP-Archiv einspielen.
4. `dig @192.168.178.4` prüfen und DNS in der Fritz!Box wieder auf `192.168.178.4` setzen.
