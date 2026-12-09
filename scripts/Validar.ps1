<#
  Revisa que un cambio sea seguro antes de abrir un Pull Request. Lo ejecuta también
  GitHub Actions en cada PR, y el PR no se puede fusionar si falla.

      .\scripts\Validar.ps1
#>
. "$PSScriptRoot\_comun.ps1"
$errores = New-Object System.Collections.Generic.List[string]

# 1. Los scripts de PowerShell no tienen errores de sintaxis.
foreach ($script in Get-ChildItem (Join-Path $Raiz 'scripts') -Filter *.ps1) {
    $tokens = $null; $fallos = $null
    [System.Management.Automation.Language.Parser]::ParseFile($script.FullName, [ref]$tokens, [ref]$fallos) | Out-Null
    foreach ($fallo in $fallos) { $errores.Add("$($script.Name): $($fallo.Message) (línea $($fallo.Extent.StartLineNumber))") }
}

# 2. server.toml mantiene las reglas de seguridad del servidor.
if (-not (Test-Path $ArchivoToml)) {
    $errores.Add('Falta servidor/server.toml')
} else {
    $reglas = @(
        @{ S = 'server';  C = 'online_mode';  V = 'true';  M = 'online_mode debe ser true: sin eso cualquiera entra con cualquier nombre.' },
        @{ S = 'server';  C = 'whitelist';    V = 'true';  M = 'whitelist debe ser true: solo entran los jugadores aprobados.' },
        @{ S = 'panel';   C = 'allow_public'; V = 'false'; M = 'El panel web no puede quedar expuesto a internet (panel.allow_public = false).' },
        @{ S = 'api';     C = 'allow_public'; V = 'false'; M = 'La API de control no puede quedar expuesta a internet (api.allow_public = false).' },
        @{ S = 'api';     C = 'token';        V = '';      M = 'No subas el token de la API (api.token debe quedar vacío).' },
        @{ S = 'discord'; C = 'webhook';      V = '';      M = 'No subas el webhook de Discord: es un secreto (discord.webhook debe quedar vacío).' }
    )
    foreach ($regla in $reglas) {
        if ((Get-ValorToml $regla.S $regla.C) -ne $regla.V) { $errores.Add("server.toml: $($regla.M)") }
    }
    $puerto = Get-ValorToml 'server' 'port'
    if (-not ($puerto -match '^\d+$' -and [int]$puerto -ge 1024 -and [int]$puerto -le 65535)) {
        $errores.Add("server.toml: el puerto '$puerto' no es válido (1024-65535).")
    }
    $panel = Get-ValorToml 'panel' 'bind'
    if ($panel -and $panel -notmatch '^(127\.0\.0\.1|localhost|100\.)') {
        $errores.Add("server.toml: panel.bind '$panel' debe ser 127.0.0.1 o una dirección de Tailscale (100.x).")
    }
    if (-not (Get-ValorToml 'world' 'name')) { $errores.Add('server.toml: falta world.name.') }
}

# 3. Cada datapack tiene un pack.mcmeta con JSON válido.
foreach ($paquete in Get-ChildItem $DirDatapacks -Directory -ErrorAction SilentlyContinue) {
    $meta = Join-Path $paquete.FullName 'pack.mcmeta'
    if (-not (Test-Path $meta)) { $errores.Add("datapacks/$($paquete.Name): falta pack.mcmeta."); continue }
    try { Get-Content $meta -Raw | ConvertFrom-Json | Out-Null }
    catch { $errores.Add("datapacks/$($paquete.Name)/pack.mcmeta no es JSON válido.") }
}

# 4. No se suben mundos, ejecutables, listas de jugadores ni otros archivos del servidor.
if ((Get-Command git -ErrorAction SilentlyContinue) -and (Test-Path (Join-Path $Raiz '.git'))) {
    Push-Location $Raiz
    try {
        $archivos = git ls-files
        foreach ($archivo in $archivos) {
            if ($archivo -like 'servidor/*' -and $archivo -ne 'servidor/server.toml') {
                $errores.Add("No se suben archivos del servidor: $archivo")
            } elseif ($archivo -match '\.(exe|dll|jar|zip|mca|dat|hzperf)$') {
                $errores.Add("No se suben binarios, mundos ni copias: $archivo")
            }
        }
    } finally { Pop-Location }
}

if ($errores.Count) {
    Write-Host "Se encontraron $($errores.Count) problema(s):" -ForegroundColor Red
    $errores | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    exit 1
}
Write-Host 'Todo en orden.' -ForegroundColor Green
