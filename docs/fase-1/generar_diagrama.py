"""Genera un diagrama draw.io editable y PDF desde las columnas del SQL."""
from pathlib import Path
import re
import xml.etree.ElementTree as ET
from html import escape
from reportlab.pdfgen import canvas
from reportlab.lib.colors import HexColor, white

ROOT = Path(__file__).resolve().parent
SQL = (ROOT / '01_estructura.sql').read_text(encoding='utf-8')
tables = {}
for name, body in re.findall(r'create table public\.(\w+) \((.*?)\n\);', SQL, re.S):
    fields = []
    for line in body.splitlines():
        match = re.match(r'  (\w+) (uuid|bigint|smallint|boolean|text|timestamptz|varchar\(\d+\))(.*)', line)
        if not match:
            continue
        col, typ, rest = match.groups()
        markers = []
        if 'primary key' in rest: markers.append('PK')
        if 'references ' in rest: markers.append('FK')
        if 'unique' in rest: markers.append('UQ')
        if name == 'perfiles' and col == 'correo': markers.append('UQ*')
        if name == 'evidencias' and col in ('bucket', 'ruta_objeto'): markers.append('UQ*')
        if not ('not null' in rest or 'primary key' in rest): markers.append('NULL')
        if 'identity' in rest: markers.append('IDENTITY')
        fields.append((col, typ, ', '.join(markers)))
    tables[name] = fields

assert len(tables) == 9
assert all(any('PK' in f[2] for f in fields) for fields in tables.values())
assert len(re.findall(r'references public\.', SQL)) == 9
assert sum('FK' in field[2] for fields in tables.values() for field in fields) == 9
assert set(re.findall(r'alter table public\.(\w+) enable row level security;', SQL)) == set(tables)

# Coordenadas desde arriba; espacios laterales reservados a conectores.
W, H, BW = 1500, 1120, 350
positions = {
    'categorias': (35, 130), 'prioridades': (35, 300),
    'ubicaciones': (35, 500), 'estados_reporte': (35, 780),
    'perfiles': (470, 130), 'reportes': (470, 400),
    'evidencias': (1105, 130), 'historial_estados': (1105, 510),
    'notificaciones': (1105, 800),
}
def height(name): return 44 + len(tables[name]) * 22

# Relaciones explícitas con puntos para evitar atravesar las entidades.
edges = [
 ('categorias','reportes', [(385,174),(410,174),(410,480),(470,480)], '1 : 0..N', (412,460)),
 ('prioridades','reportes', [(385,355),(425,355),(425,510),(470,510)], '1 : 0..N', (427,490)),
 ('ubicaciones','reportes', [(385,555),(470,555)], '1 : 0..N', (395,544)),
 ('estados_reporte','reportes', [(385,835),(440,835),(440,600),(470,600)], '1 : 0..N', (442,780)),
 ('perfiles','reportes', [(645,262),(645,400)], '0..1 : 0..N', (660,330)),
 ('reportes','evidencias', [(820,455),(960,455),(960,240),(1105,240)], '1 : 0..N', (975,228)),
 ('reportes','historial_estados', [(820,570),(1105,570)], '1 : 0..N', (920,557)),
 ('estados_reporte','historial_estados', [(210,912),(210,985),(1030,985),(1030,620),(1105,620)], '1 : 0..N', (770,973)),
 ('historial_estados','notificaciones', [(1280,642),(1280,800)], '1 : 0..1', (1295,727)),
]

out = ROOT / 'output' / 'pdf'
out.mkdir(parents=True, exist_ok=True)
c = canvas.Canvas(str(out / '02_diagrama_er.pdf'), pagesize=(W,H))
c.setTitle('CampusFix - Diagrama entidad-relacion - Fase 1')
c.setAuthor('CampusFix')
c.setFillColor(HexColor('#f4f7fb')); c.rect(0,0,W,H,fill=1,stroke=0)
def text(x,y,s,size=11,color='#23364d',bold=False):
    c.setFillColor(HexColor(color)); c.setFont('Helvetica-Bold' if bold else 'Helvetica',size)
    c.drawString(x,H-y,s)
text(35,44,'CampusFix | Diagrama entidad-relacion',27,bold=True)
text(35,72,'Unidad 4 - Fase 1 | Modelo logico para PostgreSQL / Supabase | 01 diciembre 2026',13)
text(35,97,'9 tablas | PK y FK explicitas | Catalogos + reportes + evidencias + seguimiento + avisos',12)

