# CampusFix: CRUD completo y experiencia de usuario

## Fase 4: funcionalidad CRUD

La entidad principal `reportes` completa las cuatro operaciones con datos de Supabase:

| Operación | Pantalla y persistencia |
| --- | --- |
| Crear | Nuevo reporte valida y ejecuta INSERT. El servidor asigna ID, fechas y estado inicial. |
| Consultar | Inicio, Reportes y Detalle muestran registros de PostgreSQL y relaciones. Actualizar datos o el gesto de recarga vuelven a consultar. |
| Editar | Detalle > Editar reporte abre el formulario precargado. Guarda título, descripción, categoría, prioridad, ubicación y detalle de ubicación mediante UPDATE filtrado por ID. |
| Eliminar | Detalle > Eliminar reporte abre AlertDialog. Cancelar no envía DELETE. Eliminar definitivamente ejecuta DELETE filtrado por ID y actualiza las listas. |

El estado se edita con el selector de Detalle. Los cambios de estado generan historial y avisos mediante los triggers existentes. Editar otros campos conserva el identificador, la fecha de creación, el estado y las evidencias. La edición no crea eventos de estado si ese campo no cambia.

Se reutiliza `NewReportScreen` para alta y edición, con un `ReportModel` opcional. El acceso a datos sigue separado en `SupabaseReportRepository`; `ReportStore` coordina las escrituras y actualiza las listas únicamente después de la respuesta del servidor. Las políticas y permisos de fase 2 ya permitían estas operaciones; no se desactivó RLS ni se añadieron claves privilegiadas.

Al eliminar el reporte, PostgreSQL elimina en cascada los metadatos de evidencias, el historial y los avisos. **Los archivos de demostración del bucket se conservan como material de prueba**; no se ha implementado una operación de borrado de objetos ni carga de fotos desde el dispositivo. El CRUD evaluado corresponde a la entidad principal y sus registros relacionados. Si se habilitan fotos reales, habrá que añadir su ciclo de almacenamiento y limpieza antes de utilizar datos privados.

## Fase 5: validaciones y UX

| Requisito | Implementación |
| --- | --- |
| Campos obligatorios | Título y descripción rechazan vacío o espacios. Categoría, prioridad y ubicación requieren selección. Otra ubicación exige detalle. |
| Longitud | Título y detalle de ubicación: hasta 100 caracteres. Descripción: hasta 600. Las restricciones de PostgreSQL respaldan al formulario. |
| Validación visible | Mensajes bajo los campos; al enviar se desplaza al primer campo inválido. Tras el primer intento se validan los cambios del usuario. |
| Guardado | Botón Guardando, indicador circular y bloqueo de entradas durante la escritura. `ReportStore` impide escrituras simultáneas. |
| Consultas | Indicadores durante carga inicial y recarga. Botón Reintentar ante fallo de carga. Se conservan los datos consultados si falla una actualización posterior. |
| Éxito y error | SnackBar tras crear, editar, eliminar, cambiar estado o guardar lectura. Los fallos conservan campos y permiten reintentar. |
| Errores del servicio | `data_error_message.dart` traduce falta de permisos, referencia inválida, restricciones y reporte inexistente sin mostrar SQL o credenciales. Un timeout recomienda actualizar antes de repetir el envío. |
| Eliminación | AlertDialog identifica ID y título, explica el efecto y ofrece Cancelar o Eliminar definitivamente. Un fallo no elimina el elemento del estado local. |
| Recarga tras borrar | Si DELETE fue exitoso y la recarga falla, el registro se mantiene eliminado localmente y se informa del fallo de actualización. |
| Estados vacíos | Inicio y Reportes indican que aún no hay registros. Una búsqueda sin coincidencias ofrece limpiar filtros. Notificaciones indica cuando no hay avisos. |
| Evidencias | Indicadores al obtener URL y descargar imagen, mensaje y opción de reintento si falla. |
| Navegación y tamaño | Se conserva la navegación existente, contenido desplazable, campos etiquetados, controles Material y ajuste de acciones con Wrap. |

El login permanece expresamente simulado. No se añadió autenticación real: se mantiene la demostración académica con acceso compartido y RLS de fase 2. Las validaciones de formato de correo existentes se conservan en esa pantalla; no se envían contraseñas a la base.

## Archivos principales

