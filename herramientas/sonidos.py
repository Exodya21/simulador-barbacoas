"""Genera los sonidos propios del juego en arte/sonidos/*.wav (mono, 16 bits).

Son sonidos sintetizados (ruido filtrado, chasquidos y tonos), sin muestras de
nadie: no hay licencia que cumplir. Mismo resultado cada vez (semilla fija).

Bucles: Godot 4.7 no lee el punto de bucle del WAV al importar, así que el
bucle se pone en su .import (`edit/loop_mode=2`, hacia delante). Si añades un
sonido en bucle, cámbialo ahí y reimporta. El bloque `smpl` que llevan es solo
para otros programas.

Uso: python herramientas/sonidos.py   (necesita numpy)
"""
import struct
from pathlib import Path

import numpy as np

FREC = 32000
SALIDA = Path(__file__).resolve().parents[1] / "arte" / "sonidos"


# --- Utilidades ---------------------------------------------------------------

def t(segundos):
    return np.arange(int(segundos * FREC)) / FREC


def paso_bajo(x, corte):
    """Filtro paso bajo de un polo (corte en Hz)."""
    a = np.exp(-2 * np.pi * corte / FREC)
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc = (1 - a) * v + a * acc
        y[i] = acc
    return y


def paso_alto(x, corte):
    return x - paso_bajo(x, corte)


def banda(x, bajo, alto):
    return paso_bajo(paso_alto(x, bajo), alto)


def envolvente(n, ataque, caida):
    """Ataque lineal y caída exponencial (en segundos)."""
    e = np.ones(n)
    na = max(1, int(ataque * FREC))
    e[:na] = np.linspace(0, 1, na)
    e[na:] = np.exp(-np.arange(n - na) / (caida * FREC))
    return e


def chasquido(rng, largo=0.004, brillo=6000):
    """Un chasquido corto: ruido muy breve filtrado."""
    n = int(largo * FREC)
    return paso_alto(rng.standard_normal(n), brillo * 0.3) * envolvente(n, 0.0003, largo / 4)


def poner(destino, sonido, en, ganancia=1.0):
    i = int(en * FREC)
    fin = min(len(destino), i + len(sonido))
    if i < fin:
        destino[i:fin] += sonido[: fin - i] * ganancia


def bucle_suave(x, fundido=0.25):
    """Cierra el bucle: funde el final sobre el principio para que no haga clic."""
    n = int(fundido * FREC)
    rampa = np.linspace(0, 1, n)
    x = x.copy()
    x[:n] = x[:n] * rampa + x[-n:] * (1 - rampa)
    return x[:-n]


def normalizar(x, pico=0.8):
    m = np.max(np.abs(x))
    return x if m == 0 else x / m * pico


def guardar(nombre, x, bucle=False, pico=0.8):
    x = normalizar(x, pico)
    datos = (np.clip(x, -1, 1) * 32767).astype("<i2").tobytes()
    fmt = struct.pack("<HHIIHH", 1, 1, FREC, FREC * 2, 2, 16)
    trozos = b"fmt " + struct.pack("<I", len(fmt)) + fmt
    trozos += b"data" + struct.pack("<I", len(datos)) + datos
    if bucle:
        # Bloque smpl con un bucle hacia delante de toda la muestra.
        smpl = struct.pack("<9I", 0, 0, int(1e9 / FREC), 60, 0, 0, 0, 1, 0)
        smpl += struct.pack("<6I", 0, 0, 0, len(x) - 1, 0, 0)
        trozos += b"smpl" + struct.pack("<I", len(smpl)) + smpl
    riff = b"RIFF" + struct.pack("<I", 4 + len(trozos)) + b"WAVE" + trozos
    SALIDA.mkdir(parents=True, exist_ok=True)
    (SALIDA / f"{nombre}.wav").write_bytes(riff)
    print(f"{nombre}.wav  {len(x) / FREC:.2f} s{'  (bucle)' if bucle else ''}")


# --- Sonidos ------------------------------------------------------------------

def chisporroteo(rng):
    """Carne en la parrilla: siseo agudo que va y viene, con chasquidos de grasa."""
    d = 3.25
    n = len(t(d))
    siseo = banda(rng.standard_normal(n), 2500, 9000)
    ondas = paso_bajo(rng.standard_normal(n), 3.0)
    siseo *= 0.6 + 0.4 * normalizar(ondas, 1.0)
    x = siseo * 0.5
    for _ in range(int(d * 45)):
        poner(x, chasquido(rng, rng.uniform(0.002, 0.006)), rng.uniform(0, d), rng.uniform(0.3, 1.2))
    return bucle_suave(x)


def brasas(rng):
    """Carbón al rojo: crepitar suelto y un rumor grave."""
    d = 4.25
    n = len(t(d))
    x = paso_bajo(rng.standard_normal(n), 180) * 2.5
    for _ in range(int(d * 14)):
        poner(x, chasquido(rng, rng.uniform(0.003, 0.012), 3000), rng.uniform(0, d), rng.uniform(0.2, 1.0))
    return bucle_suave(x)


def llama(rng):
    """Llama del magiclick: soplido de gas suave."""
    d = 2.25
    n = len(t(d))
    x = banda(rng.standard_normal(n), 300, 2500)
    x *= 0.85 + 0.15 * normalizar(paso_bajo(rng.standard_normal(n), 6.0), 1.0)
    return bucle_suave(x)


def abanico(rng):
    """Tres abanicadas por segundo (el vaivén del modelo): soplidos de aire."""
    d = 1.0
    tt = t(d)
    aire = banda(rng.standard_normal(len(tt)), 200, 1400)
    forma = np.abs(np.sin(np.pi * 3 * tt)) ** 2
    return aire * forma


