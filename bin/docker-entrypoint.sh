#!/bin/bash -e

# Enable jemalloc for reduced memory usage and latency.
if [ -z "${LD_PRELOAD+x}" ]; then
    LD_PRELOAD=$(find /usr/lib -name libjemalloc.so.2 -print -quit)
    export LD_PRELOAD
fi

# This script is run as the 'rails' user (UID 1000)
echo "Running entrypoint as $(whoami)..."

# The log and tmp directories are now managed by Docker volumes,
# so we only need to fix permissions for files mounted from the host.
echo "Fixing host file permissions..."
if [ -f /rails/config/master.key ]; then
  # Ensure the master key is readable by the rails user.
  sudo chmod 0664 /rails/config/master.key
fi

# Remove a potentially stale server.pid file
echo "Removing stale server.pid..."
rm -f /rails/tmp/pids/server.pid

mkdir -p /rails/tmp/pids

echo "Preparing database..."
# If running the rails server, prepare the database.
if [ "${1}" = "bin/rails" ] && [ "${2}" = "server" ]; then
  bin/rails db:prepare
fi

echo "Executing command: $@"
exec "$@"