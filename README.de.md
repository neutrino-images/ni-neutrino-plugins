# Neutrino Lua plugin scripts

English: [README.md](README.md)

Dieses Repository sammelt Plugins für
[Neutrino](https://github.com/tuxbox-neutrino/neutrino), die Software,
die auf vielen Linux-Set-Top-Boxen läuft. Ein Plugin ist eine kleine
Erweiterung, die du aus dem Neutrino-Menü startest. Die Plugins hier
sind in der Skriptsprache Lua geschrieben. Sie zeigen die Mediatheken
von Fernsehsendern, lesen Nachrichten-Feeds, sichern und ersetzen die
Software der Box und mehr.

Um die Plugins zu benutzen, brauchst du dieses Repository nicht. Ein
*Image* ist die vollständige Software einer Box; die Images aus der
[Build-Umgebung](https://github.com/tuxbox-neutrino/build-environment)
des Projekts enthalten viele der Plugins schon. Hierher kommst du, um
nachzulesen, was ein Plugin tut, um eines von Hand auf eine Box zu
kopieren oder um eines zu ändern.

## Inhalt

1. [Was hier liegt](#was-hier-liegt)
2. [Ein Plugin auf die Box bringen](#ein-plugin-auf-die-box-bringen)
3. [Ein Problem melden](#ein-problem-melden)
4. [Ein Plugin ändern](#ein-plugin-ändern)
5. [Für Betreuer](#für-betreuer)
6. [Lizenz](#lizenz)

## Was hier liegt

- `plugins/` enthält die Plugins, je eines pro Verzeichnis. Die Tabelle
  unten führt sie auf.
- `share/lua/5.2/` enthält Lua-Module für Plugins. Die Image-Bauten
  nehmen daraus `n_gui.lua` und `n_helpers.lua`, als Paket
  `neutrino-lua-plugins-shared-files`, und sonst nichts. Von den Plugins
  hier lädt Neutrino Mediathek die beiden.
- `xupnpd/` enthält Skripte für den Medienserver xupnpd, Paket
  `xupnpd-content`.

| Verzeichnis | Name in Neutrino | Was es tut | Paket |
|---|---|---|---|
| `2webTVxml` | 2webTVxml | Wandelt eine Senderliste im Format `tv` oder `m3u` in das XML-Format von WebTV um, Neutrinos Liste von Internet-Streams | `to-web-tv-xml` |
| `LocalTV` | LocalTV | Erzeugt eine WebTV-Liste aus den Bouquets (Sendergruppen) einer anderen Neutrino-Box in deinem Netz, damit diese Box deren Sender zeigen kann | `local-tv` |
| `ard_mediathek` | ARD Mediathek | Zeigt die Mediathek der ARD | `ard-mediathek` |
| `browser` | Browser | Startet den Webbrowser der Box oder eine seiner Web-Apps; nur für Images, die diesen Browser enthalten | `browser` |
| [`clevertanken`](https://github.com/tuxbox-neutrino/plugin-lua-clevertanken) | Clever Tanken | Zeigt die aktuellen Kraftstoffpreise der Tankstellen rund um einen Ort in Deutschland | `clevertanken` |
| `favorites2bin` | Favoriten sichern | Packt das Favoriten-Bouquet in ein `.bin`-Paket, eine Datei, die Neutrinos Software-Aktualisierung aus einem lokalen Verzeichnis installieren kann; die Image-Bauten installieren dieses Plugin nur auf Coolstream-Boxen | `favorites-to-bin` |
| [`freeze`](https://github.com/tuxbox-neutrino/plugin-lua-freeze) | Bild einfrieren | Friert das Bild auf dem Bildschirm als Standbild ein, bis du es beendest | `freeze` |
| `heizoelpreise` | Heizölpreise | Zeigt Heizölpreise | `heizoelpreise` |
| [`logoupdater`](https://github.com/tuxbox-neutrino/plugin-lua-logoupdater) | Logo Updater | Lädt Senderlogos herunter und installiert sie | `logoupdater` |
| `mtv` | MTV | Spielt Musikvideos von MTV.de | `mtv` |
| `netzkino` | Netzkino HD | Spielt die kostenlosen Filme von Netzkino | `netzkino` |
| [`neutrino-mediathek`](https://github.com/tuxbox-neutrino/plugin-lua-neutrino-mediathek) | Neutrino Mediathek | Durchsucht und spielt Mediathek-Inhalte über den Mediathek-Dienst des Projekts | `mediathek` |
| `rcu_switcher` | Fernbedienung wechseln | Legt fest, auf welches Fernbedienungsmodell die Box hört | `rcu-switcher` |
| [`replay`](https://github.com/tuxbox-neutrino/plugin-lua-replay) | Replay | Spielt die Sendung des laufenden Senders noch einmal von Anfang an, aus dem Internet-Stream des Senders | `replay` |
| `rss` | RSS | Liest Nachrichten-Feeds (RSS) | `rss` |
| [`settingsupdater`](https://github.com/tuxbox-neutrino/plugin-lua-settingsupdater) | Settings Updater | Lädt fertige Senderlisten herunter und installiert sie | `settingsupdater` |
| `stb_backup` | Image sichern | Sichert ein installiertes Image | `stb-backup` |
| `stb_flash` | Image flashen (online) | Lädt ein Image herunter und schreibt es auf die Box | `stb-flash` |
| `stb_local-flash` | Image flashen (lokal) | Schreibt ein Image von einem lokalen Laufwerk auf die Box | `stb-flash-local` |
| `stb_log` | Neutrino Log anzeigen/ausblenden | Zeigt das Neutrino-Log auf dem Fernseher oder blendet es aus | `stb-log` |
| `stb_move` | Image Sicherung verschieben | Verschiebt eine Image-Sicherung | `stb-move` |
| `stb_plugins` | Image-Verwaltung | Menü für die vier Image-Werkzeuge: flashen, sichern, wiederherstellen, verschieben | `stb-plugins` |
| `stb_restore` | Image wiederherstellen | Stellt eine Image-Sicherung wieder her | `stb-restore` |
| `stb_shell` | Shell starten/stoppen | Startet oder stoppt die Anmeldung an der Konsole der Box | `stb-shell` |
| [`stb_startup`](https://github.com/tuxbox-neutrino/plugin-lua-stb-startup) | Multiboot | Wählt, welches der installierten Images die Box als nächstes startet | `stb-startup` |
| [`webmin-setup`](https://github.com/tuxbox-neutrino/plugin-lua-webmin-setup) | Webmin | Startet und stoppt die Web-Verwaltung Webmin und stellt ihren Port ein | `webmin-setup` |
| `webtv` | – | WebTV-Senderlisten (`*.xml`) und die Skripte, die die Adresse jedes Streams ermitteln | `webtv-by-tuxbox` |
| `zdfhbbtv` | ZDF hbbtv | Zeigt die Mediathek des ZDF | `zdfhbbtv` |

Die verlinkten Verzeichnisse sind Plugins mit eigenem Repository und
eigenem README.

Die Paketnamen stammen aus den Rezepten in
[meta-neutrino](https://github.com/tuxbox-neutrino/meta-neutrino/tree/master/recipes-neutrino/neutrino-plugins-lua).
Ein Rezept ist die Datei, die dem Image-Bau sagt, wie ein Paket
entsteht. Die Dateien `neutrino-lua-plugins.bb` und
`neutrino-lua-stb-plugins.bb` dort führen die Plugins auf, die ein
Image installiert.

## Ein Plugin auf die Box bringen

### Mit der Paketverwaltung

Für eine Box, deren Image Pakete anbietet, zum Beispiel die Images aus
der oben genannten Build-Umgebung. `<paket>` ist der Name aus der
Tabelle.

Am Fernseher öffnest du das Hauptmenü und gehst zu **Service** →
**Software-Aktualisierung** → **Paketverwaltung**. Wähle das Paket und
installiere es.

Oder vom Rechner aus, über SSH, das dir eine Kommandozeile auf der Box
gibt. Dieser Befehl holt die Liste der verfügbaren Pakete
(`opkg update`) und installiert dann das Paket und die Pakete, von
denen es abhängt (`opkg install`):

```bash
ssh root@<box-ip> "opkg update && opkg install <paket>"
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

Prüfen: Neutrino zeigt das Plugin jetzt unter dem Namen aus der Tabelle.
Viele Plugins stehen im Hauptmenü unter **Plugins**, die anderen in
einem Menü, das zu ihnen passt, die Mediatheken zum Beispiel unter
**Multimedia**. Fehlt das Plugin, wähle im Menü **Service** den Punkt
**Plugins neu laden**.

`webtv-by-tuxbox` ist die Ausnahme: Es bringt WebTV-Senderlisten und
kein Plugin. Wähle nach der Installation im selben Menü
**Kanallisten neu laden**.

### Von Hand

Für eine Box ohne Pakete. Du brauchst `git` und ein SSH-Programm mit
`scp` auf deinem Rechner; `<box-ip>` und die Anmeldung als `root` sind
unter [Mit der Paketverwaltung](#mit-der-paketverwaltung) erklärt.

Diese Schritte kopieren die Dateien des Plugins und sonst nichts. Viele
Plugins brauchen außerdem Lua-Module oder Programme, die schon auf der
Box sein müssen, zum Beispiel die Lua-Module `json` und `posix` oder
das Programm `curl`. Die Images aus der Build-Umgebung enthalten sie.
Ein Plugin mit eigenem Repository installierst du so, wie sein eigenes
README es beschreibt.

1. Hole dieses Repository auf deinen Rechner:

   ```bash
   git clone --recursive https://github.com/tuxbox-neutrino/plugin-scripts-lua.git
   cd plugin-scripts-lua
   ```

2. Kopiere die Dateien des Plugins in ein Verzeichnis, das Neutrino nach
   Plugins durchsucht. Der erste Teil des Befehls legt das Verzeichnis
   an, falls es fehlt, der zweite kopiert die Dateien:

   ```bash
   ssh root@<box-ip> mkdir -p <plugin-verzeichnis> && \
       scp -r plugins/<name>/* root@<box-ip>:<plugin-verzeichnis>/
   ```

   `<name>` ist das Verzeichnis aus der Tabelle.
   `<plugin-verzeichnis>` ist `/etc/neutrino/plugins` auf den Images aus
   der oben genannten Build-Umgebung und `/var/tuxbox/plugins`, wo
   Neutrino mit seinen Standardpfaden gebaut ist.

3. Am Fernseher öffnest du das Hauptmenü und wählst **Service** →
   **Plugins neu laden**.

Prüfen wie oben: Neutrino zeigt das Plugin.

Das Verzeichnis `webtv` enthält kein Plugin; seine Dateien gehören
deshalb woanders hin. Nimm in Schritt 2 statt `<plugin-verzeichnis>`
`/etc/neutrino/webtv` auf den Images aus der Build-Umgebung oder
`/var/tuxbox/webtv`, wo Neutrino mit seinen Standardpfaden gebaut ist.
Wähle in Schritt 3 **Kanallisten neu laden** statt
**Plugins neu laden**. Neutrino lädt dann jede WebTV-Liste, die es in
diesem Verzeichnis findet, es sei denn, du hast unter
**Einstellungen** → **Multimedia** → **WebTV** den Punkt
**WebTV-Dateien automatisch laden** ausgeschaltet.

## Ein Problem melden

Ein Plugin tut nicht, was es soll? Melde das als *Issue*, also als
öffentliche Meldung in einem Repository auf GitHub. Dafür brauchst du
ein kostenloses GitHub-Konto; du bekommst es unter
[github.com/signup](https://github.com/signup).

- Ein Plugin, dessen Verzeichnis in der Tabelle unter
  [Was hier liegt](#was-hier-liegt) verlinkt ist, hat ein eigenes
  Repository. Folge dem Link, öffne dort den Reiter **Issues** und
  wähle **New issue**.
- Für alles andere in diesem Repository öffnest du
  [github.com/tuxbox-neutrino/plugin-scripts-lua/issues](https://github.com/tuxbox-neutrino/plugin-scripts-lua/issues)
  und wählst **New issue**.

Nenne das Plugin, deine Box, Name und Version deines Images, was du
getan hast und was die Box angezeigt hat. Name und Version des Images
zeigt Neutrino im Hauptmenü unter **Information** → **Imageinfo**.

## Ein Plugin ändern

Du brauchst git und eine Box zum Testen. Die Schritte unten enden mit
`git push`; dafür brauchst du das Recht, in das Repository zu schreiben.
Fehlt dir dieses Recht, lies unter [Ohne Push-Recht](#ohne-push-recht)
weiter.

Es gibt zwei Arten von Plugins, und die Art entscheidet, wo du änderst.

### Ein Plugin, das hier als Verzeichnis liegt

Die meisten Plugins sind gewöhnliche Verzeichnisse unter `plugins/`.

1. Hole das Repository:

   ```bash
   git clone --recursive https://github.com/tuxbox-neutrino/plugin-scripts-lua.git
   cd plugin-scripts-lua
   git submodule status
   ```

   Der letzte Befehl gibt für jedes verlinkte Plugin eine Zeile aus.
   Keine davon darf mit `-` beginnen; tut es eine, lief der Klon ohne
   `--recursive`.

2. Ändere die Dateien unter `plugins/<name>/`, zum Beispiel
   `plugins/rss/rss.lua`.

3. Probiere die Änderung auf einer Box aus: Kopiere die Dateien, wie
   unter [Von Hand](#von-hand) beschrieben, und starte das Plugin.

4. Committe und pushe. Die Form der ersten Zeile steht unter
   [Commit-Subjects](#commit-subjects):

   ```bash
   git add plugins/<name>
   git commit -m "fix (<name>): <what the change does>"
   git push
   ```

5. Prüfen: `git log -1 origin/master` zeigt deinen Commit.

Die Image-Bauten holen bei jedem Lauf den neuesten Stand von `master`.
Deine Änderung ist also im nächsten Image und im nächsten Paket.

### Ein Plugin mit eigenem Repository

Die Plugins, die die Tabelle oben verlinkt, liegen in eigenen
Repositorys. Dieses Repository hält nur fest, welchen Commit jedes
dieser Plugins es verwendet; git nennt einen solchen Eintrag *Submodul*.
Nach einem Klon mit `--recursive` ist das Verzeichnis `plugins/<name>`
ein Checkout des Plugin-Repositorys.

Ändere im Repository des Plugins:

```bash
cd plugins/<name>
git switch master && git pull
```

Ein frischer Klon lässt den Checkout auf einem festen Commit stehen und
nicht auf einem Branch; deshalb kommen diese beiden Befehle zuerst.
Danach änderst, testest, committest und pushst du wie oben. Der Push
geht in das Repository des Plugins, und `git log -1 origin/master` zeigt
dort deinen Commit.

In diesem Repository änderst du nichts. Sein Eintrag wird danach auf
deinen Commit gesetzt, siehe
[Wie die verlinkten Plugins
nachziehen](#wie-die-verlinkten-plugins-nachziehen).

### Ohne Push-Recht

Ohne Schreibrecht in einem Repository bietest du deine Änderung als
*Pull Request* an: als Anfrage auf GitHub, deine Änderung zu
übernehmen. Die Betreuer sehen sie und können sie annehmen. Folge den
Schritten oben bis zum Commit und lass `git push` weg. Bei einem Plugin
mit eigenem Repository forkst du das Repository des Plugins und führst
die Befehle in `plugins/<name>` aus.

1. Lege auf GitHub einen Fork des Repositorys an. Ein Fork ist deine
   eigene Kopie des Repositorys in deinem GitHub-Konto. Wie das geht,
   beschreibt GitHub unter
   [Ein Repository forken](https://docs.github.com/de/pull-requests/how-tos/work-with-forks/fork-a-repo).
   Unter „Voraussetzungen“ führt die Seite auch zu GitHubs Anleitung,
   wie du git einrichtest und wie sich git für den Push anmeldet.

2. Lege für deinen Commit einen eigenen Branch an, trage den Fork als
   zweites *Remote* ein und pushe den Branch dorthin. Ein Remote ist in
   git ein Repository auf einem Server, das dein Klon kennt:

   ```bash
   git switch -c <branch>
   git remote add fork https://github.com/<dein-konto>/<repository>.git
   git push fork <branch>
   ```

   `<branch>` ist ein Name deiner Wahl für die Änderung, zum Beispiel
   `fix-rss-title`. `<dein-konto>` ist der Name deines GitHub-Kontos,
   `<repository>` der Name des Repositorys, das du geforkt hast, zum
   Beispiel `plugin-scripts-lua`.

3. Eröffne auf GitHub einen Pull Request aus diesem Branch, wie unter
   [Einen Pull Request von einem Fork erstellen](https://docs.github.com/de/pull-requests/how-tos/create-pull-requests/creating-a-pull-request-from-a-fork)
   beschrieben.

## Für Betreuer

### Wie die verlinkten Plugins nachziehen

Der Eintrag, der den Commit eines verlinkten Plugins festhält, heißt
hier *Pin*.

Der Workflow `update-submodule-pins.yml` setzt jeden Pin auf den
neuesten Commit im Branch des Plugins, bei jedem von ihnen `master`,
und pusht das Ergebnis als `GitHub Actions <actions@github.com>`. Ein
Push in ein Plugin-Repository startet ihn nicht. Geplant ist er einmal
pro Stunde, verlass dich aber nicht darauf. Von Mitte Oktober bis Mitte
November 2026 hat GitHub ihn nur alle paar Stunden gestartet, mit bis
zu elf Stunden zwischen zwei Läufen. Und wenn ein öffentliches
Repository 60 Tage lang keine Aktivität hatte, schaltet GitHub dessen
geplante Workflows ab. Das ist hier passiert: Der letzte geplante Lauf
war am 11. November 2026, und der Workflow lief erst wieder, nachdem
ihn im Dezember jemand von Hand eingeschaltet hatte.

Starte ihn deshalb nach einem Push in ein Plugin-Repository selbst. Hat
GitHub den Workflow abgeschaltet, schalte ihn vorher wieder ein, wie
weiter unten beschrieben. Auf GitHub: Actions →
*Update submodule pins* → *Run workflow*. Oder mit `gh`, dem
Kommandozeilenwerkzeug von GitHub:

```bash
gh workflow run update-submodule-pins.yml -R tuxbox-neutrino/plugin-scripts-lua --ref master
gh run list -R tuxbox-neutrino/plugin-scripts-lua -L 1
```

Der erste Befehl startet den Lauf; der committet die verschobenen Pins
und pusht sie nach `master`. Der zweite zeigt den Lauf und sein
Ergebnis.

So schaltest du den Workflow wieder ein. Der erste Befehl zeigt seinen
Zustand, `active` oder `disabled_inactivity`, der zweite schaltet ihn
ein:

```bash
gh workflow list -a -R tuxbox-neutrino/plugin-scripts-lua
gh workflow enable update-submodule-pins.yml -R tuxbox-neutrino/plugin-scripts-lua
```

Die 60-Tage-Regel beschreibt GitHub unter
[Deaktivieren und Aktivieren eines Workflows](https://docs.github.com/de/actions/how-tos/manage-workflow-runs/disable-and-enable-workflows).

Einen einzelnen Pin setzt du stattdessen von Hand, in einem Klon dieses
Repositorys:

```bash
git submodule update --init --remote plugins/<name>
git diff --submodule=log
git add plugins/<name>
git commit -m "chore (plugins): plugins/<name>: <subject of the newest commit>"
git push
```

Der erste Befehl holt den neuesten Commit vom `master` des Plugins. Der
zweite listet die Commits, über die der Pin springt; gibt er nichts
aus, ist der Pin schon aktuell und es gibt nichts zu committen. Das
Commit-Subject nennt den Pfad und das Subject des neuesten dieser
Commits. Ist die ganze Zeile länger als 72 Spalten, kürze sie an einer
Wortgrenze und beende sie mit `...`, sodass sie insgesamt höchstens
72 Spalten hat; so formuliert der Workflow seine Commits.

Die Sammlung [plugins](https://github.com/tuxbox-neutrino/plugins)
enthält dieses Repository als `scripts-lua` und zieht es mit demselben
Workflow nach. Ihr README beschreibt, wie ein Pin-Commit formuliert ist,
welchem Branch ein Pin folgt und was zu tun ist, wenn der Workflow
ausfällt, unter
[Was von allein passiert](https://github.com/tuxbox-neutrino/plugins/blob/master/README.de.md#was-von-allein-passiert).
Commit-Subjects haben dort eine andere Form als hier.

### Commit-Subjects

`<type> (<scope>): <summary>`, höchstens 72 Spalten. Commit-Messages
sind englisch; deshalb stehen die Platzhalter in den Commit-Befehlen
dieses READMEs auf Englisch. Der Type ist einer von `feat` (eine neue
Funktion), `fix`, `refactor`, `docs`, `build`, `ci`, `test` und `chore`
(Pflege). Der Scope nennt, was sich geändert hat: ein Verzeichnis (das
eines Plugins oder `xupnpd`), ein einzelnes Skript mit seinem Dateinamen
ohne `.lua` oder `plugins` für die Sammlung als Ganzes:

```
fix (yt_live): escape the ampersands in the channel list
chore (plugins): drop the stale stb_startup copy
```

Ältere Commits haben diese Form nicht; neue haben sie.

### Ein Plugin in ein eigenes Repository verlegen

Ziel ist ein Repository je Plugin. Die Verzeichnisse hier sind die
Plugins, die noch nicht verlegt sind. Ein neues Repository heißt
`plugin-lua-<name>`, mit `-` statt `_`: Aus `stb_startup` wurde
`plugin-lua-stb-startup`.

Halte diese Reihenfolge ein, denn jeder Schritt baut auf dem vorigen
auf:

1. Lege das Repository unter `tuxbox-neutrino/` mit den Dateien des
   Plugins und ihrer Historie an und veröffentliche einen ersten
   Versions-Tag.

2. Lass das Rezept des Plugins in `meta-neutrino` auf das neue
   Repository zeigen. Rezeptnamen weichen von Verzeichnisnamen ab; das
   Rezept findest du über seinen Quellnamen:

   ```bash
   grep -rl 'SRC_NAME = "<name>"' meta-neutrino/recipes-neutrino/neutrino-plugins-lua/
   ```

   Ein Rezept ohne `SRC_NAME` nutzt seinen eigenen Namen.

3. Ersetze das Verzeichnis hier durch den Verweis auf das neue
   Repository:

   ```bash
   git rm -r plugins/<name>
   git submodule add ../plugin-lua-<name>.git plugins/<name>
   git commit -m "build (plugins): link <name> as a submodule"
   git ls-tree HEAD plugins/<name>
   ```

   Der letzte Befehl gibt eine Zeile aus, die mit `160000 commit`
   beginnt: Das Verzeichnis ist jetzt ein Submodul.

Ein Rezept, das noch `plugins/<name>` aus diesem Repository liest,
findet nichts mehr, sobald das Verzeichnis ein Submodul ist. Deshalb
kommt Schritt 2 vor Schritt 3.

## Lizenz

Dieses Repository hat keine einheitliche Lizenz. Welche für eine Datei
gilt, entscheidet sich in dieser Reihenfolge:

1. Der Vermerk im Kopf der Datei.
2. Ohne Vermerk: der Vermerk im Hauptskript des Plugins oder Moduls,
   zu dem die Datei gehört. Das betrifft die Add-ons in
   `plugins/rss/rss_addon`, `LocalTVEpg.lua`, die Sprachdateien von
   `zdfhbbtv` und die Dateien des Moduls `feedparser` in `share/`.
3. Ohne beides: die GNU General Public License, Version 2, in
   `LICENSE`. Das betrifft die Dateien in `plugins/webtv` und vier der
   Skripte in `xupnpd/`: `xupnpd_18plus.lua`, `xupnpd_cczwei.lua`,
   `xupnpd_vimeo.lua` und `xupnpd_youtube.lua`.

Die Vermerke nennen diese Lizenzen:

| Lizenz | Wo |
|---|---|
| GNU General Public License, Version 2 oder später | `2webTVxml`, `LocalTV`, `ard_mediathek`, `heizoelpreise`, `mtv`, `rcu_switcher`, `rss`; `n_gui.lua` und `n_helpers.lua` in `share/` |
| GNU General Public License, Version 2 | `xupnpd_neutrino.lua` |
| BSD-Lizenz mit zwei Klauseln und einem Schlusssatz zu Ansichten und Schlussfolgerungen | `browser`, `stb_backup`, `stb_flash`, `stb_local-flash`, `stb_log`, `stb_move`, `stb_plugins`, `stb_restore`, `stb_shell` |
| MIT-Lizenz | `netzkino`; `feedparser/url.lua` in `share/` |
| WTFPL, Version 2 | `favorites2bin`, `zdfhbbtv` |
| BSD-Lizenz, wie `feedparser/XMLElement.lua` sie nennt | das Modul `feedparser` in `share/` |
| Creative Commons Namensnennung 3.0 | `json.lua` in `share/` |

Ein verlinktes Plugin trägt seine Lizenz im eigenen Repository.

Regel 3 ist unser Schluss, keine Aussage der Autoren dieser Dateien.
Wir ziehen ihn aus dem, was dieses Repository zeigt:

- Fünf der neun Skripte stammen überwiegend von einem Autor, dessen
  Plugins hier unter der GPL, Version 2 oder später, stehen.
- Die Skripte in `xupnpd/` erweitern xupnpd, ein Programm unter der
  GPL, Version 2. `xupnpd_neutrino.lua` daneben nennt diese Lizenz.
- Es ist die vorsichtige Lesart. Die GPL, Version 2, gibt nicht mehr
  Rechte weiter als jede Lizenz, die die Autoren dieser Dateien an
  anderer Stelle in diesem Repository nennen.

Wenn du eine dieser Dateien geschrieben hast und das anders siehst,
eröffne bitte ein Issue:
https://github.com/tuxbox-neutrino/plugin-scripts-lua/issues
