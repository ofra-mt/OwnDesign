#!/bin/sh
# Writes js/config.js from env at container start; refuses to start without the values.
set -eu
for name in API_URL SUPABASE_URL SUPABASE_PUBLISHABLE_KEY; do
  eval "value=\${$name:-}"
  if [ -z "$value" ]; then
    echo "40-config.sh: required environment variable $name is not set" >&2
    exit 1
  fi
done
envsubst '${API_URL} ${SUPABASE_URL} ${SUPABASE_PUBLISHABLE_KEY}' \
  < /etc/nginx/config.js.template > /usr/share/nginx/html/js/config.js
