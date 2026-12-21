# Aplicaciones fuera de pacman

| Aplicación actual | Restauración |
| --- | --- |
| Codex CLI y Claude Code | Instala desde su distribución oficial e inicia sesión en cada equipo. Recupera las preferencias locales desde tu copia privada. |
| T3 Code Nightly | Instala la AppImage y las herramientas CLI desde las publicaciones de T3 Code. La instalación actual usa `~/.local/opt/t3-desktop`. |
| OpenBot | Instala la AppImage desde la publicación original. La instalación actual usa `~/.local/opt/openbot`. |
| Herdr | Instala Herdr App y Herdr Core. El repositorio conserva sus atajos, preferencias visuales y temas. |
| Threebot | Instala el runtime y registra su servicio con el instalador original. Conserva `~/.threebot` de forma privada para recuperar tu instancia. |
| Godot | El perfil `dev` instala Godot desde pacman y aplica la configuración del editor 4.8. |

Los instaladores gestionan sus accesos directos y actualizaciones. Los AppImage disponibles en el equipo original se pueden trasladar desde `~/.local/opt`, con sus permisos de ejecución, si conservas sus versiones exactas. Steam reinstala juegos desde su biblioteca. Los juegos externos y guardados sin Steam Cloud se recuperan de tu copia privada.
