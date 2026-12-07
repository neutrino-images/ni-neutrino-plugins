#!/bin/sh

PIDFILE=/var/run/logomask.pid

# The PID file can outlive its logomask, and its number can pass to another
# process: stop the process only when it is named logomask, else start one.
PID=
[ -r $PIDFILE ] && read -r PID < $PIDFILE
case "$PID" in
	''|*[!0-9]*) PID= ;;
esac

if [ -n "$PID" ] && [ "$(cat "/proc/$PID/comm" 2>/dev/null)" = logomask ]; then
	echo "stopping logomask"
	kill -TERM "$PID"
else
	logomask
fi

exit 0
