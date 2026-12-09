# Servidor Horizon (Minecraft 26.3)

Servidor de Minecraft Java Edition **26.3** que corre con [Horizon](https://playhorizon.dev), la reescritura de Minecraft en Rust. Se aloja en el PC del dueño, y los amigos entran con el cliente **Horizon** o con el **Minecraft Java 26.3 oficial**.

Este repositorio guarda solo la **configuración, los scripts, los datapacks y la documentación**. El mundo, las copias de seguridad y la lista de jugadores se quedan en el PC del servidor.

> Horizon es un proyecto de la comunidad. No es oficial de Mojang ni de Microsoft. Cada jugador necesita su propia copia de Minecraft: Java Edition.

## Para jugar (amigos)

1. Pídele al dueño que te agregue a la **lista blanca** con tu nombre de Minecraft.
2. Abre Minecraft 26.3 (Horizon o el oficial) y ve a **Multijugador → Agregar servidor**.
3. Escribe la dirección que te pase el dueño:
   - **Por internet:** la dirección del túnel, por ejemplo `algo.joinmc.link`.
   - **En la misma red Wi-Fi:** la IP local del PC del servidor, por ejemplo `192.168.x.x`.

Para entrar necesitas una cuenta de Minecraft válida, porque el servidor verifica las cuentas (`online_mode`).

## Para el dueño del servidor

### Requisitos

- Windows 10/11.
- Minecraft Java Edition 26.3, jugado una vez desde el launcher oficial.
- [Horizon Launcher](https://playhorizon.dev), con el juego abierto al menos una vez. El servidor usa el `horizon-server.exe` de la versión que tenga seleccionada el launcher. Así, **cuando el launcher se actualiza, el servidor también** (solo hay que reiniciarlo).
- [playit.gg](https://playit.gg/download), para jugar por internet (ver [Jugar por internet](#jugar-por-internet)).

### Primera vez

```powershell
git clone https://github.com/MainRDSniper09/horizon-server.git
cd horizon-server
powershell -ExecutionPolicy Bypass -File .\scripts\Instalar.ps1
```

`Instalar.ps1` pide aceptar el [EULA de Minecraft](https://aka.ms/MinecraftEULA). Luego te deja como operador y en la lista blanca, usando tu cuenta del launcher.

> Si PowerShell bloquea los scripts, ejecuta esto una sola vez: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`. Así ya podrás usar `.\scripts\...` directamente.

### Uso diario

| Acción | Comando |
|---|---|
| Iniciar (en segundo plano) | `.\scripts\Iniciar.ps1` |
| Iniciar con consola en esta ventana | `.\scripts\Iniciar.ps1 -Consola` |
| Detener (guarda el mundo) | `.\scripts\Detener.ps1` |
| Estado: TPS, jugadores, RAM | `.\scripts\Servidor.ps1 status` |
| Consola en vivo (Ctrl+D para salir) | `.\scripts\Servidor.ps1 console` |
| Agregar un amigo | `.\scripts\Servidor.ps1 whitelist add NombreAmigo` |
| Quitar a alguien | `.\scripts\Servidor.ps1 whitelist remove Nombre` |
| Hacer operador | `.\scripts\Servidor.ps1 op Nombre` |
| Expulsar / banear | `.\scripts\Servidor.ps1 kick Nombre` / `ban Nombre motivo` |
| Copia de seguridad | `.\scripts\Servidor.ps1 backup` |
| Ver copias / restaurar | `.\scripts\Servidor.ps1 backups` / `restore NOMBRE` |
| Últimas líneas del log | `.\scripts\Servidor.ps1 logs -n 100` |
| Panel web (solo este PC) | `.\scripts\Servidor.ps1 panel` |
| Qué dirección pasar | `.\scripts\Mostrar-Direccion.ps1` |

El servidor hace **copias automáticas cada 6 horas** y guarda las últimas 12, en `servidor/backups`. Si se cae, se reinicia solo.

Para que arranque al iniciar sesión en Windows: `.\scripts\Servidor.ps1 service install`.

### Jugar por internet

Muchos proveedores de internet usan **CGNAT**: el router no tiene IP pública propia, así que redirigir puertos no sirve. `Mostrar-Direccion.ps1` te dice si es tu caso. La solución es un túnel con **playit.gg**, que es gratis:

1. Instala playit con el **instalador MSI oficial** de [playit.gg/download](https://playit.gg/download) (`playit-windows-x86_64-signed.msi`). Ese instalador deja un servicio de Windows (`playitd`) que mantiene el túnel. El paquete de winget solo trae la ventana, sin el servicio, y muestra *"The playit service isn't running"*.
2. Abre **Playit.gg** desde el menú Inicio, inicia sesión o crea tu cuenta, y vincula el agente con el enlace que te muestra.
3. En **Tunnels → Add tunnel**, elige **Minecraft Java**. Como destino local pon `127.0.0.1`, puerto `25565`.
4. playit te da una dirección fija, como `algo.joinmc.link`. **Esa es la que les pasas a tus amigos.** No cambia aunque cambie tu IP.

El servicio de playit arranca solo con Windows; no hace falta dejar ninguna ventana abierta. `Iniciar.ps1` revisa que el túnel esté activo y, si falta vincular la cuenta, abre playit. Mientras el servidor esté encendido, tus amigos pueden entrar.

Otras opciones:
- **Tailscale:** cada amigo instala Tailscale y entra con la IP `100.x` de tu PC. El Horizon Launcher lo trae integrado en su página *Servers*.
- **IP pública:** pídele a tu proveedor una IP pública (sin CGNAT) y redirige el puerto **TCP 25565** del router a la IP local de tu PC.

**No publiques la dirección del túnel ni tu IP en este repositorio**, porque es público. Pásasela a tus amigos por privado. La lista blanca y la verificación de cuentas evitan que entren desconocidos.

### Actualizar

1. Abre Horizon Launcher y deja que instale la versión nueva.
2. `.\scripts\Detener.ps1`, luego `.\scripts\Servidor.ps1 backup`, luego `.\scripts\Iniciar.ps1`.

`Iniciar.ps1` muestra qué versión de Horizon está usando.

## Estructura

```
servidor/server.toml   configuración del servidor (lo único de servidor/ que se versiona)
datapacks/             datapacks del servidor; se copian al mundo al iniciar
scripts/               Instalar, Iniciar, Detener, Servidor, Mostrar-Direccion, Validar
.github/               plantillas de issues/PR, CODEOWNERS y la validación automática
```

Los ajustes están explicados dentro de `servidor/server.toml`. Horizon escribe `server.properties` a partir de él en cada inicio, así que no edites `server.properties`.

## Contribuir

¿Quieres proponer un ajuste, un datapack o una mejora? Lee [CONTRIBUTING.md](CONTRIBUTING.md). Todo cambio entra por Pull Request y lo aprueba el dueño del servidor.

## Licencia

Los scripts y la documentación están bajo licencia [MIT](LICENSE). Horizon y Minecraft no se incluyen y conservan sus propias licencias.
