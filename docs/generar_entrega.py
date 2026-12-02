"""Genera la memoria técnica PDF y un ZIP de fuentes sin cachés ni claves locales."""
from pathlib import Path
import hashlib
import json
import zipfile
import shutil
from xml.sax.saxutils import escape
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, PageBreak, Image
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER
from reportlab.lib.pagesizes import A4

ROOT=Path(__file__).resolve().parents[1]
DEST=ROOT.parents[1]/'entrega-campusfix'
DEST.mkdir(exist_ok=True)
PDF=ROOT/'docs'/'output'/'pdf'/'CampusFix_arquitectura_y_entrega.pdf'
PDF.parent.mkdir(parents=True,exist_ok=True)
styles=getSampleStyleSheet()
styles.add(ParagraphStyle(name='CoverTitle',fontName='Helvetica-Bold',fontSize=30,leading=34,textColor=colors.HexColor('#173f73'),spaceAfter=16))
styles['Normal'].fontSize=10
styles['Normal'].leading=14
styles['Normal'].spaceAfter=8
styles['Heading1'].textColor=colors.HexColor('#173f73')
styles['Heading1'].fontSize=20
styles['Heading1'].leading=24
styles['Heading2'].fontSize=12
styles['Heading2'].leading=16
styles.add(ParagraphStyle(name='CaptionX',parent=styles['Normal'],fontSize=8,leading=11,alignment=TA_CENTER))
story=[]
def p(text,style='Normal'): story.append(Paragraph(text,styles[style]))
def h(text): p(text,'Heading1')
def table(rows,widths):
    data=[[Paragraph(escape(str(c)),styles['Normal']) for c in row] for row in rows]
    t=Table(data,colWidths=widths,hAlign='LEFT',repeatRows=1)
    t.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,0),colors.HexColor('#e6eff9')),('VALIGN',(0,0),(-1,-1),'TOP'),('GRID',(0,0),(-1,-1),.4,colors.HexColor('#ced8e4')),('LEFTPADDING',(0,0),(-1,-1),8),('RIGHTPADDING',(0,0),(-1,-1),8),('TOPPADDING',(0,0),(-1,-1),6),('BOTTOMPADDING',(0,0),(-1,-1),4)]))
    story.append(t)
def nextpage():story.append(PageBreak())

p('CampusFix','CoverTitle')
p('Arquitectura, implementación y evidencia','Heading1')
p('Evaluación práctica - Unidad 4<br/>Administración de datos en dispositivos móviles','Heading2')
p('Proyecto Flutter con persistencia en Supabase. Memoria técnica de las cinco fases y guía de entrega.')
table([['Fase','Resultado'],['1. Diseño','Nueve tablas, diagrama ER, claves, relaciones, índices y restricciones SQL.'],['2. Supabase','Cuatro catálogos con diez filas; doce perfiles, reportes y evidencias; treinta eventos y avisos. RLS activo.'],['3. Integración','SDK oficial, configuración pública externa, repositorio y modelos separados de las pantallas.'],['4. CRUD','Crear, consultar, editar y eliminar reportes reales con confirmación de borrado.'],['5. UX','Validaciones, carga, errores, reintento, bloqueo al guardar y estados vacíos.']],[100,405])
story.append(Spacer(1,14))
p('Estado de la entrega','Heading2')
p('Analizador sin problemas; diez pruebas locales y una prueba de CRUD contra Supabase aprobadas. Compilación web correcta. El registro temporal de la demostración visual fue retirado; permanecen los doce reportes originales.')
p('Alcance académico','Heading2')
p('Acceso compartido sin autenticación real. No se utilizan claves secretas ni service_role en Flutter. Las imágenes son fixtures identificados de demostración. La carga de nuevas fotos y el borrado de objetos de Storage no forman parte del CRUD de reportes implementado.')

nextpage();h('1. Arquitectura de la aplicación')
p('La interfaz no ejecuta consultas SQL ni llama directamente a las tablas. Cada capa tiene una responsabilidad y puede comprobarse de forma independiente.')
table([['Capa / carpeta','Responsabilidad'],['lib/config/ y main.dart','Leer SUPABASE_URL y SUPABASE_ANON_KEY mediante String.fromEnvironment; validar la clave pública e inicializar Supabase antes de runApp.'],['lib/screens/ y lib/widgets/','Navegación, formulario, detalle, filtros, diálogo de borrado y retroalimentación visual.'],['lib/providers/report_store.dart','Mantener estado compartido; coordinar cargas/escrituras y actualizar reportes, eventos y avisos tras éxito.'],['lib/services/report_repository.dart','Contrato del repositorio: load, create, update, delete, changeStatus, markRead y evidenceUrl.'],['lib/services/supabase_report_repository.dart','SDK oficial: SELECT con relaciones y páginas de 500 filas, INSERT, UPDATE y DELETE por ID; URLs firmadas para evidencias.'],['lib/models/','Convertir JSON en reportes, catálogos, ubicaciones, evidencias, eventos y notificaciones.'],['test/ y test_live/','HTTP controlado para fallos y navegación; prueba explícita contra la base académica.']],[165,340])
story.append(Spacer(1,12))
p('Comunicación entre capas','Heading2')
p('<b>Pantalla → ReportStore → ReportRepository → SDK de Supabase → PostgreSQL / Storage.</b> La respuesta JSON se transforma en modelos y notifica a la interfaz. RepositoryScope permite inyectar el repositorio durante las pruebas.')
p('Configuración y ejecución','Heading2')
p('La URL y la clave pública del entorno local están en config/supabase.local.json, excluido del ZIP y de Git. Para otra PC se copia config/supabase.example.json a ese nombre y se completan sus dos valores públicos.')
p('<font face="Courier" size="8">$env:FLUTTER_WINDOWS=\'false\'<br/>flutter pub get<br/>flutter run -d chrome --dart-define-from-file=config/supabase.local.json</font>')
p('Entorno verificado: Flutter 3.44.2 y Dart 3.12.2. La variable FLUTTER_WINDOWS se aplica al proceso de PowerShell y evita requerir symlinks para una ejecución web; no cambia ajustes permanentes de Windows.')

