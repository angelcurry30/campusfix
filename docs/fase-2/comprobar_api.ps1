param(
  [Parameter(Mandatory=$true)]
  [string]$PublishableKey
)

$ErrorActionPreference = 'Stop'
if (-not $PublishableKey.StartsWith('sb_publishable_')) {
  throw 'Usa la clave publishable pública del proyecto, no una clave secreta.'
}
$campusHeaders = @{ apikey=$PublishableKey; Prefer='count=exact' }
$campusResponse = Invoke-WebRequest -UseBasicParsing `
  -Uri 'https://obayxqfmzdixwosymnbx.supabase.co/rest/v1/reportes?select=id,titulo,estado_codigo&order=id&limit=2' `
  -Headers $campusHeaders
[PSCustomObject]@{
  Status=[int]$campusResponse.StatusCode
  ContentRange=$campusResponse.Headers['Content-Range']
  Rows=($campusResponse.Content | ConvertFrom-Json)
} | ConvertTo-Json -Depth 4
