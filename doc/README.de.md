# CleverTanken

Lua-Plugin für Neutrino zur Anzeige aktueller Kraftstoffpreise von Tankstellen in der Umgebung.

## Funktionen
- Diesel, Super E5 und Super E10; Sortierung nach Preis, bei Gleichstand nach Entfernung
- Standortsuche über deutsche Postleitzahl mit Ortsauswahl
- Plausibilitätsprüfung der Koordinaten; OpenStreetMap Nominatim als Fallback bei fehlerhaften Daten von Zippopotam.us
- **Bis zu fünf Standort-Favoriten** speichern, auswählen und löschen, ohne die PLZ erneut einzugeben
- Einstellbarer Suchradius (1–25 km), Tankstellendetails, Entfernung und Öffnungsstatus
- Preisentwicklung gegenüber dem Vortag (Messwert zur ähnlichen Uhrzeit, ±1 Stunde); `v` = gesunken, `^` = gestiegen, `=` = unverändert. Ohne Vergleichswert bleibt die Trendanzeige leer.
- 5-Minuten-Cache pro Suchkonfiguration und globaler Mindestabstand von 60 Sekunden zwischen API-Abfragen
- Filter für Tankstellennamen, die mit eigenständigem `TS` beginnen
- OSD für 720p und 1080p

## Voraussetzungen
Neutrino mit Lua, `cjson`, `curl` und CA-Zertifikat unter `/etc/ssl/certs/ca-certificates.crt`.
Für echte Kraftstoffpreise wird ein **eigener Tankerkönig-API-Key** benötigt.

## Installation
Images bauen das Plugin über das Rezept in der Schicht meta-neutrino. Von Hand:

```bash
make install DESTDIR=$PWD/dist
```

Das legt `clevertanken.lua`, `clevertanken.cfg` und den Ordner `clevertanken/` mit der Datei `VERSION` nach `dist/usr/share/tuxbox/neutrino/luaplugins/` und verlinkt sie aus `dist/usr/share/tuxbox/neutrino/plugins/`. `PREFIX`, `PLUGIN_SUBDIR` und `LUAPLUGIN_SUBDIR` setzen andere Pfade; sind beide Unterordner gleich, wird einmal installiert und nichts verlinkt. Mit `CONFIGDIR=<Verzeichnis>` kommt die Beispielkonfiguration `plugin/clevertanken.conf` dorthin; eine vorhandene Konfiguration bleibt unangetastet. `make check` lässt luajit das Plugin einlesen. Die Version steht nur in `plugin/clevertanken/VERSION`; das Plugin zeigt sie im Fenstertitel.

Die Konfiguration liegt im Konfigurationsverzeichnis von Neutrino (`DIR.CONFIGDIR`, je nach Image z. B. `/var/tuxbox/config` oder `/etc/neutrino/config`), unten kurz `<config>`.

1. **Nur bei Neuinstallation:** In `<config>/clevertanken.conf` den Demo-Schlüssel durch den eigenen API-Key ersetzen. Fehlt die Datei, `plugin/clevertanken.conf` dorthin kopieren.
2. **Bei Updates:** Die vorhandene `<config>/clevertanken.conf` **nicht überschreiben**. Die Favoriten bleiben in ihrer separaten Datei erhalten.
3. Plugin starten; über BLAU → Einstellungen → OK den Standort per PLZ auswählen.

## Bedienung
**Hauptansicht:** ROT schließen, GRÜN aktualisieren, GELB Kraftstoff wechseln, BLAU Einstellungen; AUF/AB Tankstelle auswählen, OK Details, LINKS/RECHTS Seitenwechsel.

**Einstellungen:** OK PLZ-Suche, GRÜN/GELB Suchradius ändern, BLAU Favoriten öffnen, ROT zurück.

**Favoriten:** GRÜN aktuellen Standort speichern (maximal fünf; keine doppelten Standorte), AUF/AB auswählen, OK übernehmen, GELB zweimal löschen, ROT zurück. Der aktive Standort wird gekennzeichnet.

Die Favoriten werden in `<config>/clevertanken_favorites.json` gespeichert; diese Datei enthält keinen API-Key und darf beim Update nicht überschrieben werden.

## Datenschutz und Repository
**Nie** persönliche Konfigurationen oder Laufzeitdateien committen: `clevertanken.conf`, `clevertanken_favorites.json`, `clevertanken_cache.json`, `clevertanken_history.tsv`.
Der Cache-Schlüssel enthält den API-Key. API-Anfragen enthalten den Key in der URL; daher Logs und Debug-Ausgaben vorsichtig behandeln.
Die mitgelieferte Beispielkonfiguration enthält ausschließlich einen öffentlichen Demo-Schlüssel, der keine echten Preise liefert.

## Datenquellen und Lizenzen
- Kraftstoffpreise: Tankerkönig – https://creativecommons.tankerkoenig.de/ (Datenlizenz **CC BY 4.0**). Die Quellenangabe wird im Plugin angezeigt.
- Postleitzahl-/Ortskoordinaten: Zippopotam.us – https://www.zippopotam.us/.
- Fallback für Standortkoordinaten: OpenStreetMap Nominatim – https://nominatim.org/; Daten © OpenStreetMap-Mitwirkende (**ODbL**). Nutzungsrichtlinie: https://operations.osmfoundation.org/policies/nominatim/. Keine automatisierten Massenabfragen; Nutzungsbedingungen und Attribution beachten.

**Softwarelizenz:** GNU General Public License Version 3 (**GPL-3.0-only**). Der vollständige Text steht in `LICENSE`. Die Softwarelizenz ersetzt nicht die separaten Lizenzen der verwendeten Daten und Dienste.

## Teststand und Hinweise
Die Hauptansicht, Einstellungen und Favoritenverwaltung wurden auf Neutrino Box 1 mit 720p und 1080p anhand von Screenshots geprüft. Speichern, Wechseln und Löschen von Favoriten einschließlich des aktiven Standorts wurden getestet. Tests auf weiteren Boxen und Rückmeldungen sind willkommen.

Bei zuvor gespeicherten fehlerhaften Standortkoordinaten den Standort unter Einstellungen über die PLZ-Suche erneut auswählen.