- `lib/screens/new_report_screen.dart`: alta/edición y validaciones.
- `lib/screens/report_detail_screen.dart`: editar, confirmar y eliminar, estado e historial.
- `lib/services/report_repository.dart`: contrato de UPDATE y DELETE.
- `lib/services/supabase_report_repository.dart`: consultas dirigidas al ID.
- `lib/providers/report_store.dart`: coordinación y actualización de reportes, historial y avisos.
- `lib/services/data_error_message.dart`: mensajes comprensibles.
- `lib/screens/notifications_screen.dart`, `reports_screen.dart`, `home_screen.dart` y `lib/widgets/remote_evidence.dart`: estados de carga, error y vacío.
- `test/crud_ux_test.dart`: pruebas de edición, confirmación, errores, bloqueo y tamaños.
- `test_live/supabase_connection_test.dart`: CRUD real y persistencia desde un segundo cliente.

## Verificación

Desde la raíz del proyecto en PowerShell:

```powershell
$env:FLUTTER_WINDOWS='false'
flutter analyze --no-pub
flutter test --no-pub
flutter test --no-pub test_live/supabase_connection_test.dart --dart-define-from-file=config/supabase.local.json
flutter build web --no-pub --dart-define-from-file=config/supabase.local.json
```

Las pruebas locales incluyen el contrato HTTP de las consultas, fallos de carga y reintento, historial de avisos, creación rechazada y reintentada, edición precargada y validación de Otra ubicación, conservación del formulario ante rechazo, bloqueo durante guardado, cancelación del diálogo sin DELETE, borrado fallido con datos conservados, borrado confirmado con lista y avisos actualizados, recarga fallida tras borrar y estados vacíos en 375 × 812 y 812 × 375 con texto al 160% y animaciones reducidas.

La prueba real crea un registro temporal, edita sus datos, recupera la edición desde otro cliente, cambia su estado y comprueba sus eventos y avisos. Finalmente lo elimina mediante el repositorio y comprueba que se recuperan las cantidades originales. No utiliza los reportes de demostración para pruebas destructivas ni modifica sus evidencias.

Consulta `verificacion.txt` para los resultados finales observados y `capturas/` para la evidencia de la interfaz. La validación de compilación corresponde a web; no se declara verificado APK, iOS, macOS ni Windows desktop.

Resultado observado: analizador sin problemas, diez pruebas locales aprobadas, una prueba real de CRUD en Supabase aprobada y compilación web correcta. Se comprobó además el alta y la edición desde el navegador; una consulta posterior por la API pública confirmó la persistencia y permitió limpiar únicamente el reporte temporal CF-020. Los conteos finales son 12 reportes, 30 eventos y 30 avisos.

La sesión del navegador dejó de estar disponible antes de capturar el diálogo. Se completó la evidencia del diálogo y del estado posterior mediante renderizado de la misma aplicación en una prueba automatizada de Flutter, con un servidor HTTP local de prueba. Estas dos imágenes se identifican como evidencia automatizada y no como capturas del Dashboard o de un borrado en producción. La persistencia real y el borrado en Supabase se verificaron por separado con el repositorio y la API.

## Evidencia visual guardada

![Validaciones al intentar enviar vacío](capturas/01_validaciones.jpg)

![Reporte temporal registrado con folio del servidor](capturas/02_reporte_creado.jpg)

![Edición con campos precargados](capturas/03_edicion.jpg)

![Cambios guardados conservando el folio](capturas/04_edicion_guardada.jpg)

![Diálogo renderizado por Flutter en prueba automatizada con datos locales](capturas/05_dialogo_prueba_flutter.png)

![Lista vacía tras eliminación en prueba automatizada con datos locales](capturas/06_borrado_prueba_flutter.png)

Para regenerar estas dos imágenes en esta PC: `flutter test --no-pub test/crud_ux_test.dart --plain-name 'Cancelar no borra; fallo conserva el reporte; confirmar actualiza la lista' --dart-define=CAPTURE_EVIDENCE=true`. La captura carga fuentes desde Windows y Flutter; el resto de las pruebas no requiere esas rutas.

## Recorrido para la demostración en clase

1. Entrar como invitado y abrir Crear nuevo reporte.
2. Intentar enviar vacío para mostrar las validaciones; completar campos y guardar.
3. Abrir Editar reporte, modificar datos y guardar. Comprobar que se conserva el folio.
4. Recargar la aplicación, volver a entrar y consultar el reporte para mostrar la persistencia.
5. Abrir Eliminar reporte y pulsar Cancelar para demostrar que no se borra.
6. Volver a abrir el diálogo y confirmar. Comprobar que la lista y los conteos cambian y que el reporte no reaparece al recargar.

Para compartir el código, excluir build/, .dart_tool/, cachés y config/supabase.local.json; conservar el ejemplo de configuración y los scripts/documentos de docs/.

## Referencias

- [UPDATE en el SDK de Flutter](https://supabase.com/docs/reference/dart/update).
- [DELETE con filtros y RLS](https://supabase.com/docs/reference/dart/delete).
- [Validación granular del formulario](https://api.flutter.dev/flutter/widgets/FormState/validateGranularly.html).
