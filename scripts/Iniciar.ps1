<#
  Inicia el servidor.

      .\scripts\Iniciar.ps1            # en segundo plano (puedes cerrar la ventana)
      .\scripts\Iniciar.ps1 -Consola   # en esta ventana, con la consola del servidor (Ctrl+C lo detiene)

  Antes de iniciar copia los datapacks del repositorio al mundo y revisa que el túnel
  de playit (para jugar por internet) esté activo. -SinTunel omite esa revisión.
#>
param([switch] $Consola, [switch] $SinTunel)
. "$PSScriptRoot\_comun.ps1"

$eula = Join-Path $DirServidor 'eula.txt'
if (-not (Test-Path $eula)) { throw 'Primero ejecuta .\scripts\Instalar.ps1' }

Write-Host "Horizon $(Get-VersionHorizon)" -ForegroundColor Cyan
Sync-Datapacks
if (-not $SinTunel) { Start-Playit }

if ($Consola) {
    Invoke-Horizon run
    return
}

Invoke-Horizon start
if ($LASTEXITCODE -ne 0) { throw 'El servidor no pudo iniciar. Revisa: .\scripts\Servidor.ps1 logs' }

Write-Host 'Esperando a que el mundo cargue...'
for ($i = 0; $i -lt 60; $i++) {
    Start-Sleep -Seconds 2
    $estado = (Invoke-Horizon status) -join "`n"
    if ($estado -match 'TPS') { break }
}
Write-Host $estado
Write-Host ''
& "$PSScriptRoot\Mostrar-Direccion.ps1"
