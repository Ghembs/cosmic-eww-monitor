#!/usr/bin/env python3
"""Colori del riquadro dal tema di COSMIC.

Legge il colore d'accento del tema attivo (scuro o chiaro) e ne calcola il
complementare (tinta ruotata di 180°, stessa saturazione e luminosità).
Scrive _colori.scss solo se i colori sono cambiati: Eww ricarica da solo.
  $secondario  = accento di sistema (scrittura, upload)
  $principale  = complementare (secondi, data, grafici, barre, lettura, download)
"""
import colorsys
import pathlib
import re

COSMIC = pathlib.Path.home() / ".config/cosmic"
USCITA = pathlib.Path(__file__).resolve().parent.parent / "_colori.scss"
RISERVA = "#E06439"  # se il tema non si legge


def accento() -> str:
    try:
        scuro = (COSMIC / "com.system76.CosmicTheme.Mode/v1/is_dark").read_text().strip() != "false"
        tema = "Dark" if scuro else "Light"
        testo = (COSMIC / f"com.system76.CosmicTheme.{tema}/v2/accent").read_text()
        return "#" + re.search(r'base:\s*"#([0-9A-Fa-f]{6})', testo).group(1).upper()
    except (OSError, AttributeError):
        return RISERVA


def complementare(esadecimale: str) -> str:
    r, g, b = (int(esadecimale[i:i + 2], 16) / 255 for i in (1, 3, 5))
    h, l, s = colorsys.rgb_to_hls(r, g, b)
    if s < 0.15:  # accento quasi grigio: il complementare sarebbe uguale, si usa un azzurro
        return "#63D0DF"
    r, g, b = colorsys.hls_to_rgb((h + 0.5) % 1, l, s)
    return "#{:02X}{:02X}{:02X}".format(*(round(c * 255) for c in (r, g, b)))


a = accento()
nuovo = (
    "// Generato da scripts/colori.py dal tema di COSMIC: non modificare a mano\n"
    f"$secondario: {a};\n"
    f"$principale: {complementare(a)};\n"
)
if not USCITA.exists() or USCITA.read_text() != nuovo:
    USCITA.write_text(nuovo)
