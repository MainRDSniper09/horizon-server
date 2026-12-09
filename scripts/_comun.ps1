<#
  Funciones compartidas por los scripts del servidor. No se ejecuta solo:
  los demás scripts lo cargan con  . "$PSScriptRoot\_comun.ps1"
#>
$ErrorActionPreference = 'Stop'

$Raiz         = Split-Path $PSScriptRoot -Parent
$DirServidor  = Join-Path $Raiz 'servidor'
$DirDatapacks = Join-Path $Raiz 'datapacks'
$ArchivoToml  = Join-Path $DirServidor 'server.toml'

function Get-HorizonServer {
    <# Ruta de horizon-server.exe: la variable HORIZON_SERVER, o la versión que tiene
       seleccionada Horizon Launcher (así el servidor usa siempre la versión que instala el launcher). #>
    if ($env:HORIZON_SERVER) {
        if (Test-Path $env:HORIZON_SERVER) { return $env:HORIZON_SERVER }
        throw "HORIZON_SERVER apunta a '$env:HORIZON_SERVER', pero ese archivo no existe."
    }
    $launcher  = Join-Path $env:APPDATA 'horizon-launcher'
    $versiones = Join-Path $launcher 'versions'
    $ajustes   = Join-Path $launcher 'settings.json'
    if (Test-Path $ajustes) {
        $seleccionada = (Get-Content $ajustes -Raw | ConvertFrom-Json).selected
        if ($seleccionada) {
            $exe = Join-Path $versiones "$seleccionada\horizon-server.exe"
            if (Test-Path $exe) { return $exe }
        }
    }
    if (Test-Path $versiones) {
        $exe = Get-ChildItem $versiones -Directory | Sort-Object LastWriteTime -Descending |
            ForEach-Object { Join-Path $_.FullName 'horizon-server.exe' } |
            Where-Object { Test-Path $_ } | Select-Object -First 1
        if ($exe) { return $exe }
    }
    throw ("No encontré horizon-server.exe. Instala Horizon Launcher desde https://playhorizon.dev, " +
           "abre el juego una vez, o define la variable HORIZON_SERVER con la ruta del ejecutable.")
}

function Get-VersionHorizon {
    Split-Path (Split-Path (Get-HorizonServer) -Parent) -Leaf
}

function Invoke-Horizon {
    <# Ejecuta horizon-server sobre la carpeta servidor/; deja su código de salida en $LASTEXITCODE. #>
    param([Parameter(ValueFromRemainingArguments = $true)] [string[]] $Argumentos)
    $exe = Get-HorizonServer
    & $exe --dir $DirServidor @Argumentos
}

function Get-ValorToml {
    <# Lee un valor simple de server.toml: Get-ValorToml 'world' 'name' #>
    param([string] $Seccion, [string] $Clave)
    $texto = Get-Content $ArchivoToml -Raw
    $patronBloque = '(?ms)^\[' + [regex]::Escape($Seccion) + '\][ \t]*\r?$(.*?)(?=^\[|\z)'
    $bloque = [regex]::Match($texto, $patronBloque)
    if (-not $bloque.Success) { return $null }
    $patronClave = '(?m)^[ \t]*' + [regex]::Escape($Clave) + '[ \t]*=[ \t]*("(?<s>[^"]*)"|(?<v>[^\s#]+))'
    $linea = [regex]::Match($bloque.Groups[1].Value, $patronClave)
    if (-not $linea.Success) { return $null }
    if ($linea.Groups['s'].Success) { return $linea.Groups['s'].Value }
    return $linea.Groups['v'].Value
}

$DirPlayit = if ($env:ProgramFiles) { Join-Path $env:ProgramFiles 'playit_gg\bin' } else { $null }

function Get-EstadoPlayit {
    <# Estado del túnel playit.gg: NoInstalado, Detenido, SinVincular o Activo.
       playit se instala con el MSI oficial (https://playit.gg/download): deja el servicio
       de Windows 'playitd', que mantiene el túnel aunque no haya ninguna ventana abierta. #>
    $servicio = Get-Service -Name 'playitd' -ErrorAction SilentlyContinue
    if (-not $servicio) { return 'NoInstalado' }
    if ($servicio.Status -ne 'Running') { return 'Detenido' }
    $estado = (& (Join-Path $DirPlayit 'playit.exe') status 2>&1) -join "`n"
    if ($estado -match 'Secret configured:\s*false') { return 'SinVincular' }
    return 'Activo'
}

function Start-Playit {
    <# Revisa que el túnel esté listo; si falta vincular la cuenta, abre la ventana de playit. #>
    switch (Get-EstadoPlayit) {
        'NoInstalado' { Write-Host '  playit no está instalado: no se podrá jugar por internet (ver README).' -ForegroundColor Yellow }
        'Detenido'    { & (Join-Path $DirPlayit 'playit.exe') start | Out-Null; Write-Host '  túnel playit iniciado.' }
        'SinVincular' { Start-Process (Join-Path $DirPlayit 'playit-gui.exe'); Write-Host '  playit abierto: vincula tu cuenta para activar el túnel.' -ForegroundColor Yellow }
        'Activo'      { Write-Host '  túnel playit activo.' }
    }
}

function Sync-Datapacks {
    <# Copia cada carpeta de datapacks/ al mundo (servidor/<mundo>/datapacks). #>
    $paquetes = Get-ChildItem $DirDatapacks -Directory -ErrorAction SilentlyContinue
    if (-not $paquetes) { return }
    $destino = Join-Path $DirServidor "$(Get-ValorToml 'world' 'name')\datapacks"
    New-Item -ItemType Directory -Force $destino | Out-Null
    foreach ($paquete in $paquetes) {
        robocopy $paquete.FullName (Join-Path $destino $paquete.Name) /MIR /NJH /NJS /NFL /NDL /NP | Out-Null
        if ($LASTEXITCODE -ge 8) { throw "No pude copiar el datapack $($paquete.Name)." }
        Write-Host "  datapack: $($paquete.Name)"
    }
    $global:LASTEXITCODE = 0
}
