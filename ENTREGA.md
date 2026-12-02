# Entrega final de CampusFix

## Archivos para entregar

1. Código Flutter: este directorio, con pubspec.yaml y pubspec.lock.
2. SQL: `docs/fase-1/01_estructura.sql`; datos, permisos, verificación y ampliación en `docs/fase-2/`.
3. Diagrama ER: `docs/fase-1/output/pdf/02_diagrama_er.pdf`, imagen PNG y fuente draw.io en esa misma fase.
4. Capturas de Supabase: `docs/fase-2/capturas/`.
5. Documento de arquitectura: `docs/output/pdf/CampusFix_arquitectura_y_entrega.pdf`.
6. Evidencia de la aplicación y resultados: `docs/fase-3/` y `docs/fase-4-5/`.

Las cinco fases están implementadas. El CRUD de reportes usa Supabase real, conserva datos entre sesiones y pide confirmar antes de borrar. Validaciones, carga, errores, reintentos y vacíos están cubiertos por pruebas. La demostración en vivo en clase la realiza el estudiante; el recorrido está en la documentación de las fases 4 y 5.

## Iniciar en otra PC

1. Instalar Flutter compatible con Dart 3.12.2 o superior dentro de la versión mayor 3.
2. Copiar `config/supabase.example.json` a `config/supabase.local.json`.
3. Completar URL y clave pública publishable/anon del proyecto académico.
4. Ejecutar los comandos del README. No volver a crear las tablas en el proyecto ya implementado.

El ZIP excluye `build/`, `.dart_tool/`, cachés, rutas locales de Android y configuración local de Supabase. Incluye los archivos de ejemplo, scripts, documentación y manifiesto de integridad. No se requiere GitHub para entregar el archivo ZIP.

## Alcance comprobado

Flutter web compilado; diez pruebas locales y una prueba real de CRUD aprobadas; analizador sin problemas. Doce reportes originales permanecen en la nube. Login simulado y acceso compartido académico; las fotos de prueba se consultan desde Storage. No se implementó carga de fotos del dispositivo ni autenticación real, que no son requisitos mínimos del CRUD evaluado. No se declara una prueba de ejecución en Android físico.
