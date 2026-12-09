# Datapacks

Cada carpeta de aquí es un datapack del servidor. `.\scripts\Iniciar.ps1` las copia al mundo antes de arrancar.

Para proponer uno:

1. Crea una carpeta con el nombre del datapack, en minúsculas y con guiones (ej. `mi-datapack`).
2. Dentro debe estar su `pack.mcmeta` (formato de Minecraft 26.3) y su carpeta `data/`.
3. Abre un Pull Request explicando qué hace. Solo se aceptan datapacks propios o con licencia que permita compartirlos.

Si un datapack se borra del repositorio, el dueño del servidor también debe quitarlo del mundo (`servidor/<mundo>/datapacks`) y usar `/reload`.
