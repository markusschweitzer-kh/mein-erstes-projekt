# Changelog – Skill `sort-nas`

Alle relevanten Änderungen am Skill `~/.gemini/config/skills/sort-nas/SKILL.md` und den zugehörigen Skripten werden hier dokumentiert.

---

## [1.1.0] – 2026-12-09
### Hinzugefügt
- **Video- & Untertitel-Dateinamen-Bereinigung (`scripts/clean_video_names.py`):**
  - Wiederverwendbares CLI-Skript mit `--dry-run` und `--apply` zum Entfernen von Scene-/Release-Tags (`german.dl.720p.web.h264-wvf`, `bluray`, `x264`, `ac3`, `oyhd` usw.) und MediathekView-Nummern (`-1689684282`).
  - Episoden-Schutz: Release-Tags werden erst *nach* `SxxExx` abgeschnitten (`exc-oath-sd-s01e01` bleibt erhalten); MediathekView `_(S01_E10)` wird sauber in `Show - S01E10 - Titel` umgewandelt.
  - Auflösung kryptischer Scene-Präfixe (`pso-`, `dfd-`, `cihd-`, `vector-`, `w0rm.`, `kultfilme-`) über den übergeordneten Ordnernamen.
  - Erhalt von `.forced`-Tags bei `.idx`/`.sub`/`.srt`-Untertiteln sowie automatischer Kollisionsschutz.
- **Musik & MP3-ID3-Tag-Audits (`mutagen`):**
  - Regeln für schnelle parallele SMB-Tag-Scans (`ThreadPoolExecutor`) und Sampler-Konventionen (`TPE2 = Various Artists`, einheitliche `TALB`-Tags).
- **Git-Dokumentation & Pflegepflicht:**
  - `README.md` und `CHANGES.md` unter `/Users/markusschweitzer/Documents/git-markus/sort-nas/` angelegt und verpflichtende Update-Regel in `SKILL.md` verankert.

### Geändert
- `SKILL.md`-Frontmatter (`description`) um Video-Dateinamen-Bereinigung und `mutagen`-MP3-Tag-Audits erweitert.

---

## [1.0.0] – 2026-12-04
### Hinzugefügt
- Erstversion des globalen Skills `sort-nas` unter `~/.gemini/config/skills/sort-nas/SKILL.md`.
- Wiederverwendbares Read-Only-Scan-Skript `scripts/nas_scan.py`.
- Dokumentierte Sicherheitsregeln (`_ALT_ZUM_PRUEFEN`-Quarantäne, geschützte Ordner, bytegenaue Verifizierung bei lokalen Imports).
- macOS/SMB-Praxisleitfaden (`unar`/`lsar`, NFC/NFD-Handling, `shutil.copyfile`, 2-Step-Rename, SMB-sichere Zeichen, Python-3.9-Kompatibilität).
- Etablierte NAS-Zielstrukturen für `/Volumes/Multimedia/HB`, `/Volumes/Multimedia/FILM` und `/Volumes/Multimedia/ebook` (inkl. EPUB-Metadaten-Auslesen, EPUB-Reparatur und Format-Priorität `.epub`).
