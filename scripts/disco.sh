#!/bin/sh
# Velocità di lettura/scrittura del disco, ogni 2 secondi.
# Disco: quello che contiene il sistema (/), oppure quello indicato nella variabile DISCO
# (es. DISCO=sda). Stampa: {"lettura": KB/s, "scrittura": KB/s, "lettura_t": "testo", "scrittura_t": "testo"}
if [ -z "$DISCO" ]; then
    DISCO=$(lsblk -no PKNAME "$(findmnt -no SOURCE / | sed 's/\[.*//')" 2>/dev/null | head -1)
    [ -n "$DISCO" ] || DISCO=$(findmnt -no SOURCE / | sed 's/\[.*//; s|/dev/||')
fi
leggi() { awk -v d="$DISCO" '$3 == d { print $6, $10 }' /proc/diskstats; }
set -- $(leggi); r0=${1:-0}; w0=${2:-0}
while :; do
    sleep 2
    set -- $(leggi); r=${1:-0}; w=${2:-0}
    awk -v r=$(( (r - r0) * 512 / 2048 )) -v w=$(( (w - w0) * 512 / 2048 )) '
        function t(v) { return v >= 1024 ? sprintf("%.1f MB/s", v / 1024) : v " KB/s" }
        BEGIN { printf "{\"lettura\": %d, \"scrittura\": %d, \"lettura_t\": \"%s\", \"scrittura_t\": \"%s\"}\n", r, w, t(r), t(w) }'
    r0=$r; w0=$w
done
