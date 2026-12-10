#!/usr/bin/with-contenv bashio
# DevX switch helper inside Home Assistant: reads and switches the Smart Life switches through this Home Assistant
# (the same as the office PC did) and reports to the gym console. Paired once with a 6-digit code.
H=/data
SRV=https://app.poweredbydevx.com
export DEVX_HELPER_HOME="$H" DEVX_HELPER_STDOUT=1
mkdir -p "$H"

# the helper itself comes from DevX (it keeps itself up to date after that)
if [ ! -s "$H/switch_helper.py" ]; then
  bashio::log.info "Getting the helper from DevX..."
  until curl -fsSL "$SRV/local-switch/switch_helper.py" -o "$H/switch_helper.py"; do
    bashio::log.warning "Couldn't reach DevX. Trying again in 30 s."; sleep 30
  done
fi

# talk to this Home Assistant directly (no token to copy); keep the pairing key unless asked to pair again
NAME="$(bashio::config 'name')" AGAIN="$(bashio::config 'pair_again')" python3 - <<'PY'
import json, os
p = '/data/config.json'
try:
    c = json.load(open(p))
except Exception:
    c = {}
c['ha_url'] = 'http://supervisor/core'
c['ha_token'] = os.environ.get('SUPERVISOR_TOKEN', '')
c['name'] = os.environ.get('NAME') or 'Home Assistant Pi'
if os.environ.get('AGAIN') == 'true':
    c.pop('key', None)
json.dump(c, open(p, 'w'), indent=2)
PY
if bashio::config.true 'pair_again'; then
  bashio::log.info "Pairing again. Turn 'pair_again' back off in this app's Configuration after it's paired."
fi

while true; do
  if ! grep -q '"key"' "$H/config.json"; then
    bashio::log.info "Not paired yet. A 6-digit code follows: type it in the gym console (Schedules tab -> Switch helper -> Pair)."
    python3 -u "$H/switch_helper.py" --pair || { sleep 20; continue; }
  fi
  python3 -u "$H/switch_helper.py"
  bashio::log.warning "The helper stopped. Starting it again in 10 s."
  sleep 10
done
