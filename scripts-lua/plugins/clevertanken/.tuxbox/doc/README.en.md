# CleverTanken

Deutsch: [README.de.md](README.de.md)

CleverTanken is a plugin for
[Neutrino](https://github.com/tuxbox-neutrino/neutrino), the software
that runs on many Linux set-top boxes. It shows the current fuel prices
of the filling stations around a place in Germany, cheapest first. The
prices come from the service Tankerkönig.

- Diesel, Super E5 and Super E10, sorted by price and, at equal price,
  by distance
- the place is found by its German postcode; if a postcode covers
  several places, you choose one
- up to five favourite places
- search radius from 1 to 25 km
- for each station: details, distance and whether it is open
- price change against the day before, from a reading at about the same
  time (±1 hour): `v` fallen, `^` risen, `=` unchanged
- windows for a 1280x720 and a 1920x1080 screen resolution

The plugin shows its texts in German only.

## What you need

- A box with Neutrino that runs Lua plugins.
- Internet access on the box and a correct clock, because all requests
  are encrypted.
- The Lua module `cjson`, the program `curl` and the CA certificates in
  `/etc/ssl/certs/ca-certificates.crt`. The package of the plugin
  installs them as well.
- An API key of your own from Tankerkönig:
  https://creativecommons.tankerkoenig.de/. An API key is a personal
  code that allows the plugin to ask for prices. Without it the plugin
  shows demo data and no real prices.

## Install

### With the package manager

For a box whose image offers packages. An image is the complete
software of a box; the images from the project's
[build environment](https://github.com/tuxbox-neutrino/build-environment)
offer packages. The package is called `clevertanken`.

On the TV, open the main menu and go to **Installation (service)** →
**Software Update** → **Package Management**. Choose `clevertanken` and
install it.

Or from a computer, over SSH, which gives you a command line on the
box. This command fetches the list of available packages
(`opkg update`) and then installs the package and the packages it
depends on (`opkg install`):

```bash
ssh root@<box-ip> "opkg update && opkg install clevertanken"
```

Type the commands of this page in a terminal on your computer. Every
`<…>` in them stands for a value of your own. Replace it as a whole,
together with its two angle brackets. `<box-ip>`, for example, is the
address of the box in your network: `ssh root@<box-ip>` becomes
`ssh root@192.168.1.20`. Neutrino shows the address in the main menu
under **System settings** → **Network**.

The commands are written for a shell such as bash, the usual one in a
Linux terminal. A `\` at the end of a line continues the command on the
next line. PowerShell and the command prompt of Windows do not know
that; we have not tried the commands there.

`root` is the administrator account of the box. The images from the
build environment set no password for it, so ssh asks for one only if
you have set one. The first time you connect, ssh asks whether you
trust the box; type `yes` and press Enter.

### By hand

For a box without packages. You need `git` and an SSH client with `scp`
on your computer; `<box-ip>` and the login as `root` are explained
under [With the package manager](#with-the-package-manager).

`cjson`, `curl` and the CA certificates must already be on the box;
these steps do not install them.

1. Fetch this repository on your computer:

   ```bash
   git clone https://github.com/tuxbox-neutrino/plugin-lua-clevertanken.git
   cd plugin-lua-clevertanken
   ```

2. Copy the plugin into a directory that Neutrino searches for plugins.
   The first part of the command creates the directory if it is
   missing, the second copies the files:

   ```bash
   ssh root@<box-ip> mkdir -p <plugin-dir> && \
       scp -r plugin/clevertanken.lua plugin/clevertanken.cfg \
           plugin/clevertanken root@<box-ip>:<plugin-dir>/
   ```

   `<plugin-dir>` is `/etc/neutrino/plugins` on the images from the
   build environment named above, and `/var/tuxbox/plugins` where
   Neutrino was built with its default paths.

3. Copy the example configuration into the configuration directory of
   Neutrino. The command looks first and copies only if the box has no
   `clevertanken.conf` yet, so it never overwrites your API key:

   ```bash
   ssh root@<box-ip> test -e <config-dir>/clevertanken.conf || \
       scp plugin/clevertanken.conf root@<box-ip>:<config-dir>/
   ```

   `<config-dir>` is `/etc/neutrino/config` on the images from the
   build environment named above, and `/var/tuxbox/config` where
   Neutrino was built with its default paths.

4. On the TV, open the main menu and choose **Installation (service)** →
   **Reload plugins**.

### Check

The main menu lists the plugin under **Lua Plugins** as "Clever
Tanken". With German menus the menu is called **Plugins**. If the
plugin is missing, open the main menu and choose
**Installation (service)** → **Reload plugins**.

Start the plugin. Its window title ends in "- DEMO" as long as your own
API key is not entered.

## Set it up

1. Get your API key from Tankerkönig:
   https://creativecommons.tankerkoenig.de/.

2. Enter the key in `clevertanken.conf` in the configuration directory
   of Neutrino. This command replaces the value in the line `apikey=`;
   put your key in place of `<your-key>`:

   ```bash
   ssh root@<box-ip> "sed -i 's/^apikey=.*/apikey=<your-key>/' \
       <config-dir>/clevertanken.conf"
   ```

   `<config-dir>` is `/etc/neutrino/config` on the images from the
   build environment, and `/var/tuxbox/config` where Neutrino was built
   with its default paths. `<box-ip>` and the login as `root` are
   explained under
   [With the package manager](#with-the-package-manager).

3. Start the plugin. Press BLUE for the settings, then OK for the
   postcode search. Enter your postcode with the number keys and press
   GREEN. If the postcode covers several places, choose yours and press
   OK. Then press RED to go back to the list.

Check: the title of the list no longer ends in "- DEMO", and the list
shows the stations around your place. If it shows "Fehler: API-Schutz:
naechste Anfrage in … s" instead, wait that many seconds and press
GREEN: the plugin leaves at least 60 seconds between two requests to
Tankerkönig.

The plugin writes the place, the radius and the fuel into
`clevertanken.conf` itself. You only enter the API key by hand.

## Use

**Main view**

| Key | What it does |
|---|---|
| Up, Down | choose a station |
| Left, Right | change the page |
| OK | shows the details of the station |
| RED | closes the plugin |
| GREEN | fetches the prices again |
| YELLOW | changes the fuel |
| BLUE | opens the settings |

**Settings**

| Key | What it does |
|---|---|
| OK | opens the postcode search |
| GREEN, YELLOW | make the search radius larger or smaller |
| BLUE | opens the favourites |
| RED | goes back |

**Favourites**

| Key | What it does |
|---|---|
| GREEN | saves the current place; at most five, and no place twice |
| Up, Down | choose a favourite |
| OK | makes the favourite the current place |
| YELLOW, pressed twice | deletes the favourite |
| RED | goes back |

The current place is marked in the list.

The plugin keeps prices for five minutes per search and waits at least
60 seconds between two requests to Tankerkönig. Without a reading from
the day before, the price change stays empty.

The list leaves out stations whose name begins with "TS" as a word of
its own, such as "TS Morsbach" or "TS-Gebhardshain".

## Your data

The plugin keeps these files in the configuration directory of
Neutrino:

| File | Holds |
|---|---|
| `clevertanken.conf` | your API key, the place, the radius, the fuel |
| `clevertanken_favorites.json` | your favourite places; no API key |
| `clevertanken_cache.json` | the prices fetched last; it contains the API key |
| `clevertanken_history.tsv` | earlier prices for the price change |

- An update of the package keeps your `clevertanken.conf`. If you copy
  files by hand, do not overwrite `clevertanken.conf` and
  `clevertanken_favorites.json`.
- The requests carry the API key in their address. Treat logs and debug
  output of the box with care.
- Never add these four files to a repository. The example
  `plugin/clevertanken.conf` here carries only the public demo key.

## If something does not work

**The title of the list ends in "- DEMO" and the list shows
"Demo-Daten - keine realen Kraftstoffpreise", or the settings show
"Demo-Schluessel: keine echten Preise".** The configuration still
carries the demo key. Enter your own API key as described under
[Set it up](#set-it-up).

**The plugin shows "API-Key fehlt (Konfiguration)."** The line `apikey=`
in `clevertanken.conf` is empty. Enter your API key there.

**The list shows "Fehler: API-Schutz: naechste Anfrage in … s".** The
plugin leaves at least 60 seconds between two requests to Tankerkönig.
If, within that time, it needs prices it has not stored, for example
after a new place, radius, fuel or API key, it shows this message in
place of the stations. Wait that many seconds and press GREEN.

**The stations do not fit your place.** Choose the place again: BLUE for
the settings, OK for the postcode search.

**Something else does not work.** Report it as an *issue*, a public
report in the plugin's repository on GitHub: open
[github.com/tuxbox-neutrino/plugin-lua-clevertanken/issues](https://github.com/tuxbox-neutrino/plugin-lua-clevertanken/issues)
and click **New issue**. You need a free GitHub account for that; you
can create one at [github.com/signup](https://github.com/signup). Say
which box you use, the name and version of your image, what you did and
what the box showed. Neutrino shows the name and version of the image
in the main menu under **Information** → **Image info**. Remove your
API key from anything you paste, addresses and log lines included:
everyone can read an issue.

## Data sources and their licenses

- Fuel prices: Tankerkönig, https://creativecommons.tankerkoenig.de/,
  data under CC BY 4.0. The plugin shows the attribution.
- Coordinates of a postcode: Zippopotam.us, https://www.zippopotam.us/.
- If those coordinates are implausible: OpenStreetMap Nominatim,
  https://nominatim.org/, data © OpenStreetMap contributors (ODbL). The
  plugin sends at most one request per search; see the usage policy at
  https://operations.osmfoundation.org/policies/nominatim/.

## For developers and packagers

| File | What it is |
|---|---|
| `plugin/clevertanken.lua` | the plugin |
| `plugin/clevertanken.cfg` | the description Neutrino reads: name, type |
| `plugin/clevertanken.conf` | the example configuration with the demo key |
| `plugin/clevertanken/VERSION` | the version; it is kept only here, and the plugin shows it in its window titles |

The Makefile installs the plugin into a directory tree, the way a
package build needs it:

```bash
make install DESTDIR=$PWD/dist
```

This puts `clevertanken.lua`, `clevertanken.cfg` and the directory
`clevertanken/` with `VERSION` into
`dist/usr/share/tuxbox/neutrino/luaplugins/` and links them from
`dist/usr/share/tuxbox/neutrino/plugins/`. `PREFIX`, `PLUGIN_SUBDIR` and
`LUAPLUGIN_SUBDIR` choose other paths. If both subdirectories are the
same, the files are installed once and nothing is linked. With
`CONFIGDIR=<dir>` the example configuration goes to that directory as
well; a configuration that is already there is left alone.

`make check` lets `luajit` read the plugin and reports syntax errors. It
needs `luajit` on your computer.

Every push to `master` raises the last number in
`plugin/clevertanken/VERSION`. The workflow "Plugin Version Bump" does
that with a commit of its own, so run `git pull` before you push again.
The workflow "Package Plugin" is started by hand; it sets the tag for
the version and keeps an archive of the sources with its run.

The images build the package with the recipe `clevertanken_git.bb` in
[meta-neutrino](https://github.com/tuxbox-neutrino/meta-neutrino/tree/master/recipes-neutrino/neutrino-plugins-lua).

## Author and license

CleverTanken is by knicko. The plugin is under the GNU General Public
License, version 3 (GPL-3.0-only); see `LICENSE`. This license does not
replace the separate licenses of the data and services that the plugin
uses.
