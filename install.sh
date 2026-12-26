#!/bin/sh
# Installa il riquadro per l'utente corrente: compila il programma dei dati, avvio automatico all'accesso e comando "riquadro".
# Uso: ./install.sh            (dalla cartella del repository, ovunque sia)
#      ./install.sh --rimuovi  (toglie avvio automatico e comando; i file restano)
set -e
QUI="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
EWW_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/eww"
AUTOSTART="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/eww-riquadro.desktop"
COMANDO="$HOME/.local/bin/riquadro"

if [ "$1" = "--rimuovi" ]; then
    eww close-all 2>/dev/null || true
    pkill -f "$QUI/scripts/apri.sh" 2>/dev/null || true
    rm -f "$AUTOSTART"
    [ -L "$COMANDO" ] && rm -f "$COMANDO"
    echo "Avvio automatico e comando rimossi. La cartella $QUI è rimasta."
    exit 0
fi

# Requisiti
manca=""
command -v eww >/dev/null || manca="$manca eww"
python3 -c 'import gi; gi.require_version("Gdk", "3.0")' 2>/dev/null || manca="$manca python-gobject"
fc-list | grep -qi "open sans" || echo "Avviso: font Open Sans non trovato (su Arch: ttf-opensans), verrà usato un altro font."
if [ -n "$manca" ]; then
    echo "Mancano:$manca  (su Arch/CachyOS: yay -S$manca)"
    exit 1
fi

# Programma dei dati (disco, rete, batteria, colori): da blood/ a bin/
BLOOD="$(command -v blood || echo "$HOME/.blood/bin/blood")"
if [ -x "$BLOOD" ]; then
    echo "Compilo bin/riquadro_blood..."
    mkdir -p "$QUI/bin"
    # file nuovo e poi scambio: quello in uso non si può sovrascrivere
    if ! (cd "$QUI/blood" && "$BLOOD" build -o "$QUI/bin/riquadro_blood.nuovo"); then
        rm -f "$QUI/bin/riquadro_blood.nuovo"
        echo "Compilazione non riuscita. Serve Blood 0.0.23: $BLOOD toolchain install 0.0.23"
        exit 1
    fi
    mv -f "$QUI/bin/riquadro_blood.nuovo" "$QUI/bin/riquadro_blood"
elif [ -x "$QUI/bin/riquadro_blood" ]; then
    echo "Blood non trovato: uso bin/riquadro_blood già compilato."
else
    echo "Manca Blood 0.0.23, che serve a compilare il programma dei dati."
    echo "Istruzioni: https://github.com/anomalyco/blood#get-started  (poi rilancia install.sh)"
    exit 1
fi

# Eww legge la configurazione da ~/.config/eww: se il repository è altrove, ci mette un collegamento
if [ "$QUI" != "$(readlink -f "$EWW_DIR" 2>/dev/null)" ]; then
    if [ -e "$EWW_DIR" ]; then
        echo "Esiste già $EWW_DIR: spostala o cancellala, poi rilancia."
        exit 1
    fi
    ln -s "$QUI" "$EWW_DIR"
    echo "Collegato $EWW_DIR -> $QUI"
fi

mkdir -p "$(dirname "$AUTOSTART")" "$(dirname "$COMANDO")"
cat > "$AUTOSTART" <<FINE
[Desktop Entry]
Type=Application
Name=Riquadro desktop (Eww)
Comment=Orologio e risorse di sistema sullo sfondo
Exec=$QUI/scripts/apri.sh --segui
X-GNOME-Autostart-enabled=true
FINE
ln -sf "$QUI/scripts/sposta.sh" "$COMANDO"
echo "Avvio automatico: $AUTOSTART"
echo "Comando: riquadro  ($COMANDO; ~/.local/bin deve essere nel PATH)"

# Avvio immediato, staccato dal terminale
pkill -f "$QUI/scripts/apri.sh" 2>/dev/null || true
setsid "$QUI/scripts/apri.sh" --segui >/dev/null 2>&1 < /dev/null &
echo "Riquadro avviato."
