# explicit defines for calendar version
define(ver_major, 2026)
define(ver_minor, 12)

define(ver_git, m4_esyscmd([
	GITBRANCH=$(git rev-parse --abbrev-ref HEAD);
	GITDESCRIBE=$(git describe --always --tags --dirty);
	printf "$GITDESCRIBE $GITBRANCH"
]))

define(ver_date, m4_esyscmd([
	BUILTDATE=$(date);
	printf "$BUILTDATE"
]))

AC_INIT([NI-Neutrino-Plugins],[ver_major.ver_minor],[https://www.neutrino-images.de])
AM_INIT_AUTOMAKE([foreign])
m4_ifdef([AM_SILENT_RULES], [AM_SILENT_RULES])
AC_GNU_SOURCE

AC_DEFINE(PACKAGE_VERSION_MAJOR, ver_major, [Major version number])
# handle PACKAGE_VERSION_MINOR as string because of possible leading zero
AC_DEFINE(PACKAGE_VERSION_MINOR, "ver_minor", [Minor version number])
AC_DEFINE(PACKAGE_VERSION_GIT, "ver_git", [internal vcs version info])
AC_DEFINE(PACKAGE_VERSION_DATE, "ver_date", [internal built date])

TUXBOX_APPS
TUXBOX_APPS_DIRECTORY
TUXBOX_APPS_PKGCONFIG
TUXBOX_BOXTYPE

AC_PROG_CC
AC_PROG_CXX
PKG_PROG_PKG_CONFIG
## both disabled => libtool still defaults to static
##                  at least the libtool I tested with ;-)
## --enable-shared => build only shared
## --enable-shared --enable-static => build both
AC_DISABLE_STATIC
AC_SYS_LARGEFILE
LT_INIT

PKG_CHECK_MODULES(CURL,libcurl)
PKG_CHECK_MODULES(FREETYPE,freetype2)
PKG_CHECK_MODULES(PNG,libpng)

AC_ARG_WITH(lua-libdir,
	AS_HELP_STRING([--with-lua-libdir=PATH], [path to Lua libdir @<:@default=NONE@:>@]]),
	[LUA_LIBDIR="$withval"],
	AC_MSG_ERROR([need --with-lua-libdir=...]))
AC_SUBST(LUA_LIBDIR)

AC_ARG_WITH(lua-datadir,
	AS_HELP_STRING([--with-lua-datadir=PATH], [path to Lua datadir @<:@default=NONE@:>@]]),
	[LUA_DATADIR="$withval"],
	AC_MSG_ERROR([need --with-lua-datadir=...]))
AC_SUBST(LUA_DATADIR)

AC_ARG_WITH(neutrino-source,
	AS_HELP_STRING([--with-neutrino-source=PATH], [path where Neutrino source is located @<:@default=NONE@:>@]]),
	[NEUTRINO_SOURCE="$withval"],
	[NEUTRINO_SOURCE=""])
AC_SUBST(NEUTRINO_SOURCE)

AC_ARG_WITH(neutrino-build,
	AS_HELP_STRING([--with-neutrino-build=PATH], [path where Neutrino is built @<:@default=NONE@:>@]]),
	[NEUTRINO_BUILD="$withval"],
	[NEUTRINO_BUILD=""])
AC_SUBST(NEUTRINO_BUILD)

# ----------------------------------------------------------------------------
# --disable-all switches off every plugin that is on by default; single ones
# come back with --enable-<plugin>, in any order (configure reads all options
# before it looks at them). Plugins that are off by default stay off.
# ----------------------------------------------------------------------------

AC_ARG_ENABLE(all,
	AS_HELP_STRING([--disable-all], [disable all plugins, enable single ones again with --enable-<plugin>]),
	[enable_all="$enableval"],
	[enable_all="yes"])

# ----------------------------------------------------------------------------
# plugins in C/C++: <plugin>/
# ----------------------------------------------------------------------------

AC_ARG_ENABLE(asc2uni,
	AS_HELP_STRING([--enable-asc2uni], [enable asc2uni @<:@default=yes@:>@]),
	[enable_asc2uni="$enableval"],
	[enable_asc2uni="$enable_all"])
AM_CONDITIONAL(ENABLE_ASC2UNI, test "$enable_asc2uni" = "yes")

AC_ARG_ENABLE(coolitsclimax,
	AS_HELP_STRING([--enable-coolitsclimax], [enable coolitsclimax @<:@default=yes@:>@]),
	[enable_coolitsclimax="$enableval"],
	[enable_coolitsclimax="$enable_all"])
