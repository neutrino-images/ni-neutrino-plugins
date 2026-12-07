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

#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/wait.h>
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

/* process group of the command that runs, 0 when none does */
static volatile sig_atomic_t cmd_group = 0;

/* For a signal handler: passes the signal on to the command that runs. */
void cmd_signal(int signum)
{
	pid_t group = cmd_group;
	int saved = errno;

	if (group)
		kill(-group, signum);
	/* the code the handler interrupts may be about to read errno */
	errno = saved;
}

/* Starts the command through the shell, in a process group of its own: that
   way cmd_signal() reaches the command and what it starts, and nothing else.
   out becomes the standard output of the command, -1 leaves that as it is.
   One command at a time; 0 when it could not be started. */
static pid_t cmd_start(const char *cmd, int out)
{
	struct sigaction sa;
	sigset_t all, old;
	pid_t pid;
	int s;

	if (cmd_group)
		return 0;
	/* no signal between the start of the command and the note of its group */
	sigfillset(&all);
	sigprocmask(SIG_BLOCK, &all, &old);
	pid = fork();
	if (pid == 0) {
		setpgid(0, 0);
		/* the handlers of the caller are not for the command */
		for (s = 1; s < NSIG; s++)
			if (!sigaction(s, NULL, &sa) && sa.sa_handler != SIG_IGN)
				signal(s, SIG_DFL);
		sigprocmask(SIG_SETMASK, &old, NULL);
		if (out == STDOUT_FILENO)
			fcntl(out, F_SETFD, 0);
		else if (out >= 0)
			dup2(out, STDOUT_FILENO);
		execl("/bin/sh", "sh", "-c", cmd, (char *)NULL);
		_exit(127);
	}
	if (pid > 0) {
		/* from here as well: the command may not have come to it yet */
		setpgid(pid, pid);
		cmd_group = pid;
	}
	sigprocmask(SIG_SETMASK, &old, NULL);
	return pid > 0 ? pid : 0;
}

/* Waits for the command that runs. Its status as waitpid() gives it, -1 when
   there is none to get. */
static int cmd_end(void)
{
	pid_t pid = cmd_group;
	int status = -1;

	if (!pid)
		return -1;
	while (waitpid(pid, &status, 0) == -1) {
		/* no status where the kernel reaps the children of the caller */
		if (errno != EINTR) {
			status = -1;
			break;
		}
	}
	cmd_group = 0;
	return status;
}

FILE *cmd_open(const char *cmd)
{
	int fd[2];
	FILE *fh;

	if (cmd_group || pipe(fd) == -1)
		return NULL;
	/* the pipe is for this command, not for the ones after it */
	fcntl(fd[0], F_SETFD, FD_CLOEXEC);
	fcntl(fd[1], F_SETFD, FD_CLOEXEC);
	if (!cmd_start(cmd, fd[1])) {
		close(fd[0]);
		close(fd[1]);
		return NULL;
	}
	close(fd[1]);
	if (!(fh = fdopen(fd[0], "r"))) {
		close(fd[0]);
		cmd_end();
	}
	return fh;
}

int cmd_close(FILE *fh)
{
	fclose(fh);
	return cmd_end();
}
