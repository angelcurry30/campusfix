# CampusFix: diseño de base de datos

Unidad 4 · Fase 1 · 1 de diciembre de 2026

Actualización posterior: la fase 2 amplió a diez filas cada catálogo mediante `../fase-2/07_completar_catalogos.sql`. Los campos, relaciones y diagrama de esta fase siguen vigentes; las cantidades descritas aquí corresponden al diseño inicial.

## Entregables y alcance

- `01_estructura.sql`: estructura PostgreSQL destinada a un proyecto nuevo de Supabase.
- `output/pdf/02_diagrama_er.pdf`: diagrama completo con campos, tipos y cardinalidades.
- `02_diagrama_er.png`: imagen del mismo diagrama.
- `02_diagrama_er.drawio`: fuente editable en diagrams.net (draw.io).
- `generar_diagrama.py`: generador reproducible del diagrama.

Se conserva el dominio de CampusFix: incidencias de infraestructura y servicios universitarios. Este diseño no cambia Flutter ni crea recursos en la nube. No representa una base de datos ya implementada. La ejecución del SQL, las políticas, los datos de prueba y las capturas corresponden a la fase 2.

## Entidades

| Tabla | Propósito y restricciones principales |
| --- | --- |
| categorias | Siete categorías existentes. Código estable como PK; nombre obligatorio y único. |
| prioridades | Baja, Media y Alta. Código PK; nombre y orden únicos. |
| estados_reporte | Recibido, En revisión, En proceso, Resuelto. Código PK; nombre, descripción y orden. |
| ubicaciones | Catálogo de ocho ubicaciones. Nombre único; bandera para exigir detalle en Otra ubicación. |
| perfiles | Nombre y correo opcional para identificar al autor. UUID PK; correo único sin distinguir mayúsculas. No es una tabla de contraseñas ni implementa autenticación. |
| reportes | Entidad principal del CRUD. Título de hasta 100 y descripción de hasta 600 caracteres; referencias obligatorias a categoría, prioridad, estado y ubicación. Autor opcional. |
| evidencias | Archivos asociados a un reporte: bucket, ruta, nombre, MIME, tamaño y fecha. Un objeto de Storage no puede repetirse. JPEG, PNG o WebP, hasta 10 MiB. |
| historial_estados | Cada alta o cambio de estado registra el estado de ese momento y su fecha. Conserva varios eventos por reporte. |
| notificaciones | Un aviso por evento del historial. Fecha de creación y fecha de lectura opcional; no se duplica el estado actual del reporte. |

El SQL es el diccionario exacto de campos: incluye tipos, longitudes, PK, FK, NOT NULL, UNIQUE, CHECK, DEFAULT, índices y reglas de borrado. El diagrama representa esos mismos campos; su leyenda explica la nulabilidad y las abreviaturas.

## Relaciones y cardinalidades

| Padre | Hijo | Cardinalidad y regla |
| --- | --- | --- |
| categorias | reportes | 1 a 0..N. Cada reporte tiene una categoría. RESTRICT al borrar el catálogo. |
| prioridades | reportes | 1 a 0..N. Cada reporte tiene una prioridad. RESTRICT. |
| estados_reporte | reportes | 1 a 0..N. Cada reporte tiene un estado actual. RESTRICT. |
| ubicaciones | reportes | 1 a 0..N. Cada reporte tiene una ubicación. RESTRICT. |
| perfiles | reportes | 1 a 0..N; un reporte tiene 0..1 autor. SET NULL al borrar un perfil. |
| reportes | evidencias | 1 a 0..N. Cada evidencia pertenece a un reporte. CASCADE. |
| reportes | historial_estados | 1 a 0..N por FK; el trigger garantiza al menos un evento al crear desde el flujo normal. CASCADE. |
| estados_reporte | historial_estados | 1 a 0..N. Cada evento conserva un estado. RESTRICT. |
| historial_estados | notificaciones | 1 a 0..1 por FK UNIQUE; el trigger crea un aviso por evento del reporte. CASCADE. |

No existe una relación N:M en el alcance actual; no hace falta inventar una tabla intermedia. La relación 1:1 opcional entre evento y aviso se implementa con una FK UNIQUE.

## Reglas del dominio y normalización

