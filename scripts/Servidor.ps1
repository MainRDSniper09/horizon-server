<#
  Cualquier comando de horizon-server sobre la carpeta servidor/. Ejemplos:

      .\scripts\Servidor.ps1 status                    # estado: TPS, jugadores, RAM
      .\scripts\Servidor.ps1 console                   # consola en vivo (Ctrl+D para salir)
      .\scripts\Servidor.ps1 whitelist add NombreAmigo # dejar entrar a un amigo
      .\scripts\Servidor.ps1 op NombreAmigo            # hacerlo operador
      .\scripts\Servidor.ps1 players                   # quién está conectado
      .\scripts\Servidor.ps1 cmd say Hola a todos      # comando de consola
      .\scripts\Servidor.ps1 backup                    # copia de seguridad del mundo
      .\scripts\Servidor.ps1 backups                   # lista de copias
      .\scripts\Servidor.ps1 logs -n 100               # últimas líneas del log
      .\scripts\Servidor.ps1 panel                     # enlace al panel web (solo este PC)
      .\scripts\Servidor.ps1 config set world.difficulty=hard
#>
. "$PSScriptRoot\_comun.ps1"
if (-not $args) {
    Get-Content $PSCommandPath | Select-Object -Skip 1 -First 13
    return
}
Invoke-Horizon @args
exit $LASTEXITCODE