AM_CONDITIONAL(ENABLE_COOLITSCLIMAX, test "$enable_coolitsclimax" = "yes")

AC_ARG_ENABLE(emmrd,
	AS_HELP_STRING([--enable-emmrd], [enable emmrd @<:@default=yes@:>@]),
	[enable_emmrd="$enableval"],
	[enable_emmrd="$enable_all"])
AM_CONDITIONAL(ENABLE_EMMRD, test "$enable_emmrd" = "yes")

AC_ARG_ENABLE(fritzcallmonitor,
	AS_HELP_STRING([--enable-fritzcallmonitor], [enable fritzcallmonitor @<:@default=yes@:>@]),
	[enable_fritzcallmonitor="$enableval"],
	[enable_fritzcallmonitor="$enable_all"])
AM_CONDITIONAL(ENABLE_FRITZCALLMONITOR, test "$enable_fritzcallmonitor" = "yes")

AC_ARG_ENABLE(fritzinfomonitor,
	AS_HELP_STRING([--enable-fritzinfomonitor], [enable fritzinfomonitor @<:@default=yes@:>@]),
	[enable_fritzinfomonitor="$enableval"],
	[enable_fritzinfomonitor="$enable_all"])
AM_CONDITIONAL(ENABLE_FRITZINFOMONITOR, test "$enable_fritzinfomonitor" = "yes")

AC_ARG_ENABLE(getrc,
	AS_HELP_STRING([--enable-getrc], [enable getrc @<:@default=yes@:>@]),
	[enable_getrc="$enableval"],
	[enable_getrc="$enable_all"])
AM_CONDITIONAL(ENABLE_GETRC, test "$enable_getrc" = "yes")

AC_ARG_ENABLE(input,
	AS_HELP_STRING([--enable-input], [enable input @<:@default=yes@:>@]),
	[enable_input="$enableval"],
	[enable_input="$enable_all"])
AM_CONDITIONAL(ENABLE_INPUT, test "$enable_input" = "yes")

AC_ARG_ENABLE(logomask,
	AS_HELP_STRING([--enable-logomask], [enable logomask @<:@default=yes@:>@]),
	[enable_logomask="$enableval"],
	[enable_logomask="$enable_all"])
AM_CONDITIONAL(ENABLE_LOGOMASK, test "$enable_logomask" = "yes")

AC_ARG_ENABLE(logoview,
	AS_HELP_STRING([--enable-logoview], [enable logoview @<:@default=yes@:>@]),
	[enable_logoview="$enableval"],
	[enable_logoview="$enable_all"])
AM_CONDITIONAL(ENABLE_LOGOVIEW, test "$enable_logoview" = "yes")

AS_IF(test "$enable_logoview" = "yes",
	AS_IF(test -z "$NEUTRINO_SOURCE", AC_MSG_ERROR([logoview needs --with-neutrino-source=...]))
	AS_IF(test -z "$NEUTRINO_BUILD",  AC_MSG_ERROR([logoview needs --with-neutrino-build=...])))

AC_ARG_ENABLE(msgbox,
	AS_HELP_STRING([--enable-msgbox], [enable msgbox @<:@default=yes@:>@]),
	[enable_msgbox="$enableval"],
	[enable_msgbox="$enable_all"])
AM_CONDITIONAL(ENABLE_MSGBOX, test "$enable_msgbox" = "yes")

AC_ARG_ENABLE(oscammon,
	AS_HELP_STRING([--enable-oscammon], [enable oscammon @<:@default=yes@:>@]),
	[enable_oscammon="$enableval"],
	[enable_oscammon="$enable_all"])
AM_CONDITIONAL(ENABLE_OSCAMMON, test "$enable_oscammon" = "yes")

AC_ARG_ENABLE(satfind,
	AS_HELP_STRING([--enable-satfind], [enable satfind @<:@default=yes@:>@]),
	[enable_satfind="$enableval"],
	[enable_satfind="$enable_all"])
AM_CONDITIONAL(ENABLE_SATFIND, test "$enable_satfind" = "yes")

AC_ARG_ENABLE(shellexec,
	AS_HELP_STRING([--enable-shellexec], [enable shellexec @<:@default=yes@:>@]),
	[enable_shellexec="$enableval"],
	[enable_shellexec="$enable_all"])
AM_CONDITIONAL(ENABLE_SHELLEXEC, test "$enable_shellexec" = "yes")

