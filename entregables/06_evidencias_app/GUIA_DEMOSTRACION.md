# Guía de demostración en clase

Esta guía acompaña las capturas y los registros de pruebas. La demostración en vivo la realiza el estudiante.

1. Ejecuta la app con Flutter y la configuración pública del proyecto, siguiendo el README principal. Abre también el Table Editor de Supabase en la tabla `reportes`.
2. Entra como invitado. Explica que el acceso es una demostración académica compartida y no autentica usuarios reales.
3. Muestra Inicio y Reportes. Explica que el listado y los catálogos se consultan desde Supabase.
4. Abre Nuevo reporte e intenta enviar el formulario vacío para mostrar las validaciones. Completa los campos con un título identificable de demostración y guarda. Actualiza el Table Editor para localizar el nuevo registro.
5. Abre el detalle, selecciona Editar reporte y muestra el formulario precargado. Cambia título o descripción, guarda y verifica el mismo ID en Supabase.
6. Cierra y vuelve a abrir la app. Comprueba que el reporte editado sigue en el listado y conserva los cambios.
7. Abre Eliminar reporte. Primero cancela y muestra que el registro continúa. Después confirma la eliminación del reporte de demostración y actualiza el Table Editor para comprobar que desapareció.
8. Explica la comunicación: pantalla → ReportStore → SupabaseReportRepository → Supabase. Muestra `lib/services/supabase_report_repository.dart`, el modelo de datos y el diagrama ER.

Usa únicamente datos de prueba. No borres reportes ajenos. La carga de nuevas fotografías desde el dispositivo y la autenticación real no están implementadas; las evidencias existentes se recuperan de Storage.
