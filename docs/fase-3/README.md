# CampusFix: conexión de Flutter con Supabase

Actualización posterior: la edición completa y la eliminación con confirmación ya se implementaron en las fases 4 y 5. Consulta `../fase-4-5/README.md`; el alcance descrito en esta página corresponde a la entrega de fase 3.

## Implementación

La aplicación utiliza `supabase_flutter` 2.18.3 (dependencia oficial, fijada también en pubspec.lock). `main.dart` inicializa Supabase antes de `runApp` con la URL y una clave pública configuradas mediante `String.fromEnvironment`.

Se preparó `config/supabase.local.json` para el proyecto del usuario. Está excluido de Git. La configuración contiene únicamente la URL y la clave publishable pública: la variable se llama `SUPABASE_ANON_KEY` para conservar la terminología de la evaluación. La validación admite claves publishable o JWT anon y rechaza claves secretas y JWT con rol distinto de anon. No se incluye contraseña de PostgreSQL ni `service_role`.

En Flutter se usa `publishableKey`, parámetro vigente del SDK instalado; acepta la clave pública que antes se denominaba anon key. La clave pública formará parte del cliente compilado: la protección depende de RLS y de los permisos de la base, no de ocultarla con variables de entorno.

## Arquitectura

```text
config/supabase.local.json -> String.fromEnvironment -> main.dart
                                                       |
                                               Supabase.initialize
                                                       |
Pantallas -> ReportStore -> ReportRepository -> SupabaseReportRepository
                |                                    |
      carga, error, bloqueo de guardado           SDK oficial
                |                                    |
                +--------- modelos <------ PostgreSQL y Storage
```

| Ruta | Responsabilidad |
| --- | --- |
| lib/config/supabase_config.dart | Leer y validar la configuración pública |
| lib/main.dart | Inicialización del SDK y aplicación |
| lib/services/report_repository.dart | Contrato de acceso a datos y snapshot |
| lib/services/supabase_report_repository.dart | SELECT, INSERT y UPDATE, relaciones, paginación y URLs firmadas |
| lib/services/repository_scope.dart | Proveer el repositorio a las pantallas e inyectarlo en pruebas |
| lib/providers/report_store.dart | Estado compartido, coordinación de carga/escritura y actualización de listas |
| lib/models/ | Convertir JSON de PostgreSQL en modelos de Dart |
| lib/screens/ | Presentación, formularios y navegación, sin consultas directas a Supabase |
| test/support/ | Servidor HTTP y codec de prueba; no se importan desde producción |
| test_live/supabase_connection_test.dart | Prueba explícita contra el proyecto académico real |

El repositorio consulta los cuatro catálogos, reportes, historial y avisos. Recupera páginas de 500 filas para no depender del límite predeterminado de una sola respuesta. Los reportes incluyen sus relaciones de categoría, prioridad, estado, ubicación y metadatos de evidencias. Las notificaciones reconstruyen el estado del momento de su evento, sin sustituirlo por el estado actual del reporte.

Los códigos y etiquetas de catálogos se leen del servidor. Solo los iconos y colores tienen correspondencias locales y una presentación genérica para códigos nuevos. Se eliminó `lib/data/mock_reports.dart`; la app no recurre a datos ficticios en memoria cuando falla la conexión.

## Comportamiento integrado

- Al entrar se consultan los datos de Supabase con indicador de carga y opción de reintentar si falla.
- Inicio muestra conteos derivados de los registros recibidos.
- Reportes permite consultar y filtrar por los estados del catálogo remoto.
- Nuevo reporte lee categoría, prioridad y ubicación desde Supabase y registra la incidencia en la nube. Otra ubicación requiere detalle. Un envío fallido conserva los campos.
- Detalle consulta los metadatos del reporte cargado, muestra su historial real y permite guardar otro estado. Los triggers de PostgreSQL generan los eventos y avisos.
- Las evidencias existentes se muestran usando URLs firmadas del bucket privado; tienen carga y mensaje de error.
- Las lecturas individuales y masivas de avisos se guardan en Supabase.
- El botón Actualizar datos y el gesto de recarga en Inicio vuelven a consultar el servidor. Salir y entrar recupera los registros persistidos.
- El perfil indica una sesión académica compartida; no presenta el correo fijo de un estudiante como si fuera una identidad autenticada.