AC_ARG_ENABLE(showiframe,
	AS_HELP_STRING([--enable-showiframe], [enable showiframe @<:@default=yes@:>@]),
	[enable_showiframe="$enableval"],
	[enable_showiframe="$enable_all"])
AM_CONDITIONAL(ENABLE_SHOWIFRAME, test "$enable_showiframe" = "yes")

AC_ARG_ENABLE(stbup,
	AS_HELP_STRING([--enable-stbup], [enable stbup @<:@default=yes@:>@]),
	[enable_stbup="$enableval"],
	[enable_stbup="$enable_all"])
AM_CONDITIONAL(ENABLE_STBUP, test "$enable_stbup" = "yes")

AC_ARG_ENABLE(sysinfo,
	AS_HELP_STRING([--enable-sysinfo], [enable sysinfo @<:@default=yes@:>@]),
	[enable_sysinfo="$enableval"],
	[enable_sysinfo="$enable_all"])
AM_CONDITIONAL(ENABLE_SYSINFO, test "$enable_sysinfo" = "yes")

AC_ARG_ENABLE(tuxcal,
	AS_HELP_STRING([--enable-tuxcal], [enable tuxcal @<:@default=yes@:>@]),
	[enable_tuxcal="$enableval"],
	[enable_tuxcal="$enable_all"])
AM_CONDITIONAL(ENABLE_TUXCAL, test "$enable_tuxcal" = "yes")

AC_ARG_ENABLE(tuxcom,
	AS_HELP_STRING([--enable-tuxcom], [enable tuxcom @<:@default=yes@:>@]),
	[enable_tuxcom="$enableval"],
	[enable_tuxcom="$enable_all"])
AM_CONDITIONAL(ENABLE_TUXCOM, test "$enable_tuxcom" = "yes")

AC_ARG_ENABLE(tuxmail,
	AS_HELP_STRING([--enable-tuxmail], [enable tuxmail @<:@default=yes@:>@]),
	[enable_tuxmail="$enableval"],
	[enable_tuxmail="$enable_all"])
AM_CONDITIONAL(ENABLE_TUXMAIL, test "$enable_tuxmail" = "yes")

AC_ARG_ENABLE(tuxwetter,
	AS_HELP_STRING([--enable-tuxwetter], [enable tuxwetter @<:@default=yes@:>@]),
	[enable_tuxwetter="$enableval"],
	[enable_tuxwetter="$enable_all"])
AM_CONDITIONAL(ENABLE_TUXWETTER, test "$enable_tuxwetter" = "yes")

AC_ARG_ENABLE(vinfo,
	AS_HELP_STRING([--enable-vinfo], [enable vinfo @<:@default=yes@:>@]),
	[enable_vinfo="$enableval"],
	[enable_vinfo="$enable_all"])
AM_CONDITIONAL(ENABLE_VINFO, test "$enable_vinfo" = "yes")

# ----------------------------------------------------------------------------
# Lua: scripts-lua/plugins/<plugin>/
# ----------------------------------------------------------------------------

AC_ARG_ENABLE(2webtvxml,
	AS_HELP_STRING([--enable-2webtvxml], [enable 2webTVxml @<:@default=yes@:>@]),
	[enable_2webtvxml="$enableval"],
	[enable_2webtvxml="$enable_all"])
AM_CONDITIONAL(ENABLE_2WEBTVXML, test "$enable_2webtvxml" = "yes")

AC_ARG_ENABLE(add-locale,
	AS_HELP_STRING([--enable-add-locale], [enable add-locale @<:@default=yes@:>@]),
	[enable_add_locale="$enableval"],
	[enable_add_locale="$enable_all"])
AM_CONDITIONAL(ENABLE_ADD_LOCALE, test "$enable_add_locale" = "yes")

AC_ARG_ENABLE(ard_mediathek,
	AS_HELP_STRING([--enable-ard_mediathek], [enable ard_mediathek @<:@default=yes@:>@]),
	[enable_ard_mediathek="$enableval"],
	[enable_ard_mediathek="$enable_all"])
AM_CONDITIONAL(ENABLE_ARD_MEDIATHEK, test "$enable_ard_mediathek" = "yes")

AC_ARG_ENABLE(clevertanken,
	AS_HELP_STRING([--enable-clevertanken], [enable clevertanken @<:@default=yes@:>@]),
	[enable_clevertanken="$enableval"],
	[enable_clevertanken="$enable_all"])
