# Subprojekt: PDF-Zeitschriften-Server für iPad (Proxmox + NAS)

> **Status:** Planung / Konzeption  
> **Übergeordnetes Projekt:** [`../CONTEXT.md`](../CONTEXT.md) · **Aufgabenliste:** [`../TODO.md`](../TODO.md)

Ziel dieses Subprojekts ist es, eine Sammlung von **PDF-Zeitschriften** zentral (auf dem NAS / über den Proxmox-Server `pve1`) zu lagern und komfortabel auf dem **iPad** zu lesen – idealerweise mit Cover-Übersicht, Lesefortschritt, flüssigem Blättern bei großen Dateien (50–300 MB), Doppelseiten-Ansicht und Offline-Verfügbarkeit für unterwegs.

---

## 1. Grundlegende Ansätze für zentrale PDFs mit iPad-Zugriff

Entscheidend ist weniger der reine Speicherort auf dem Server, sondern **wie das iPad auf die PDFs zugreift** (nur lesen vs. markieren/annotieren, dauerhaft offline vs. nur im WLAN/VPN, Volltextsuche vs. Ordnerstruktur).

### 1.1 Direkter Zugriff per SMB / Netzfreigabe (iPad „Dateien“-App)
- **Prinzip:** PDFs liegen in einem Ordner auf dem Server (SMB-Freigabe); das iPad verbindet sich über die native Dateien-App (*Mit Server verbinden*).
- **Stärken:** Kein zusätzlicher Dienst nötig, einfache Ordnerstruktur, schnelle Vorschau direkt in der Dateien-App.
- **Grenzen:** Schwach bei sehr großen PDF-Mengen mit Volltextsuche; beim Markieren/Bearbeiten großer PDFs über Netzfreigaben kann es zu Konflikten oder Verzögerungen kommen. Außerhalb des Heimnetzes ist ein VPN erforderlich.

### 1.2 Dokumenten- oder Medien-/Bibliotheks-Server
- **Dokumentenverwaltung (z. B. Paperless-ngx):** Ideal zum Durchsuchen, Taggen und Archivieren von Dokumenten/Briefen – aber weniger auf komfortables, längeres Lesen von Zeitschriften oder Fachbüchern ausgelegt.
- **WebDAV / Nextcloud / OwnCloud:** Bietet Ordnerstruktur, Versionierung/Sync und Weboberfläche; lässt sich in die iPad-Dateien-App oder PDF-Apps einbinden.

### 1.3 Dedizierte iPad-PDF-App mit Server-Anbindung
- Für aktives Lesen, Markieren oder Nachschlagen (z. B. **PDF Expert**, **Documents by Readdle**, **GoodNotes**, **Notability**).
- Viele Apps unterstützen SMB/WebDAV oder Sync-Ordner direkt.
- **Praxis-Tipp:** Für flüssiges Blättern und sauberes Speichern ist es meist besser, PDFs lokal in der App zu öffnen/herunterzuladen statt dauerhaft direkt über eine latenzbehaftete Netzwerkdatei zu arbeiten.

### 1.4 Allgemeine Praxis-Punkte bei vielen PDFs
- **Dateigröße & OCR:** Gescannte PDFs ohne Texterkennung sind groß und nicht durchsuchbar; OCR beschleunigt die Suche deutlich.
- **Offline-Verfügbarkeit:** Unterwegs (ohne stabiles VPN/Mobilfunk) sollten wichtige Ordner oder Favoriten offline auf dem iPad liegen.
- **Struktur vs. Suche:** Bei hunderten/tausenden PDFs sparen einheitliche Dateinamen (z. B. `YYYY-MM-DD_Thema_Quelle.pdf`) oder ein Index/Server enorm Zeit.

---

## 2. Besondere Anforderungen bei PDF-Zeitschriften

Bei Zeitschriften steht nicht die Aktenverwaltung im Vordergrund, sondern eine **„Zeitschriftenkiosk“-Bibliothek** mit:
- **Cover-Übersicht** und Gruppierung nach Zeitschrift / Jahrgang
- **Lesefortschritt** (gemerkte Seite)
- **Flüssigem Blättern** trotz großer Dateien (oft `50–300 MB` mit hochauflösenden Doppelseiten)
- **Doppelseiten-Ansicht** im Querformat mit **separatem Deckblatt**, damit Doppelseiten-Layouts nicht auseinandergerissen werden
- **Einfachem Offline-Download** einzelner Ausgaben vor Reisen (Urlaub/Zug) oder Zugriff per **WireGuard-VPN** nach Hause

