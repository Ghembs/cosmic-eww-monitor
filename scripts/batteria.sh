#!/bin/sh
# Stato della prima batteria trovata (BAT0, BAT1...), in JSON per Eww.
# Sui PC senza batteria stampa "presente": false e il riquadro nasconde la sezione.
for b in /sys/class/power_supply/BAT*; do
    [ -r "$b/capacity" ] || continue
    printf '{"presente": true, "capacita": %s, "stato": "%s"}\n' "$(cat "$b/capacity")" "$(cat "$b/status")"
    exit 0
done
echo '{"presente": false, "capacita": 0, "stato": "Unknown"}'