AM_CONDITIONAL(ENABLE_CLEVERTANKEN, test "$enable_clevertanken" = "yes")

AC_ARG_ENABLE(dailyme,
	AS_HELP_STRING([--enable-dailyme], [enable dailyme @<:@default=yes@:>@]),
	[enable_dailyme="$enableval"],
	[enable_dailyme="$enable_all"])
AM_CONDITIONAL(ENABLE_DAILYME, test "$enable_dailyme" = "yes")

AC_ARG_ENABLE(epgfilter,
	AS_HELP_STRING([--enable-epgfilter], [enable epgfilter @<:@default=yes@:>@]),
	[enable_epgfilter="$enableval"],
	[enable_epgfilter="$enable_all"])
AM_CONDITIONAL(ENABLE_EPGFILTER, test "$enable_epgfilter" = "yes")

AC_ARG_ENABLE(epgscan-setup,
	AS_HELP_STRING([--enable-epgscan-setup], [enable epgscan-setup @<:@default=yes@:>@]),
	[enable_epgscan_setup="$enableval"],
	[enable_epgscan_setup="$enable_all"])
AM_CONDITIONAL(ENABLE_EPGSCAN_SETUP, test "$enable_epgscan_setup" = "yes")

AC_ARG_ENABLE(favorites2bin,
	AS_HELP_STRING([--enable-favorites2bin], [enable favorites2bin @<:@default=yes@:>@]),
	[enable_favorites2bin="$enableval"],
	[enable_favorites2bin="$enable_all"])
AM_CONDITIONAL(ENABLE_FAVORITES2BIN, test "$enable_favorites2bin" = "yes")

AC_ARG_ENABLE(freeze,
	AS_HELP_STRING([--enable-freeze], [enable freeze @<:@default=yes@:>@]),
	[enable_freeze="$enableval"],
	[enable_freeze="$enable_all"])
AM_CONDITIONAL(ENABLE_FREEZE, test "$enable_freeze" = "yes")

AC_ARG_ENABLE(fritzinfomonitor-setup,
	AS_HELP_STRING([--enable-fritzinfomonitor-setup], [enable fritzinfomonitor-setup @<:@default=yes@:>@]),
	[enable_fritzinfomonitor_setup="$enableval"],
	[enable_fritzinfomonitor_setup="$enable_all"])
AM_CONDITIONAL(ENABLE_FRITZINFOMONITOR_SETUP, test "$enable_fritzinfomonitor_setup" = "yes")

AC_ARG_ENABLE(heizoelpreise,
	AS_HELP_STRING([--enable-heizoelpreise], [enable heizoelpreise @<:@default=yes@:>@]),
	[enable_heizoelpreise="$enableval"],
	[enable_heizoelpreise="$enable_all"])
AM_CONDITIONAL(ENABLE_HEIZOELPREISE, test "$enable_heizoelpreise" = "yes")

AC_ARG_ENABLE(localtv,
	AS_HELP_STRING([--enable-localtv], [enable localtv @<:@default=yes@:>@]),
	[enable_localtv="$enableval"],
	[enable_localtv="$enable_all"])
AM_CONDITIONAL(ENABLE_LOCALTV, test "$enable_localtv" = "yes")

AC_ARG_ENABLE(logoupdater,
	AS_HELP_STRING([--enable-logoupdater], [enable logoupdater @<:@default=yes@:>@]),
	[enable_logoupdater="$enableval"],
	[enable_logoupdater="$enable_all"])
AM_CONDITIONAL(ENABLE_LOGOUPDATER, test "$enable_logoupdater" = "yes")

AC_ARG_ENABLE(mediathek,
	AS_HELP_STRING([--enable-mediathek], [enable mediathek @<:@default=yes@:>@]),
	[enable_mediathek="$enableval"],
	[enable_mediathek="$enable_all"])
AM_CONDITIONAL(ENABLE_MEDIATHEK, test "$enable_mediathek" = "yes")

AC_ARG_ENABLE(mtv,
	AS_HELP_STRING([--enable-mtv], [enable mtv @<:@default=no@:>@]),
	[enable_mtv="$enableval"],
	[enable_mtv="no"])
AM_CONDITIONAL(ENABLE_MTV, test "$enable_mtv" = "yes")

AC_ARG_ENABLE(netzkino,
	AS_HELP_STRING([--enable-netzkino], [enable netzkino @<:@default=yes@:>@]),
	[enable_netzkino="$enableval"],
	[enable_netzkino="$enable_all"])
