#!/bin/sh
# Sposta il riquadro sul desktop (su tutti gli schermi, in proporzione) e ricorda la posizione.
#
#   riquadro                              mostra la posizione attuale
#   riquadro su|giu|sinistra|destra [N]   sposta di N punti percentuali (predefinito 5)
#   riquadro alto-sinistra|alto-destra|basso-sinistra|basso-destra|centro
#   riquadro X Y                          posizione in percentuale, da 0 a 100
#   riquadro reset                        torna in alto a destra
# 0 = attaccato al bordo sinistro/superiore, 100 = al bordo destro/inferiore, 50 = al centro.
DIR="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
FILE="$DIR/posizione"
PX=99; PY=13
[ -f "$FILE" ] && . "$FILE"

aiuto() { sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 1; }
numero() { case "$1" in ''|*[!0-9]*) return 1 ;; esac; }

passo=${2:-5}
case "$1" in
    "")  echo "Posizione: ${PX}% da sinistra, ${PY}% dall'alto"; exit 0 ;;
    su|giu|giù|sinistra|destra)
        numero "$passo" || aiuto
        case "$1" in
            su)       PY=$((PY - passo)) ;;
            giu|giù)  PY=$((PY + passo)) ;;
            sinistra) PX=$((PX - passo)) ;;
            destra)   PX=$((PX + passo)) ;;
        esac ;;
    alto-sinistra)  PX=0;   PY=0 ;;
    alto-destra)    PX=100; PY=0 ;;
    basso-sinistra) PX=0;   PY=100 ;;
    basso-destra)   PX=100; PY=100 ;;
    centro)         PX=50;  PY=50 ;;
    reset)          PX=99;  PY=13 ;;
    *)  numero "$1" && numero "$2" || aiuto
        PX=$1; PY=$2 ;;
esac
limita() { [ "$1" -lt 0 ] && echo 0 && return; [ "$1" -gt 100 ] && echo 100 && return; echo "$1"; }
PX=$(limita "$PX"); PY=$(limita "$PY")

printf '# Posizione del riquadro in percentuale (0 = bordo sinistro/superiore, 100 = destro/inferiore).\n# Vale in proporzione su ogni schermo. La scrive scripts/sposta.sh.\nPX=%s\nPY=%s\n' "$PX" "$PY" > "$FILE"
echo "Posizione: ${PX}% da sinistra, ${PY}% dall'alto"
"$DIR/scripts/apri.sh"
