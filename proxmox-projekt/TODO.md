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
- [x] **Uptime Kuma** Admin-Konto, `ntfy`-Alarm (`iPhone (ntfy)`) und alle 7 HTTP-Monitore (`pve1:8006`, `VM 103 :80`, `LXC 104 :80`, `LXC 105 :28226`, `LXC 106 :8096`, `LXC 107 :2283`, `LXC 108 :13378`) eingerichtet & alle `200/302 OK`

---

## 2. Kleine offene Punkte an laufenden Stacks *(erledigt)*
- [x] **Home Assistant (`http://homeassistant.local` / `http://192.168.178.3`, `ssh ha`):** Grundkonfiguration & Smart-Home-Integrationen *(separater Chat)* + **Sungrow Wallbox (`AC011E-01`, Modbus `slave: 3`)**, Solar-vs.-Netz-Aufteilung, Monats-/Jahres-Zähler & Reiter **„Wallbox“** im Solar-Dashboard eingerichtet (`11.12.2026`)
- [x] **Jellyfin (`http://192.168.178.6:8096`):** Im Dashboard → *Bibliotheken* die alte Bibliothek „Hörbücher“ entfernt *(Hörbücher laufen jetzt auf `LXC 108` Audiobookshelf)*

---

## 3. Migration: Pi-hole → `LXC 104` (`192.168.178.4`) *(erledigt am `11.12.2026`)*
> Details & Recovery: [`docs/02-pihole.md`](./docs/02-pihole.md)

- [x] Bestandsaufnahme auf dem zweiten Raspberry Pi (`192.168.178.20`) & **Teleporter-Backup** (`pi-hole_pihole_teleporter_2026-12-11_11-01-35_CET.zip`) exportiert
- [x] **LXC 104** angelegt (Debian 12, `512 MB` RAM, 2 Kerne, `8 GB` Disk auf `local-lvm`, feste IP `192.168.178.4/24`, `onboot=1`, Boot-Priorität `order=1`)
- [x] Pi-hole (`v6.6` / Web `v6.6.1` / FTL `v6.9`) installiert & Teleporter-Backup inkl. `pihole.toml` (Web-Passwort), 2 Gruppen (`Default` + `ungefiltert`), 4 Clients & `87.680` Gravity-Domains eingespielt
- [x] DNS-Auflösung & Adblocking live getestet (`dig @192.168.178.4 heise.de` → `193.99.144.80`, `doubleclick.net` → `0.0.0.0`, Web-UI `http://192.168.178.4/admin` erreichbar)
- [x] Lokalen DNS-Server in der Fritz!Box von `1.1.1.1` auf `192.168.178.4` umgestellt, Conditional Forwarding (`192.168.178.0/24` → `192.168.178.1`, `fritz.box`) aktiviert & Fritz!Box neu gestartet *(alter Pi-hole-Raspi `192.168.178.20` als Reserve)*

---

## 4. Migration: Paperless-ngx + Scanner-Samba → `LXC 105` (`192.168.178.5`) *(erledigt am `10.12.2026`)*
> Details & Recovery: [`docs/03-paperless.md`](./docs/03-paperless.md)

- [x] Bestandsaufnahme auf `raspi5` (`192.168.178.11`): `docker-compose.yml` (Port `28226:8000`, `postgres:18`, `redis:8`, `tika`, `gotenberg`), `docker-compose.env`, `.env`, `smb.conf` (`[SCANNER]`, `min protocol = NT1`) & Volumes ausgelesen
- [x] **LXC 105** angelegt (Debian 12 + Docker `29.10.1` + Compose `v5.8.1` + Samba, **4 GB RAM**, 4 Kerne, 24 GB Disk auf `local-lvm`, feste IP `192.168.178.5/24`, `onboot=1`)
- [x] **Exakte Pfade** eingerichtet: `/home/markus/paperless-data`, `/home/markus/paperless-ngx/export`, `/home/markus/samba-share`
- [x] Daten, `paperless_data`-Volume & sauberer PostgreSQL-18-Dump (`pg_dump` ARM64 → AMD64, `112` Dokumente) migriert und Stack auf `http://192.168.178.5:28226` gestartet
- [x] Samba-Server (`[SCANNER]` mit 1:1 übernommenem `markus`-Passwort-Hash, `min protocol = NT1`) eingerichtet, Epson ES-580W auf `\\192.168.178.5\SCANNER` umgestellt & Test-Scan erfolgreich in Paperless importiert
- [x] Cutover: Paperless-Container auf `raspi5` gestoppt & auf `--restart=no` gesetzt *(Daten auf `raspi5` als Fallback belassen)*

