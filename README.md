# Dotfiles personales para CachyOS

Hyprland, Noctalia con Mocha e Ink, login Mocha sobre greetd, Fish, Starship, Kitty, Neovim y preferencias del escritorio. Los archivos compartidos viven en `home/`, con rutas relativas al directorio personal.

## Instalar en otro equipo

Selecciona **Hyprland (Noctalia)** en el instalador de CachyOS. Ejecuta estos comandos como tu usuario normal. El instalador de dotfiles usa `sudo` para pacman y greetd cuando corresponde. [Guía de CachyOS para Hyprland y Noctalia](https://wiki.cachyos.org/configuration/desktop_environments/hyprland/).

```bash
sudo pacman -Syu --needed git
mkdir -p ~/dev/personal
git clone URL_DE_TU_REPOSITORIO ~/dev/personal/dotfiles
cd ~/dev/personal/dotfiles
./dotfiles bootstrap --replace dev gaming extras
./dotfiles shell
./dotfiles login
```

- `bootstrap` instala el escritorio y las herramientas de uso diario. Puedes omitir `dev`, `gaming` o `extras`. Steam requiere que tu instalación tenga habilitado el repositorio correspondiente.
- `--replace` aplica tus preferencias sobre las de fábrica y guarda los archivos sustituidos bajo `${XDG_STATE_HOME:-~/.local/state}/dotfiles/backups/`. Puedes revisar el plan con `./dotfiles apply --dry-run --replace` una vez instalados los paquetes.
- `bootstrap` instala el fondo incluido en `assets/wallpaper.png`. Si quieres un fondo distinto para ese equipo, coloca el PNG en `local/wallpaper.png` antes de aplicar. El login Mocha usa el fondo instalado cuando ejecutas `./dotfiles login`.
- Para recuperar el perfil de pantalla del portátil, ejecuta `mkdir -p local && cp examples/monitor.lua local/monitor.lua` antes de aplicar. Conserva 1920×1080 a 60 Hz en `eDP-1` y el modo espejo inicial. Modifica el archivo para otra pantalla. Sin un perfil se usa el modo preferido de cada monitor detectado.
- `./dotfiles login` también activa GNOME Keyring en PAM: el llavero se crea y se desbloquea con tu contraseña de inicio, y la sigue cuando la cambias con `passwd`. Guarda respaldos `*.before-dotfiles` en `/etc/pam.d/`. Los secretos quedan en `~/.local/share/keyrings/`, fuera del repositorio; puedes verlos con Seahorse.
- `./dotfiles login` configura Mocha para el usuario actual, con respaldo en `/etc/greetd/config.toml.before-dotfiles` si cambia el comando de greetd. El cambio entra en vigor al reiniciar. `./dotfiles login --stock` vuelve al greeter oficial. Si ya tienes otro gestor de inicio, aplica la migración guiada antes de ejecutar el comando. [Guía oficial del greeter](https://docs.noctalia.dev/greeter/installation/).
- Si necesitas Bluetooth, impresión o Tailscale, habilita en ese equipo los servicios que uses. Con el perfil `extras`, puedes usar `sudo systemctl enable --now bluetooth.service cups.service tailscaled.service` y registrar Tailscale con tu cuenta.

## Sincronizar cambios

Edita la copia en `home/` y ejecuta `./dotfiles apply`. Si editaste un archivo gestionado desde la aplicación o directamente en tu directorio personal, trae solo ese archivo al repositorio.

```bash
./dotfiles capture .config/kitty/kitty.conf
git diff
./dotfiles apply
git add home/.config/kitty/kitty.conf
git commit -m "Actualiza Kitty"
git push
```

En el otro equipo, usa `./dotfiles sync` para hacer un pull fast-forward y aplicar los archivos. Usa `./dotfiles update` para sincronizar y actualizar CachyOS con pacman. Puedes añadir los perfiles que quieras instalar también en ese equipo, por ejemplo `./dotfiles update dev`. Si hay ediciones locales pendientes, la aplicación se detiene y muestra los archivos en conflicto. Si retiras del repositorio un archivo previamente gestionado, se retira de ese equipo tras guardar una copia cuando coincide con la versión aplicada.

Noctalia genera los archivos de tema listados en `seeds.txt`. Se copian cuando faltan. Para sincronizar cambios de colores, edita las paletas o plantillas de `home/.config/noctalia/`. La interfaz de Noctalia guarda preferencias locales en `~/.local/state/noctalia/settings.toml`, que puede prevalecer sobre el TOML compartido. Pasa al TOML los ajustes que quieras compartir y revisa los valores correspondientes en el estado local.

### Teclado y audio

| Acción | Atajo | Barra |
| --- | --- | --- |
| Alternar teclado latam / us | `Super+K` | Clic en el indicador de idioma |
| Siguiente salida de audio | `Super+O` | Clic derecho en el volumen |
| Elegir la salida en una lista | `Super+Shift+O` | Clic izquierdo abre el panel de audio |
| Siguiente micrófono | `Super+I` | Clic derecho en el micrófono |
| Elegir el micrófono en una lista | `Super+Shift+I` | Clic izquierdo abre el panel de audio |

Los cambios de audio incluyen HDMI, USB, Bluetooth conectado y los puertos internos del portátil. La distribución inicial es la primera de `kb_layout` en `home/.config/hypr/config/inputs.lua`. La barra solo muestra las baterías `BAT0` y `BAT1`. Si tu portátil usa otro nombre (`ls /sys/class/power_supply`), cámbialo en `[widget.battery]`.

### Tema de Firefox

Abre Firefox una vez y localiza el perfil activo en `about:profiles`. En el subdirectorio `chrome` de ese perfil, enlaza `userChrome.css` y `userContent.css` a los archivos del mismo nombre en `~/.config/noctalia/generated/firefox/`. Si el perfil ya contiene esos archivos, guarda una copia antes de sustituirlos. Activa `toolkit.legacyUserProfileCustomizations.stylesheets` en `about:config` y reinicia Firefox.

## Qué recuperar desde una copia privada

Guarda aparte los datos personales, proyectos, claves, credenciales, perfiles de navegador, redes, configuraciones de cuentas, partidas y el contenido de `local/`. Cada equipo gestiona su arranque, disco, kernel, drivers y servicios de red según su hardware. `packages/installed.txt` registra los paquetes explícitos del equipo original. `packages/foreign.txt` registra los paquetes externos detectados. Consulta [las aplicaciones instaladas fuera de pacman](packages/apps.md) para retomar esas herramientas.
