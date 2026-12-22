#!/system/bin/sh
# Hold the session lock until recovery completes, even if the worker dies.
sh ./run.sh "$1" 9>&- &
worker=$!
trap 'kill "$worker" 2>/dev/null; wait "$worker"' TERM INT
wait "$worker"
if [ -f powered ] || [ -f voted ]; then
 sh ./run.sh recover
fi
