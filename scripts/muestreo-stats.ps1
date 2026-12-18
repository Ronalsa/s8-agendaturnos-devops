# =====================================================================
# Mejora 5: muestreo periodico de metricas para construir una linea base
# =====================================================================
# Registra N muestras de docker stats --no-stream en un archivo CSV.
# Uso:
#   powershell -ExecutionPolicy Bypass -File scripts\muestreo-stats.ps1 -Muestras 10 -Intervalo 30
param(
    [string]$Contenedor = "agendaturnos-web",
    [int]$Muestras = 10,
    [int]$Intervalo = 30,
    [string]$Salida = "evidencias\muestreo-stats.csv"
)
New-Item -ItemType Directory -Force -Path (Split-Path $Salida) | Out-Null
"fecha_hora;cpu;memoria;mem_pct;net_io;block_io;pids" | Set-Content -Path $Salida -Encoding UTF8
for ($i = 1; $i -le $Muestras; $i++) {
    $fila = docker stats --no-stream --format "{{.CPUPerc}};{{.MemUsage}};{{.MemPerc}};{{.NetIO}};{{.BlockIO}};{{.PIDs}}" $Contenedor
    $linea = (Get-Date -Format "yyyy-MM-dd HH:mm:ss") + ";" + $fila
    Add-Content -Path $Salida -Value $linea -Encoding UTF8
    Write-Output "Muestra $i de ${Muestras}: $linea"
    if ($i -lt $Muestras) { Start-Sleep -Seconds $Intervalo }
}
Write-Output "Muestras guardadas en $Salida"