AM_CONDITIONAL(ENABLE_NETZKINO, test "$enable_netzkino" = "yes")

AC_ARG_ENABLE(xstreamity,
	AS_HELP_STRING([--enable-xstreamity], [enable xstreamity @<:@default=yes@:>@]),
	[enable_xstreamity="$enableval"],
	[enable_xstreamity="$enable_all"])
AM_CONDITIONAL(ENABLE_XSTREAMITY, test "$enable_xstreamity" = "yes")

AC_ARG_ENABLE(openvpn-setup,
	AS_HELP_STRING([--enable-openvpn-setup], [enable openvpn-setup @<:@default=yes@:>@]),
	[enable_openvpn_setup="$enableval"],
	[enable_openvpn_setup="$enable_all"])
AM_CONDITIONAL(ENABLE_OPENVPN_SETUP, test "$enable_openvpn_setup" = "yes")

AC_ARG_ENABLE(plutotv-update,
	AS_HELP_STRING([--enable-plutotv-update], [enable plutotv-update @<:@default=yes@:>@]),
	[enable_plutotv_update="$enableval"],
	[enable_plutotv_update="$enable_all"])
AM_CONDITIONAL(ENABLE_PLUTOTV_UPDATE, test "$enable_plutotv_update" = "yes")

AC_ARG_ENABLE(plutotv-vod,
	AS_HELP_STRING([--enable-plutotv-vod], [enable plutotv-vod @<:@default=yes@:>@]),
	[enable_plutotv_vod="$enableval"],
	[enable_plutotv_vod="$enable_all"])
AM_CONDITIONAL(ENABLE_PLUTOTV_VOD, test "$enable_plutotv_vod" = "yes")

AC_ARG_ENABLE(rcu_switcher,
	AS_HELP_STRING([--enable-rcu_switcher], [enable rcu_switcher @<:@default=yes@:>@]),
	[enable_rcu_switcher="$enableval"],
	[enable_rcu_switcher="$enable_all"])
AM_CONDITIONAL(ENABLE_RCU_SWITCHER, test "$enable_rcu_switcher" = "yes")

AC_ARG_ENABLE(replay-lua,
	AS_HELP_STRING([--enable-replay-lua], [enable replay plugin (lua) @<:@default=yes@:>@]),
	[enable_replay_lua="$enableval"],
	[enable_replay_lua="$enable_all"])
AM_CONDITIONAL(ENABLE_REPLAY_LUA, test "$enable_replay_lua" = "yes")

AC_ARG_ENABLE(rss,
	AS_HELP_STRING([--enable-rss], [enable rss-reader @<:@default=yes@:>@]),
	[enable_rss="$enableval"],
	[enable_rss="$enable_all"])
AM_CONDITIONAL(ENABLE_RSS, test "$enable_rss" = "yes")

AC_ARG_ENABLE(spiegel_tv_doc,
	AS_HELP_STRING([--enable-spiegel_tv_doc], [enable spiegel-tv-doc @<:@default=yes@:>@]),
	[enable_spiegel_tv_doc="$enableval"],
	[enable_spiegel_tv_doc="$enable_all"])
AM_CONDITIONAL(ENABLE_SPIEGEL_TV_DOC, test "$enable_spiegel_tv_doc" = "yes")

AC_ARG_ENABLE(stb_startup,
	AS_HELP_STRING([--enable-stb_startup], [enable stb_startup @<:@default=yes@:>@]),
	[enable_stb_startup="$enableval"],
	[enable_stb_startup="$enable_all"])
AM_CONDITIONAL(ENABLE_STB_STARTUP, test "$enable_stb_startup" = "yes")

AC_ARG_ENABLE(tierwelt,
	AS_HELP_STRING([--enable-tierwelt], [enable tierwelt @<:@default=yes@:>@]),
	[enable_tierwelt="$enableval"],
	[enable_tierwelt="$enable_all"])
AM_CONDITIONAL(ENABLE_TIERWELT, test "$enable_tierwelt" = "yes")

AC_ARG_ENABLE(userbouquets,
	AS_HELP_STRING([--enable-userbouquets], [enable userbouquets @<:@default=yes@:>@]),
	[enable_userbouquets="$enableval"],
	[enable_userbouquets="$enable_all"])
AM_CONDITIONAL(ENABLE_USERBOUQUETS, test "$enable_userbouquets" = "yes")