El acceso de la pantalla de login sigue rotulado como simulado. El modo académico no autentica personas y comparte reportes y avisos según las políticas de fase 2. La edición completa del reporte, su eliminación con diálogo y la carga de fotografías desde el dispositivo pertenecen a las siguientes fases. Se retiró el botón que fingía adjuntar una foto; los archivos ya existentes sí se consultan desde Storage.

## Ejecución en esta PC

Entorno comprobado: Flutter 3.44.2 y Dart 3.12.2. Se ajustó el requisito del SDK de Dart a `^3.12.2`; el proyecto original exigía una versión superior a la instalada.

En PowerShell, desde la raíz del proyecto:

```powershell
$env:FLUTTER_WINDOWS='false'
flutter pub get
flutter run -d chrome --dart-define-from-file=config/supabase.local.json
```

`FLUTTER_WINDOWS=false` limita estos comandos a los destinos habilitados distintos de Windows desktop. Evita pedir el modo de desarrollador del sistema solo para preparar una app web; no cambia permanentemente la configuración de Flutter ni Windows. Para compilar una app nativa de Windows será necesario volver a habilitar ese destino y disponer del soporte de symlinks requerido por Flutter.

Para otra computadora, copiar `config/supabase.example.json` a `config/supabase.local.json` y completar URL y clave pública antes de ejecutar. No añadir una clave secreta.

## Verificación reproducible

```powershell
$env:FLUTTER_WINDOWS='false'
flutter analyze --no-pub
flutter test --no-pub
flutter test --no-pub test_live/supabase_connection_test.dart --dart-define-from-file=config/supabase.local.json
flutter build web --no-pub --dart-define-from-file=config/supabase.local.json
```

Las pruebas locales verifican el contrato HTTP y los catálogos dinámicos, carga fallida y reintento, conservación de estados históricos y lectura de avisos, navegación móvil y reintento de formulario tras un rechazo del servidor. Los datos de esas pruebas viven exclusivamente en test/.

La prueba real crea un reporte con título único, lo consulta desde un segundo cliente, cambia su estado, comprueba sus eventos, guarda la lectura de un aviso y obtiene una URL firmada de una evidencia existente. Al terminar elimina únicamente el reporte temporal y comprueba que se mantienen las cantidades originales de reportes y avisos. No borra ni altera los doce reportes de demostración. Las secuencias pueden avanzar por ese registro temporal.

El registro final de resultados y capturas se guarda en esta carpeta después de ejecutar las comprobaciones. La compilación web no equivale a verificar APK, iOS, macOS o Windows desktop.

Resultado: cinco pruebas locales y una prueba contra Supabase real aprobadas; analizador sin problemas; compilación web correcta. Se revisaron Inicio, el detalle con imagen de Storage, los diez filtros de estado y el estado vacío de Programado en la vista previa local, sin errores observados en consola. Consulta `verificacion.txt` para el registro.

## Capturas de la integración

![Inicio con datos de Supabase](capturas/01_inicio.jpg)

![Detalle con evidencia obtenida de Storage](capturas/02_detalle_storage.jpg)

![Reportes y diez estados del catálogo remoto](capturas/03_reportes_catalogos.jpg)

![Estado vacío al filtrar Programado](capturas/04_estado_vacio.jpg)

## Referencias

- [Inicializar el SDK oficial de Flutter](https://supabase.com/docs/reference/dart/initializing).
- [Guía oficial de Supabase para Flutter](https://supabase.com/docs/guides/getting-started/quickstarts/flutter).
- [Permisos RLS](https://supabase.com/docs/guides/database/postgres/row-level-security).
