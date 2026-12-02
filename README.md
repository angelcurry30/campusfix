# CampusFix

Aplicación Flutter para registrar y consultar incidencias de infraestructura y servicios del campus. Conserva la navegación y el tema de la maqueta original, con persistencia real en Supabase.

## Estado de la evaluación

- **Fase 1:** diseño de nueve tablas, diagrama ER y script SQL en `docs/fase-1/`.
- **Fase 2:** proyecto Supabase configurado; cuatro catálogos de diez filas, doce perfiles, doce reportes, doce evidencias, treinta eventos y treinta avisos. Scripts y capturas en `docs/fase-2/`.
- **Fase 3:** SDK oficial `supabase_flutter`, inicialización por configuración, repositorio separado de las pantallas y consumo de datos reales. Arquitectura y verificación en `docs/fase-3/`.
- **Fase 4:** CRUD completo de reportes, formulario de edición precargado y eliminación con confirmación.
- **Fase 5:** validaciones, manejo de errores, indicadores de carga y estados vacíos. Documentación y evidencia de ambas fases en `docs/fase-4-5/`.

El formulario crea y edita reportes en la nube; el detalle guarda cambios de estado, muestra el historial y permite eliminar con confirmación. Las evidencias existentes se recuperan desde Storage y la lectura de avisos se persiste. La carga de nuevas fotos desde el dispositivo no está implementada y los archivos de demostración del bucket se conservan al eliminar sus reportes.

El acceso sigue siendo una demostración sin autenticación real. El modo invitado y el acceso simulado usan una bandeja académica compartida. Las políticas permiten operar datos de prueba con la clave pública; no cargar información privada en este modo.

## Ejecutar en esta PC

Flutter comprobado: 3.44.2, Dart 3.12.2. En PowerShell desde esta carpeta:

```powershell
$env:FLUTTER_WINDOWS='false'
flutter pub get
flutter run -d chrome --dart-define-from-file=config/supabase.local.json
```

El archivo local ya se preparó para el proyecto académico y está excluido de Git. Para otro entorno, copiar `config/supabase.example.json` a `config/supabase.local.json` y completar la URL y la clave **pública**. Nunca usar `service_role`, una clave secreta ni la contraseña de PostgreSQL en Flutter.

`FLUTTER_WINDOWS=false` limita esta ejecución a los otros destinos sin cambiar permanentemente ajustes del sistema. Para preparar la versión nativa de Windows con plugins, Flutter requiere soporte de enlaces simbólicos.

## Organización

| Carpeta | Contenido |
| --- | --- |
| lib/config/ | Validación de configuración pública |
| lib/services/ | Contrato del repositorio, consultas de Supabase e inyección |
| lib/providers/ | Estado de carga, datos, errores y escrituras |
| lib/models/ | Catálogos, reportes, evidencias, eventos y avisos |
| lib/screens/ | Interfaz y navegación |
| lib/widgets/ | Componentes reutilizables |
| test/ | Pruebas locales con HTTP controlado |
| test_live/ | Verificación explícita contra Supabase real |
| docs/ | Entregables y resultados de cada fase |

## Verificación

```powershell
$env:FLUTTER_WINDOWS='false'
flutter analyze --no-pub
flutter test --no-pub
flutter test --no-pub test_live/supabase_connection_test.dart --dart-define-from-file=config/supabase.local.json
flutter build web --no-pub --dart-define-from-file=config/supabase.local.json
```

La prueba real crea y elimina solo su propio reporte temporal. Comprueba que las cantidades de reportes y avisos se conserven al finalizar. Las secuencias de identificadores pueden tener saltos por las pruebas.

Para compartir el código, excluir `build/`, `.dart_tool/`, cachés del IDE y `config/supabase.local.json`. La configuración de ejemplo sí debe incluirse.

## Aplicación web

Abre [CampusFix en GitHub Pages](https://angelcurry30.github.io/campusfix/). Consulta [GITHUB_PAGES.md](GITHUB_PAGES.md) para recompilar y publicar.


## Entregables para evaluación

Todos los archivos de entrega están organizados en [entregables/](entregables/README.md).

