"""Íconos PNG del sitio a partir del diseño de public/favicon.svg (la clonocélula verde).

Genera en public/: favicon.ico (16, 32 y 48), apple-touch-icon.png (180, cuadrado lleno:
el iPhone le redondea las esquinas solo), icon-192.png e icon-512.png (para el manifest).
El dibujo se repite acá con PIL (círculos y un rectángulo redondeado), dibujado grande y
achicado, así queda suave. Si cambia favicon.svg, actualizar también este script.

Uso: tools/.venv/Scripts/python.exe tools/make_icons.py
"""
from pathlib import Path
from PIL import Image, ImageDraw

PUBLIC = Path(__file__).resolve().parent.parent / 'public'
FONDO = '#001c2a'


def dibujar(lado: int, esquinas: bool = True) -> Image.Image:
    s = 16  # se dibuja 16 veces más grande y después se achica
    k = lado * s / 64  # el SVG mide 64×64
    im = Image.new('RGBA', (lado * s, lado * s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    if esquinas:
        d.rounded_rectangle([0, 0, lado * s - 1, lado * s - 1], radius=12 * k, fill=FONDO)
    else:
        d.rectangle([0, 0, lado * s, lado * s], fill=FONDO)

    def circulo(cx, cy, r, fill=None, outline=None, width=0):
        d.ellipse([(cx - r) * k, (cy - r) * k, (cx + r) * k, (cy + r) * k], fill=fill, outline=outline, width=round(width * k))

    circulo(32, 32, 24, fill='#003749')  # borde oscuro (stroke 4 centrado en r=22)
    circulo(32, 32, 20, fill='#1ece5d')
    for cx, cy, r in ((25, 27, 5), (38, 24, 3.5), (36, 38, 6), (24, 40, 3)):
        circulo(cx, cy, r, fill='#0a7a3a')
    # aro lima al 60% (stroke 2 en r=22)
    aro = Image.new('RGBA', im.size, (0, 0, 0, 0))
    ImageDraw.Draw(aro).ellipse([(32 - 23) * k, (32 - 23) * k, (32 + 23) * k, (32 + 23) * k], outline=(208, 236, 18, 153), width=round(2 * k))
    im.alpha_composite(aro)
    return im.resize((lado, lado), Image.LANCZOS)


def main():
    dibujar(180, esquinas=False).convert('RGB').save(PUBLIC / 'apple-touch-icon.png', optimize=True)
    for lado in (192, 512):
        dibujar(lado).save(PUBLIC / f'icon-{lado}.png', optimize=True)
    dibujar(256).save(PUBLIC / 'favicon.ico', sizes=[(16, 16), (32, 32), (48, 48)])
    for f in ('apple-touch-icon.png', 'icon-192.png', 'icon-512.png', 'favicon.ico'):
        print(f, (PUBLIC / f).stat().st_size, 'bytes')


if __name__ == '__main__':
    main()
