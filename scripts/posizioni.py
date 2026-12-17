#!/usr/bin/env python3
"""Calcola dove aprire il riquadro su ogni schermo, partendo da una posizione in percentuale.

Uso: posizioni.py PX PY
  PX, PY = 0..100: 0 = attaccato al bordo sinistro/superiore, 100 = al bordo
  destro/inferiore, 50 = al centro. Lo spazio usato è quello libero (schermo meno
  il riquadro), quindi la posizione è la stessa in proporzione a ogni risoluzione.
Stampa una riga per schermo: "indice x y allineamento" (pixel dall'angolo in alto a sinistra).
"""
import sys

import gi

gi.require_version("Gdk", "3.0")
from gi.repository import Gdk  # noqa: E402

LARGHEZZA, ALTEZZA = 320, 440  # misure del riquadro in pixel
MARGINE = 20                   # distanza minima dai bordi


def allineamento(px: float) -> str:
    """Orologio e data verso il bordo più vicino; al centro nel terzo di mezzo."""
    return "start" if px < 33.4 else "end" if px > 66.6 else "center"


px, py = (min(100.0, max(0.0, float(v))) for v in sys.argv[1:3])
schermi = Gdk.Display.get_default()
for i in range(schermi.get_n_monitors()):
    g = schermi.get_monitor(i).get_geometry()
    x = MARGINE + round(px / 100 * max(0, g.width - LARGHEZZA - 2 * MARGINE))
    y = MARGINE + round(py / 100 * max(0, g.height - ALTEZZA - 2 * MARGINE))
    print(i, x, y, allineamento(px))
