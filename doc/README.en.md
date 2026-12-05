# Replay

Neutrino Lua plugin that plays the programme of the channel being
watched again from its start. It does not record anything: it takes the
broadcaster's own internet stream (MPEG-DASH), which reaches back some
time, and starts it as many minutes back as the current programme has
been running. How far back a stream reaches depends on the broadcaster.

The plugin appears in Neutrino's multimedia menu as "Replay". Its texts
are German only.

## Channels

The plugin knows the streams of these channels, by the name the channel
has in the channel list (an " HD" at the end is ignored):

3sat, ARD alpha, arte, BR Fernsehen Nord, BR Fernsehen Süd, Das Erste,
hr-fernsehen, KiKA, MDR Sachsen, MDR S-Anhalt, MDR Thüringen, NDR FS HH,
NDR FS MV, NDR FS NDS, NDR FS SH, ONE, phoenix, Radio Bremen, rbb Berlin,
rbb Brandenburg, SR Fernsehen, SWR BW, SWR RP, tagesschau24, WDR in its
regional variants (Aachen, Bielefeld, Bonn, Dortmund, Duisburg,
Düsseldorf, Essen, Köln, Münster, Siegen, Wuppertal), ZDF, ZDFinfo and
ZDFneo.

On any other channel the plugin says that replay is not available.

## Keys

While the replay is playing, the keys of Neutrino's movie player apply.
In addition:

- Left (or the key set for "quick zap down") opens a list to jump:
  back by 1, 5, 10 or 25 minutes or to the oldest point the stream
  keeps, forward by 1, 5, 10 or 25 minutes, or `0` for the live
  position.
- Right (or the key set for "quick zap up") and Stop end the replay.

The title of the player shows how many minutes back the replay is and
how many minutes the stream keeps.

## Requirements

- Neutrino with Lua and a player that plays MPEG-DASH
- internet access
- the `msgbox` plugin, which draws the jump list
- Neutrino's web server on port 80 of the box, reachable without a
  login from the box itself: the plugin asks it for the current channel
  and programme (`/control/getchannelinfo`)

## Contents

- `plugin/replay-lua.lua` – the plugin
- `plugin/replay-lua.cfg` – the plugin descriptor
- `plugin/replay-lua_hint.png` – the hint icon
- `plugin/replay-lua/VERSION` – the version of this repository's
  releases. The line "Version" in the header of the plugin is the
  author's own count and is left as it comes.
- `doc/README.de.md` – the German documentation

The files are named `replay-lua` to tell the plugin apart from the
Python plugin of the same purpose.

## Install

Images build the plugin through the recipe in the meta-neutrino layer.
By hand:

```bash
make install DESTDIR=$PWD/dist
```

This installs `replay-lua.lua`, `replay-lua.cfg`, `replay-lua_hint.png`
and the directory `replay-lua/` with `VERSION` into
`dist/usr/share/tuxbox/neutrino/luaplugins/` and links them from
`dist/usr/share/tuxbox/neutrino/plugins/`. `PREFIX`, `PLUGIN_SUBDIR` and
`LUAPLUGIN_SUBDIR` set other paths; when both subdirectories are the
same, the files are installed once and nothing is linked.

`make check` lets luajit parse the plugin.

## How it works

The plugin downloads the stream's manifest to `/tmp/output.mpd`, sets
the start of its period to the wanted number of minutes back and hands
that file to the player. The file is removed when the plugin ends. The
addresses of the streams are written into the plugin; when a
broadcaster changes one, replay for that channel stops working until
the address is updated.

## Authors and license

The first version, from 2022, was written by Jacek Jendrzej (satbaby)
and Sven Hoefer (vanhofen) and published under the WTFPL, version 2.
The present plugin is a rewrite by jokel from 2024, with changes by
BPanther and others; its file names no license of its own.
