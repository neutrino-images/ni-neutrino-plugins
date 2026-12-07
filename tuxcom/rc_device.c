/*
	Copyright (C) 2026 Tuxbox-Project (lookup of the event handler)

	License: GPL

	This program is free software; you can redistribute it and/or modify
	it under the terms of the GNU General Public License as published by
	the Free Software Foundation; either version 2 of the License, or
	(at your option) any later version.

	This program is distributed in the hope that it will be useful,
	but WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
	GNU General Public License for more details.

	You should have received a copy of the GNU General Public License
	along with this program; if not, write to the Free Software
	Foundation, Inc., 675 Mass Ave, Cambridge, MA 02139, USA.
*/

#define _GNU_SOURCE
#include <ctype.h>
#include <errno.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include "rc_device.h"
#include <rc_device_hardcoded.h>

/* fields of a device entry in /proc/bus/input/devices */
#define NAME_FIELD	"N: Name="
#define HANDLERS_FIELD	"H: Handlers="

/* the device can be opened for reading */
static int usable(const char *dev)
{
	int fd = open(dev, O_RDONLY);

	if (fd < 0)
		return 0;
	close(fd);
	return 1;
}

/*
 * Return the number of the first handler named eventN in a blank-separated
 * list of handler names, or -1 if the list has none.
 */
static int event_number(const char *list)
{
	char *end;
	long n;

	while (list)
	{
		while (*list == ' ')
			list++;

		if (!strncmp(list, "event", 5) && isdigit((unsigned char)list[5]))
		{
			errno = 0;
			n = strtol(list + 5, &end, 10);
			if (!errno && n <= INT_MAX && (*end == ' ' || *end == '\n' || *end == '\0'))
				return (int)n;
		}
		list = strchr(list, ' ');
	}
	return -1;
}

void get_rc_device(char *rc_device)
{
	char *line = NULL;
	size_t size = 0;
	int event = -1;
	FILE *f;

	if (access("/dev/input/nevis_ir", F_OK) == 0)
	{
		sprintf(rc_device, "%s", "/dev/input/nevis_ir");
		return;
	}

	if ((f = fopen("/proc/bus/input/devices", "r")))
	{
		while (getline(&line, &size, f) != -1)
		{
			if (strncmp(line, NAME_FIELD, strlen(NAME_FIELD)) || !strstr(line, "advanced remote control"))
				continue;

			/* the entry of a device ends at the next empty line */
			while (event < 0 && getline(&line, &size, f) != -1 && line[0] != '\n')
			{
				if (!strncmp(line, HANDLERS_FIELD, strlen(HANDLERS_FIELD)))
					event = event_number(line + strlen(HANDLERS_FIELD));
			}
			break;
		}
		free(line);
		fclose(f);
	}
	if (event >= 0)
	{
		sprintf(rc_device, "/dev/input/event%d", event);
		return;
	}

	/* no remote control in the device list: the fixed device of the box model */
	if (usable(RC_DEVICE))
		sprintf(rc_device, "%s", RC_DEVICE);
	else if (usable(RC_DEVICE_FALLBACK))
		sprintf(rc_device, "%s", RC_DEVICE_FALLBACK);
	else
		sprintf(rc_device, "%s", "/dev/input/event0");
}
