# Offene Tasks – Homelab Proxmox (`pve1`)

> Übersicht aller aktuell offenen Aufgaben, geordnet nach sinnvoller Reihenfolge.  
> Komplettes Migrationsprotokoll: [`checkliste.md`](./checkliste.md) · Architektur: [`CONTEXT.md`](./CONTEXT.md) · Handbücher: [`docs/`](./docs/)

---

## 1. Monitoring & Alarme einrichten *(sofort umsetzbar)*

> **Bereits auf `pve1` erledigt:** `rasdaemon`, `lm-sensors`, 30-Sekunden-Health-Logger (`/var/log/pve-health.log`) sowie Read-Only-API-Benutzer **`hass@pve`** (`PVEAuditor` auf `/`) mit Token **`hass@pve!homeassistant`** sind eingerichtet.

### 1.1 Proxmox-VE-Integration in Home Assistant (`VM 103`) *(via HA Marketplace)*
- [x] In Home Assistant (`http://homeassistant.local` / `http://192.168.178.3`) unter *Einstellungen → Add-ons → Add-on-Store* **`Terminal & SSH`** installiert *(Hinweis: seit HA 2026.11 ist HACS nativ als **Marketplace** integriert, kein separates HACS-Skript mehr nötig)*
- [x] Unter *Einstellungen → Marketplace → Aus Link hinzufügen* das Custom-Repository `https://github.com/dougiteixeira/proxmoxve` hinzugefügt, mit GitHub (`markusschweitzer-kh`) verknüpft, **`Proxmox VE`** installiert und HA neu gestartet
- [x] Unter *Geräte & Dienste → Proxmox VE* verbunden:
  - **Host / Port:** `192.168.178.2` · `8006` · **SSL verifizieren:** `false`
  - **Realm / User:** `pve` / `hass` (`hass@pve`)
  - **Token-ID:** `homeassistant` · **Token-Secret:** *<aus Passwortmanager>*
  - **Überwachte Objekte:** Node `pve1`, `VM 103`, `LXC 106`, `LXC 108`, Storage `local` & `local-lvm` *(Schema: `Extended`, Präfix `pve`; später auch `104`, `105`, `107` ergänzen)*
- [x] Push-Automation in Home Assistant angelegt (`notify.mobile_app_ms_16pro` bei Ausfall/Wiederherstellung von `LXC 106`/`108` sowie `pve1`/HA-Neustart) und erfolgreich getestet

### 1.2 Zusatz-Monitoring auf dem Mac mini (`192.168.178.116`)
- [x] **Beszel Hub** (`v0.21.2`) nativ per Homebrew + LaunchAgent (`de.homelab.beszel`) eingerichtet → `http://192.168.178.116:8090` *(Daten: `~/.local/share/beszel`, Logs: `~/Library/Logs/beszel.log`)*
- [x] **Uptime Kuma** (`v2.5.12`) nativ per Node + LaunchAgent (`de.homelab.uptime-kuma`) eingerichtet → `http://192.168.178.116:3001` *(Daten: `~/.local/share/uptime-kuma`, Logs: `~/Library/Logs/uptime-kuma.log`)*
- [x] **Beszel** Admin-Konto, `ntfy`-Webhook, Status-Alarm und **`beszel-agent` (`v0.21.2`) auf `pve1`** (Port `45876`, systemd-Service) eingerichtet & verifiziert (`pve1` = `up`)
- [x] **Uptime Kuma** Admin-Konto, `ntfy`-Alarm (`iPhone (ntfy)`) und 4 HTTP-Monitore (`pve1:8006`, `VM 103 :80`, `LXC 106 :8096`, `LXC 108 :13378`) eingerichtet *(Zugangsdaten & `ntfy`-Topic im Passwortmanager sichern + Topic in der iOS-App `ntfy` abonnieren)*

---

## 2. Kleine offene Punkte an laufenden Stacks
- [ ] **Home Assistant (`http://homeassistant.local` / `http://192.168.178.3`):** Grundkonfiguration & gewünschte Smart-Home-Integrationen abschließen
- [ ] **Jellyfin (`http://192.168.178.6:8096`):** Im Dashboard → *Bibliotheken* die alte Bibliothek „Hörbücher“ entfernen *(Hörbücher laufen jetzt auf `LXC 108` Audiobookshelf)*

---

## 3. Migration: Pi-hole → `LXC 104` (`192.168.178.4`) *(Phase 1)*
> Details & Recovery: [`docs/02-pihole.md`](./docs/02-pihole.md)

