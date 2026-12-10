# CleverTanken

English: [README.en.md](README.en.md)

CleverTanken ist ein Plugin für
[Neutrino](https://github.com/tuxbox-neutrino/neutrino), die Software,
die auf vielen Linux-Set-Top-Boxen läuft. Es zeigt die aktuellen
Kraftstoffpreise der Tankstellen rund um einen Ort in Deutschland, die
günstigste zuerst. Die Preise kommen vom Dienst Tankerkönig.

- Diesel, Super E5 und Super E10, sortiert nach Preis und bei gleichem
  Preis nach Entfernung
- der Ort wird über seine deutsche Postleitzahl gefunden; deckt eine
  Postleitzahl mehrere Orte ab, wählst du einen aus
- bis zu fünf Orte als Favoriten
- Suchradius von 1 bis 25 km
- zu jeder Tankstelle: Details, Entfernung und ob sie geöffnet ist
- Preisänderung gegenüber dem Vortag, aus einem Messwert zu etwa
  derselben Uhrzeit (±1 Stunde): `v` gesunken, `^` gestiegen, `=`
  unverändert
- Fenster für eine Bildschirmauflösung von 1280x720 und von 1920x1080

Das Plugin zeigt seine Texte nur auf Deutsch.

## Das brauchst du

- Eine Box mit Neutrino, das Lua-Plugins ausführt.
- Internetzugang auf der Box und eine richtig gestellte Uhr, weil alle
  Anfragen verschlüsselt sind.
- Das Lua-Modul `cjson`, das Programm `curl` und die CA-Zertifikate in
  `/etc/ssl/certs/ca-certificates.crt`. Das Paket des Plugins
  installiert sie mit.
- Einen eigenen API-Key von Tankerkönig:
  https://creativecommons.tankerkoenig.de/. Ein API-Key ist ein
  persönlicher Schlüssel, mit dem das Plugin Preise abfragen darf. Ohne
  ihn zeigt das Plugin Demo-Daten und keine echten Preise.

## Installieren

### Mit der Paketverwaltung

Für eine Box, deren Image Pakete anbietet. Ein Image ist die
vollständige Software einer Box; die Images aus der
[Build-Umgebung](https://github.com/tuxbox-neutrino/build-environment)
des Projekts bieten Pakete an. Das Paket heißt `clevertanken`.

Am Fernseher öffnest du das Hauptmenü und gehst zu **Service** →
**Software-Aktualisierung** → **Paketverwaltung**. Wähle `clevertanken`
und installiere es.

Oder vom Rechner aus, über SSH, das dir eine Kommandozeile auf der Box
gibt. Dieser Befehl holt die Liste der verfügbaren Pakete
(`opkg update`) und installiert dann das Paket und die Pakete, von
denen es abhängt (`opkg install`):

```bash
ssh root@<box-ip> "opkg update && opkg install clevertanken"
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

`cjson`, `curl` und die CA-Zertifikate müssen schon auf der Box sein;
diese Schritte installieren sie nicht.

1. Hole dieses Repository auf deinen Rechner:

   ```bash
   git clone https://github.com/tuxbox-neutrino/plugin-lua-clevertanken.git
   cd plugin-lua-clevertanken
   ```

2. Kopiere das Plugin in ein Verzeichnis, das Neutrino nach Plugins
   durchsucht. Der erste Teil des Befehls legt das Verzeichnis an,
   falls es fehlt, der zweite kopiert die Dateien:

   ```bash
   ssh root@<box-ip> mkdir -p <plugin-verzeichnis> && \
       scp -r plugin/clevertanken.lua plugin/clevertanken.cfg \
           plugin/clevertanken root@<box-ip>:<plugin-verzeichnis>/
   ```

   `<plugin-verzeichnis>` ist `/etc/neutrino/plugins` auf den Images aus
   der oben genannten Build-Umgebung und `/var/tuxbox/plugins`, wo
   Neutrino mit seinen Standardpfaden gebaut ist.

3. Kopiere die Beispielkonfiguration in das Konfigurationsverzeichnis
   von Neutrino. Der Befehl sieht erst nach und kopiert nur, wenn auf
   der Box noch keine `clevertanken.conf` liegt; er überschreibt deinen
   API-Key also nie:

   ```bash
   ssh root@<box-ip> test -e <konfigurationsverzeichnis>/clevertanken.conf || \
       scp plugin/clevertanken.conf root@<box-ip>:<konfigurationsverzeichnis>/
   ```

   `<konfigurationsverzeichnis>` ist `/etc/neutrino/config` auf den
   Images aus der oben genannten Build-Umgebung und
   `/var/tuxbox/config`, wo Neutrino mit seinen Standardpfaden gebaut
   ist.

4. Am Fernseher öffnest du das Hauptmenü und wählst **Service** →
   **Plugins neu laden**.

### Prüfen

Im Hauptmenü steht das Plugin unter **Plugins** als „Clever Tanken“.
Mit englischen Menüs heißt das Menü **Lua Plugins**. Fehlt das Plugin,
öffne das Hauptmenü und wähle **Service** → **Plugins neu laden**.

Starte das Plugin. Sein Fenstertitel endet auf „- DEMO“, solange dein
eigener API-Key nicht eingetragen ist.

## Einrichten

1. Hole dir deinen API-Key bei Tankerkönig:
   https://creativecommons.tankerkoenig.de/.

2. Trage den Key in `clevertanken.conf` im Konfigurationsverzeichnis
   von Neutrino ein. Dieser Befehl ersetzt den Wert in der Zeile
   `apikey=`; setze deinen Key an die Stelle von `<dein-key>`:

   ```bash
   ssh root@<box-ip> "sed -i 's/^apikey=.*/apikey=<dein-key>/' \
       <konfigurationsverzeichnis>/clevertanken.conf"
   ```

   `<konfigurationsverzeichnis>` ist `/etc/neutrino/config` auf den
   Images aus der Build-Umgebung und `/var/tuxbox/config`, wo Neutrino
   mit seinen Standardpfaden gebaut ist. `<box-ip>` und die Anmeldung
   als `root` sind unter
   [Mit der Paketverwaltung](#mit-der-paketverwaltung) erklärt.

3. Starte das Plugin. Drücke BLAU für die Einstellungen, dann OK für
   die Postleitzahl-Suche. Gib deine Postleitzahl mit den Zifferntasten
   ein und drücke GRÜN. Deckt die Postleitzahl mehrere Orte ab, wähle
   deinen und drücke OK. Drücke dann ROT, um zur Liste zurückzukehren.

Prüfen: Der Titel der Liste endet nicht mehr auf „- DEMO“, und die
Liste zeigt die Tankstellen rund um deinen Ort. Zeigt sie stattdessen
„Fehler: API-Schutz: naechste Anfrage in … s“, warte so viele Sekunden
und drücke GRÜN: Das Plugin lässt zwischen zwei Anfragen an Tankerkönig
mindestens 60 Sekunden vergehen.

Ort, Radius und Kraftstoff schreibt das Plugin selbst in
`clevertanken.conf`. Von Hand trägst du nur den API-Key ein.

## Benutzen

**Hauptansicht**

| Taste | Was sie tut |
|---|---|
| Auf, Ab | wählt eine Tankstelle |
| Links, Rechts | wechselt die Seite |
| OK | zeigt die Details der Tankstelle |
| ROT | schließt das Plugin |
| GRÜN | holt die Preise neu |
| GELB | wechselt den Kraftstoff |
| BLAU | öffnet die Einstellungen |

**Einstellungen**

| Taste | Was sie tut |
|---|---|
| OK | öffnet die Postleitzahl-Suche |
| GRÜN, GELB | vergrößert oder verkleinert den Suchradius |
| BLAU | öffnet die Favoriten |
| ROT | geht zurück |

**Favoriten**

| Taste | Was sie tut |
|---|---|
| GRÜN | speichert den aktuellen Ort; höchstens fünf, und keinen Ort doppelt |
| Auf, Ab | wählt einen Favoriten |
| OK | macht den Favoriten zum aktuellen Ort |
| GELB, zweimal gedrückt | löscht den Favoriten |
| ROT | geht zurück |

Der aktuelle Ort ist in der Liste markiert.

Das Plugin behält Preise fünf Minuten je Suche und wartet mindestens
60 Sekunden zwischen zwei Anfragen an Tankerkönig. Ohne Messwert vom
Vortag bleibt die Preisänderung leer.

Die Liste lässt Tankstellen aus, deren Name mit „TS“ als eigenem Wort
beginnt, zum Beispiel „TS Morsbach“ oder „TS-Gebhardshain“.

## Deine Daten

Das Plugin legt diese Dateien im Konfigurationsverzeichnis von
Neutrino an:

| Datei | Enthält |
|---|---|
| `clevertanken.conf` | deinen API-Key, den Ort, den Radius, den Kraftstoff |
| `clevertanken_favorites.json` | deine Favoriten; keinen API-Key |
| `clevertanken_cache.json` | die zuletzt geholten Preise; sie enthält den API-Key |
| `clevertanken_history.tsv` | frühere Preise für die Preisänderung |

- Eine Aktualisierung des Pakets behält deine `clevertanken.conf`.
  Kopierst du Dateien von Hand, dann überschreibe `clevertanken.conf`
  und `clevertanken_favorites.json` nicht.
- Die Anfragen enthalten den API-Key in ihrer Adresse. Behandle Logs und
  Debug-Ausgaben der Box mit Vorsicht.
- Nimm diese vier Dateien nie in ein Repository auf. Das Beispiel
  `plugin/clevertanken.conf` hier enthält nur den öffentlichen
  Demo-Schlüssel.

## Wenn etwas nicht klappt

**Der Titel der Liste endet auf „- DEMO“ und die Liste zeigt
„Demo-Daten - keine realen Kraftstoffpreise“, oder die Einstellungen
zeigen „Demo-Schluessel: keine echten Preise“.** Die Konfiguration
enthält noch den Demo-Schlüssel. Trage deinen eigenen API-Key ein, wie
unter [Einrichten](#einrichten) beschrieben.

**Das Plugin zeigt „API-Key fehlt (Konfiguration).“** Die Zeile
`apikey=` in `clevertanken.conf` ist leer. Trage dort deinen API-Key
ein.

**Die Liste zeigt „Fehler: API-Schutz: naechste Anfrage in … s“.** Das
Plugin lässt zwischen zwei Anfragen an Tankerkönig mindestens
60 Sekunden vergehen. Braucht es vor Ablauf dieser Zeit Preise, die es
nicht gespeichert hat, zum Beispiel nach neuem Ort, Radius, Kraftstoff
oder API-Key, zeigt es diese Meldung statt der Tankstellen. Warte so
viele Sekunden und drücke GRÜN.

**Die Tankstellen passen nicht zu deinem Ort.** Wähle den Ort neu: BLAU
für die Einstellungen, OK für die Postleitzahl-Suche.

**Etwas anderes klappt nicht.** Melde es als *Issue*, also als
öffentliche Meldung im Repository des Plugins auf GitHub: Öffne
[github.com/tuxbox-neutrino/plugin-lua-clevertanken/issues](https://github.com/tuxbox-neutrino/plugin-lua-clevertanken/issues)
und wähle **New issue**. Dafür brauchst du ein kostenloses
GitHub-Konto; du bekommst es unter
[github.com/signup](https://github.com/signup). Nenne deine Box, Name
und Version deines Images, was du getan hast und was die Box angezeigt
hat. Name und Version des Images zeigt Neutrino im Hauptmenü unter
**Information** → **Imageinfo**. Lass deinen API-Key weg, auch in
Adressen und Log-Zeilen, die du einfügst: Ein Issue kann jeder lesen.

## Datenquellen und ihre Lizenzen

- Kraftstoffpreise: Tankerkönig,
  https://creativecommons.tankerkoenig.de/, Daten unter CC BY 4.0. Das
  Plugin zeigt die Quellenangabe an.
- Koordinaten einer Postleitzahl: Zippopotam.us,
  https://www.zippopotam.us/.
- Wenn diese Koordinaten unplausibel sind: OpenStreetMap Nominatim,
  https://nominatim.org/, Daten © OpenStreetMap-Mitwirkende (ODbL). Das
  Plugin sendet höchstens eine Anfrage je Suche; siehe die
  Nutzungsrichtlinie unter
  https://operations.osmfoundation.org/policies/nominatim/.

## Für Entwickler und Paketbauer

| Datei | Was sie ist |
|---|---|
| `plugin/clevertanken.lua` | das Plugin |
| `plugin/clevertanken.cfg` | die Beschreibung, die Neutrino liest: Name, Typ |
| `plugin/clevertanken.conf` | die Beispielkonfiguration mit dem Demo-Schlüssel |
| `plugin/clevertanken/VERSION` | die Version; sie steht nur hier, und das Plugin zeigt sie in seinen Fenstertiteln |

Das Makefile installiert das Plugin in einen Verzeichnisbaum, so wie ein
Paketbau ihn braucht:

```bash
make install DESTDIR=$PWD/dist
```

Das legt `clevertanken.lua`, `clevertanken.cfg` und den Ordner
`clevertanken/` mit `VERSION` nach
`dist/usr/share/tuxbox/neutrino/luaplugins/` und verlinkt sie aus
`dist/usr/share/tuxbox/neutrino/plugins/`. `PREFIX`, `PLUGIN_SUBDIR` und
`LUAPLUGIN_SUBDIR` wählen andere Pfade. Sind beide Unterordner gleich,
werden die Dateien einmal installiert und nichts verlinkt. Mit
`CONFIGDIR=<Verzeichnis>` kommt auch die Beispielkonfiguration in dieses
Verzeichnis; eine Konfiguration, die dort schon liegt, bleibt
unangetastet.

`make check` lässt `luajit` das Plugin einlesen und meldet
Syntaxfehler. Dafür muss `luajit` auf deinem Rechner installiert sein.

Jeder Push nach `master` erhöht die letzte Zahl in
`plugin/clevertanken/VERSION`. Das erledigt der Workflow „Plugin
Version Bump“ mit einem eigenen Commit; hole ihn deshalb mit
`git pull`, bevor du wieder pushst. Den Workflow „Package Plugin“
startest du von Hand; er setzt den Tag für die Version und legt ein
Archiv der Quellen bei seinem Lauf ab.

Die Images bauen das Paket mit dem Rezept `clevertanken_git.bb` in
[meta-neutrino](https://github.com/tuxbox-neutrino/meta-neutrino/tree/master/recipes-neutrino/neutrino-plugins-lua).

## Autor und Lizenz

CleverTanken stammt von knicko. Das Plugin steht unter der GNU General
Public License, Version 3 (GPL-3.0-only); siehe `LICENSE`. Diese Lizenz
ersetzt nicht die separaten Lizenzen der Daten und Dienste, die das
Plugin nutzt.
