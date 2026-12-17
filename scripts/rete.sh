#!/bin/sh
# Velocità di rete sull'interfaccia della rotta predefinita (Wi-Fi o cavo), ogni 2 secondi.
# Sostituisce EWW_NET, che in Eww 0.6 resta a zero.
# Stampa: {"giu": KB/s, "su": KB/s, "giu_t": "testo", "su_t": "testo"}
leggi() {
    IF=$(ip route show default 2>/dev/null | awk '{print $5; exit}')
    awk -v i="${IF:-wlan0}:" '$1 == i { print $2, $10 }' /proc/net/dev
}
set -- $(leggi); g0=${1:-0}; s0=${2:-0}
while :; do
    sleep 2
    set -- $(leggi); g=${1:-0}; s=${2:-0}
    awk -v g=$(( (g - g0) / 2048 )) -v s=$(( (s - s0) / 2048 )) '
        function t(v) { return v >= 1024 ? sprintf("%.1f MB/s", v / 1024) : v " KB/s" }
        BEGIN { if (g < 0) g = 0; if (s < 0) s = 0
                printf "{\"giu\": %d, \"su\": %d, \"giu_t\": \"%s\", \"su_t\": \"%s\"}\n", g, s, t(g), t(s) }'
    g0=$g; s0=$s
done
