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

#ifndef __UTIL_H__
#define __UTIL_H__

#include <stdio.h>

/* PID of the running logomask that the PID file names, 0 when it names none */
int logomask_pid(const char *pidfile);

/* 1 when the line of the config file holds the masks of the channel with this id */
int chan_line(const char *line, const char *id);

/* display mode that an answer of pzapit names, -1 when it names none from 0 to max */
int mode_number(const char *answer, int max);

/* popen(cmd, "r") and pclose() with the command in a process group of its
   own, for one command at a time */
FILE *cmd_open(const char *cmd);
int cmd_close(FILE *fh);
/* system(cmd) the same way, as two calls: cmd_start() starts the command and
   is 0 when it could not, cmd_end() waits for it. Its status as waitpid()
   gives it, -1 when there is none to get. */
int cmd_start(const char *cmd);
int cmd_end(void);

/* for a signal handler: passes the signal on to the command that runs */
void cmd_signal(int signum);

#endif
