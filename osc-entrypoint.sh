#!/bin/bash
set -e

# === Section 1: Port Configuration ===
BIND_PORT="${PORT:-8080}"
export NTFY_LISTEN_HTTP=":${BIND_PORT}"

# === Section 2: OSC Public URL Configuration ===
if [ -n "$OSC_HOSTNAME" ]; then
  export NTFY_BASE_URL="https://${OSC_HOSTNAME}"
fi

# === Section 3: DATABASE_URL Parsing ===
# If DATABASE_URL is set, pass it through as NTFY_DATABASE_URL (PostgreSQL)
if [ -n "$DATABASE_URL" ]; then
  export NTFY_DATABASE_URL="$DATABASE_URL"
fi

# === Section 4: Persistent Storage Path Configuration ===
# ntfy treats file-based and database storage as mutually exclusive:
# if DATABASE_URL is set, cache-file and auth-file must NOT be set.
if [ -z "$DATABASE_URL" ]; then
  if [ -z "$NTFY_CACHE_FILE" ]; then
    export NTFY_CACHE_FILE="/var/cache/ntfy/cache.db"
  fi
  if [ -z "$NTFY_AUTH_FILE" ]; then
    export NTFY_AUTH_FILE="/var/cache/ntfy/auth.db"
  fi
fi

# attachment-cache-dir requires base-url to be set (ntfy enforces this)
if [ -n "$NTFY_BASE_URL" ] && [ -z "$NTFY_ATTACHMENT_CACHE_DIR" ]; then
  export NTFY_ATTACHMENT_CACHE_DIR="/var/cache/ntfy/attachments"
fi

# === Section 5: Default behind-proxy setting for OSC ===
# OSC always puts a reverse proxy in front of the service
export NTFY_BEHIND_PROXY="${NTFY_BEHIND_PROXY:-true}"

# === Section 6: Execute the original command ===
exec "$@"
