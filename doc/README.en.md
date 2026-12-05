# CleverTanken

Neutrino Lua plugin that shows the current fuel prices of filling
stations nearby in Germany. The prices come from the Tankerkönig API.

- Diesel, Super E5 and Super E10, sorted by price and, at equal price,
  by distance
- location search by German postcode, with a choice between the places
  the postcode covers
- up to five favourite locations
- search radius from 1 to 25 km, station details, distance and whether
  the station is open
- price change against the day before, from a reading at about the same
  time (±1 hour)
- a cache of five minutes per search and at least 60 seconds between two
  API requests
- window sizes for a 1280x720 and a 1920x1080 OSD

The plugin appears in Neutrino's plugin list as "Clever Tanken". Its
texts are German only; `doc/README.de.md` describes the keys.

## Requirements

- Neutrino with Lua and the Lua module `cjson`
- `curl`, the CA certificates in `/etc/ssl/certs/ca-certificates.crt`,
  internet access and a correct clock, as all requests go over HTTPS
- an API key of your own from Tankerkönig
  (https://creativecommons.tankerkoenig.de/). The example configuration
  carries the public demo key, which returns no real prices.

## Contents

- `plugin/clevertanken.lua` – the plugin
- `plugin/clevertanken.cfg` – the plugin descriptor
- `plugin/clevertanken.conf` – example configuration with the demo key
- `plugin/clevertanken/VERSION` – the version, the only place it is kept;
  the plugin shows it in its window titles
- `doc/README.de.md` – the German documentation
- `LICENSE` – GNU General Public License, version 3

## Install

Images build the plugin through the recipe in the meta-neutrino layer.
By hand:

```bash
make install DESTDIR=$PWD/dist
```

This installs `clevertanken.lua`, `clevertanken.cfg` and the directory
`clevertanken/` with `VERSION` into
`dist/usr/share/tuxbox/neutrino/luaplugins/` and links them from
`dist/usr/share/tuxbox/neutrino/plugins/`. `PREFIX`, `PLUGIN_SUBDIR` and
`LUAPLUGIN_SUBDIR` set other paths; when both subdirectories are the
same, the files are installed once and nothing is linked. With
`CONFIGDIR=<dir>` the example configuration goes there as well; an
existing configuration is left alone.

`make check` lets luajit parse the plugin.

## Configuration

The plugin reads `clevertanken.conf` from Neutrino's configuration
directory (`DIR.CONFIGDIR`, depending on the image for example
`/var/tuxbox/config` or `/etc/neutrino/config`). Put your own API key
into `apikey`; if the file is missing, copy
`plugin/clevertanken.conf` there first. The location is chosen in the
plugin: BLUE (settings), then OK for the postcode search. The plugin
writes the other keys (`location`, `lat`, `lng`, `radius`, `fuel`)
itself.

Next to it the plugin keeps `clevertanken_favorites.json`,
`clevertanken_cache.json` and `clevertanken_history.tsv`. The cache
holds the API key, and the requests carry it in their URL, so treat
logs and debug output with care.

## Data sources and licenses

- Fuel prices: Tankerkönig, https://creativecommons.tankerkoenig.de/,
  data licensed under CC BY 4.0. The plugin shows the attribution.
- Postcode coordinates: Zippopotam.us, https://www.zippopotam.us/.
- Fallback for coordinates: OpenStreetMap Nominatim,
  https://nominatim.org/, data © OpenStreetMap contributors (ODbL). The
  plugin sends at most one request per search; see the usage policy at
  https://operations.osmfoundation.org/policies/nominatim/.

## License

GNU General Public License version 3 (GPL-3.0-only), see `LICENSE`. The
software license does not replace the separate licenses of the data and
services the plugin uses.
