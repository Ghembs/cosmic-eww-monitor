# cosmic-eww-monitor

Un riquadro sul desktop con orologio e risorse di sistema, per il desktop
[COSMIC](https://system76.com/cosmic), fatto con [Eww](https://github.com/elkowar/eww).

*English summary below.*

Mostra:
- ora, secondi e data;
- processore, con utilizzo, temperatura e grafico;
- memoria;
- lettura e scrittura del disco;
- download e upload di rete;
- batteria.

Resta sullo sfondo, sotto le finestre, e lascia passare i clic.

- **Su tutti gli schermi**, nella stessa posizione in proporzione anche con risoluzioni diverse. Si riapre da solo quando colleghi o scolleghi un monitor.
- **Colori presi dal tema di COSMIC**. Il colore d'accento colora scrittura e upload. Il suo complementare, cioè la tinta ruotata di 180°, colora tutto il resto. Quando cambi l'accento nelle Impostazioni, il riquadro si aggiorna entro 5 secondi.
- **Colori di avviso fissi**:
  - processore e memoria diventano arancioni dal 75% e rossi dal 90%;
  - la batteria diventa arancione col caricatore scollegato e rossa sotto il 20%.
- **Spostabile da terminale** con il comando `riquadro`.
- **Leggero**: circa 45 MB di RAM e una frazione di punto percentuale di CPU.

## Requisiti

- COSMIC, o un altro compositor Wayland che supporti il protocollo layer-shell;
- [Eww](https://github.com/elkowar/eww) 0.6 (su Arch/CachyOS: `yay -S eww`);
- `python3` con PyGObject (`python-gobject`);
- il font Open Sans (`ttf-opensans`), facoltativo.

## Installazione

```sh
git clone https://github.com/Ghembs/cosmic-eww-monitor.git ~/.config/eww
~/.config/eww/install.sh
```

Il repository può stare anche in un'altra cartella. In quel caso `install.sh` crea `~/.config/eww` come collegamento alla cartella. Se `~/.config/eww` esiste già, lo script si ferma senza toccare niente.

`install.sh`:
- aggiunge il riquadro all'avvio automatico (`~/.config/autostart/eww-riquadro.desktop`);
- crea il comando `riquadro` in `~/.local/bin`;
- avvia subito il riquadro.

Per toglierlo:

```sh
~/.config/eww/install.sh --rimuovi
```

Toglie l'avvio automatico e il comando, ma lascia i file.

## Spostare il riquadro

La posizione è in percentuale. 0 vuol dire attaccato al bordo sinistro o superiore, 100 al bordo destro o inferiore, 50 al centro.

```sh
riquadro                       # posizione attuale
riquadro 50 30                 # al centro, al 30% dall'alto
riquadro giu 10                # su, giu, sinistra, destra: di 5 punti, o di quanti ne indichi
riquadro basso-sinistra        # alto-sinistra, alto-destra, basso-sinistra, basso-destra, centro
riquadro reset                 # in alto a destra
```

Orologio e data si allineano verso il bordo più vicino: a sinistra nel terzo sinistro dello schermo, al centro in quello centrale, a destra in quello destro.

La posizione si salva nel file `posizione` e resta valida dopo il riavvio.

## File

| File | Contenuto |
|---|---|
| `eww.yuck` | struttura del riquadro |
| `eww.scss` | aspetto; i colori di avviso sono all'inizio |
| `scripts/apri.sh` | apre il riquadro su ogni schermo; ogni 5 secondi controlla monitor e colori |
| `scripts/colori.py` | legge l'accento di COSMIC e scrive `_colori.scss` |
| `scripts/posizioni.py` | trasforma le percentuali in pixel per ogni schermo; contiene le misure del riquadro |
| `scripts/sposta.sh` | il comando `riquadro` |
| `scripts/disco.sh`, `rete.sh`, `batteria.sh` | letture di disco, rete e batteria |

`_colori.scss` e `posizione` sono generati sul singolo sistema e non fanno parte del repository.

## Note

- **Disco:** il riquadro misura il disco che contiene il sistema (`/`). Per misurarne un altro, imposta la variabile `DISCO`, per esempio `DISCO=sda`.
- **Rete:** segue la connessione in uso, Wi‑Fi o cavo. Non usa la variabile `EWW_NET` di Eww, che in Eww 0.6 resta a zero.
- **Batteria:** usa la prima batteria trovata. Sui PC fissi, senza batteria, la sezione non compare.
- **Temperatura:** viene letta sui processori Intel (`coretemp`) e AMD (`k10temp`). Su altri processori compare un trattino.
- **Misure del riquadro:** sono 320 × 440 pixel, scritte in `scripts/posizioni.py`. Se aggiungi righe, aggiorna l'altezza, altrimenti vicino al bordo inferiore il riquadro esce dallo schermo.
- **Etichette:** in `eww.scss` niente `letter-spacing`, perché fa troncare le etichette con i puntini. Niente spazi all'inizio dei testi, perché Eww li cancella: per distanziare due valori usa un `margin` nel CSS.

## Licenza

[PolyForm Noncommercial 1.0.0](LICENSE.md): uso, modifica e condivisione liberi per scopi non commerciali, mantenendo l'avviso in [NOTICE](NOTICE).

---

## English summary

A desktop widget for COSMIC, built with Eww. It shows the clock, CPU usage and temperature, memory, disk read/write, network down/up and battery.
- It appears on every monitor at the same relative position.
- Its colours follow the COSMIC accent colour and its complement.
- Warning colours (orange, red) stay fixed.

Install with `git clone https://github.com/Ghembs/cosmic-eww-monitor.git ~/.config/eww && ~/.config/eww/install.sh` (needs `eww` 0.6 and `python-gobject`). Move it with `riquadro X Y`, where X and Y are percentages from the top-left corner, or with `riquadro su|giu|sinistra|destra [N]`.

Licensed under PolyForm Noncommercial 1.0.0.
