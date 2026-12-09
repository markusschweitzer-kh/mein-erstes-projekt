# Skill-Dokumentation: `sort-nas`

Der globale Antigravity-Skill **`sort-nas`** bündelt alle bewährten Regeln, Sicherheitsmechanismen, Zielstrukturen und Hilfsskripte zum Prüfen, Entpacken, Deduplizieren, Umbenennen und Strukturieren von Medienbibliotheken auf dem gemounteten NAS (`/Volumes/Multimedia`) sowie zum Import lokaler Downloads (`~/Downloads/Hörbücher`, `~/Downloads/mediathek`).

---

## Speicherorte

| Bestandteil | Pfad |
| :--- | :--- |
| **Skill-Definition** | `~/.gemini/config/skills/sort-nas/SKILL.md` |
| **Scan-Skript (Read-Only)** | `~/.gemini/config/skills/sort-nas/scripts/nas_scan.py` |
| **Video-/Untertitel-Cleaner** | `~/.gemini/config/skills/sort-nas/scripts/clean_video_names.py` |
| **Diese Dokumentation (Git)** | `/Users/markusschweitzer/Documents/git-markus/sort-nas/README.md` |
| **Änderungsprotokoll (Git)** | `/Users/markusschweitzer/Documents/git-markus/sort-nas/CHANGES.md` |

> **Pflege-Regel:** Bei jeder Änderung an `SKILL.md` oder den Skripten unter `scripts/` müssen sowohl `README.md` als auch `CHANGES.md` in diesem Git-Repository aktualisiert werden.

---

## Voraussetzungen auf dem Mac

- **NAS-Mount:** `/Volumes/Multimedia` per SMB eingebunden
- **Archiv-Entpacker:** `unar` / `lsar` via Homebrew (`/opt/homebrew/bin/unar`) – unterstützt RAR4, RAR5, Multi-Part `.r00`/`.r01`, ZIP und 7z
- **MP3-ID3-Tags:** Python-Paket `mutagen` (`pip3 install --user mutagen`)
- **Python:** macOS System-`python3` (Python 3.9+ kompatibel)

---

## Kern-Sicherheitsregeln

1. **Read-Only-Scan & Dry-Run zuerst:** Keine Datei wird verschoben, umbenannt oder gelöscht, bevor eine Analyse bzw. Vorschau geprüft und freigegeben wurde.
2. **Quarantäne statt hartem Löschen:** Duplikate, Original-Archive (nach verifiziertem Entpacken), redundante E-Book-Formate, Sample-Videos und leere/Müll-Ordner werden sicher nach `<Zielordner>/_ALT_ZUM_PRUEFEN/` verschoben (`duplikate/`, `archive/`, `andere_formate/`, `samples/`, `muell/`).
3. **Geschützte Ordner (nicht ungefragt antasten):**
   - Private Familienvideos: `/Volumes/Multimedia/FILM/11-Hanna_lilly_video`
   - Sonderordner bei Hörbüchern: `###2024`, `-Sachbuch`, `-biogra`, `-gehört`
4. **Bytegenaue Prüfung bei lokalen Imports:** Lokale Dateien werden erst aufs NAS kopiert (`shutil.copyfile`), jede Datei auf exakte Bytegröße geprüft und erst danach lokal gelöscht.
5. **macOS-/SMB-Schutz:** NFC-Unicode-Normalisierung bei Umlauten, `try/except FileExistsError` bei `mkdir`, 2-Step-Rename bei reinen Groß-/Kleinschreibungs-Änderungen und Verzicht auf SMB-verbotene Zeichen (`?`, `:`, `<`, `>`, `"`, `|`, `*`).

---

## Zielstrukturen auf `/Volumes/Multimedia`

### 1. Hörbücher (`/Volumes/Multimedia/HB`)
- **`HB/HB/`:** Audiobookshelf-kompatibel als `Autor/Titel/` bzw. `Autor/Serie - Band - Titel/`
- **`HB/HB-KIDS/`:** Bekannte Kinder-Serien direkt auf oberster Ebene (`Die drei Fragezeichen`, `Die drei Fragezeichen Kids`, `Conni`, `Pumuckl`, `TKKG`, `Bibi Blocksberg`, `5 Freunde`, `Der kleine Drache Kokosnuss`), Einzeltitel unter `Vorname Nachname/Titel/`