nextpage();h('2. Modelo de datos y acceso')
table([['Tabla','Función / relación','Filas'],['categorias','Catálogo referenciado por reportes.','10'],['prioridades','Diez niveles de atención con código y orden.','10'],['estados_reporte','Estados principales y alternativos de seguimiento.','10'],['ubicaciones','Ubicaciones del campus; Otra ubicación exige detalle.','10'],['perfiles','Autores opcionales; UUID y correos sintéticos example.test.','12'],['reportes','Entidad principal con cinco FK, título, descripción y fechas.','12'],['evidencias','Metadatos de archivos vinculados al reporte.','12'],['historial_estados','Estado y fecha de cada alta o cambio del reporte.','30'],['notificaciones','Un aviso por evento; fecha de lectura opcional.','30']],[110,355,40])
story.append(Spacer(1,10))
p('Integridad y persistencia','Heading2')
p('IDENTITY genera el ID numérico; Flutter presenta el folio CF-001 sin contar filas. Las FK impiden referencias inexistentes. Los campos obligatorios y límites se validan en Flutter y PostgreSQL. El servidor conserva la fecha de creación y actualiza la fecha de modificación.')
p('Un trigger registra el evento y el aviso dentro de la transacción del reporte. Al eliminar un reporte, CASCADE borra sus evidencias de metadatos, historial y avisos. Los PNG de demostración del bucket se conservan; eliminar una fila no elimina un archivo remoto.')
p('RLS y permisos','Heading2')
p('RLS está activo en las nueve tablas. Las políticas del proyecto académico permiten operar reportes con los roles anon y authenticated; la lectura de avisos es compartida. Los catálogos y perfiles son de solo lectura para el cliente. Las funciones de trigger usan SECURITY INVOKER. La clave pública no otorga privilegios administrativos.')
p('Los diez niveles de prioridad son una decisión académica para cumplir la cantidad solicitada, no una norma oficial. Los estados alternativos no constituyen etapas consecutivas obligatorias. Los nombres y códigos se consultan desde la base.')
p('Ubicación de entregables','Heading2')
p('docs/fase-1/: SQL de estructura y diagrama en PDF, PNG y draw.io. docs/fase-2/: datos, políticas, ampliación de catálogos, comprobaciones y capturas del Dashboard. El orden de reproducción está documentado en esos directorios; no volver a ejecutar la estructura sobre el proyecto existente.')

nextpage();h('3. CRUD, validaciones y errores')
table([['Operación','Recorrido y resultado'],['Crear','Formulario obligatorio; INSERT remoto; ID, estado y fechas desde el servidor; evento y aviso automáticos.'],['Consultar','Inicio, listado, detalle, filtros y búsqueda. Botón Actualizar y gesto de recarga consultan la nube.'],['Editar','Detalle > Editar reporte: campos precargados; UPDATE por ID de título, descripción, categoría, prioridad y ubicación. Conserva folio, creación y evidencias.'],['Eliminar','Detalle > Eliminar reporte: AlertDialog identifica el registro. Cancelar no ejecuta DELETE. Confirmar borra por ID y actualiza lista, conteos y avisos.']],[95,410])
story.append(Spacer(1,12))
p('Validaciones y retroalimentación','Heading2')
p('Se rechazan textos vacíos o con solo espacios. Título y detalle: hasta 100 caracteres; descripción: hasta 600. Los selectores requieren una opción válida; Otra ubicación requiere detalle. Se muestra el error bajo el campo y se desplaza al primer campo inválido.')
p('Guardar deshabilita el envío y las entradas; muestra progreso e impide escrituras concurrentes. Un rechazo conserva los valores. Los mensajes de éxito/error usan SnackBar. Los estados vacíos distinguen una base sin reportes de una búsqueda sin coincidencias.')
p('data_error_message.dart traduce errores de permisos, FK, restricciones y registro inexistente sin revelar consultas o credenciales. Ante timeout se recomienda actualizar antes de repetir, pues la respuesta podría haberse perdido después del guardado. Si DELETE ya tuvo éxito y falla la recarga, el estado local no restaura el reporte.')
p('Pruebas y límites','Heading2')
p('Diez pruebas locales cubren contrato HTTP, errores y reintento, edición, ubicación adicional, bloqueo al guardar, cancelación y fallo de borrado, eliminación confirmada, cascadas y vacíos. Se comprobó el listado vacío en 375 × 812 y 812 × 375 con texto al 160% y animaciones reducidas.')
p('La prueba real crea su registro temporal, edita todos los campos principales, consulta desde otro cliente, cambia estado, verifica avisos y lo elimina. Los datos originales se conservan. Se verificó web; no se declara compilación APK ni validación en un teléfono físico.')