AC_ARG_ENABLE(zdfhbbtv,
	AS_HELP_STRING([--enable-zdfhbbtv], [enable zdfhbbtv @<:@default=yes@:>@]),
	[enable_zdfhbbtv="$enableval"],
	[enable_zdfhbbtv="$enable_all"])
AM_CONDITIONAL(ENABLE_ZDFHBBTV, test "$enable_zdfhbbtv" = "yes")

dnl enable n_libraries by conditions set above
AM_CONDITIONAL(ENABLE_N_LIBRARIES, test "$enable_mediathek" = "yes")

# ----------------------------------------------------------------------------
# Lua: scripts-lua/plugins/webtv/
# ----------------------------------------------------------------------------

AC_ARG_ENABLE(filmon,
	AS_HELP_STRING([--enable-filmon], [enable webtv filmon @<:@default=yes@:>@]),
	[enable_filmon="$enableval"],
	[enable_filmon="$enable_all"])
AM_CONDITIONAL(ENABLE_FILMON, test "$enable_filmon" = "yes")

AC_ARG_ENABLE(plutotv,
	AS_HELP_STRING([--enable-plutotv], [enable webtv plutotv @<:@default=yes@:>@]),
	[enable_plutotv="$enableval"],
	[enable_plutotv="$enable_all"])
AM_CONDITIONAL(ENABLE_PLUTOTV, test "$enable_plutotv" = "yes")

AC_ARG_ENABLE(rakutentv,
	AS_HELP_STRING([--enable-rakutentv], [enable webtv rakutentv @<:@default=yes@:>@]),
	[enable_rakutentv="$enableval"],
	[enable_rakutentv="$enable_all"])
AM_CONDITIONAL(ENABLE_RAKUTENTV, test "$enable_rakutentv" = "yes")

AC_ARG_ENABLE(sportschau,
	AS_HELP_STRING([--enable-sportschau], [enable webtv sportschau @<:@default=yes@:>@]),
	[enable_sportschau="$enableval"],
	[enable_sportschau="$enable_all"])
AM_CONDITIONAL(ENABLE_SPORTSCHAU, test "$enable_sportschau" = "yes")

AC_ARG_ENABLE(yt_live,
	AS_HELP_STRING([--enable-yt_live], [enable webtv yt_live @<:@default=yes@:>@]),
	[enable_yt_live="$enableval"],
	[enable_yt_live="$enable_all"])
AM_CONDITIONAL(ENABLE_YT_LIVE, test "$enable_yt_live" = "yes")

AC_ARG_ENABLE(zdfsport,
	AS_HELP_STRING([--enable-zdfsport], [enable webtv zdfsport @<:@default=yes@:>@]),
	[enable_zdfsport="$enableval"],
	[enable_zdfsport="$enable_all"])
AM_CONDITIONAL(ENABLE_ZDFSPORT, test "$enable_zdfsport" = "yes")

# ----------------------------------------------------------------------------
# Python: scripts-py/
# ----------------------------------------------------------------------------

# BOXTYPEs that have python
case "$BOXTYPE" in
	coolstream)
		have_python=no
	;;
	*)
		have_python=yes
	;;
esac
AM_CONDITIONAL(HAVE_PYTHON, test "$have_python" = "yes")

# ----------------------------------------------------------------------------
# Python: scripts-py/plugins/<plugin>/
# ----------------------------------------------------------------------------

AC_ARG_ENABLE(apiinfo,
	AS_HELP_STRING([--enable-apiinfo], [enable apiinfo (python) @<:@default=no@:>@]),
	[enable_apiinfo="$enableval"],
	[enable_apiinfo="no"])
AM_CONDITIONAL(ENABLE_APIINFO, test "$enable_apiinfo" = "yes" -a "$have_python" = "yes")

AC_ARG_ENABLE(apitest,
	AS_HELP_STRING([--enable-apitest], [enable apitest (python) @<:@default=no@:>@]),
	[enable_apitest="$enableval"],
	[enable_apitest="no"])
AM_CONDITIONAL(ENABLE_APITEST, test "$enable_apitest" = "yes" -a "$have_python" = "yes")

AC_ARG_ENABLE(replay-py,
	AS_HELP_STRING([--enable-replay-py], [enable replay plugin (python) @<:@default=no@:>@]),
	[enable_replay_py="$enableval"],
	[enable_replay_py="no"])
AM_CONDITIONAL(ENABLE_REPLAY_PY, test "$enable_replay_py" = "yes" -a "$have_python" = "yes")

