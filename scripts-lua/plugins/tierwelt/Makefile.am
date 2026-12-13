plugindir = $(PLUGINDIR)

plugin_DATA = \
	tierwelt.cfg \
	tierwelt.lua \
	tierwelt_hint.png

# The channel logo is named after the channel, with a space in it. Automake's
# DATA rules split their file lists at spaces, so a logo_DATA would install
# "TIERWELT" and "live.png"; install it here, quoted, the way they would.
logodir = $(ICONSDIR)/logo
logo = TIERWELT live.png

install-data-local:
	$(MKDIR_P) '$(DESTDIR)$(logodir)'
	$(INSTALL_DATA) '$(srcdir)/$(logo)' '$(DESTDIR)$(logodir)/$(logo)'

uninstall-local:
	rm -f '$(DESTDIR)$(logodir)/$(logo)'