### Lösungswege im Überblick
1. **Dedizierter Magazin-/Comic-/E-Book-Server (am komfortabelsten):**
   - **Komga** (sehr beliebt für PDFs, Comics & Zeitschriften; ressourcenschonend per Docker/LXC, behält Ordnerstruktur bei, Cover, Lesestatus, Web-Reader & OPDS)
   - **Kavita** (ähnlich wie Komga, modernerer Web-Reader, Sammlungen/Leselisten, OPDS & PWA)
   - **Calibre-Web** (gut für E-Books/Metadaten, für reine Zeitschriften-Serien sind Komga oder Kavita in der Praxis meist angenehmer und schneller)
2. **Pragmatische Lösung ohne Extra-Serverdienst:**
   - **SMB-Freigabe** (`Magazinname/Jahr/Ausgabe.pdf`) + **Documents by Readdle** (kostenlos) oder **PDF Expert** auf dem iPad.
   - Vorteil gegenüber Apples Dateien-App: zuverlässigere Bedienung bei `150+ MB`-Dateien, Cover-Thumbnails, schneller lokaler Download zum Lesen und anschließendes Löschen vom iPad.

---

## 3. Optionen auf dem Proxmox-Server (`pve1`)

Auf Proxmox können die Dienste wahlweise als schlanker **LXC-Container** oder in einer **Docker-VM / Docker-LXC** betrieben werden. Die Zeitschriften-Ordner werden per **Bind Mount** (LXC) oder **NFS/SMB-Mount** eingebunden.

### Option A: Komga *(Empfehlung für „Zeitschriften-Kiosk“-Optik)*
- **Proxmox-Betrieb:** Docker-Container oder Proxmox Community Script (LXC); ca. `1–2 GB RAM`.
- **iPad-Nutzung:**
  - *Variante 1 (kostenlos, ohne Extra-App):* In Safari öffnen → *Teilen → Zum Home-Bildschirm* (PWA mit Cover-Übersicht, Lesefortschritt, Doppelseiten-Ansicht).
  - *Variante 2 (mit iPad-App & echtem Offline-Modus):* Reader-App wie **Panels** oder **YACReader** (per API/OPDS) anbinden und einzelne Ausgaben mit einem Tipp lokal aufs iPad laden.

### Option B: Kavita *(Moderne Alternative mit starker Web-App)*
- **Proxmox-Betrieb:** Sehr leichtgewichtig per Docker oder LXC (`~512 MB – 1 GB RAM`).
- **iPad-Nutzung:** Direkt in Safari als Web-App (PWA) oder über OPDS-fähige Apps (**Panels**, **Chunky**, **KyBook 3**).

### Option C: Samba / SMB-Fileserver-LXC *(Minimalistisch)*
- **Proxmox-Betrieb:** Winziger Debian-/Alpine-LXC mit Samba (oder bestehende NAS-Freigabe direkt nutzen).
- **iPad-Nutzung:** Einmal per SMB in **Documents by Readdle** oder **PDF Expert** einbinden, Ausgaben bei Bedarf lokal herunterladen und nach dem Lesen wieder löschen.

### Vergleich: Magazin-Server vs. SMB-Lösung

| Kriterium | Komga / Kavita | SMB + Documents / PDF Expert |
| :--- | :--- | :--- |
| **Optik & Komfort** | Digitaler Zeitschriftenkiosk (Cover, Serien, „Weiterlesen“) | Klassische Ordnerstruktur |
| **Einrichtung auf Proxmox** | ~10–15 Minuten (Docker oder LXC) | ~5 Minuten (bei bestehendem SMB: 0 Minuten) |
| **Lesen auf dem iPad** | Sehr gut im Browser (PWA) oder per Reader-App (inkl. Offline-Download) | Sehr flüssig lokal in der App, Doppelseiten-Ansicht top |
| **Wartung** | Automatischer Scan neuer PDFs im Ordner | Keine |

---

## 4. Detailvergleich: Komga vs. Kavita

Beide sind kostenlose Open-Source-Server (Docker/LXC, Cover-Thumbnails, Lesefortschritt, OPDS, Web-Reader), unterscheiden sich aber deutlich in Philosophie und PDF-Handling:

### 4.1 Kernphilosophie & Bibliotheksstruktur
- **Komga (ordnerbasiert):**
  - Respektiert die bestehende Ordnerstruktur auf dem NAS 1:1 (`Magazin/Jahr/Ausgabe.pdf`). Jeder Ordner mit Dateien wird automatisch eine „Serie“.
  - Sehr sauber und vorhersehbar ohne Nachpflege von Metadaten.
- **Kavita (metadaten- & tagbasiert):**
  - Ähnlich wie Plex/Jellyfin für Bücher/Magazine; parst Datei- und Ordnernamen nach Serien/Bänden/Kapiteln und setzt stark auf Tags, Sammlungen und Leselisten.
  - *Eigenheit bei Zeitschriften:* Da Kavita stark auf Manga/Comics (`Vol. 01 Ch. 02`) optimiert ist, können Zeitschriften mit Datums- oder Ausgabennummern (z. B. `c't 2026-14.pdf`, `Ausgabe 05-2026.pdf`) ohne saubere Benennung oder Metadaten-Anpassung teils ungünstig gruppiert werden.

### 4.2 PDF-Handling & Leseerlebnis auf dem iPad
- **Komga:**
  - Rendert PDF-Seiten serverseitig on-the-fly als hochauflösende Bilder für den Web-Reader (oder liefert das Original-PDF per OPDS/API an Apps wie Panels).
  - **Vorteil:** Sehr schneller Seitenwechsel im Browser auch bei `200 MB`-PDFs (iPad muss nicht das gesamte PDF vorab laden/parsen); starke Doppelseiten-Ansicht mit separatem Deckblatt.
  - **Nachteil:** Im Web-Reader kein Text markier-/kopierbar (Original-PDF lässt sich aber jederzeit mit einem Klick laden).
- **Kavita:**
  - Nutzt einen eingebauten nativen PDF-Viewer im Browser (**PDF.js**).
  - **Vorteil:** Vektorscharfer Text beim Hineinzoomen in kleine Zeitschriftenschrift, Textauswahl und PDF-interne Suche direkt im Web-Reader sowie schöne Themes (Hell/Dunkel/Sepia).
  - **Nachteil:** Sehr große, bildlastige Zeitschriften (`150–300 MB`) können in Safari auf dem iPad beim initialen Laden etwas schwerfälliger wirken als Komgas seitenweises Streaming.

### 4.3 Ökosystem & iPad-Apps
- **Komga:** Breitere Drittanbieter-Unterstützung (**Panels**, **Chunky**, **YACReader**, Mihon/Tachiyomi-Forks) inkl. direkter Komga-API und sauberem Offline-Download + Lesefortschritt-Sync.
- **Kavita:** Stärkere eigene Web-App (PWA) mit anpassbaren Leseprofilen; unterstützt ebenfalls OPDS (z. B. **Panels**, **KyBook 3**).

