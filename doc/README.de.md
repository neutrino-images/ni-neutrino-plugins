# Replay

Lua-Plugin für Neutrino, das die Sendung des gerade laufenden Senders
noch einmal von vorn abspielt. Es nimmt dafür nichts auf: Es nutzt den
Internet-Stream des Senders (MPEG-DASH), der ein Stück in die
Vergangenheit reicht, und startet ihn so viele Minuten zurück, wie die
aktuelle Sendung schon läuft. Wie weit ein Stream zurückreicht, hängt
vom Sender ab.

Das Plugin erscheint im Multimedia-Menü von Neutrino als „Replay“. Seine
Texte sind nur deutsch.

## Sender

Das Plugin kennt die Streams dieser Sender, und zwar unter dem Namen,
den der Sender in der Kanalliste hat (ein „ HD“ am Ende wird ignoriert):

3sat, ARD alpha, arte, BR Fernsehen Nord, BR Fernsehen Süd, Das Erste,
hr-fernsehen, KiKA, MDR Sachsen, MDR S-Anhalt, MDR Thüringen, NDR FS HH,
NDR FS MV, NDR FS NDS, NDR FS SH, ONE, phoenix, Radio Bremen, rbb Berlin,
rbb Brandenburg, SR Fernsehen, SWR BW, SWR RP, tagesschau24, WDR in
seinen Regionalfassungen (Aachen, Bielefeld, Bonn, Dortmund, Duisburg,
Düsseldorf, Essen, Köln, Münster, Siegen, Wuppertal), ZDF, ZDFinfo und
ZDFneo.

Auf jedem anderen Sender meldet das Plugin, dass Replay nicht verfügbar
ist.

## Tasten

Während das Replay läuft, gelten die Tasten des Movieplayers von
Neutrino. Zusätzlich:

- Links (oder die Taste für „Schnellzap runter“) öffnet eine Liste zum
  Springen: 1, 5, 10 oder 25 Minuten zurück oder an den ältesten Punkt,
  den der Stream vorhält, 1, 5, 10 oder 25 Minuten vor oder `0` für die
  Live-Position.
- Rechts (oder die Taste für „Schnellzap hoch“) und Stopp beenden das
  Replay.

Der Titel des Players zeigt, wie viele Minuten das Replay zurückliegt
und wie viele Minuten der Stream vorhält.

## Voraussetzungen

- Neutrino mit Lua und einem Player, der MPEG-DASH abspielt
- Internetzugang
- das Plugin `msgbox`, das die Sprungliste zeichnet
- der Webserver von Neutrino auf Port 80 der Box, von der Box selbst
  ohne Anmeldung erreichbar: Das Plugin fragt dort den laufenden Sender
  und die Sendung ab (`/control/getchannelinfo`)

## Inhalt

- `plugin/replay-lua.lua` – das Plugin
- `plugin/replay-lua.cfg` – die Plugin-Beschreibung
- `plugin/replay-lua_hint.png` – das Hinweis-Icon
- `plugin/replay-lua/VERSION` – die Version der Veröffentlichungen
  dieses Repositorys. Die Zeile „Version“ im Kopf des Plugins ist die
  eigene Zählung des Autors und bleibt, wie sie kommt.
- `doc/README.en.md` – die englische Dokumentation

Die Dateien heißen `replay-lua`, damit das Plugin vom Python-Plugin mit
demselben Zweck zu unterscheiden ist.

## Installation

Images bauen das Plugin über das Rezept in der Schicht meta-neutrino.
Von Hand:

```bash
make install DESTDIR=$PWD/dist
```

Das legt `replay-lua.lua`, `replay-lua.cfg`, `replay-lua_hint.png` und
den Ordner `replay-lua/` mit der Datei `VERSION` nach
`dist/usr/share/tuxbox/neutrino/luaplugins/` und verlinkt sie aus
`dist/usr/share/tuxbox/neutrino/plugins/`. `PREFIX`, `PLUGIN_SUBDIR` und
`LUAPLUGIN_SUBDIR` setzen andere Pfade; sind beide Unterordner gleich,
wird einmal installiert und nichts verlinkt.

`make check` lässt luajit das Plugin einlesen.

## Arbeitsweise

Das Plugin lädt das Manifest des Streams nach `/tmp/output.mpd`, setzt
den Beginn seiner Periode um die gewünschte Zahl von Minuten zurück und
übergibt diese Datei dem Player. Die Datei wird entfernt, wenn das
Plugin endet. Die Adressen der Streams stehen im Plugin; ändert ein
Sender eine davon, funktioniert Replay für diesen Sender nicht mehr, bis
die Adresse nachgezogen ist.

## Autoren und Lizenz

Die erste Fassung von 2022 stammt von Jacek Jendrzej (satbaby) und Sven
Hoefer (vanhofen) und wurde unter der WTFPL, Version 2, veröffentlicht.
Das heutige Plugin ist eine Neufassung von jokel aus dem Jahr 2024 mit
Änderungen von BPanther und anderen; seine Datei nennt keine eigene
Lizenz.
