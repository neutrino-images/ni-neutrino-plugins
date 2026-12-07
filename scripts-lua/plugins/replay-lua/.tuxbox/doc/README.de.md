# Replay

English: [README.en.md](README.en.md)

Replay ist ein Plugin für
[Neutrino](https://github.com/tuxbox-neutrino/neutrino), die Software,
die auf vielen Linux-Set-Top-Boxen läuft. Es spielt die Sendung des
Senders, den du gerade siehst, noch einmal von vorn ab. Es nimmt dafür
nichts auf. Es nutzt den Internet-Stream des Senders, der ein Stück in
die Vergangenheit reicht, und startet ihn so viele Minuten zurück, wie
die Sendung schon läuft. Wie weit ein Stream zurückreicht, hängt vom
Sender ab.

## Das brauchst du

- Eine Box mit Neutrino, das Lua-Plugins ausführt und dessen Player
  MPEG-DASH-Streams abspielt, das Stream-Format, das die Sender hier
  verwenden.
- Internetzugang auf der Box.
- Das Programm `msgbox`, das die Liste zum Springen zeichnet. Das Paket
  des Plugins installiert es mit.
- Den Webserver von Neutrino auf Port 80 der Box; das ist seine
  Voreinstellung. Das Plugin fragt ihn nach dem laufenden Sender und
  der laufenden Sendung.
- Einen Sender, den das Plugin kennt, siehe [Sender](#sender).

## Installieren

Die Images aus der
[Build-Umgebung](https://github.com/tuxbox-neutrino/build-environment)
des Projekts enthalten Replay schon. Ein Image ist die vollständige
Software einer Box.

### Mit der Paketverwaltung

Für eine Box, deren Image Pakete anbietet und das Plugin nicht enthält.
Das Paket heißt `replay`.

Am Fernseher öffnest du das Hauptmenü und gehst zu **Service** →
**Software-Aktualisierung** → **Paketverwaltung**. Wähle `replay` und
installiere es.

Oder vom Rechner aus, über SSH, das dir eine Kommandozeile auf der Box
gibt. Dieser Befehl holt die Liste der verfügbaren Pakete
(`opkg update`) und installiert dann das Paket und die Pakete, von
denen es abhängt (`opkg install`):

```bash
ssh root@<box-ip> "opkg update && opkg install replay"
```

Gib die Befehle dieser Seite in einem Terminal auf deinem Rechner ein.
Jedes `<…>` darin steht für einen Wert von dir. Ersetze es als Ganzes,
auch die beiden spitzen Klammern: Mit `<box-ip>`, der Adresse der Box
in deinem Netz, wird aus `ssh root@<box-ip>` zum Beispiel
`ssh root@192.168.1.20`. Neutrino zeigt die Adresse im Hauptmenü unter
**Einstellungen** → **Netzwerk**.

Die Befehle sind für eine Shell wie bash geschrieben, die übliche in
einem Linux-Terminal. Ein `\` am Zeilenende setzt den Befehl in der
nächsten Zeile fort. PowerShell und die Eingabeaufforderung von Windows
kennen das nicht; dort haben wir die Befehle nicht ausprobiert.

`root` ist das Administratorkonto der Box. Die Images aus der
Build-Umgebung setzen dafür kein Passwort; ssh fragt also nur danach,
wenn du eines gesetzt hast. Beim ersten Verbinden fragt ssh, ob du der
Box vertraust; tippe `yes` und drücke Enter.

### Von Hand

Für eine Box ohne Pakete. Du brauchst `git` und ein SSH-Programm mit
`scp` auf deinem Rechner; `<box-ip>` und die Anmeldung als `root` sind
unter [Mit der Paketverwaltung](#mit-der-paketverwaltung) erklärt.

`msgbox` muss schon auf der Box sein; diese Schritte installieren es
nicht. Dieser Befehl gibt den Pfad des Programms aus, zum Beispiel
`/usr/bin/msgbox`, wenn es da ist, und nichts, wenn es fehlt:

```bash
ssh root@<box-ip> command -v msgbox
```

1. Hole dieses Repository auf deinen Rechner:

   ```bash
   git clone https://github.com/tuxbox-neutrino/plugin-lua-replay.git
   cd plugin-lua-replay
   ```

2. Kopiere das Plugin in ein Verzeichnis, das Neutrino nach Plugins
   durchsucht. Der erste Teil des Befehls legt das Verzeichnis an,
   falls es fehlt, der zweite kopiert die Dateien:

   ```bash
   ssh root@<box-ip> mkdir -p <plugin-verzeichnis> && \
       scp -r plugin/* root@<box-ip>:<plugin-verzeichnis>/
   ```

   `<plugin-verzeichnis>` ist `/etc/neutrino/plugins` auf den Images aus
   der oben genannten Build-Umgebung und `/var/tuxbox/plugins`, wo
   Neutrino mit seinen Standardpfaden gebaut ist.

3. Am Fernseher öffnest du das Hauptmenü und wählst **Service** →
   **Plugins neu laden**.

### Prüfen

Im Menü **Multimedia** steht das Plugin als „Replay“. Mit englischen
Menüs heißt das Menü **Media**. Fehlt das Plugin, öffne das Hauptmenü
und wähle **Service** → **Plugins neu laden**.

## Benutzen

1. Schalte auf einen der [Sender](#sender) unten.
2. Öffne das Menü **Multimedia** und starte **Replay**. Die laufende
   Sendung beginnt noch einmal von vorn.

Während Replay läuft, gelten die Tasten des Movieplayers von Neutrino.
Zusätzlich, mit der voreingestellten Tastenbelegung von Neutrino:

| Taste | Was sie tut |
|---|---|
| Ab | öffnet die Liste zum Springen |
| Auf | beendet Replay |
| Stopp | beendet Replay |
| Exit | beendet Replay; ist die Infobar eingeblendet, schließt der erste Druck die Infobar |

Ab und Auf stehen für die Tasten, die in der Tastenbelegung von
Neutrino **Kanal runter** und **Kanal hoch** heißen. Hast du sie unter
**Einstellungen** → **Tasten** → **Tastenbelegungen bearbeiten** →
**Schnellumschaltung** geändert, gelten deine Tasten. Links und Rechts
tun nur dann dasselbe wie Ab und Auf, wenn **Funktion der li/re-Tasten**
unter **Tastenbelegungen bearbeiten** auf **Umschalten** steht. Mit der
Voreinstellung **Virtual Zap** blenden sie die Infobar ein.

Die Liste zum Springen bietet 1, 5, 10 oder 25 Minuten zurück, den
ältesten Punkt, den der Stream vorhält, 1, 5, 10 oder 25 Minuten vor und
`0` für die Live-Position, die Replay mit einer Minute Abstand spielt.
Der Titel des Players zeigt, wie viele Minuten Replay zurückliegt und
wie viele Minuten der Stream vorhält. Hat der Sender den Stream erst vor
Kurzem neu gestartet, hält er weniger vor: Replay geht dann höchstens
bis zu diesem Start zurück, und der Titel zeigt die kleinere Zahl.

Das Plugin zeigt seine Texte nur auf Deutsch.

## Sender

Das Plugin kennt die Streams dieser Sender. Es findet einen Sender über
den Namen, den er in der Kanalliste der Box hat; ein „ HD“ im Namen
wird ignoriert, „WDR HD Köln“ zählt also als „WDR Köln“.

3sat, ARD alpha, arte, BR Fernsehen Nord, BR Fernsehen Süd (auch als
„BR Süd“), Das Erste, hr-fernsehen, KiKA, MDR Sachsen, MDR S-Anhalt,
MDR Thüringen, NDR FS HH, NDR FS MV, NDR FS NDS, NDR FS SH, ONE,
phoenix (auch als „PHOENIX“), Radio Bremen, rbb Berlin,
rbb Brandenburg, SR Fernsehen, SWR BW, SWR RP, tagesschau24, WDR in
seinen Regionalfassungen (Aachen, Bielefeld, Bonn, Dortmund, Duisburg,
Düsseldorf, Essen, Köln, Münster, Siegen, Wuppertal), ZDF, ZDFinfo und
ZDFneo (auch als „zdf_neo“).

## Wenn etwas nicht klappt

**Das Plugin zeigt „Replay nicht verfügbar für - “ und einen
Sendernamen.** Das Plugin hat für den Sender unter diesem Namen keinen
Stream. Vergleiche den Namen in der Meldung mit der Liste oben. Steht
der Sender in der Liste, heißt in deiner Kanalliste aber anders, findet
das Plugin ihn nicht. Auf der Box, mit der wir getestet haben, nennt
die Kanalliste zum Beispiel einen Sender „SWR RLP HD“, während das
Plugin ihn als „SWR RP“ kennt. Replay bleibt für diesen Sender dann
nicht verfügbar, bis der Name „SWR RLP“ in der Tabelle `sender_mpd` in
`plugin/replay-lua.lua` ergänzt ist.

**Das Plugin zeigt „Konnte mpd nicht finden / laden.“** Die Box konnte
die Beschreibung des Streams nicht laden: Die Box ist offline, oder die
Adresse des Streams antwortet nicht mehr. Die Adressen stehen im
Plugin. Ändert ein Sender seine Adresse, funktioniert Replay für diesen
Sender nicht mehr, bis die Adresse in `plugin/replay-lua.lua`
nachgezogen ist.

**Etwas anderes klappt nicht, oder ein Sender braucht einen neuen Namen
oder eine neue Adresse im Plugin.** Melde es als *Issue*, also als
öffentliche Meldung im Repository des Plugins auf GitHub: Öffne
[github.com/tuxbox-neutrino/plugin-lua-replay/issues](https://github.com/tuxbox-neutrino/plugin-lua-replay/issues)
und wähle **New issue**. Dafür brauchst du ein kostenloses
GitHub-Konto; du bekommst es unter
[github.com/signup](https://github.com/signup). Nenne deine Box, Name
und Version deines Images, was du getan hast und was die Box angezeigt
hat. Name und Version des Images zeigt Neutrino im Hauptmenü unter
**Information** → **Imageinfo**.

## Für Entwickler und Paketbauer

| Datei | Was sie ist |
|---|---|
| `plugin/replay-lua.lua` | das Plugin |
| `plugin/replay-lua.cfg` | die Beschreibung, die Neutrino liest: Name, Typ, Menü |
| `plugin/replay-lua_hint.png` | das Icon für den Menüeintrag |
| `plugin/replay-lua/VERSION` | die Version der Veröffentlichungen dieses Repositorys |

Die Dateien heißen `replay-lua`, damit das Plugin vom Python-Plugin mit
demselben Zweck zu unterscheiden ist. Die Zeile „Version“ im Kopf des
Plugins ist die eigene Zählung des Autors und bleibt, wie sie kommt.

Das Plugin lädt die Beschreibung des Streams nach `/tmp/output.mpd`,
verschiebt die darin genannte Startzeit (`availabilityStartTime`) um
die gewünschte Zahl von Minuten nach hinten und übergibt diese Datei
dem Player. Ein Player zählt die Teile eines Livestreams von dieser
Zeit an, er beginnt also so viele Minuten vor der Live-Position. Das
Plugin entfernt die Datei, wenn es endet.

Das Makefile installiert das Plugin in einen Verzeichnisbaum, so wie ein
Paketbau ihn braucht:

```bash
make install DESTDIR=$PWD/dist
```

Das legt die vier Dateien nach
`dist/usr/share/tuxbox/neutrino/luaplugins/` und verlinkt sie aus
`dist/usr/share/tuxbox/neutrino/plugins/`. `PREFIX`, `PLUGIN_SUBDIR` und
`LUAPLUGIN_SUBDIR` wählen andere Pfade. Sind beide Unterordner gleich,
werden die Dateien einmal installiert und nichts verlinkt.

`make check` lässt `luajit` das Plugin einlesen und meldet
Syntaxfehler. Dafür muss `luajit` auf deinem Rechner installiert sein.

Jeder Push nach `master` erhöht die letzte Zahl in
`plugin/replay-lua/VERSION`. Das erledigt der Workflow „Plugin Version
Bump“ mit einem eigenen Commit; hole ihn deshalb mit `git pull`, bevor
du wieder pushst. Den Workflow „Package Plugin“ startest du von Hand;
er setzt den Tag für die Version und legt ein Archiv der Quellen bei
seinem Lauf ab.

Die Images bauen das Paket mit dem Rezept `replay_git.bb` in
[meta-neutrino](https://github.com/tuxbox-neutrino/meta-neutrino/tree/master/recipes-neutrino/neutrino-plugins-lua).

## Autoren und Lizenz

Die erste Fassung von 2022 stammt von Jacek Jendrzej (satbaby) und Sven
Hoefer (vanhofen). Von der ersten Woche an trug der Kopf der Datei
diese Zeilen:

```
Copyright (C) 2022 Jacek Jendrzej 'satbaby'
Copyright (C) 2022 Sven Hoefer 'vanhofen'

License: WTFPLv2
```

Das heutige Plugin ist eine Neufassung von jokel aus dem Jahr 2024 mit
Änderungen von BPanther und anderen. Die Neufassung hat den Kopf der
Datei ersetzt, und seitdem nennt die Datei keine Lizenz und kein
Copyright ihrer Autoren. Einige Zeilen der ersten Fassung stehen noch
darin, deshalb bleiben ihre Copyright-Zeilen hier erhalten. Die eine
Copyright-Zeile, die heute im Kopf steht, gilt den Änderungen aus
diesem Repository.

Das Plugin ist aus der Plugin-Sammlung eines kompatiblen Forks
übernommen; die Commits nennen ihre Quelle in der Commit-Message
(`Origin commit data`). Dieses Repository gibt das Plugin unter
GPL-2.0-only weiter, siehe `LICENSE`. So kommen wir auf diese Lizenz:

- Die erste Fassung stand unter der WTFPL, Version 2. Diese Lizenz
  erlaubt jedem, mit dem Werk zu tun, was er will, also auch, es unter
  einer anderen Lizenz weiterzugeben.
- Alle späteren Änderungen, darunter die Neufassung, sind in dieser
  Sammlung entstanden. Die Sammlung hat seit 2019 auf ihrer obersten
  Ebene eine Lizenzdatei, `COPYING`, mit der GNU General Public
  License, Version 2. Seit der Neufassung nennt keine Datei des Plugins
  eine andere Lizenz; wir gehen deshalb davon aus, dass diese
  Änderungen unter der Lizenz der Sammlung stehen.
- Kein Autor hat irgendwo „oder jede spätere Version“ geschrieben.
  Deshalb nennen wir nur Version 2.
- Das Rezept `replay_git.bb` gab das Paket schon als GPL-2.0-only an,
  bevor es dieses Repository gab.

Das ist unser Schluss, keine Aussage der Autoren: Die Sammlung sagt
nicht für jedes Plugin, welche Lizenz gilt. Wenn du zu den Autoren
gehörst und das anders siehst, eröffne bitte ein Issue.
