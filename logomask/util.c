/*
	Copyright (C) 2026 Tuxbox-Project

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

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "util.h"

/* PID from the file; 0 without a file or without a number in it that names one process */
static int read_pid(const char *pidfile)
{
	FILE *fd;
	int pid = 0;

	if (!(fd = fopen(pidfile, "r")))
		return 0;
	if (fscanf(fd, "%d", &pid) != 1 || pid <= 1)
		pid = 0;
	fclose(fd);
	return pid;
}

/* The PID file can outlive the logomask that wrote it, and its number can pass
   to another process: the PID counts only while the process under it is named
   logomask and is not the caller. */
int logomask_pid(const char *pidfile)
{
	char path[32], name[32];
	FILE *fd;
	int pid = read_pid(pidfile);

	if (!pid || pid == getpid())
		return 0;
	snprintf(path, sizeof(path), "/proc/%d/comm", pid);
	if (!(fd = fopen(path, "r")))
		return 0;
	if (!fgets(name, sizeof(name), fd))
		name[0] = 0;
	fclose(fd);
	name[strcspn(name, "\n")] = 0;
	return strcmp(name, "logomask") ? 0 : pid;
}

/* A line belongs to the channel whose id is its first field. The id anywhere
   else in the line does not count: ids come without leading zeros, so one can
   be the tail of another. */
int chan_line(const char *line, const char *id)
{
	size_t n = strlen(id);

	return n && !strncmp(line, id, n) && (line[n] == ',' || !line[n]);
}

/* pzapit answers the question for a display mode with the number of the
   mode, the last word of its answer. The masks are stored per mode, and for
   a number that is none from 0 to max there are no masks. */
int mode_number(const char *answer, int max)
{
	const char *word = strrchr(answer, ' ');
	char *end;
	long n;

	word = word ? word + 1 : answer;
	n = strtol(word, &end, 10);
	if (end == word || *end || n < 0 || n > max)
		return -1;
	return (int)n;
}