- [ ] Bestandsaufnahme auf dem zweiten Raspberry Pi (aktuelle IP, Upstream-DNS, lokale DNS-Einträge) & **Teleporter-Backup** exportieren
- [ ] **LXC 104** anlegen (Debian 12, `512 MB` RAM, `8 GB` Disk auf `local-lvm`, feste IP `192.168.178.4/24`, `onboot=1`)
- [ ] Pi-hole installieren & Teleporter-Backup einspielen
- [ ] DNS-Auflösung testen (`dig @192.168.178.4`) und DNS-Fallback für Wartungsfenster festlegen
- [ ] Lokalen DNS-Server in der Fritz!Box auf `192.168.178.4` umstellen & alten Pi-hole-Raspi abschalten/als Reserve behalten

---

## 4. Migration: Paperless-ngx + Scanner-Samba → `LXC 105` (`192.168.178.5`) *(Phase 1 – RAM beachten!)*
> Details & Recovery: [`docs/03-paperless.md`](./docs/03-paperless.md)  
> **RAM-Hinweis:** Nach der Erhöhung von `LXC 106` (Jellyfin) auf `2 GB` sind auf `pve1` bereits `~4,3 / 7,6 GiB` belegt (`~3,3 GiB` frei). Mit `LXC 104` (`512 MB`) + `LXC 105` (`2,5 GB`) wird es unter 8 GB Gesamt-RAM sehr knapp – am besten **Punkt 5 (NAS-Backup)** vorziehen und Paperless erst nach dem RAM-Upgrade (Punkt 6.1) migrieren oder übergangsweise mit knappem `1,5–2 GB`-Limit testen.

- [ ] Bestandsaufnahme auf `raspi5` (`192.168.178.11`): `docker-compose.yml`, `.env` (inkl. `PAPERLESS_SECRET_KEY`), `smb.conf` & Volume-Stände auslesen
- [ ] Backup/Export auf `raspi5` über [`scripts/backup-paperless.sh`](./scripts/backup-paperless.sh) erstellen *(zuerst `--dry-run`)*
- [ ] **LXC 105** anlegen (Debian 12 + Docker, `2,5 GB` RAM, feste IP `192.168.178.5/24`, `onboot=1`)
- [ ] **Exakte Pfade** einrichten: `/home/markus/paperless-data`, `/home/markus/paperless-ngx/export`, `/home/markus/samba-share`
- [ ] Volumes (`paperless_pgdata`, `paperless_data`, `paperless_redisdata`) & Dokumente migrieren, Stack über [`compose/paperless/docker-compose.yml`](./compose/paperless/docker-compose.yml) starten
- [ ] Samba-Server (`config/samba/smb.conf`) einrichten, Netzwerkscanner auf `192.168.178.5` umstellen & Test-Scan prüfen
- [ ] Cutover: Paperless-Container auf `raspi5` stoppen *(Daten auf `raspi5` als Fallback belassen)*

---

## 5. NAS-Backup (`vzdump`) in Proxmox einrichten *(Phase 1)*
- [ ] NAS-Freigabe (SMB/CIFS oder NFS) als Backup-Storage in `pve1` einbinden
- [ ] Automatische `vzdump`-Backup-Jobs für `VM 103`, `LXC 104`, `LXC 105`, `LXC 106` & `LXC 108` anlegen *(5-TB-USB-Mounts sind bereits via `backup=0` ausgenommen)*
- [ ] Einen vollständigen Backup-Lauf manuell testen
- [ ] Backup-Platzhalter in allen Handbüchern (`docs/00-proxmox-host.md` bis `docs/06-audiobookshelf.md`) mit der echten Storage-ID & dem Zeitplan ausfüllen

---

## 6. Hardware-Upgrade & Migration: Immich → `LXC 107` (`192.168.178.7`) *(Phase 2)*
> Details & Recovery: [`docs/05-immich.md`](./docs/05-immich.md) · **Wichtig:** Erst nach Einbau von RAM-Upgrade & 1-TB-NVMe!

### 6.1 Hardware-Upgrade (`pve1`)
- [ ] RAM-Upgrade (`32/64 GB DDR4-2666+`) und `1-TB-M.2-NVMe` (Slot 2) einbauen
- [ ] `1-TB-NVMe` formatieren (`ext4`) und per UUID unter `/mnt/pve/data-1tb` in `/etc/fstab` einbinden (`config/proxmox/fstab.example`)
- [ ] RAM-Limits erhöhen: `VM 103` → `4 GB`, `LXC 105` → `4 GB`, `LXC 106` → `4 GB`, `LXC 108` → `1–2 GB`