---

## 5. NAS-Backup (`vzdump`) in Proxmox einrichten *(Fokus: Configs, DBs & Metadaten)*
> **Wichtige Rahmenbedingung:** Alle Rohmedien (Filme, Bilder, MP3/Hörbücher, PDFs) liegen bereits zusätzlich auf dem **NAS**. Die Proxmox-Backups sichern daher gezielt nur die **schlanken, unersetzlichen Configs, Datenbanken & Metadaten** (alle großen Medien-Mounts haben bereits `backup=0`).

- [ ] NAS-Freigabe (SMB/CIFS oder NFS) als Backup-Storage in `pve1` einbinden
- [ ] Automatische `vzdump`-Backup-Jobs für `VM 103`, `LXC 104`, `LXC 105`, `LXC 106`, `LXC 107` & `LXC 108` anlegen *(5-TB-USB- und 1-TB-NVMe-Medien-Mounts sind via `backup=0` ausgenommen → Backups bleiben klein & schnell!)*
- [ ] Einen vollständigen Backup-Lauf manuell testen
- [ ] Backup-Platzhalter in allen Handbüchern (`docs/00-proxmox-host.md` bis `docs/06-audiobookshelf.md`) mit der echten Storage-ID & dem Zeitplan ausfüllen

---

## 6. Hardware-Upgrade & Migration: Immich → `LXC 107` (`192.168.178.7`) *(Phase 2)*
> Details & Recovery: [`docs/05-immich.md`](./docs/05-immich.md) · **Wichtig:** Erst nach Einbau von RAM-Upgrade & 1-TB-NVMe!

### 6.1 Hardware-Upgrade (`pve1`)
- [x] RAM-Upgrade (**64 GB** `2 × 32 GB` DDR4-2666) und **1-TB-M.2-NVMe (`Samsung SSD 990 1TB`)** (Slot 2) einbauen *(inkl. neuer Wärmeleitpaste am `09.12.2026`)*
- [x] `1-TB-NVMe` formatieren (`ext4`, Label `data-1tb`, UUID `69f2bd69-2761-4140-baf9-73d999ceb30a`) und per UUID unter `/mnt/pve/data-1tb` in `/etc/fstab` einbinden (`config/proxmox/fstab.example`)
- [x] RAM-Limits erhöhen: `VM 103` → `4 GB`, `LXC 106` → `4 GB`, `LXC 108` → `2 GB` *(LXC 105 & 107 direkt mit Ziel-RAM anlegen)*

### 6.2 Immich-Migration (~287 GB von `raspi5`)
- [x] **LXC 107** angelegt (Debian 12 + Docker `29.10.1` + Compose `v5.8.1`, **12 GB RAM**, 4 Kerne, 32 GB Disk auf `local-lvm`, feste IP `192.168.178.7/24`, Intel iGPU `/dev/dri/renderD128` + `card1` per `vainfo` verifiziert)
- [x] **Exakte Bind-Mounts** eingerichtet (`1 TB NVMe`, `backup=0`):
  - `/home/markus/extbilder` (`markus` + `yvette`, `202,2 GB` → `/mnt/pve/data-1tb/immich/extbilder`)
  - `/opt/stacks/immich/library` (`84,9 GB` → `/mnt/pve/data-1tb/immich/library`)
  - PostgreSQL auf `256 GB NVMe`: `/opt/stacks/immich/postgres` (`local-lvm`)