def click(rng):
    """Chispa piezoeléctrica del magiclick."""
    x = np.zeros(len(t(0.12)))
    poner(x, chasquido(rng, 0.006, 8000), 0.0, 1.0)
    poner(x, chasquido(rng, 0.003, 9000), 0.025, 0.5)
    return x


def encendido(rng):
    """El carbón de la chimenea prende: un «fuuum» grave que se abre."""
    tt = t(1.2)
    x = paso_bajo(rng.standard_normal(len(tt)), 400) * 3
    x += banda(rng.standard_normal(len(tt)), 800, 3000) * 0.4
    return x * envolvente(len(tt), 0.08, 0.35)


def volcado(rng):
    """Brasas cayendo en la parrilla: golpes de carbón y un soplo de chispas."""
    d = 1.4
    x = paso_bajo(rng.standard_normal(len(t(d))), 500) * envolvente(len(t(d)), 0.02, 0.4) * 1.5
    for _ in range(40):
        en = abs(rng.normal(0.15, 0.2))
        golpe = chasquido(rng, rng.uniform(0.01, 0.03), rng.uniform(1500, 4000))
        poner(x, golpe, en, rng.uniform(0.3, 1.0))
    return x


def corte(rng):
    """Cuchillo cortando carne: deslizamiento húmedo y un golpe en la tabla."""
    tt = t(0.5)
    x = banda(rng.standard_normal(len(tt)), 600, 4000) * np.sin(np.pi * np.clip(tt / 0.35, 0, 1)) * 0.6
    golpe = paso_bajo(rng.standard_normal(int(0.08 * FREC)), 600) * envolvente(int(0.08 * FREC), 0.001, 0.02) * 4
    poner(x, golpe, 0.33)
    return x


def sal(rng):
    """Salero: tres sacudidas con granos que caen."""
    x = np.zeros(len(t(0.7)))
    for k in range(3):
        n = int(0.09 * FREC)
        sacudida = paso_alto(rng.standard_normal(n), 4000) * envolvente(n, 0.005, 0.03)
        poner(x, sacudida, 0.05 + k * 0.18)
        for _ in range(25):
            poner(x, chasquido(rng, 0.0015, 9000), 0.07 + k * 0.18 + rng.uniform(0, 0.12), rng.uniform(0.1, 0.4))
    return x


def venta(rng):
    """Venta: dos notas de campanilla (como una caja registradora pequeña)."""
    tt = t(0.9)
    x = np.zeros(len(tt))
    for en, f in [(0.0, 1318.5), (0.12, 1760.0)]:
        nota = t(0.75)
        tono = np.sin(2 * np.pi * f * nota) + 0.3 * np.sin(2 * np.pi * f * 2.76 * nota)
        poner(x, tono * envolvente(len(nota), 0.002, 0.2), en)
    return x


def limpiar(rng):
    """Trapo frotando: dos pasadas de ruido suave."""
    tt = t(0.6)
    aire = banda(rng.standard_normal(len(tt)), 500, 3500)
    forma = np.sin(np.pi * np.clip(tt / 0.3, 0, 2)) ** 2
    return aire * forma


def ensuciar(rng):
    """Comida cayendo al suelo: golpe blando y húmedo."""
    tt = t(0.4)
    golpe = paso_bajo(rng.standard_normal(len(tt)), 350) * envolvente(len(tt), 0.002, 0.06) * 3
    chof = banda(rng.standard_normal(len(tt)), 800, 3000) * envolvente(len(tt), 0.004, 0.05) * 0.5
    return golpe + chof


def basura(rng):
    """Comida en el cubo de basura: golpe hueco con resonancia."""
    tt = t(0.6)
    golpe = paso_bajo(rng.standard_normal(len(tt)), 500) * envolvente(len(tt), 0.002, 0.04) * 3
    hueco = (np.sin(2 * np.pi * 140 * tt) + 0.5 * np.sin(2 * np.pi * 310 * tt)) * envolvente(len(tt), 0.003, 0.15)
    return golpe + hueco * 0.6


def pinzas_coger(rng):
    """Pinzas que se cierran: clic metálico."""
    tt = t(0.25)
    x = np.zeros(len(tt))
    poner(x, chasquido(rng, 0.004, 7000), 0.0)
    metal = sum(np.sin(2 * np.pi * f * tt) * a for f, a in [(2350, 1.0), (3920, 0.6), (5610, 0.4)])
    return x + metal * envolvente(len(tt), 0.001, 0.04) * 0.35


def pinzas_soltar(rng):
    """Pinzas que se abren: clic más suave y grave."""
    tt = t(0.2)
    x = np.zeros(len(tt))
    poner(x, chasquido(rng, 0.003, 4000), 0.0, 0.6)
    metal = sum(np.sin(2 * np.pi * f * tt) * a for f, a in [(1700, 1.0), (2900, 0.5)])
    return x + metal * envolvente(len(tt), 0.001, 0.03) * 0.25


SONIDOS = {
    # nombre: (función, en bucle)
    "chisporroteo": (chisporroteo, True),
    "brasas": (brasas, True),
    "llama": (llama, True),
    "abanico": (abanico, True),
    "click": (click, False),
    "encendido": (encendido, False),
    "volcado": (volcado, False),
    "corte": (corte, False),
    "sal": (sal, False),
    "venta": (venta, False),
    "limpiar": (limpiar, False),
    "ensuciar": (ensuciar, False),
    "basura": (basura, False),
    "pinzas_coger": (pinzas_coger, False),
    "pinzas_soltar": (pinzas_soltar, False),
}


def main():
    for i, (nombre, (funcion, bucle)) in enumerate(SONIDOS.items()):
        rng = np.random.default_rng(20261206 + i)
        guardar(nombre, funcion(rng), bucle)


if __name__ == "__main__":
    main()