### 4.4 Technischer Footprint auf Proxmox
- **Komga:** Java / Kotlin (Spring Boot) – benötigt ca. `1–2 GB RAM` (insbesondere beim Generieren von Thumbnails großer PDFs).
- **Kavita:** .NET (C#) – im Leerlauf etwas sparsamer (`~512 MB – 1 GB RAM`), sehr reaktionsschnelle Oberfläche.

### Kompakte Übersicht

| Kriterium | Komga | Kavita |
| :--- | :--- | :--- |
| **Ordnerstruktur** | 1:1-Spiegel der NAS-Ordner (kein Aufwand) | Basiert stärker auf Dateinamen-Parsing & Metadaten |
| **Zeitschriften-Dateinamen** | Kommt problemlos mit Datum/Ausgabennummern klar | Benötigt teils saubere Benennungsregeln |
| **PDF-Zoom & Text** | Server rendert Seiten als Bilder (schnell, kein Text-Copy) | Natives PDF-Rendering (scharfer Text, durchsuchbar) |
| **iPad-App-Support** | Beste Integration (z. B. **Panels**) | Beste eigenständige Web-UI / PWA |
| **RAM-Bedarf (Proxmox)** | `~1–2 GB` | `~512 MB – 1 GB` |

### Entscheidungshilfe
- **Komga wählen**, wenn die Zeitschriften bereits sauber in Ordnern auf dem NAS liegen (`Magazin/Jahr/Ausgabe.pdf`), keine Metadaten-Pflege gewünscht ist und gerne eine dedizierte iPad-App wie **Panels** für Offline-Downloads genutzt wird.
- **Kavita wählen**, wenn direkt in Safari (PWA) mit gestochen scharfem Vektor-Textzoom und PDF-Textsuche gelesen werden soll und Sammlungen/Leselisten wichtig sind.

---

## 5. NAS-Anbindung & Verhalten bei Offline-NAS

Wenn die PDFs auf einem separaten NAS liegen und in Proxmox/LXC eingebunden sind, passiert bei einem Offline-NAS (Neustart, Stromausfall, Wartung, Schlafmodus) typischerweise Folgendes:

### 5.1 Auf Proxmox / LXC / Container
- **Mount „hängt“ (SMB/CIFS oder `hard`-NFS):** Prozesse, die auf den Ordner zugreifen (Scan, Öffnen einer Ausgabe, Verzeichnislisting), blockieren bis zum Timeout oder bis das NAS zurück ist.
- **Bind Mount auf Proxmox:** Ist das NAS am Host gemountet und per Bind Mount in den LXC gereicht, liefert der Pfad im Container entweder `Input/output error` / `No such host` oder hängt kurz.
- **Kein Systemabsturz:** Solange das Betriebssystem des LXC/der VM lokal auf Proxmox liegt, stürzt der Container nicht ab. *(Hinweis: Beim Container-Start kann ein fehlender Host-Bind-Mount zu einer Startmeldung führen.)*

### 5.2 Auf dem iPad
- **Lokal heruntergeladene / gecachte Ausgaben:** Funktionieren problemlos weiter.
- **Nicht geladene Ausgaben / Direktzugriff:**
  - SMB/Ordner-App: Fehlermeldung (*Server nicht verfügbar* / *Verbindung fehlgeschlagen*) oder endloses Laden.
  - Komga/Kavita: Oberfläche lädt ggf. noch aus dem Cache, das Öffnen nicht gecachter Ausgaben oder Bibliotheks-Updates schlagen fehl.

### 5.3 Sobald das NAS wieder online ist
- Die meisten Clients und Mounts fangen sich automatisch.
- Falls ein laufender Dienst (Komga/Kavita) in einen Hänger gelaufen ist, hilft ein kurzer Neustart des Containers/Dienstes, damit der Ordner-Watcher wieder sauber greift.
- **Kein Datenverlust:** Solange kein Schreibvorgang abgebrochen wurde, bleiben alle PDFs auf dem NAS unversehrt.

### 5.4 Tipps für robusten Betrieb
- **NFS-Mount-Optionen:** Für reine Lese-Bibliotheken (PDF-Zeitschriften) eher `soft` (mit vernünftigem `timeo`) abwägen statt dauerhaft blockierendem `hard`-Mount.
- **Offline-Puffer:** Ausgaben für Zug/Urlaub oder bei schlafendem NAS vorab kurz lokal auf dem iPad cachen/herunterladen.
- **iPad-Einstellung:** Im Querformat im jeweiligen Reader **„Doppelseiten“ + „Deckblatt separat“** aktivieren.

---

## 6. Offene Entscheidungen & nächste Schritte

- [ ] **Tool-Auswahl treffen:** **Komga** *(Ordnerstruktur 1:1 + Panels-App)* vs. **Kavita** *(starke Safari-PWA + Vektor-PDF/Suche)* vs. reines **SMB + Documents/PDF Expert**
- [ ] **Speicherort & NAS-Anbindung klären:** NAS per **NFS (`soft`)** oder **SMB/CIFS** an `pve1` anbinden *(oder ausgewählte Zeitschriften lokal/USB ablegen)*
- [ ] **Container-Planung auf `pve1`:** Entscheidung ob eigener LXC (z. B. `LXC 109` / `LXC 110`, `1–2 GB` RAM nach RAM-Upgrade bzw. `512–1024 MB` für Kavita) und Deployment per Docker Compose (`compose/<tool>/docker-compose.yml`)
- [ ] **iPad-Client einrichten:** Safari-PWA oder **Panels** / **Documents** testen (inkl. Doppelseiten-Ansicht + Offline-Download)
- [ ] **Unterwegs-Zugriff (optional):** WireGuard-VPN auf Router oder Proxmox für spontanes Nachladen unterwegs
