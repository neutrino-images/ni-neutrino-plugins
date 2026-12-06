# Replay

Deutsch: [README.de.md](README.de.md)

Replay is a plugin for
[Neutrino](https://github.com/tuxbox-neutrino/neutrino), the software
that runs on many Linux set-top boxes. It plays the programme of the
channel you are watching again from its start. It does not record
anything. It uses the internet stream of the broadcaster, which reaches
back some time, and starts it as many minutes back as the programme has
been running. How far back a stream reaches depends on the broadcaster.

## What you need

- A box with Neutrino that runs Lua plugins and whose player plays
  MPEG-DASH streams, the stream format the broadcasters use here.
- Internet access on the box.
- The program `msgbox`, which draws the list for jumping. The package
  of the plugin installs it as well.
- The web server of Neutrino on port 80 of the box, which is its
  default. The plugin asks it for the channel and the programme that
  are running.
- A channel that the plugin knows, see [Channels](#channels).

## Install

The images from the project's
[build environment](https://github.com/tuxbox-neutrino/build-environment)
contain Replay already. An image is the complete software of a box.

### With the package manager

For a box whose image offers packages and does not contain the plugin.
The package is called `replay`.

On the TV, open the main menu and go to **Installation (service)** →
**Software Update** → **Package Management**. Choose `replay` and
install it.

Or from a computer, over SSH, which gives you a command line on the
box. This command fetches the list of available packages
(`opkg update`) and then installs the package and the packages it
depends on (`opkg install`):

```bash
ssh root@<box-ip> "opkg update && opkg install replay"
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

`msgbox` must already be on the box; these steps do not install it.
This command prints the path of the program, for example
`/usr/bin/msgbox`, when it is there, and nothing when it is missing:

```bash
ssh root@<box-ip> command -v msgbox
```

1. Fetch this repository on your computer:

   ```bash
   git clone https://github.com/tuxbox-neutrino/plugin-lua-replay.git
   cd plugin-lua-replay
   ```

2. Copy the plugin into a directory that Neutrino searches for plugins.
   The first part of the command creates the directory if it is
   missing, the second copies the files:

   ```bash
   ssh root@<box-ip> mkdir -p <plugin-dir> && \
       scp -r plugin/* root@<box-ip>:<plugin-dir>/
   ```

   `<plugin-dir>` is `/etc/neutrino/plugins` on the images from the
   build environment named above, and `/var/tuxbox/plugins` where
   Neutrino was built with its default paths.

3. On the TV, open the main menu and choose **Installation (service)** →
   **Reload plugins**.

### Check

The **Media** menu lists the plugin as "Replay". With German menus the
menu is called **Multimedia**. If the plugin is missing, open the main
menu and choose **Installation (service)** → **Reload plugins**.

## Use

1. Switch to one of the [channels](#channels) below.
2. Open the **Media** menu and start **Replay**. The programme that is
   running starts again from its beginning.

While Replay plays, the keys of Neutrino's movie player apply. In
addition, with Neutrino's default key settings:

| Key | What it does |
|---|---|
| Down | opens the list for jumping |
| Up | ends Replay |
| Stop | ends Replay |
| Exit | ends Replay; while the infobar is showing, the first press closes the infobar |

Down and Up stand for the keys that Neutrino's key setup calls
**channel down** and **channel up**. If you changed them under
**System settings** → **Key setup** → **Edit keybindings** →
**Quickzap**, your keys apply. Left and Right do the same as Down and
Up only if **Left/Right key behaviour** under **Edit keybindings** is
set to **Zap**. With its default, **Virtual zap**, they show the
infobar.

The list for jumping offers 1, 5, 10 or 25 minutes back, the oldest
point the stream holds, 1, 5, 10 or 25 minutes forward, and `0` for the
live position, which Replay plays one minute behind. The title of the
player shows how many minutes Replay is behind and how many minutes the
stream holds. A stream that its broadcaster started anew a short while
ago holds less: Replay then goes back to that start at most, and the
title shows the smaller number.

The plugin shows its texts in German only.

## Channels

The plugin knows the streams of these channels. It finds a channel by
the name it has in the channel list of the box; an " HD" in the name is
ignored, so "WDR HD Köln" counts as "WDR Köln".

3sat, ARD alpha, arte, BR Fernsehen Nord, BR Fernsehen Süd (also as
"BR Süd"), Das Erste, hr-fernsehen, KiKA, MDR Sachsen, MDR S-Anhalt,
MDR Thüringen, NDR FS HH, NDR FS MV, NDR FS NDS, NDR FS SH, ONE,
phoenix (also as "PHOENIX"), Radio Bremen, rbb Berlin,
rbb Brandenburg, SR Fernsehen, SWR BW, SWR RP, tagesschau24, WDR in its
regional versions (Aachen, Bielefeld, Bonn, Dortmund, Duisburg,
Düsseldorf, Essen, Köln, Münster, Siegen, Wuppertal), ZDF, ZDFinfo and
ZDFneo (also as "zdf_neo").

## If something does not work

**The plugin shows "Replay nicht verfügbar für - " and a channel name.**
The plugin has no stream for the channel under that name. Compare the
name in the message with the list above. If the channel is in the list
but has another name in your channel list, the plugin does not find it.
On the box we tested with, for example, the channel list calls one
channel "SWR RLP HD", while the plugin knows it as "SWR RP". Replay
then stays unavailable for that channel until the name "SWR RLP" is
added to the table `sender_mpd` in `plugin/replay-lua.lua`.

**The plugin shows "Konnte mpd nicht finden / laden."** The box could
not load the description of the stream: the box is offline, or the
address of the stream no longer answers. The addresses are written
into the plugin. When a broadcaster changes its address, Replay stops
working for that channel until the address in `plugin/replay-lua.lua`
is corrected.

**Something else does not work, or a channel needs a new name or a new
address in the plugin.** Report it as an *issue*, a public
report in the plugin's repository on GitHub: open
[github.com/tuxbox-neutrino/plugin-lua-replay/issues](https://github.com/tuxbox-neutrino/plugin-lua-replay/issues)
and click **New issue**. You need a free GitHub account for that; you
can create one at [github.com/signup](https://github.com/signup). Say
which box you use, the name and version of your image, what you did and
what the box showed. Neutrino shows the name and version of the image
in the main menu under **Information** → **Image info**.

## For developers and packagers

| File | What it is |
|---|---|
| `plugin/replay-lua.lua` | the plugin |
| `plugin/replay-lua.cfg` | the description Neutrino reads: name, type, menu |
| `plugin/replay-lua_hint.png` | the icon for the menu entry |
| `plugin/replay-lua/VERSION` | the version of the releases of this repository |

The files are called `replay-lua` so that the plugin can be told from
the Python plugin with the same purpose. The line "Version" in the head
of the plugin is the author's own count and stays as it comes.

The plugin loads the description of the stream to `/tmp/output.mpd`,
moves the start time named in it (`availabilityStartTime`) later by the
wanted number of minutes and hands that file to the player. A player
counts the parts of a live stream from that time, so it begins that
many minutes before the live position. The plugin removes the file when
it ends.

The Makefile installs the plugin into a directory tree, the way a
package build needs it:

```bash
make install DESTDIR=$PWD/dist
```

This puts the four files into
`dist/usr/share/tuxbox/neutrino/luaplugins/` and links them from
`dist/usr/share/tuxbox/neutrino/plugins/`. `PREFIX`, `PLUGIN_SUBDIR` and
`LUAPLUGIN_SUBDIR` choose other paths. If both subdirectories are the
same, the files are installed once and nothing is linked.

`make check` lets `luajit` read the plugin and reports syntax errors. It
needs `luajit` on your computer.

Every push to `master` raises the last number in
`plugin/replay-lua/VERSION`. The workflow "Plugin Version Bump" does
that with a commit of its own, so run `git pull` before you push again.
The workflow "Package Plugin" is started by hand; it sets the tag for
the version and keeps an archive of the sources with its run.

The images build the package with the recipe `replay_git.bb` in
[meta-neutrino](https://github.com/tuxbox-neutrino/meta-neutrino/tree/master/recipes-neutrino/neutrino-plugins-lua).

## Authors and license

The first version of 2022 is by Jacek Jendrzej (satbaby) and Sven
Hoefer (vanhofen). From its first week on, the head of the file carried
these lines:

```
Copyright (C) 2022 Jacek Jendrzej 'satbaby'
Copyright (C) 2022 Sven Hoefer 'vanhofen'

License: WTFPLv2
```

Today's plugin is a rewrite by jokel from 2024 with changes by BPanther
and others. The rewrite replaced the head of the file, and since then
the file names no license and no copyright of its authors. A few lines
of the first version are still part of it, so its copyright lines are
kept here. The one copyright line in the head today covers the changes
made in this repository.

The plugin was taken over from the plugin collection of a compatible
fork; the commits name their source in their messages (`Origin commit
data`). This repository distributes the plugin under GPL-2.0-only, see
`LICENSE`. This is how we arrive at that license:

- The first version was under the WTFPL, version 2. That license allows
  everyone to do with the work whatever they want, which includes
  passing it on under another license.
- All later changes, the rewrite among them, were made in that
  collection. Since 2019 the collection has had one license file at its
  top level, `COPYING`, with the GNU General Public License, version 2.
  Since the rewrite no file of the plugin has named another license, so
  we take these changes to be under the license of the collection.
- No author has written "or any later version" anywhere. We therefore
  name version 2 only.
- The recipe `replay_git.bb` declared the package as GPL-2.0-only
  before this repository existed.

This is our conclusion, not a statement by the authors: the collection
does not say for each plugin which license applies. If you are one of
the authors and see it differently, please open an issue.
