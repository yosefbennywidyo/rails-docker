#!/bin/bash -e

# --- TEMPORARY FIX: Adjust permissions for volume-mounted files ---
# Fix ownership for the non-root user (assuming UID 1000 or 'rails')
chown -R 1000:1000 /rails

# Fix permissions for sensitive config files
chmod 0600 /rails/config/master.key 

# Fix permissions for the log directory
chmod 0775 /rails/log

# Create development.log if it doesn't exist and set permissions
touch /rails/log/development.log
chmod 0664 /rails/log/development.log
# ------------------------------------------------------------------

# Remove a potentially stale server.pid file
if [ -f /rails/tmp/pids/server.pid ]; then
  rm /rails/tmp/pids/server.pid
fi

# If running the rails server then create or migrate existing database
if [ "${@: -2:1}" == "./bin/rails" ] && [ "${@: -1:1}" == "server" ]; then
  ./bin/rails db:prepare
fi

# Run the CMD as the non-root user (e.g., rails)
exec su -s /bin/bash -c "$@" rails