### 6.2 Immich-Migration (~271 GiB von `raspi5`)
- [ ] **LXC 107** anlegen (Debian 12 + Docker, **`8–12 GB` RAM**, feste IP `192.168.178.7/24`, Intel iGPU `/dev/dri/renderD128` + `card1`)
- [ ] **Exakte Bind-Mounts** einrichten (`1 TB NVMe`, `backup=0`):
  - `/home/markus/extbilder/markus` (`186 GiB`)
  - `/home/markus/extbilder/yvette` (`2,9 GiB`)
  - `/opt/stacks/immich/library` (`80 GiB`)
  - PostgreSQL auf `256 GB NVMe`: `/opt/stacks/immich/postgres` (`1,3 GiB`)
- [ ] Vorab-Sync der ~271 GiB via [`scripts/sync-immich.sh`](./scripts/sync-immich.sh) *(zuerst `--dry-run`)*
- [ ] Cutover-Fenster: Immich auf `raspi5` stoppen, finalen Delta-Sync & PostgreSQL-Dump ([`scripts/backup-immich-db.sh`](./scripts/backup-immich-db.sh)) ausführen
- [ ] PostgreSQL-Restore auf `LXC 107` (identische `IMMICH_VERSION`), Stack starten & Alben/Thumbnails/EXIF/Mobile-App prüfen

### 6.3 Abschluss & Offline-Backup (Samsung T7)
- [ ] `raspi5` übergangsweise unverändert als Fallback behalten, bis alle Dienste stabil laufen
- [ ] Danach Samsung Portable SSD T7 (1 TB) als abnehmbare Offline-Backup-Platte einrichten und [`scripts/offline-backup-t7.sh`](./scripts/offline-backup-t7.sh) testen

---

## 7. Neuer Stack: PDF-Server → `LXC 109` (`192.168.178.9`) *(z. B. Stirling-PDF)*
> Selbstgehostetes PDF-Toolkit (Zusammenführen, Teilen, Komprimieren, Drehen, Konvertieren, OCR, Signieren – ideale Ergänzung zu Paperless-ngx).

- [ ] Tool-Auswahl finalisieren (Empfehlung: **Stirling-PDF** via Docker; leichtgewichtig, lokale Verarbeitung ohne Cloud)
- [ ] **LXC 109** anlegen (Debian 12 + Docker, `1 GB` RAM – am besten nach RAM-Upgrade bzw. mit `512–1024 MB` Limit, `8 GB` Disk auf `local-lvm`, feste IP `192.168.178.9/24`, `onboot=1`)
- [ ] `compose/stirling-pdf/docker-compose.yml` anlegen (inkl. deutscher OCR-Sprachpakete `deu+eng`, Zeitzone `Europe/Berlin`) und deployen
- [ ] Handbuch `docs/07-pdf-server.md` (inkl. Backup & Recovery) anlegen und in `CONTEXT.md` + `vzdump`-Backup-Job aufnehmen

---

## 8. Subprojekt: PDF-Zeitschriften-Server für iPad *(Komga / Kavita + NAS)*
> Vollständige Konzeption, Vergleich (Komga vs. Kavita vs. SMB) & NAS-Offline-Verhalten: [`pdf-zeitschriften/README.md`](./pdf-zeitschriften/README.md)

- [ ] Tool-Entscheidung treffen: **Komga** *(Ordnerstruktur 1:1, beste iPad-App-Anbindung wie Panels, `1–2 GB` RAM)* vs. **Kavita** *(starke Safari-PWA, nativer PDF.js-Zoom & Textsuche, `512 MB–1 GB` RAM)* vs. **SMB + Documents/PDF Expert**
- [ ] NAS-Anbindung festlegen (**NFS `soft`** mit sinnvollem `timeo` vs. **SMB/CIFS**) und Mount-Pfad auf `pve1` definieren
- [ ] Container auf `pve1` anlegen (z. B. `LXC 110` / `192.168.178.10` – oder `LXC 109`, falls statt Stirling-PDF) und Docker-Compose-Stack deployen
- [ ] iPad-Lese-Setup testen (Safari-PWA oder **Panels**, Doppelseiten-Ansicht mit separatem Deckblatt & Offline-Download für unterwegs)
