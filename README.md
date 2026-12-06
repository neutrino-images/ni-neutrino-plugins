# Neutrino Lua plugin scripts

Deutsch: [README.de.md](README.de.md)

This repository collects plugins for
[Neutrino](https://github.com/tuxbox-neutrino/neutrino), the software
that runs on many Linux set-top boxes. A plugin is a small add-on that
you start from the Neutrino menu. The plugins here are written in the
scripting language Lua. They show the media libraries of TV stations,
read news feeds, back up and replace the software of the box, and more.

You do not need this repository to use the plugins. An *image* is the
complete software of a box; the images from the project's
[build environment](https://github.com/tuxbox-neutrino/build-environment)
already contain many of the plugins. Come here to see what a plugin
does, to copy one to a box by hand, or to change one.

## Contents

1. [What is in here](#what-is-in-here)
2. [Get a plugin onto your box](#get-a-plugin-onto-your-box)
3. [Report a problem](#report-a-problem)
4. [Change a plugin](#change-a-plugin)
5. [For maintainers](#for-maintainers)
6. [License](#license)

## What is in here

- `plugins/` holds the plugins, one directory each. The table below
  lists them.
- `share/lua/5.2/` holds Lua modules for plugins. The image builds take
  `n_gui.lua` and `n_helpers.lua` from it, as the package
  `neutrino-lua-plugins-shared-files`, and nothing else. Of the plugins
  here, Neutrino Mediathek loads the two.
- `xupnpd/` holds scripts for the xupnpd media server, package
  `xupnpd-content`.

| Directory | Name in Neutrino | What it does | Package |
|---|---|---|---|
| `2webTVxml` | 2webTVxml | Converts a channel list in `tv` or `m3u` format into the XML format of WebTV, Neutrino's list of internet streams | `to-web-tv-xml` |
| `LocalTV` | LocalTV | Makes a WebTV list from the bouquets (channel groups) of another Neutrino box in your network, so that this box can show that box's channels | `local-tv` |
| `ard_mediathek` | ARD Mediathek | Shows the media library of the ARD | `ard-mediathek` |
| `browser` | Browser | Starts the web browser of the box or one of its web apps; only for images that contain this browser | `browser` |
| [`clevertanken`](https://github.com/tuxbox-neutrino/plugin-lua-clevertanken) | Clever Tanken | Shows the current fuel prices of the filling stations around a place in Germany | `clevertanken` |
| `favorites2bin` | Save favorites | Packs the favourites bouquet into a `.bin` package, a file that Neutrino's software update can install from a local directory; the image builds install this plugin on Coolstream boxes only | `favorites-to-bin` |
| [`freeze`](https://github.com/tuxbox-neutrino/plugin-lua-freeze) | Freeze Screen | Freezes the picture on the screen as a still until you end it | `freeze` |
| `heizoelpreise` | Heizölpreise | Shows heating oil prices | `heizoelpreise` |
| [`logoupdater`](https://github.com/tuxbox-neutrino/plugin-lua-logoupdater) | Logo Updater | Downloads and installs channel logos | `logoupdater` |
| `mtv` | MTV | Plays music videos from MTV.de | `mtv` |
| `netzkino` | Netzkino HD | Plays the free films of Netzkino | `netzkino` |
| [`neutrino-mediathek`](https://github.com/tuxbox-neutrino/plugin-lua-neutrino-mediathek) | Neutrino Mediathek | Searches and plays media library content through the project's Mediathek service | `mediathek` |
| `rcu_switcher` | RC Switcher | Chooses which remote control model the box obeys | `rcu-switcher` |
| [`replay`](https://github.com/tuxbox-neutrino/plugin-lua-replay) | Replay | Plays the programme of the channel you are watching again from its start, from the broadcaster's internet stream | `replay` |
| `rss` | RSS | Reads news feeds (RSS) | `rss` |
| [`settingsupdater`](https://github.com/tuxbox-neutrino/plugin-lua-settingsupdater) | Settings Updater | Downloads and installs ready-made channel lists | `settingsupdater` |
| `stb_backup` | Backup image | Backs up an installed image | `stb-backup` |
| `stb_flash` | Flash image online | Downloads an image and writes it to the box | `stb-flash` |
| `stb_local-flash` | Flash image (local) | Writes an image from a local drive to the box | `stb-flash-local` |
| `stb_log` | Show/Hide Neutrino Log | Shows or hides the Neutrino log on the TV screen | `stb-log` |
| `stb_move` | Move image backup | Moves an image backup | `stb-move` |
| `stb_plugins` | Image-management | Menu for the four image tools: flash, back up, restore, move | `stb-plugins` |
| `stb_restore` | Restore image | Restores an image backup | `stb-restore` |
| `stb_shell` | start/stop shell | Starts or stops the login prompt on the console of the box | `stb-shell` |
| [`stb_startup`](https://github.com/tuxbox-neutrino/plugin-lua-stb-startup) | Multiboot | Chooses which of the installed images the box starts next | `stb-startup` |
| [`webmin-setup`](https://github.com/tuxbox-neutrino/plugin-lua-webmin-setup) | Webmin | Starts and stops the Webmin web administration and sets its port | `webmin-setup` |
| `webtv` | – | WebTV channel lists (`*.xml`) and the scripts that find the address of each stream | `webtv-by-tuxbox` |
| `zdfhbbtv` | ZDF hbbtv | Shows the media library of the ZDF | `zdfhbbtv` |

The linked directories are plugins with a repository and a README of
their own.

The package names come from the recipes in
[meta-neutrino](https://github.com/tuxbox-neutrino/meta-neutrino/tree/master/recipes-neutrino/neutrino-plugins-lua).
A recipe is the file that tells the image build how to make a package.
The files `neutrino-lua-plugins.bb` and `neutrino-lua-stb-plugins.bb`
there list the plugins that an image installs.

## Get a plugin onto your box

### With the package manager

For a box whose image offers packages, such as the images from the
build environment named above. `<package>` is the name from the table.

On the TV, open the main menu and go to **Installation (service)** →
**Software Update** → **Package Management**. Choose the package and
install it.

Or from a computer, over SSH, which gives you a command line on the
box. This command fetches the list of available packages
(`opkg update`) and then installs the package and the packages it
depends on (`opkg install`):

```bash
ssh root@<box-ip> "opkg update && opkg install <package>"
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

Check: Neutrino now lists the plugin under the name from the table.
Many plugins appear in the main menu under **Lua Plugins**, the others
in a menu that fits them, for example the media libraries under
**Media**. If the plugin is missing, choose **Reload plugins** in the
**Installation (service)** menu.

`webtv-by-tuxbox` is the exception: it brings WebTV channel lists and no
plugin. After installing it, choose **Reload channel lists** in the
same menu.

### By hand

For a box without packages. You need `git` and an SSH client with `scp`
on your computer; `<box-ip>` and the login as `root` are explained
under [With the package manager](#with-the-package-manager).

These steps copy the files of the plugin and nothing else. Many plugins
also need Lua modules or programs that must already be on the box, for
example the Lua modules `json` and `posix`, or the program `curl`. The
images from the build environment contain them. A plugin with a
repository of its own is installed as its own README describes.

1. Fetch this repository on your computer:

   ```bash
   git clone --recursive https://github.com/tuxbox-neutrino/plugin-scripts-lua.git
   cd plugin-scripts-lua
   ```

2. Copy the files of the plugin into a directory that Neutrino searches
   for plugins. The first part of the command creates the directory if
   it is missing, the second copies the files:

   ```bash
   ssh root@<box-ip> mkdir -p <plugin-dir> && \
       scp -r plugins/<name>/* root@<box-ip>:<plugin-dir>/
   ```

   `<name>` is the directory from the table. `<plugin-dir>` is
   `/etc/neutrino/plugins` on the images from the build environment
   named above, and `/var/tuxbox/plugins` where Neutrino was built with
   its default paths.

3. On the TV, open the main menu and choose **Installation (service)** →
   **Reload plugins**.

Check as above: Neutrino lists the plugin.

The directory `webtv` holds no plugin, so its files go elsewhere. In
step 2, use `/etc/neutrino/webtv` in place of `<plugin-dir>` on the
images from the build environment, or `/var/tuxbox/webtv` where
Neutrino was built with its default paths. In step 3, choose
**Reload channel lists** in place of **Reload plugins**. Neutrino then
loads every WebTV list it finds in that directory, unless you switched
off **Auto-load WebTV files** under **System settings** →
**Multimedia** → **WebTV**.

## Report a problem

Does a plugin not do what it should? Report the problem as an *issue*,
a public report in a repository on GitHub. You need a free GitHub
account for that; you can create one at
[github.com/signup](https://github.com/signup).

- A plugin whose directory is linked in the table under
  [What is in here](#what-is-in-here) has a repository of its own.
  Follow that link, open the **Issues** tab there and click
  **New issue**.
- For everything else in this repository, open
  [github.com/tuxbox-neutrino/plugin-scripts-lua/issues](https://github.com/tuxbox-neutrino/plugin-scripts-lua/issues)
  and click **New issue**.

Say which plugin it is, which box you use, the name and version of your
image, what you did and what the box showed. Neutrino shows the name
and version of the image in the main menu under **Information** →
**Image info**.

## Change a plugin

You need git and a box to test on. The steps below end with `git push`,
which needs the right to write to the repository. Without that right,
see [Without push rights](#without-push-rights).

There are two kinds of plugin, and the kind decides where you make the
change.

### A plugin that is a directory here

Most plugins are plain directories under `plugins/`.

1. Fetch the repository:

   ```bash
   git clone --recursive https://github.com/tuxbox-neutrino/plugin-scripts-lua.git
   cd plugin-scripts-lua
   git submodule status
   ```

   The last command prints one line for each linked plugin. None of
   them may start with `-`; if one does, the clone ran without
   `--recursive`.

2. Change the files under `plugins/<name>/`, for example
   `plugins/rss/rss.lua`.

3. Try the change on a box: copy the files as described under
   [By hand](#by-hand) and start the plugin.

4. Commit and push. The form of the first line is described under
   [Commit subjects](#commit-subjects):

   ```bash
   git add plugins/<name>
   git commit -m "fix (<name>): <what the change does>"
   git push
   ```

5. Check: `git log -1 origin/master` shows your commit.

The image builds fetch the newest state of `master` each time they run.
Your change is therefore in the next image and in the next package.

### A plugin with a repository of its own

The plugins that the table above links are kept in repositories of
their own. This repository only records which commit of each of them it
uses; git calls such an entry a *submodule*. After a clone with
`--recursive`, the directory `plugins/<name>` is a checkout of the
plugin's repository.

Make the change in the plugin's repository:

```bash
cd plugins/<name>
git switch master && git pull
```

A fresh clone leaves the checkout on a fixed commit and not on a
branch, so these two commands come first. Then change, test, commit and
push as above. The push goes to the plugin's repository, and
`git log -1 origin/master` there shows your commit.

You do not change anything in this repository. Its entry is moved to
your commit afterwards, see
[How the linked plugins follow](#how-the-linked-plugins-follow).

### Without push rights

Without the right to write to a repository, you offer your change as a
*pull request*: a request on GitHub to take your change into the
repository. The maintainers see it and can accept it. Follow the steps
above up to the commit and leave out `git push`. For a plugin with a
repository of its own, fork the plugin's repository and run the
commands in `plugins/<name>`.

1. Fork the repository on GitHub. A fork is your own copy of the
   repository in your GitHub account. GitHub describes how under
   [Fork a repository](https://docs.github.com/en/pull-requests/how-tos/work-with-forks/fork-a-repo).
   Under "Prerequisites", that page also leads to GitHub's guide for
   setting up git and the login that git needs to push.

2. Put your commit on a branch of its own, add the fork as a second
   *remote* and push the branch there. A remote is git's word for a
   repository on a server that your clone knows:

   ```bash
   git switch -c <branch>
   git remote add fork https://github.com/<your-account>/<repository>.git
   git push fork <branch>
   ```

   `<branch>` is a name of your choice for the change, for example
   `fix-rss-title`. `<your-account>` is the name of your GitHub account,
   and `<repository>` the name of the repository you forked, for
   example `plugin-scripts-lua`.

3. On GitHub, open a pull request from that branch, as described under
   [Creating a pull request from a fork](https://docs.github.com/en/pull-requests/how-tos/create-pull-requests/creating-a-pull-request-from-a-fork).

## For maintainers

### How the linked plugins follow

The entry that records the commit of a linked plugin is called a *pin*
here.

The workflow `update-submodule-pins.yml` moves each pin to the newest
commit on the plugin's branch, which is `master` for each of them, and
pushes the result as `GitHub Actions <actions@github.com>`. A push to a
plugin's repository does not start it. It is scheduled once an hour, but
do not count on that. From mid-October to mid-November 2026 GitHub
started it only every few hours, with up to eleven hours between two
runs. And when a public repository has had no activity for 60 days,
GitHub switches its scheduled workflows off. That happened here: the
last scheduled run was on 11 November 2026, and the workflow ran again
only after it was switched on by hand in December.

So start it yourself after a push to a plugin's repository. If GitHub
has switched the workflow off, switch it on first, as described further
down. On GitHub: Actions → *Update submodule pins* → *Run workflow*. Or
with `gh`, the command line tool of GitHub:

```bash
gh workflow run update-submodule-pins.yml -R tuxbox-neutrino/plugin-scripts-lua --ref master
gh run list -R tuxbox-neutrino/plugin-scripts-lua -L 1
```

The first command starts the run, which commits the moved pins and
pushes them to `master`. The second shows the run and its result.

This is how to switch the workflow on again. The first command shows
its state, `active` or `disabled_inactivity`, the second switches it
on:

```bash
gh workflow list -a -R tuxbox-neutrino/plugin-scripts-lua
gh workflow enable update-submodule-pins.yml -R tuxbox-neutrino/plugin-scripts-lua
```

GitHub describes the 60-day rule under
[Disabling and enabling a workflow](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/disable-and-enable-workflows).

To move one pin by hand instead, in a clone of this repository:

```bash
git submodule update --init --remote plugins/<name>
git diff --submodule=log
git add plugins/<name>
git commit -m "chore (plugins): plugins/<name>: <subject of the newest commit>"
git push
```

The first command fetches the newest commit of the plugin's `master`.
The second lists the commits the pin moves over; if it prints nothing,
the pin is current already and there is nothing to commit. The commit
subject names the path and the subject of the newest of those commits.
If the whole line is longer than 72 columns, cut it at a word boundary
and end it with `...`, so that it has at most 72 columns in all; that
is how the workflow words its commits.

The collection [plugins](https://github.com/tuxbox-neutrino/plugins)
contains this repository as `scripts-lua` and follows it with the same
workflow. Its README describes how a pin commit is worded, which branch
a pin follows and what to do when the workflow fails, under
[What happens on its own](https://github.com/tuxbox-neutrino/plugins#what-happens-on-its-own).
Commit subjects there have a different form than here.

### Commit subjects

`<type> (<scope>): <summary>`, at most 72 columns. Commit messages are
written in English. The type is one of `feat` (a new feature), `fix`,
`refactor`, `docs`, `build`, `ci`, `test` and `chore` (upkeep). The
scope names what changed: a directory (a plugin's, or `xupnpd`), a
single script by its file name without `.lua`, or `plugins` for the
collection as a whole:

```
fix (yt_live): escape the ampersands in the channel list
chore (plugins): drop the stale stb_startup copy
```

Older commits do not follow this form; new ones do.

### Move a plugin into a repository of its own

The aim is one repository per plugin. The directories here are the
plugins that have not been moved yet. A new repository is named
`plugin-lua-<name>`, with `_` turned into `-`: `stb_startup` became
`plugin-lua-stb-startup`.

Keep this order, because each step relies on the one before it:

1. Create the repository under `tuxbox-neutrino/` with the files of the
   plugin and their history, and publish a first version tag.

2. Point the plugin's recipe in `meta-neutrino` at the new repository.
   Recipe names differ from directory names; find the recipe by its
   source name:

   ```bash
   grep -rl 'SRC_NAME = "<name>"' meta-neutrino/recipes-neutrino/neutrino-plugins-lua/
   ```

   A recipe without `SRC_NAME` uses its own name.

3. Replace the directory here by the link to the new repository:

   ```bash
   git rm -r plugins/<name>
   git submodule add ../plugin-lua-<name>.git plugins/<name>
   git commit -m "build (plugins): link <name> as a submodule"
   git ls-tree HEAD plugins/<name>
   ```

   The last command prints a line that starts with `160000 commit`: the
   directory is a submodule now.

A recipe that still reads `plugins/<name>` from this repository finds
nothing once the directory is a submodule. Step 2 therefore comes before
step 3.

## License

This repository has no single license. Which one applies to a file is
decided in this order:

1. The notice at the head of the file.
2. Without one, the notice in the main script of the plugin or module
   the file belongs to. This covers the add-ons in
   `plugins/rss/rss_addon`, `LocalTVEpg.lua`, the language files of
   `zdfhbbtv` and the files of the `feedparser` module in `share/`.
3. Without either, the GNU General Public License, version 2, in
   `LICENSE`. This covers the files in `plugins/webtv` and four of the
   scripts in `xupnpd/`: `xupnpd_18plus.lua`, `xupnpd_cczwei.lua`,
   `xupnpd_vimeo.lua` and `xupnpd_youtube.lua`.

The notices name these licenses:

| License | Where |
|---|---|
| GNU General Public License, version 2 or later | `2webTVxml`, `LocalTV`, `ard_mediathek`, `heizoelpreise`, `mtv`, `rcu_switcher`, `rss`; `n_gui.lua` and `n_helpers.lua` in `share/` |
| GNU General Public License, version 2 | `xupnpd_neutrino.lua` |
| Two-clause BSD license with a closing sentence on views and conclusions | `browser`, `stb_backup`, `stb_flash`, `stb_local-flash`, `stb_log`, `stb_move`, `stb_plugins`, `stb_restore`, `stb_shell` |
| MIT license | `netzkino`; `feedparser/url.lua` in `share/` |
| WTFPL, version 2 | `favorites2bin`, `zdfhbbtv` |
| BSD license, as `feedparser/XMLElement.lua` names it | the `feedparser` module in `share/` |
| Creative Commons Attribution 3.0 | `json.lua` in `share/` |

A linked plugin has its license in its own repository.

Rule 3 is our conclusion, not a statement by the authors of those
files. We draw it from what this repository shows:

- Five of the nine scripts were mostly written by an author whose
  plugins here are under the GPL, version 2 or later.
- The scripts in `xupnpd/` extend xupnpd, a program under the GPL,
  version 2. `xupnpd_neutrino.lua` next to them names that license.
- It is the cautious reading. The GPL, version 2, passes on no more
  rights than any license that the authors of these files name
  elsewhere in this repository.

If you wrote one of these files and see it differently, please open an
issue: https://github.com/tuxbox-neutrino/plugin-scripts-lua/issues