- [x] Vorab-Sync der ~287 GB (`60.189` + `113.158` Dateien) per `rsync` (`--dry-run` → `52 Min.`, ~`90–97 MB/s`, `0` Fehler) abgeschlossen
- [x] Cutover-Fenster: Immich auf `raspi5` gestoppt *(Daten als Fallback erhalten)*, finalen Delta-Sync & PostgreSQL-Dump (`360 MB` gz) ausgeführt
- [x] PostgreSQL-Restore auf `LXC 107` (`54.600` Assets, `Immich v3.4.2`, inkl. `immich_power_tools` auf `:8001` & Intel iGPU `/dev/dri`), alle Container `healthy` *(Stichprobe in Web-UI & Mobile-App auf `http://192.168.178.7:2283` umstellen; `LXC 107` bei Gelegenheit noch in Uptime Kuma & HA-Proxmox-Integration aufnehmen)*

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

---

## 9. Disaster Recovery (DR-Konzept & Restore-Test)
> **Grundprinzip:** Alle Rohmedien (Filme, Bilder, MP3/Hörbücher, PDFs) existieren bereits zusätzlich auf dem **NAS**. Der DR-Fokus liegt daher klar auf **Configs, Datenbanken und Metadaten** (Alben, Gesichter, Tags, Watched-/Hörstatus, Automationen, Host-Configs) – damit bleiben alle Backups sehr schlank und ein Restore geht schnell.  
> *(Hinweis: Prüfen, ob neue iPhone-Uploads in Immich `/opt/stacks/immich/library/upload/` ebenfalls regelmäßig aufs NAS gespiegelt werden, falls sie dort noch nicht liegen.)*

- [ ] **Proxmox-Host-Konfiguration sichern:** Automatische Sicherung von `/etc/pve/`, `/etc/fstab`, `/etc/network/interfaces`, `/usr/local/sbin/pve-health-logger.sh` & relevanten Host-Skripten auf Mac mini + NAS
- [ ] **Mac-mini-Monitoring-Configs sichern:** Sicherung von `~/.local/share/beszel`, `~/.local/share/uptime-kuma/data` und `~/Library/LaunchAgents/de.homelab.*.plist` einplanen
- [ ] **Zentrales DR-Runbook anlegen (`docs/disaster-recovery.md`):** Klare Schritt-für-Schritt-Anleitung für:
  - Ausfall einzelner Container/VMs (`vzdump`-Restore von Config & Metadaten)
  - Defekt der `256 GB` System-NVMe (Proxmox-Neuinstallation + Restore-Reihenfolge: `LXC 104` Pi-hole → `VM 103` HA → `LXC 105` Paperless → `LXC 107` Immich → `LXC 106` Jellyfin → `LXC 108` Audiobookshelf)
  - Defekt der `1 TB` Daten-NVMe oder `5 TB` USB-Platte (Rohmedien einfach vom NAS zurückkopieren + bestehende DBs/Metadaten wieder einhängen)
  - Totalausfall des Mac mini (Neuaufbau Beszel / Uptime Kuma / Mac-Backup-LaunchAgents)
- [ ] **3-2-1-Backup-Check (Configs & Metadaten):** Sicherstellen, dass alle kritischen Configs, DBs & Metadaten (`vzdump`, Paperless-DB/Export, Immich-DB, HA-Config, Proxmox-Host-Config) zusätzlich auf der abnehmbaren **Samsung T7** als Offline-Kopie liegen
- [ ] **Praktischen Restore-Drill durchführen:** Mindestens je einen Test-Restore für `vzdump` (auf temporäre Test-ID), Paperless (`document_exporter` / DB-Dump) und Immich-DB-Dump durchspielen und dokumentieren

---

## 10. Passwort- & Secrets-Speicher (1Password / Notfall-Zugang)
> Ziel: Alle Zugangsdaten, API-Tokens, SSH-Keys und Recovery-Secrets sind vollständig, aktuell und auch bei einem Totalausfall von `pve1` jederzeit erreichbar.

- [ ] **1Password-Homelab-Tresor vervollständigen & prüfen:**
  - **Proxmox & Netz:** `pve1` (`root`-Passwort, SSH-Key `~/.ssh/id_ed25519_proxmox`, API-Token `hass@pve!homeassistant`), Fritz!Box, NAS (Admin + Backup-User), Epson ES-580W Admin-Passwort
  - **Monitoring (Mac mini):** Beszel (`markus@homelab.local`), Uptime Kuma (`markus`), geheimes `ntfy`-Topic
  - **Stacks:** Home Assistant (Admin + Backup-Encryption-Key), Paperless-ngx (Admin, `PAPERLESS_SECRET_KEY`, GMX-Passwort, Samba-User `markus`), Immich (Admin, `DB_PASSWORD`, `IMMICH_API_KEY`), Jellyfin, Audiobookshelf, Pi-hole
