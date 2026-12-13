plugindir = $(PLUGINDIR)

plugin_DATA = \
	tierwelt.cfg \
	tierwelt.lua \
	tierwelt_hint.png

# doesn't work; see below
#logodir = $(ICONSDIR)/logo

#logo_DATA = \
#	TIERWELT live.png

# workaround to install channellogo with space in filename
install-exec-local:
	install -D -m 0755 $(srcdir)/"TIERWELT live.png" $(DESTDIR)$(ICONSDIR)/logo/"TIERWELT live.png"

uninstall-hook:
	rm -f $(DESTDIR)$(ICONSDIR)/logo/"TIERWELT live.png"
