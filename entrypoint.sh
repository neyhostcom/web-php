#!/bin/sh
# Wings gives the command of the server in STARTUP, with {{VARIABLE}} for its variables.
cd /home/container || exit 1
umask 022
command=$(printf '%s' "$STARTUP" | sed -e 's/{{/${/g' -e 's/}}/}/g')
eval "exec $command"
