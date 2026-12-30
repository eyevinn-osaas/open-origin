#!/bin/bash
set -euo pipefail

PORT="${PORT:-8080}"
case "$PORT" in
  18080|18081|18082) echo "PORT=$PORT is used internally, choose another" >&2; exit 1 ;;
  *[!0-9]*|'') echo "PORT must be a number" >&2; exit 1 ;;
esac

# The CMAF-Ingest door always exists and always asks for a bearer token.
# Without an IngestToken it gets a random one, which leaves it closed.
if [ -n "${IngestToken:-}" ]; then
  INGEST_TOKEN="$IngestToken"
fi
if [ -z "${INGEST_TOKEN:-}" ]; then
  INGEST_TOKEN="$(head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n')"
fi
if [ "${#INGEST_TOKEN}" -lt 32 ]; then
  echo "IngestToken must be at least 32 random characters (openssl rand -hex 32)" >&2
  exit 1
fi
export INGEST_TOKEN
unset IngestToken

mkdir -p /data/segments
if [ ! -e /data/config.cue ]; then
  cp /etc/open-origin/config.default.cue /data/config.cue
fi

sed "s/__PORT__/${PORT}/" /etc/open-origin/nginx.conf.template > /tmp/nginx.conf

# -h: never follow a symlink out of the volume.
chown -Rh origin:origin /data

# nginx runs beside the node; the node stays PID 1 and gets the signals.
su-exec origin nginx -c /tmp/nginx.conf -e stderr -g 'daemon off;' &

if [ -n "${OSC_HOSTNAME:-}" ]; then
  echo "open-origin console: https://${OSC_HOSTNAME}/"
  echo "open-origin HLS:     https://${OSC_HOSTNAME}/channels/<channel>/hls/index.m3u8"
  echo "open-origin DASH:    https://${OSC_HOSTNAME}/channels/<channel>/dash/manifest.mpd"
fi

if [ "${1:-}" = "open-origin" ] && [ -n "${LogLevel:-}" ]; then
  set -- "$@" -log-level "$LogLevel"
fi

exec su-exec origin "$@"