1. Los catálogos evitan repetir sus nombres en cada reporte. Los códigos coinciden con los enums actuales de Dart (`electricity`, `low`, `received`, etc.). Colores e iconos siguen siendo presentación, no datos persistentes.
2. El identificador principal de un reporte es BIGINT IDENTITY. Flutter mostrará `CF-` seguido del número con un mínimo de tres dígitos: CF-001, CF-010, CF-1000. No se usa el conteo de filas para generar identificadores; puede haber saltos después de borrar.
3. Un invitado puede crear reportes con `autor_id = NULL`. Si se utiliza un perfil, la FK lo relaciona con el autor. Ese identificador por sí solo no acredita identidad ni autoriza acceso. El inicio de sesión real no es requisito mínimo de esta fase.
4. Las notificaciones corresponden al reporte a través de su evento. En la demostración sin autenticación, la lectura es compartida. Si posteriormente se requiere una bandeja privada por persona o avisos a múltiples destinatarios, se diseñará una tabla de destinatarios y se vincularán perfiles a Supabase Auth antes de habilitar ese comportamiento.
5. El historial guarda eventos, no una copia mutable del reporte. Cambiar el título o la descripción no crea un aviso de estado. El trigger no restringe saltos entre estados: el recorrido secuencial de la demostración será responsabilidad del servicio de Flutter.
6. `creado_en` y `actualizado_en` se establecen en el servidor. Editar conserva la fecha de creación. Todas las fechas son TIMESTAMPTZ; Flutter las presenta en hora local.
7. Un título o descripción con solo espacios es inválido. Otra ubicación exige `ubicacion_detalle`; un trigger valida la bandera del catálogo. No se debe cambiar esa bandera sin revisar los reportes existentes. El correo tiene una comprobación básica de formato; no equivale a verificar su propiedad.
8. `hasPhoto` deja de ser una bandera persistida: se calcula por la existencia de evidencias. Los binarios vivirán en Supabase Storage, no en una columna de la base de datos. La creación del bucket, las políticas de objetos y la carga de fotos pertenecen a fases posteriores.
9. Al borrar un reporte se borran en cascada sus metadatos de evidencias, historial y avisos. Esto NO borra los objetos en Storage: la integración deberá eliminarlos o encolarlos para limpieza y manejar fallos parciales. El historial es de seguimiento académico, no una auditoría inmutable.
10. Los nombres de catálogos, las fechas de eventos y los datos propios de cada entidad se almacenan por separado. Los conteos del inicio y el estado sin leer son derivados, no columnas redundantes.

## SQL y seguridad preparada

El script se ejecutará una sola vez en SQL Editor, sobre un proyecto nuevo. Usa BEGIN/COMMIT y no contiene DROP ni reemplazos de tablas. Si falla, habrá que revisar el error y efectuar ROLLBACK si el editor mantiene la transacción abierta antes de reintentar. No debe aplicarse sobre una base existente sin comparar primero su estructura.

RLS queda activado en las nueve tablas, sin políticas de acceso. Esto es intencional: la fase 1 define el modelo; la fase 2 configurará permisos y políticas para el modo académico elegido. Con RLS activo, la API no permite el acceso con una clave pública hasta definir políticas. Referencia: [Supabase, Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security).

Las funciones de trigger usan SECURITY INVOKER y referencias de esquema explícitas. Las políticas de fase 2 deberán permitir los INSERT de historial y notificaciones que producen los triggers, además del CRUD de reportes y la lectura de catálogos; si falta un permiso, toda la operación falla y se revierte. También se comprobarán los permisos de secuencias IDENTITY. No se incluye ninguna clave de Supabase en estos entregables.

## Correspondencia con Flutter

| Campo/comportamiento actual | Persistencia diseñada |
| --- | --- |
| ReportModel.id | reportes.id; folio visible derivado en Flutter |
| title / description | reportes.titulo / descripcion |
| category / priority / status | FK a categorias / prioridades / estados_reporte |
| location | ubicaciones.nombre + reportes.ubicacion_detalle cuando corresponda |
| createdAt | reportes.creado_en |
| hasPhoto | existencia de filas en evidencias |
| ReportStore.add | INSERT reportes; trigger crea historial y aviso |
| ReportStore.advance | UPDATE reportes.estado_codigo; trigger crea historial y aviso |
| CampusNotice.date / read | notificaciones.creado_en / leida_en IS NOT NULL |
| Editar y eliminar, todavía ausentes | UPDATE y DELETE sobre reportes |

## Datos de prueba y decisión pendiente de la fase 2

El SQL carga los catálogos funcionales existentes, no reportes ficticios en las vistas. En la siguiente fase se prepararán registros de prueba persistidos para demostrar el CRUD. La consigna pide al menos 10 a 15 registros por tabla; su aplicación literal a prioridades (3), estados (4), categorías (7) y ubicaciones (8) no corresponde al dominio actual. Se deberá aclarar con el docente si los catálogos están exceptuados antes de declarar satisfecho ese punto. Este diseño no inventa estados o prioridades para inflar cantidades.

## Validación y límites

El generador comprueba que el SQL y el diagrama tengan las mismas tablas y columnas, PK en las nueve tablas, nueve FK y RLS habilitado en todas. Se renderiza el PDF y se inspecciona la imagen. Esa revisión es estática: la ejecución real del SQL y las pruebas de restricciones, cascadas, triggers, permisos y políticas se realizarán en Supabase en fase 2. No se afirma que el script ya haya sido ejecutado en un servidor.
