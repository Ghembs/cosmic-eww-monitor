#!/bin/sh
# Apre il riquadro su ogni schermo collegato e lo riapre quando colleghi o scolleghi un monitor.
# Ogni 5 secondi aggiorna anche i colori se cambi l'accento di COSMIC.
QUI="$(dirname "$(readlink -f "$0")")"   # cartella degli script
apri_tutti() {
    PX=99; PY=13   # posizione in percentuale salvata da sposta.sh
    [ -f "$QUI/../posizione" ] && . "$QUI/../posizione"
    eww close-all >/dev/null 2>&1
    # una riga per schermo: indice, x, y in pixel e allineamento dell'orologio
    python3 -I "$QUI/posizioni.py" "$PX" "$PY" 2>/dev/null |
    while read -r i x y allinea; do
        eww open riquadro --id "riquadro$i" --arg schermo="$i" \
            --arg x="${x}px" --arg y="${y}px" --arg allinea="$allinea" >/dev/null 2>&1
    done
}
collegati() { cat /sys/class/drm/card*-*/status 2>/dev/null | grep -c '^connected'; }

COLORI="$QUI/colori.py"   # colori dal tema di COSMIC
python3 -I "$COLORI"
eww ping >/dev/null 2>&1 || { eww daemon; sleep 2; }
apri_tutti
[ "$1" = "--segui" ] || exit 0
prima=$(collegati)
while :; do
    sleep 5
    python3 -I "$COLORI"   # riscrive _colori.scss solo se l'accento è cambiato
    ora=$(collegati)
    [ "$ora" != "$prima" ] && { sleep 2; apri_tutti; prima=$ora; }
done