mx = ET.Element('mxfile', host='app.diagrams.net', version='24.7.17')
diagram = ET.SubElement(mx,'diagram',name='CampusFix ER',id='campusfix-fase1')
model = ET.SubElement(diagram,'mxGraphModel',dx='1500',dy='1120',grid='1',gridSize='10',page='1',pageWidth=str(W),pageHeight=str(H))
root = ET.SubElement(model,'root')
ET.SubElement(root,'mxCell',id='0'); ET.SubElement(root,'mxCell',id='1',parent='0')
def vertex(identifier, value, x,y,w,h,style):
    cell=ET.SubElement(root,'mxCell',id=identifier,value=value,style=style,vertex='1',parent='1')
    ET.SubElement(cell,'mxGeometry',x=str(x),y=str(y),width=str(w),height=str(h),attrib={'as':'geometry'})
vertex('title','CampusFix | Diagrama entidad-relacion',35,15,1100,40,'text;html=1;fontSize=27;fontStyle=1;align=left;')
vertex('subtitle','Unidad 4 - Fase 1 | PostgreSQL / Supabase | 9 tablas',35,60,1100,30,'text;html=1;fontSize=14;align=left;')

for index,(source,target,points,label,labelpos) in enumerate(edges):
    c.setStrokeColor(HexColor('#57738e')); c.setLineWidth(1.4)
    p=c.beginPath(); p.moveTo(points[0][0],H-points[0][1])
    for x,y in points[1:]: p.lineTo(x,H-y)
    c.drawPath(p)
    # Punto del padre y flecha hacia la entidad dependiente.
    x,y=points[0]; c.setFillColor(HexColor('#57738e')); c.circle(x,H-y,3,fill=1,stroke=0)
    x,y=points[-1]; px,py=points[-2]
    p=c.beginPath()
    if x>px: p.moveTo(x-7,H-y+4);p.lineTo(x,H-y);p.lineTo(x-7,H-y-4)
    elif y>py: p.moveTo(x-4,H-y+7);p.lineTo(x,H-y);p.lineTo(x+4,H-y+7)
    c.drawPath(p)
    text(*labelpos,label,11,bold=True)
    cell=ET.SubElement(root,'mxCell',id=f'edge{index}',value=label,source=source,target=target,edge='1',parent='1',style='edgeStyle=orthogonalEdgeStyle;html=1;endArrow=block;startArrow=oval;strokeColor=#57738e;fontSize=12;')
    geo=ET.SubElement(cell,'mxGeometry',relative='1',attrib={'as':'geometry'})
    arr=ET.SubElement(geo,'Array',attrib={'as':'points'})
    for x,y in points[1:-1]:ET.SubElement(arr,'mxPoint',x=str(x),y=str(y))

for name,fields in tables.items():
    x,y=positions[name]; bh=height(name)
    c.setStrokeColor(HexColor('#b9cada')); c.setFillColor(white)
    c.roundRect(x,H-y-bh,BW,bh,8,fill=1,stroke=1)
    c.setFillColor(HexColor('#173f73')); c.rect(x,H-y-34,BW,34,fill=1,stroke=0)
    text(x+12,y+23,name,15,'#ffffff',True)
    html='<b>'+name+'</b><hr>'
    for row,(col,typ,marks) in enumerate(fields):
        yy=y+53+row*22
        text(x+12,yy,col,10,bold='PK' in marks)
        text(x+168,yy,typ,9)
        text(x+251,yy,marks,8,'#476882')
        html+=escape(f'{col} : {typ}'+(f' [{marks}]' if marks else ''))+'<br>'
    vertex(name,html,x,y,BW,bh,'rounded=1;whiteSpace=wrap;html=1;align=left;verticalAlign=top;spacing=10;fontSize=12;fillColor=#ffffff;strokeColor=#173f73;')

legend='PK: clave primaria | FK: clave foranea | UQ: unico | NULL: opcional | Sin NULL: obligatorio | IDENTITY: numero generado'
text(35,1030,legend,12,bold=True)
text(35,1053,'Cada conector se lee padre : hijo. El autor es opcional. Historial-aviso usa FK UNIQUE; cada alta o cambio genera ambos por trigger.',11)
text(35,1076,'UQ*: correo unico por lower(correo); evidencias: unico compuesto (bucket, ruta_objeto). SQL adjunto: DEFAULT, CHECK, indices y RLS.',11)
vertex('legend',legend+'<br>Cada conector: padre : hijo. UQ*: lower(correo), o compuesto (bucket, ruta_objeto). SQL adjunto para restricciones completas.',35,1020,1420,70,'text;html=1;align=left;fontSize=13;')
c.showPage(); c.save()
ET.indent(mx)
ET.ElementTree(mx).write(ROOT/'02_diagrama_er.drawio',encoding='utf-8',xml_declaration=True)
print(f'Validacion estatica OK: {len(tables)} tablas, {sum(map(len,tables.values()))} columnas, 9 FK, 9 PK, 9 tablas con RLS.')
print('Generados PDF y draw.io. SQL pendiente de ejecucion en Supabase (fase 2).')