nextpage();h('4. Evidencia y demostración')
p('La captura siguiente procede de la app Flutter ejecutada contra Supabase: una edición conservó CF-020 y guardó título y descripción. Una consulta posterior independiente por API confirmó la persistencia. El registro temporal fue eliminado al cerrar la comprobación.')
img=ROOT/'docs/fase-4-5/capturas/04_edicion_guardada.jpg'
if img.exists():
    story.append(Image(str(img),width=250,height=336))
    p('Captura real del navegador: edición persistida.','CaptionX')
p('Recorrido para defender el proyecto','Heading2')
p('1. Crear un reporte vacío para enseñar las validaciones; completar y guardar.<br/>2. Editar datos y conservar el folio.<br/>3. Recargar la app y consultar la misma incidencia.<br/>4. Abrir Eliminar, cancelar y comprobar que permanece.<br/>5. Confirmar la eliminación y recargar para comprobar que no reaparece.')
p('La demostración en vivo en clase corresponde al estudiante. Este paquete incluye el recorrido, el código y los resultados; no sustituye esa presentación. La evidencia adicional del diálogo se genera con datos locales de prueba y está etiquetada como tal en docs/fase-4-5/.')
p('Referencias oficiales','Heading2')
p('<link href="https://supabase.com/docs/reference/dart/initializing">Supabase Flutter: inicialización</link> · <link href="https://supabase.com/docs/reference/dart/update">UPDATE</link> · <link href="https://supabase.com/docs/reference/dart/delete">DELETE</link> · <link href="https://supabase.com/docs/guides/database/postgres/row-level-security">RLS</link> · <link href="https://api.flutter.dev/flutter/widgets/FormState/validateGranularly.html">Flutter: validación</link>')

def footer(c,doc):
    c.setStrokeColor(colors.HexColor('#ced8e4'));c.line(44,42,A4[0]-44,42)
    c.setFont('Helvetica',8);c.setFillColor(colors.HexColor('#52647b'))
    c.drawString(44,29,'CampusFix | Memoria técnica de entrega | Unidad 4')
    c.drawRightString(A4[0]-44,29,str(doc.page))
doc=SimpleDocTemplate(str(PDF),pagesize=A4,rightMargin=45,leftMargin=45,topMargin=42,bottomMargin=55,title='CampusFix - Arquitectura y entrega',author='CampusFix')
doc.build(story,onFirstPage=footer,onLaterPages=footer)
shutil.copy2(PDF,DEST/PDF.name)
shutil.copy2(ROOT/'docs/fase-1/output/pdf/02_diagrama_er.pdf',DEST/'CampusFix_diagrama_ER.pdf')

# Empaquetado por lista de exclusiones explícita, sin alterar el proyecto.
excluded_dirs={'.git','.dart_tool','build','.idea','.gradle','ephemeral','__pycache__','.pub-cache','.pub','node_modules','tmp'}
excluded_files={'supabase.local.json','local.properties','Generated.xcconfig','flutter_export_environment.sh','.flutter-plugins-dependencies','.DS_Store'}
files=[]
for path in sorted(ROOT.rglob('*')):
    if not path.is_file():continue
    relative=path.relative_to(ROOT)
    if any(part in excluded_dirs for part in relative.parts):continue
    if path.name in excluded_files or path.name.startswith('.env') or path.suffix in {'.iml','.log','.pyc'}:continue
    files.append(path)
manifest={str(p.relative_to(ROOT)).replace('\\','/'):hashlib.sha256(p.read_bytes()).hexdigest() for p in files}
archive=DEST/'CampusFix_entrega_completa.zip'
with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
    for path in files:z.write(path,'campusfix/'+path.relative_to(ROOT).as_posix())
    z.writestr('MANIFIESTO_SHA256.json',json.dumps(manifest,ensure_ascii=False,indent=2))
with zipfile.ZipFile(archive) as z:
    assert z.testzip() is None
    names=z.namelist()
    assert not any('/build/' in n or '/.dart_tool/' in n or 'supabase.local.json' in n for n in names)
    assert 'campusfix/pubspec.lock' in names
    assert 'campusfix/docs/output/pdf/CampusFix_arquitectura_y_entrega.pdf' in names
print(f'PDF: {PDF}')
print(f'ZIP: {archive} | {archive.stat().st_size:,} bytes | {len(files)} archivos + manifiesto')
(DEST/'SHA256.txt').write_text(hashlib.sha256(archive.read_bytes()).hexdigest()+'  '+archive.name+'\n',encoding='utf-8')
