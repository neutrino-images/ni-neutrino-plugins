PREFIX            ?= /usr/share/tuxbox/neutrino
PLUGIN_SUBDIR     ?= plugins
LUAPLUGIN_SUBDIR  ?= luaplugins
DESTDIR           ?=

# Neutrino's configuration directory. When it is set, "make install" also
# puts the example configuration there, but never over an existing one: it
# holds the user's API key and location.
CONFIGDIR         ?=

PROGRAM_PREFIX         ?=
PROGRAM_SUFFIX         ?=
PROGRAM_TRANSFORM_NAME ?=

PLUGIN_NAME   := clevertanken
PLUGIN_DIR    :=
LUAPLUGIN_DIR :=

# Allow absolute PLUGIN_DIR/LUAPLUGIN_DIR (e.g. passed from a recipe via
# N_PLUGIN_DIR/N_LUAPLUGIN_DIR)
ifeq ($(PLUGIN_DIR),)
  ifneq ($(PLUGIN_SUBDIR),)
    PLUGIN_DIR := $(PREFIX)/$(PLUGIN_SUBDIR)
  endif
endif
ifeq ($(LUAPLUGIN_DIR),)
  ifneq ($(LUAPLUGIN_SUBDIR),)
    LUAPLUGIN_DIR := $(PREFIX)/$(LUAPLUGIN_SUBDIR)
  endif
endif

SOURCE_DIR  ?= $(CURDIR)/plugin
PLUGIN_SRC  := $(SOURCE_DIR)/$(PLUGIN_NAME)
PLUGIN_LUA  := $(SOURCE_DIR)/$(PLUGIN_NAME).lua
PLUGIN_CFG  := $(SOURCE_DIR)/$(PLUGIN_NAME).cfg
PLUGIN_CONF := $(SOURCE_DIR)/$(PLUGIN_NAME).conf

INSTALL ?= install
RM      ?= rm -f
RMR     ?= rm -rf
LN      ?= ln -sf
MKDIR   ?= install -d
LUA     ?= luajit

all:
	@echo "Nothing to build - Lua plugin"

define compute_names
name='$(PLUGIN_NAME)'; \
name="$(PROGRAM_PREFIX)$${name}$(PROGRAM_SUFFIX)"; \
if [ -n "$(PROGRAM_TRANSFORM_NAME)" ]; then \
	name=$$(printf '%s' "$$name" | sed '$(PROGRAM_TRANSFORM_NAME)'); \
fi; \
lua_dst="$$name.lua"; \
cfg_dst="$$name.cfg"; \
dir_dst="$$name"
endef

PRIMARY_DIR := $(LUAPLUGIN_DIR)
ifeq ($(strip $(PRIMARY_DIR)),)
PRIMARY_DIR := $(PLUGIN_DIR)
endif
SECONDARY_DIR :=
ifneq ($(strip $(PRIMARY_DIR)),$(strip $(PLUGIN_DIR)))
SECONDARY_DIR := $(PLUGIN_DIR)
endif

# Files are installed one by one instead of "cp -a" so that no build host
# uid/gid ends up in a package.
define install_target
@set -e; \
$(call compute_names); \
if [ -n "$1" ]; then \
	$(MKDIR) "$1"; \
	$(MKDIR) "$1/$$dir_dst"; \
	$(INSTALL) -m 0644 "$(PLUGIN_LUA)" "$1/$$lua_dst"; \
	$(INSTALL) -m 0644 "$(PLUGIN_CFG)" "$1/$$cfg_dst"; \
	$(INSTALL) -m 0644 "$(PLUGIN_SRC)/VERSION" "$1/$$dir_dst/VERSION"; \
fi
endef

define uninstall_target
@set -e; \
$(call compute_names); \
if [ -n "$1" ]; then \
	$(RM) "$1/$$lua_dst"; \
	$(RM) "$1/$$cfg_dst"; \
	$(RMR) "$1/$$dir_dst"; \
fi
endef

# The secondary directory only gets links, so both plugin paths always serve
# identical content.
define link_target
@set -e; \
$(call compute_names); \
src="$(abspath $(DESTDIR)$1)"; \
dst="$2"; \
rel_prefix=""; \
if [ "$(dir $(PRIMARY_DIR))" = "$(dir $(SECONDARY_DIR))" ]; then \
	rel_prefix="../$(notdir $(PRIMARY_DIR))"; \
fi; \
if [ -n "$$dst" ]; then \
	$(MKDIR) "$$dst"; \
	$(RMR) "$$dst/$$lua_dst" "$$dst/$$cfg_dst" "$$dst/$$dir_dst"; \
	if [ -n "$$rel_prefix" ]; then \
		$(LN) "$$rel_prefix/$$lua_dst" "$$dst/$$lua_dst"; \
		$(LN) "$$rel_prefix/$$cfg_dst" "$$dst/$$cfg_dst"; \
		$(LN) "$$rel_prefix/$$dir_dst" "$$dst/$$dir_dst"; \
	else \
		$(LN) "$$src/$$lua_dst" "$$dst/$$lua_dst"; \
		$(LN) "$$src/$$cfg_dst" "$$dst/$$cfg_dst"; \
		$(LN) "$$src/$$dir_dst" "$$dst/$$dir_dst"; \
	fi; \
fi
endef

# The configuration keeps its name under PROGRAM_PREFIX/SUFFIX: the plugin
# opens clevertanken.conf by that name.
define install_config
@set -e; \
conf="$(DESTDIR)$(CONFIGDIR)/$(PLUGIN_NAME).conf"; \
$(MKDIR) "$(DESTDIR)$(CONFIGDIR)"; \
if [ -e "$$conf" ]; then \
	echo "keeping existing $$conf"; \
else \
	$(INSTALL) -m 0644 "$(PLUGIN_CONF)" "$$conf"; \
fi
endef

install:
ifeq ($(strip $(PRIMARY_DIR)),)
	@true
else
	$(call install_target,$(DESTDIR)$(PRIMARY_DIR))
endif
ifneq ($(strip $(SECONDARY_DIR)),)
	$(call link_target,$(PRIMARY_DIR),$(DESTDIR)$(SECONDARY_DIR))
endif
ifneq ($(strip $(CONFIGDIR)),)
	$(call install_config)
endif

# The configuration, favorites, cache and price history in CONFIGDIR are
# the user's data and stay.
uninstall:
ifeq ($(strip $(PRIMARY_DIR)),)
	@true
else
	$(call uninstall_target,$(DESTDIR)$(PRIMARY_DIR))
endif
ifneq ($(strip $(SECONDARY_DIR)),)
	$(call uninstall_target,$(DESTDIR)$(SECONDARY_DIR))
endif

# The box has no standalone Lua interpreter; luajit speaks the same 5.1
# dialect, so a parse check here catches a broken file before a build.
check:
	$(LUA) -e 'assert(loadfile("$(PLUGIN_LUA)"))'

clean:
	@echo "Nothing to clean"

.PHONY: all install uninstall check clean