# ----------------------------------------------------------------------------
# Python: scripts-py/plugins/webtv/
# ----------------------------------------------------------------------------

AC_ARG_ENABLE(streamlink,
	AS_HELP_STRING([--enable-streamlink], [enable webtv streamlink (python) @<:@default=yes with python@:>@]),
	[enable_streamlink="$enableval"],
	[enable_streamlink="$enable_all"])
AM_CONDITIONAL(ENABLE_STREAMLINK, test "$enable_streamlink" = "yes" -a "$have_python" = "yes")

AC_ARG_ENABLE(streamlink-plutotv,
	AS_HELP_STRING([--enable-streamlink-plutotv], [enable webtv streamlink plutotv (python) @<:@default=yes with python@:>@]),
	[enable_streamlink_plutotv="$enableval"],
	[enable_streamlink_plutotv="$enable_all"])
AM_CONDITIONAL(ENABLE_STREAMLINK_PLUTOTV, test "$enable_streamlink_plutotv" = "yes" -a "$enable_streamlink" = "yes" -a "$have_python" = "yes")

AC_ARG_ENABLE(streamlink-samsungtvplus,
	AS_HELP_STRING([--enable-streamlink-samsungtvplus], [enable webtv streamlink samsungtvplus (python) @<:@default=yes with python@:>@]),
	[enable_streamlink_samsungtvplus="$enableval"],
	[enable_streamlink_samsungtvplus="$enable_all"])
AM_CONDITIONAL(ENABLE_STREAMLINK_SAMSUNGTVPLUS, test "$enable_streamlink_samsungtvplus" = "yes" -a "$enable_streamlink" = "yes" -a "$have_python" = "yes")

# ----------------------------------------------------------------------------
# shell: scripts-sh/plugins/<plugin>/
# ----------------------------------------------------------------------------

AC_ARG_ENABLE(autoreboot,
	AS_HELP_STRING([--enable-autoreboot], [enable autoreboot @<:@default=yes@:>@]),
	[enable_autoreboot="$enableval"],
	[enable_autoreboot="$enable_all"])
AM_CONDITIONAL(ENABLE_AUTOREBOOT, test "$enable_autoreboot" = "yes")

AC_ARG_ENABLE(dropbox_uploader,
	AS_HELP_STRING([--enable-dropbox_uploader], [enable dropbox_uploader @<:@default=yes@:>@]),
	[enable_dropbox_uploader="$enableval"],
	[enable_dropbox_uploader="$enable_all"])
AM_CONDITIONAL(ENABLE_DROPBOX_UPLOADER, test "$enable_dropbox_uploader" = "yes")

AC_ARG_ENABLE(epgscan,
	AS_HELP_STRING([--enable-epgscan], [enable epgscan @<:@default=yes@:>@]),
	[enable_epgscan="$enableval"],
	[enable_epgscan="$enable_all"])
AM_CONDITIONAL(ENABLE_EPGSCAN, test "$enable_epgscan" = "yes")

AC_ARG_ENABLE(imgbackup,
	AS_HELP_STRING([--enable-imgbackup], [enable imgbackup @<:@default=yes@:>@]),
	[enable_imgbackup="$enableval"],
	[enable_imgbackup="$enable_all"])
AM_CONDITIONAL(ENABLE_IMGBACKUP, test "$enable_imgbackup" = "yes")

AC_ARG_ENABLE(mountpointmanagement,
	AS_HELP_STRING([--enable-mountpointmanagement], [enable mountpointmanagement @<:@default=yes@:>@]),
	[enable_mountpointmanagement="$enableval"],
	[enable_mountpointmanagement="$enable_all"])
AM_CONDITIONAL(ENABLE_MOUNTPOINTMANAGEMENT, test "$enable_mountpointmanagement" = "yes")

AC_ARG_ENABLE(pr-auto-timer,
	AS_HELP_STRING([--enable-pr-auto-timer], [enable pr-auto-timer @<:@default=yes@:>@]),
	[enable_pr_auto_timer="$enableval"],
	[enable_pr_auto_timer="$enable_all"])
AM_CONDITIONAL(ENABLE_PR_AUTO_TIMER, test "$enable_pr_auto_timer" = "yes")

AC_ARG_ENABLE(smarthomeinfo,
	AS_HELP_STRING([--enable-smarthomeinfo], [enable smarthomeinfo @<:@default=yes@:>@]),
	[enable_smarthomeinfo="$enableval"],
	[enable_smarthomeinfo="$enable_all"])
