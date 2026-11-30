# Adventskalender (info-beamer hosted package)

Zeigt pro Adventstag (1.–24. Dezember) ein eigenes Video oder Bild.
Außerhalb des Zeitraums oder für Tage ohne Türchen läuft das Fallback.

## Einrichtung

1. Videos hochladen (Assets), z. B. `tuer-01.mp4` … `tuer-24.mp4`
   (H.264, 1920×1080, 25/30 fps).
2. Setup aus diesem Package anlegen.
3. Unter "Türchen" pro Tag einen Eintrag: Tag wählen, Video wählen.
4. Zeitzone prüfen (Default: Europe/Berlin). Neues Türchen öffnet um 00:00.
5. Testen: "Testmodus" auf einen Tag stellen, prüfen, danach wieder auf **Aus**.

Videos laufen in Endlosschleife, solange der Tag aktiv ist.

## Funktionsweise

- `service` (Python) berechnet das lokale Datum per pytz und schickt es alle
  5 s an `node.lua` (Lua kennt keine Zeitzonen).
- `node.lua` wählt das passende Asset und lädt es nur bei Wechsel neu.
- Ohne gültige Systemzeit (kein NTP) wird das Fallback gezeigt.

`hosted.py` stammt aus https://github.com/info-beamer/package-sdk (BSD-2-Clause).

## Import

[![Import](https://cdn.infobeamer.com/s/img/import.png)](https://info-beamer.com/use?url=https://github.com/saerdnaer/package-adventskalender)