- [ ] **Break-Glass / Notfall-Zugang absichern:** 1Password **Emergency Kit** + Offline-Zugriff für den Notfall (Verlust von Mac/iPhone oder Ausfall des Heimnetzes) sicher hinterlegen
- [ ] **Entscheidung Passwort-Architektur:** **1Password** bewusst als externen Master behalten *(erreichbar, auch wenn `pve1` komplett offline ist)* – optional prüfen, ob zusätzlich ein lokaler **Vaultwarden**-Container (nur als sekundärer Speicher) überhaupt gewünscht ist

---

## 11. HTTPS-Zertifikate & Reverse Proxy für die Dienste
> Ziel: Verschlüsselte HTTPS-Verbindungen ohne Browser-/App-Zertifikatswarnungen und saubere Hostnamen statt IP+Port (für Proxmox, Home Assistant, Paperless, Immich, Jellyfin, Audiobookshelf, Beszel, Uptime Kuma).

- [ ] **Konzept festlegen:** **Reverse Proxy** (Empfehlung: **Caddy** oder **Nginx Proxy Manager** in eigenem LXC) mit **Let's Encrypt via DNS-01-Challenge** über eigene Domain *(liefert echte, gültige HTTPS-Zertifikate komplett **ohne** offene Ports `80`/`443` im Router!)*
- [ ] **Lokales DNS (Split-DNS):** Nach Migration von **Pi-hole (`LXC 104`)** lokale DNS-Einträge auf den Reverse Proxy anlegen (z. B. `immich.<domain>`, `paperless.<domain>`, `ha.<domain>`, `jellyfin.<domain>`, `abs.<domain>`, `pve.<domain>`)
- [ ] **Zertifikate & Auto-Renewal einrichten:** Automatische Erneuerung konfigurieren (inkl. Proxmox-Web-UI `pve1:8006` via ACME/DNS-01 oder Proxy) und auf Mac, iPhone & iPad ohne Zertifikatswarnung verifizieren
- [ ] **Mobile-Apps & Integrationen umstellen:** Immich-App, Home-Assistant-App, Audiobookshelf-App und Uptime-Kuma-Monitore auf die neuen HTTPS-URLs umstellen

---

## 12. Absicherung & Kontrolle der Fritz!Box (Erreichbarkeit von außen)
> Ziel: Minimale Angriffsfläche nach außen – keine unnötigen offenen Ports, sicherer Fernzugriff bevorzugt per WireGuard-VPN.

- [ ] **Fritz!Box-Sicherheits-Audit durchführen:**
  - *Internet → Freigaben → Portfreigaben:* Alle bestehenden **IPv4- und IPv6-Portfreigaben** prüfen und nicht mehr benötigte Regeln (z. B. alte Raspi-Freigaben) entfernen
  - **Selbstständige Portfreigaben (UPnP / PCP)** für alle Geräte deaktivieren; prüfen, dass kein **Exposed Host** aktiv ist
  - *Internet → Freigaben → FRITZ!Box-Dienste* & **MyFRITZ!**: Prüfen, was von außen erreichbar ist; nur zwingend Nötiges aktiv lassen
  - Fritz!OS-Updates, starke Benutzerpasswörter & 2FA-Bestätigung in der Fritz!Box prüfen
- [ ] **Sicheren Fernzugriff per WireGuard-VPN einrichten / prüfen:**
  - **WireGuard-VPN** direkt in der Fritz!Box für iPhone, iPad & MacBook einrichten *(sicherer Zugriff auf alle Homelab-Dienste ohne offene Ports!)*
  - **VPN On-Demand** in der iOS WireGuard-App testen (schaltet sich außerhalb des Heim-WLANs automatisch ein)
- [ ] **Ausnahmen sauber trennen:** Falls ein einzelner Dienst künftig ohne VPN erreichbar sein soll (z. B. geteilte Immich-Alben), niemals direkt per Port-Forwarding freigeben, sondern nur über abgesicherten Reverse Proxy / Tunnel + starke Passwörter / 2FA
