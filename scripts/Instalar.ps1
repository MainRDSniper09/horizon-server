<#
  Prepara el servidor la primera vez en este PC (o en el de quien quiera probar cambios).

      .\scripts\Instalar.ps1                       # usa tu cuenta del launcher como operador
      .\scripts\Instalar.ps1 -Jugador MiNombre     # o indica el nombre de Minecraft

  Pide aceptar el EULA de Minecraft, que es obligatorio para correr un servidor,
  y deja al jugador en la lista blanca y como operador.
#>
param(
    [string] $Jugador,
    [switch] $AceptoEula
)
. "$PSScriptRoot\_comun.ps1"

$exe = Get-HorizonServer
Write-Host "Horizon encontrado: $(Get-VersionHorizon)" -ForegroundColor Cyan

$eula = Join-Path $DirServidor 'eula.txt'
if (-not ((Test-Path $eula) -and ((Get-Content $eula -Raw) -match '(?m)^eula=true'))) {
    if (-not $AceptoEula) {
        Write-Host 'Para correr un servidor hay que aceptar el EULA de Minecraft: https://aka.ms/MinecraftEULA'
        $respuesta = Read-Host '¿Lo aceptas? (s/n)'
        if ($respuesta -notmatch '^(s|si|sí|y|yes)$') { throw 'Sin aceptar el EULA no se puede iniciar el servidor.' }
    }
    $fecha = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    Set-Content $eula "# https://aka.ms/MinecraftEULA aceptado el $fecha`neula=true" -Encoding ascii
    Write-Host 'EULA aceptado.' -ForegroundColor Green
}

if (-not $Jugador) {
    $cuentas = Join-Path $env:APPDATA 'horizon-launcher\accounts.json'
    if (Test-Path $cuentas) {
        $datos = Get-Content $cuentas -Raw | ConvertFrom-Json
        $Jugador = ($datos.accounts | Where-Object { $_.uuid -eq $datos.selected } | Select-Object -First 1).name
    }
}
if ($Jugador) {
    Invoke-Horizon whitelist add $Jugador
    Invoke-Horizon op $Jugador
    Write-Host "$Jugador está en la lista blanca y es operador." -ForegroundColor Green
} else {
    Write-Warning 'No encontré tu nombre de jugador. Ejecuta: .\scripts\Instalar.ps1 -Jugador TuNombre'
}

Write-Host ''
Write-Host 'Listo. Inicia el servidor con:  .\scripts\Iniciar.ps1' -ForegroundColor Green
