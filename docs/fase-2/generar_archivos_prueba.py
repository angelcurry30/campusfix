"""Crea PNG claramente identificados como fixtures, sin fingir fotografías reales."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

destino=Path(__file__).resolve().parent/'archivos-prueba'
destino.mkdir(exist_ok=True)
font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',24)
small=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',18)
for n in range(1,13):
    im=Image.new('RGB',(720,260),'#edf3fa')
    d=ImageDraw.Draw(im)
    d.rectangle((0,0,720,65),fill='#173f73')
    d.text((24,18),f'CampusFix | Archivo de prueba {n:02}',font=font,fill='white')
    d.text((24,100),'EVIDENCIA DE DEMOSTRACION',font=font,fill='#173f73')
    d.text((24,150),'Fixture para verificar almacenamiento y relaciones.',font=small,fill='#23364d')
    d.text((24,190),'No representa una fotografia de una incidencia real.',font=small,fill='#23364d')
    im.save(destino/f'demo-{n:02}.png')
print('12 PNG de prueba generados.')
