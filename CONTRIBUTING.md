# Cómo contribuir

¡Gracias por querer mejorar el servidor! Todo cambio entra por **Pull Request** (PR). Ninguno se fusiona sin la **aprobación del dueño del servidor** (@MainRDSniper09) y sin que pase la validación automática.

## Qué se puede aportar

- **Ajustes del servidor** en `servidor/server.toml`: dificultad, distancia de visión, mensaje del día, número de jugadores…
- **Datapacks** en `datapacks/`. Ver [datapacks/README.md](datapacks/README.md).
- **Mejoras a los scripts** de `scripts/`.
- **Documentación**: README, guías, correcciones.

## Qué no se acepta

- Mundos, copias de seguridad, logs ni archivos de `servidor/` distintos de `server.toml`.
- Ejecutables, `.jar`, `.zip` o binarios. Horizon se instala con su launcher.
- Secretos: tokens, webhooks de Discord, contraseñas, IPs o direcciones del túnel.
- Desactivar `online_mode` o la lista blanca, o exponer el panel o la API a internet.
- Contenido de terceros sin permiso para compartirlo.

La validación automática (`scripts/Validar.ps1`) rechaza la mayoría de estos casos sola.

## Paso a paso

1. Haz un **fork** del repositorio con el botón *Fork* de GitHub.
2. Clona tu fork y crea una rama con un nombre que describa el cambio:
   ```powershell
   git clone https://github.com/TU_USUARIO/horizon-server.git
   cd horizon-server
   git checkout -b ajuste/dificultad-dificil
   ```
3. Haz tu cambio. Si tienes Horizon instalado, puedes probarlo con tu propio servidor local:
   ```powershell
   .\scripts\Instalar.ps1
   .\scripts\Iniciar.ps1 -Consola
   ```
4. Valida antes de subir:
   ```powershell
   .\scripts\Validar.ps1
   ```
5. Haz commit con un mensaje claro y súbelo a tu fork:
   ```powershell
   git add .
   git commit -m "Sube la dificultad a difícil"
   git push -u origin ajuste/dificultad-dificil
   ```
6. En GitHub, abre el **Pull Request** hacia `main` y llena la plantilla.
7. El dueño revisa el PR. Puede pedirte cambios: súbelos a la misma rama y el PR se actualiza solo. Cuando lo apruebe, lo fusiona.

Cuando se fusiona un cambio de configuración o un datapack, se aplica la próxima vez que el dueño reinicie el servidor.

## Nombres de ramas

- `ajuste/...` para cambios de `server.toml`
- `datapack/...` para datapacks nuevos o cambiados
- `script/...` para scripts
- `docs/...` para documentación

## Reportar problemas o proponer ideas

Usa la pestaña **Issues**, con las plantillas *Reportar un problema* o *Proponer una idea*. Los errores del propio Horizon (no de este servidor) van al [proyecto Horizon](https://gitlab.com/horizon-rust/horizon/-/issues).

## Convivencia

Sé respetuoso en issues, PRs y en el juego. El dueño del servidor puede cerrar PRs o quitar acceso a quien no lo sea.
