param(
  [string]$RepositoryName = 'campusfix',
  [string]$ConfigFile = 'config/supabase.local.json'
)
$ErrorActionPreference = 'Stop'
if ($RepositoryName -notmatch '^[A-Za-z0-9_.-]+$') {
  throw 'Nombre de repositorio inválido.'
}
Push-Location (Split-Path $PSScriptRoot -Parent)
try {
  if (!(Test-Path -LiteralPath $ConfigFile)) {
    throw 'Copia config/supabase.example.json a config/supabase.local.json y configura la URL y la clave pública.'
  }
  flutter pub get
  if ($LASTEXITCODE -ne 0) { throw 'No se pudieron resolver las dependencias.' }
  flutter build web --release --base-href "/$RepositoryName/" "--dart-define-from-file=$ConfigFile"
  if ($LASTEXITCODE -ne 0) { throw 'Falló la compilación web.' }
  New-Item -ItemType File -Path 'build/web/.nojekyll' -Force | Out-Null
  Write-Host 'Publica el contenido de build/web en la raíz de la rama gh-pages.'
} finally {
  Pop-Location
}
