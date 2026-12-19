#!/usr/bin/env bash
# atomducky-tunnel.sh — expose the AtomDucky web UI to the internet via ngrok,
# and push the public URL to the board so its status bar shows it.
#
# ngrok runs on THIS computer, which must be on the same network as the Pico.
# The Pico (CircuitPython) cannot run ngrok itself; this forwards ngrok's public
# HTTPS URL to the Pico's LAN address (IP:4774).
#
# SECURITY: the AtomDucky panel injects keystrokes and runs attacks. Exposing it
# to the internet is risky, so this script REQUIRES basic-auth and refuses to run
# without it. Only tunnel when you need to; press Ctrl-C to stop and close it.
#
# Setup:
#   1. Install ngrok and create an account (see the repo README).
#   2. cp scripts/ngrok.env.example scripts/ngrok.env   # gitignored
#      and fill in NGROK_AUTHTOKEN, TUNNEL_USER, TUNNEL_PASS.
#   3. ./scripts/atomducky-tunnel.sh 10.56.2.80         # or set PICO_IP in ngrok.env
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="$ROOT/scripts/ngrok.env"

die() { printf '\e[1;31m[!]\e[0m %s\n' "$*" >&2; exit 1; }
log() { printf '\e[1;36m[*]\e[0m %s\n' "$*"; }

[[ -f "$ENV_FILE" ]] || die "no $ENV_FILE — run: cp scripts/ngrok.env.example scripts/ngrok.env  and fill it in"
set -a; . "$ENV_FILE"; set +a

: "${NGROK_AUTHTOKEN:?set NGROK_AUTHTOKEN in scripts/ngrok.env}"
: "${TUNNEL_USER:?set TUNNEL_USER in scripts/ngrok.env (auth is required)}"
: "${TUNNEL_PASS:?set TUNNEL_PASS in scripts/ngrok.env (auth is required)}"

PICO_IP="${1:-${PICO_IP:-}}"
[[ -n "$PICO_IP" ]] || die "pass the Pico IP as the first argument, or set PICO_IP in ngrok.env"
PICO_PORT="${PICO_PORT:-4774}"
: "${NGROK_EXTRA_ARGS:=}"
NGROK_API="${NGROK_API:-http://127.0.0.1:4040}"
BOARD="http://$PICO_IP:$PICO_PORT"

[[ ${#TUNNEL_PASS} -ge 8 ]] || die "TUNNEL_PASS must be at least 8 characters"
command -v ngrok >/dev/null || die "ngrok not installed. See README -> 'Remote access with ngrok'."
command -v curl  >/dev/null || die "curl is required"

# Catch a wrong IP before opening the tunnel.
curl -fsS -m 4 "$BOARD/device_info" >/dev/null 2>&1 \
  && log "Reached AtomDucky at $BOARD" \
  || log "Warning: couldn't reach $BOARD — check the Pico is on and the IP is correct"

log "Registering authtoken"
ngrok config add-authtoken "$NGROK_AUTHTOKEN" >/dev/null

# Start ngrok in the background so we can read its URL and push it to the board.
LOG="$(mktemp)"
# shellcheck disable=SC2086
ngrok http "$PICO_IP:$PICO_PORT" \
    --basic-auth "$TUNNEL_USER:$TUNNEL_PASS" \
    ${NGROK_DOMAIN:+--url "$NGROK_DOMAIN"} \
    $NGROK_EXTRA_ARGS --log stdout >"$LOG" 2>&1 &
NGROK_PID=$!

cleanup() {
    curl -fsS -m 4 -X POST "$BOARD/set_tunnel" --data "" >/dev/null 2>&1 || true   # clear the bar
    kill "$NGROK_PID" 2>/dev/null || true
    rm -f "$LOG"
}
trap cleanup EXIT INT TERM

# Read the public URL from ngrok's local API.
URL=""
for _ in $(seq 1 30); do
    kill -0 "$NGROK_PID" 2>/dev/null || die "ngrok exited early:\n$(cat "$LOG")"
    URL="$(curl -fsS -m 3 "$NGROK_API/api/tunnels" 2>/dev/null \
        | grep -oE '"public_url":"https://[^"]+"' | head -1 \
        | sed 's/.*"public_url":"//; s/"$//')"
    [[ -n "$URL" ]] && break
    sleep 1
done
[[ -n "$URL" ]] || die "couldn't read the ngrok URL from $NGROK_API/api/tunnels"

log "Public URL: $URL"
if curl -fsS -m 5 -X POST "$BOARD/set_tunnel" --data "$URL" >/dev/null 2>&1; then
    log "Pushed URL to the AtomDucky status bar"
else
    log "Couldn't reach the Pico to set the status bar (the tunnel still works)"
fi

log "Tunnel is live. Ctrl-C to stop (this also clears the status bar)."
wait "$NGROK_PID"