AM_CONDITIONAL(ENABLE_SMARTHOMEINFO, test "$enable_smarthomeinfo" = "yes")

AC_ARG_ENABLE(wortraten,
	AS_HELP_STRING([--enable-wortraten], [enable wortraten @<:@default=no@:>@]),
	[enable_wortraten="$enableval"],
	[enable_wortraten="no"])
AM_CONDITIONAL(ENABLE_WORTRATEN, test "$enable_wortraten" = "yes")

AC_CONFIG_FILES([
Makefile
asc2uni/Makefile
cooliTSclimax/Makefile
data/Makefile
data/fonts/Makefile
emmrd/Makefile
FritzCallMonitor/Makefile
FritzInfoMonitor/Makefile
getrc/Makefile
initfb/Makefile
input/Makefile
logomask/Makefile
logoview/Makefile
msgbox/Makefile
oled_ctrl/Makefile
oscammon/Makefile
satfind/Makefile
scripts-lua/Makefile
scripts-lua/plugins/Makefile
scripts-lua/plugins/2webTVxml/Makefile
scripts-lua/plugins/add-locale/Makefile
scripts-lua/plugins/ard_mediathek/Makefile
scripts-lua/plugins/clevertanken/Makefile
scripts-lua/plugins/dailyme/Makefile
scripts-lua/plugins/epgfilter/Makefile
scripts-lua/plugins/EPGscan-setup/Makefile
scripts-lua/plugins/favorites2bin/Makefile
scripts-lua/plugins/freeze/Makefile
scripts-lua/plugins/FritzInfoMonitor-setup/Makefile
scripts-lua/plugins/heizoelpreise/Makefile
scripts-lua/plugins/LocalTV/Makefile
scripts-lua/plugins/logoupdater/Makefile
scripts-lua/plugins/mediathek/Makefile
scripts-lua/plugins/mtv/Makefile
scripts-lua/plugins/n_libraries/Makefile
scripts-lua/plugins/netzkino/Makefile
scripts-lua/plugins/ni-xstreamity/Makefile
scripts-lua/plugins/openvpn-setup/Makefile
scripts-lua/plugins/openvpn-setup/openvpn-setup/Makefile
scripts-lua/plugins/plutotv-update/Makefile
scripts-lua/plugins/plutotv-vod/Makefile
scripts-lua/plugins/replay-lua/Makefile
scripts-lua/plugins/rcu_switcher/Makefile
scripts-lua/plugins/rss/Makefile
scripts-lua/plugins/spiegel-tv-doc/Makefile
scripts-lua/plugins/stb-startup/Makefile
scripts-lua/plugins/stb-startup-ddt/Makefile
scripts-lua/plugins/tierwelt/Makefile
scripts-lua/plugins/userbouquets/Makefile
scripts-lua/plugins/webradio/Makefile
scripts-lua/plugins/webtv/Makefile
scripts-lua/plugins/zdfhbbtv/Makefile
scripts-py/Makefile
scripts-py/plugins/Makefile
scripts-py/plugins/webtv/Makefile
scripts-py/plugins/apiinfo/Makefile
scripts-py/plugins/apitest/Makefile
scripts-py/plugins/replay-py/Makefile
scripts-sh/Makefile
scripts-sh/plugins/Makefile
scripts-sh/plugins/autoreboot/Makefile
scripts-sh/plugins/dropbox_uploader/Makefile
scripts-sh/plugins/EPGscan/Makefile
scripts-sh/plugins/get-compiler/Makefile
scripts-sh/plugins/imgbackup/Makefile
scripts-sh/plugins/mountpointmanagement/Makefile
scripts-sh/plugins/plugins-hide/Makefile
scripts-sh/plugins/pr-auto-timer/Makefile
scripts-sh/plugins/smarthomeinfo/Makefile
scripts-sh/plugins/wortraten/Makefile
shellexec/Makefile
shellexec/shellexec.conf
showiframe/Makefile
stbup/Makefile
sysinfo/Makefile
turnoff_power/Makefile
tuxcal/Makefile
tuxcal/daemon/Makefile
tuxcom/Makefile
tuxmail/Makefile
tuxmail/daemon/Makefile
tuxwetter/Makefile
tuxwetter/icons/Makefile
vinfo/Makefile
])

# init scripts
AC_CONFIG_FILES([
scripts-sh/plugins/plugins-hide/plugins-hide
])

AC_OUTPUT
