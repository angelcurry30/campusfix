# CampusFix en GitHub Pages

Repositorio: https://github.com/angelcurry30/campusfix
Aplicación: https://angelcurry30.github.io/campusfix/

La rama `repweb` contiene el código fuente y los entregables. La rama `gh-pages` contiene únicamente la aplicación web compilada, con `.nojekyll` y `<base href="/campusfix/">`. En Settings > Pages, el origen debe ser **Deploy from a branch**, rama **gh-pages**, carpeta **/(root)**.

## Recompilar

Con Flutter 3.44.2, configura `config/supabase.local.json` a partir del ejemplo y ejecuta desde la raíz:

```powershell
./scripts/build_pages.ps1
```

Publica el contenido de `build/web/` en la raíz de `gh-pages`, conservando las subcarpetas. Nunca publiques el archivo de configuración local, contraseñas ni claves secretas. La compilación web incluye necesariamente la URL y la clave pública de Supabase; el acceso a los datos depende de las políticas RLS del servidor.

La aplicación usa rutas con fragmentos (`#`) para permitir recargar vistas sin reglas especiales de redirección del servidor. Los cambios de reportes se guardan en Supabase; GitHub Pages sirve los archivos de la interfaz.

El acceso invitado y el inicio de sesión simulado pertenecen a la demostración académica compartida, sin autenticación real. Utiliza solo datos de prueba.