### 2. Filme, Serien & Dokus (`/Volumes/Multimedia/FILM`)
- **`Serien/`:** `<Serienname>/Staffel XX/Serienname - S01E01 - Titel.ext`
- **`Filme/`:** Flache, sauber benannte Einzelfilme (`Titel (Jahr).ext`) sortiert in Jahresordner:
  `2025/`, `2024/`, `2023/`, `2022/`, `2021/`, `2020/`, `2015 - 2019/`, `Vor 2015/`, `Ohne Jahr/` sowie `Sammlungen/` (`Das Parfum`, `Die Bestatterin`, `Eberhofer`, `Halo Legends`, `Jussi Adler-Olsen`, `Tatort`)
- **Themen- & Franchise-Ordner:** `1-SIFI/`, `2-Action/`, `3-Musik/`, `5-Familie/`, `6-HDR/`, `8-007/` (`NN - Deutscher Titel (Jahr).ext`), `9-HarryPotter/`, `Dokus/`, `Yvette/`, `2026/`
- **Dateinamen-Bereinigung:** Entfernt Scene-/Release-Tags (`german.dl.720p.web.h264-wvf`, `bluray`, `x264`, `ac3`, `oyhd` usw.), MediathekView-IDs (`-1689684282`), löst kryptische Präfixe (`pso-`, `dfd-`, `cihd-`, `vector-`, `w0rm.`) über den Ordnernamen auf, erhält `.forced` bei Untertiteln und repariert fehlende Punkte vor `mp4`.

### 3. Musik & MP3-ID3-Tags (`/Volumes/Multimedia/Musik`)
- Paralleles Auslesen über SMB per `ThreadPoolExecutor` + `mutagen` (Stichprobe von bis zu 3 MP3s pro Ordner für schnelle Dry-Runs)
- Bei Samplern (`2-Sampler`): `Album Artist (TPE2)` = `Various Artists`, einheitliche `Album (TALB)`-Tags pro Ordner, fehlende ID3-Header und Tracknummern aus Ordner-/Dateinamen ergänzen

### 4. E-Books (`/Volumes/Multimedia/ebook`)
- **`Sammlung/`:** `<A-Z>/<Vorname Nachname>/<Titel>.<ext>` (vereinheitlichtes `Vorname Nachname`, umgedrehtes `Nachname, Vorname`)
- **`00--Kids/`:** `<Serie oder Vorname Nachname>/<Titel>.<ext>`
- **Format-Priorität:** `.epub` > `.azw3`/`.azw` > `.mobi` > `.pdf` > `.cbz`/`.cbr` > sonstige (Bücher, die es *nur* als `.pdf`/`.mobi` gibt, bleiben erhalten)
- **EPUB-Intelligenz:** Auslesen von `<dc:creator>` & `<dc:title>` aus `content.opf` bei ISBN-Dateien; automatisches Wiederverpacken versehentlich entpackter EPUB-Ordner (`OEBPS/`, `META-INF/`, `mimetype`)
- **Hygiene:** Redundante Autorennamen im Dateinamen entfernen, `[kinder]`/`[ebook]`/`[german]`/Calibre-`(ID)` streichen (`[english]` → `(EN)`)

---

## Nutzung der Hilfsskripte

### 1. Read-Only Bestandsaufnahme (`nas_scan.py`)
```bash
python3 ~/.gemini/config/skills/sort-nas/scripts/nas_scan.py "/Volumes/Multimedia/FILM/2026"
```
Gibt Ordner-/Dateizahlen, Gesamtgröße, Dateiendungen, Archive, leere Ordner, kaputte `mp4`-Endungen und Duplikat-Kandidaten aus.

### 2. Video- & Untertitel-Dateinamen bereinigen (`clean_video_names.py`)
Zuerst immer im Dry-Run prüfen:
```bash
python3 ~/.gemini/config/skills/sort-nas/scripts/clean_video_names.py "/Volumes/Multimedia/FILM/Serien" --dry-run
```
Nach Prüfung der Vorschau anwenden:
```bash
python3 ~/.gemini/config/skills/sort-nas/scripts/clean_video_names.py "/Volumes/Multimedia/FILM/Serien" --apply
```
Kollisionen werden automatisch erkannt und sicher übersprungen.
