# CampusFix: implementación en Supabase

Unidad 4 · Fase 2 · 1 de diciembre de 2026

## Resultado

Proyecto: **CampusFix**. Organización: **CampusFix Académico**, plan gratuito.

- Referencia del proyecto: `obayxqfmzdixwosymnbx`.
- [Abrir Table Editor de reportes](https://supabase.com/dashboard/project/obayxqfmzdixwosymnbx/editor/17705?schema=public).
- URL de servicios: `https://obayxqfmzdixwosymnbx.supabase.co`.
- Región observada: `us-east-2`, East US (Ohio).

Se creó la estructura de la fase 1 sobre un esquema public vacío. Se cargaron los catálogos, los datos sintéticos y los archivos de prueba; se configuraron permisos y políticas RLS. La información está almacenada en la nube. La integración posterior de Flutter está documentada en `../fase-3/README.md`.

## Cantidades verificadas

| Tabla | Filas | RLS | Políticas |
| --- | ---: | --- | ---: |
| categorias | 10 | Activo | 1 |
| prioridades | 10 | Activo | 1 |
| estados_reporte | 10 | Activo | 1 |
| ubicaciones | 10 | Activo | 1 |
| perfiles | 12 | Activo | 1 |
| reportes | 12 | Activo | 1 |
| evidencias | 12 | Activo | 1 |
| historial_estados | 30 | Activo | 2 |
| notificaciones | 30 | Activo | 3 |

Los reportes se distribuyen en tres recibidos, tres en revisión, tres en proceso y tres resueltos. El historial contiene doce altas y dieciocho cambios de estado. Los 30 avisos fueron creados por los triggers; diez se marcaron como leídos durante la carga de prueba.

Los perfiles son identificadores de demostración, con correos `pruebaNN@example.test`; no son cuentas de Supabase Auth ni personas reales. Las doce imágenes contienen el rótulo de evidencia de demostración; no son fotografías reales del campus. Hay doce objetos subidos a Storage y doce filas que los relacionan con sus reportes.

## Acceso académico sin login

RLS permanece habilitado. Las políticas públicas permiten que los roles `anon` y `authenticated` consulten los datos de demostración y ejecuten el CRUD sobre reportes. Esto conserva el modo invitado previsto en el proyecto.

El acceso es compartido: quien use la clave pública puede leer, editar y borrar los reportes académicos. No existe aislamiento por persona ni una cuenta administrativa de mantenimiento implementada en Flutter. No cargar datos personales reales en este modo. Una aplicación con usuarios y datos privados necesita otras políticas y autenticación.

Los catálogos y perfiles solo permiten SELECT a esos roles. La app no puede cambiar sus valores. Se conceden INSERT y UPDATE únicamente sobre las columnas editables de reportes y evidencias, y UPDATE solo de `leida_en` en avisos. El historial y la creación de avisos tienen los permisos de inserción necesarios para los triggers SECURITY INVOKER.

El bucket `evidencias` es privado, admite JPEG, PNG y WebP y tiene un límite de 10 MB según Dashboard. Tiene una política SELECT para los archivos de esta demostración; no se habilitó carga ni borrado anónimo de objetos en Storage. La carga de archivos se realizó con el Dashboard. Cuando se integre carga o borrado de fotos desde Flutter se deberán definir y probar esos permisos, además de limpiar objetos al borrar reportes.

La pantalla de políticas puede mostrar **API Disabled** junto a una nota de permisos personalizados en la tabla. Se comprobó por separado que Data API está habilitada y que la lectura REST funciona con la clave pública existente. Ese indicador no se utilizó como evidencia de bloqueo: los permisos por columna y las operaciones efectivas se verificaron mediante consultas y pruebas.

Referencias técnicas: [RLS](https://supabase.com/docs/guides/database/postgres/row-level-security), [permisos por columna](https://supabase.com/docs/guides/database/postgres/column-level-security), [acceso a Storage](https://supabase.com/docs/guides/storage/security/access-control).

## Pruebas realizadas

Se ejecutó el contenido de `05_verificacion.sql` con `SET LOCAL ROLE anon` dentro de una transacción que terminó en ROLLBACK:

- INSERT y SELECT de un reporte con sus valores predeterminados.
- Creación automática del primer evento y aviso.
- UPDATE de título y estado, conservando la fecha de creación.
- Segundo evento y aviso al cambiar de estado.
- UPDATE de lectura de avisos.
- Rechazo de título con solo espacios.
- Rechazo de una categoría inexistente por FK.
- Rechazo de Otra ubicación sin detalle.
- Rechazo de escritura pública en el catálogo de prioridades.
- DELETE de reporte y cascada de su historial.

La prueba terminó sin errores y la consulta posterior conservó los doce reportes originales. Las secuencias IDENTITY pueden tener saltos por las inserciones revertidas; eso es normal y los identificadores no deben generarse contando filas.

Después de subir las evidencias se consultaron nuevamente las nueve tablas y sus políticas: se observaron los conteos de la tabla anterior, RLS activo en todas y doce metadatos de evidencias.

También se consultó la API REST con la clave **publishable** existente, sin utilizar `service_role` ni la contraseña de la base:

```text
GET /rest/v1/reportes?select=id,titulo,estado_codigo&order=id&limit=2
Prefer: count=exact
HTTP 206
Content-Range: 0-1/12
Dos registros devueltos: id 1 e id 2, ambos en estado resolved.
```

El 206 es la respuesta a una consulta paginada con conteo exacto. Confirma lectura real mediante Data API; el ciclo de escritura se probó en SQL con el rol anon. Todavía no se afirma que el CRUD funcione desde Flutter, que los objetos sean cargables desde la app o que exista autenticación real.

## Scripts y reproducción

**No volver a ejecutar sobre el proyecto ya configurado.** Para reproducir en un proyecto nuevo:

1. Ejecutar `../fase-1/01_estructura.sql`.
2. Ejecutar `02_datos_prueba.sql` una sola vez; aborta si perfiles o reportes ya tienen filas.
3. Ejecutar `03_acceso_academico.sql` una sola vez.
4. En Storage crear un bucket privado llamado `evidencias`, límite de 10 MB y MIME `image/jpeg,image/png,image/webp`. Subir los doce PNG de `archivos-prueba/`. Pueden regenerarse con `generar_archivos_prueba.py` y Pillow.
5. Ejecutar `04_metadatos_evidencias.sql`; comprueba que los objetos estén subidos y evita duplicar sus metadatos.
6. Ejecutar `05_verificacion.sql` y `06_conteos_rls.sql`.
7. Ejecutar `07_completar_catalogos.sql` y volver a consultar `06_conteos_rls.sql` para obtener los diez registros en cada catálogo.

La configuración del bucket se hizo desde la interfaz; no está incluida en el SQL de estructura. Los scripts no contienen claves ni contraseñas. `comprobar_api.ps1` permite repetir la consulta pública pasando la clave publishable por parámetro; no guarda la clave en archivos.

## Catálogos completados

La ampliación solicitada se ejecutó con `07_completar_catalogos.sql`: cada catálogo tiene diez filas y las tablas operativas tienen doce o más. Se añadieron Seguridad, Accesibilidad y Jardinería; Auditorio y Estacionamiento; estados alternativos de seguimiento como Programado, En espera de materiales, En espera de información, Reabierto, Cancelado y Duplicado; y niveles adicionales de atención. Los niveles de prioridad se ordenan: Sin clasificar, Planificada, Preventiva, Baja, Normal, Media, Preferente, Alta, Urgente y Crítica. Esta escala ampliada es una decisión académica para satisfacer la cantidad solicitada, no una norma de clasificación de mantenimiento.

Los códigos originales y las relaciones de los reportes se conservaron. Los estados alternativos no son etapas consecutivas obligatorias. Flutter consulta los diez estados y permite elegir el que corresponda; el historial muestra solamente cambios realmente registrados.

## Capturas

Las capturas proceden del Dashboard real. Las columnas anchas se desplazan horizontalmente en Table Editor; el SQL de estructura contiene el detalle completo.

### Conteos y RLS

![Nueve tablas con sus cantidades y RLS](capturas/02_conteos_rls.jpg)

### Tablas creadas

![Listado de las nueve tablas en Table Editor](capturas/03_tablas.jpg)

### Registros de reportes

![Doce reportes persistidos en Table Editor](capturas/04_reportes_datos.jpg)

### Estructura de reportes

![Campos y claves de reportes](capturas/05_reportes_estructura.jpg)

### Políticas

![Política académica de CRUD de reportes](capturas/06_politicas.jpg)

### Storage

![Doce PNG almacenados en el bucket evidencias](capturas/01_storage.jpg)

### Data API

![Data API habilitada en el proyecto](capturas/07_data_api.jpg)
