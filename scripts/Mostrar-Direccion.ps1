<#
  Muestra la dirección que debes pasarle a tus amigos según desde dónde se conecten.

      .\scripts\Mostrar-Direccion.ps1
#>
. "$PSScriptRoot\_comun.ps1"

$puerto = Get-ValorToml 'server' 'port'
$sufijo = if ($puerto -eq '25565') { '' } else { ":$puerto" }

$red = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway -and $_.NetAdapter.Status -eq 'Up' } | Select-Object -First 1
$ipLocal = $red.IPv4Address.IPAddress
$puertaEnlace = $red.IPv4DefaultGateway.NextHop

Write-Host '=== Cómo se conectan tus amigos ===' -ForegroundColor Cyan
Write-Host "En este PC:              localhost$sufijo"
Write-Host "En tu misma red Wi-Fi:   $ipLocal$sufijo"

switch (Get-EstadoPlayit) {
    'Activo'      { Write-Host 'Por internet (playit.gg): la dirección de tu túnel (ej. algo.joinmc.link), en https://playit.gg/account/tunnels' -ForegroundColor Green }
    'SinVincular' { Write-Host 'Por internet: falta vincular playit con tu cuenta (abre "Playit.gg" desde el menú Inicio).' -ForegroundColor Yellow }
    'Detenido'    { Write-Host 'Por internet: el servicio de playit está detenido (ejecuta: playit start).' -ForegroundColor Yellow }
    default       { Write-Host 'Por internet: playit no está instalado. Ver README, sección "Jugar por internet".' -ForegroundColor Yellow }
}

try {
    $ipPublica = (Invoke-RestMethod 'https://api.ipify.org' -TimeoutSec 10).Trim()
    $saltos = tracert -d -h 2 -w 700 $ipPublica | Select-String '^\s+\d+\s'
    $primerSalto = ($saltos | Select-Object -First 1).Line
    if ($primerSalto -and $primerSalto -match [regex]::Escape($ipPublica)) {
        Write-Host "Tu router tiene IP pública ($ipPublica): también puedes redirigir el puerto TCP $puerto a $ipLocal en el router." -ForegroundColor Gray
    } else {
        Write-Host 'Tu proveedor usa CGNAT (tu router no tiene IP pública propia): redirigir puertos no sirve; usa playit.gg o Tailscale.' -ForegroundColor Gray
    }
} catch {
    Write-Host 'No pude comprobar la IP pública (¿sin internet?).' -ForegroundColor Gray
}
Write-Host "Router: $puertaEnlace" -ForegroundColor Gray
