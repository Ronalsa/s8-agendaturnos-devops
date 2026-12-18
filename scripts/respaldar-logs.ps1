# =====================================================================
# Mejora 1: respaldo de logs antes de detener el servicio
# =====================================================================
# Guarda la salida completa de docker logs (con marcas de tiempo) en
# evidencias\logs y, con -Detener, ejecuta luego docker compose down.
# Uso:
#   powershell -ExecutionPolicy Bypass -File scripts\respaldar-logs.ps1
#   powershell -ExecutionPolicy Bypass -File scripts\respaldar-logs.ps1 -Detener
param(
    [string]$Contenedor = "agendaturnos-web",
    [string]$Carpeta = "evidencias\logs",
    [switch]$Detener
)
New-Item -ItemType Directory -Force -Path $Carpeta | Out-Null
$archivo = Join-Path $Carpeta ("logs-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".txt")
cmd /c "docker logs --timestamps $Contenedor > `"$archivo`" 2>&1"
if ($LASTEXITCODE -ne 0) {
    Write-Output "No fue posible obtener los logs de $Contenedor. No se detiene el servicio."
    exit 1
}
$lineas = (Get-Content $archivo).Count
Write-Output "Respaldo creado: $archivo ($lineas lineas)"
if ($Detener) {
    docker compose down
}