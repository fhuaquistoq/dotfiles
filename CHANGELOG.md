# Changelog

## Sin publicar

- Añade el cambio de teclado entre latam y us con `Super+K` y desde la barra.
- Añade el cambio de salida de audio y micrófono con atajos y desde la barra, incluido Bluetooth.
- Muestra en la barra solo la batería del portátil, no la de periféricos como el ratón.
- Evita que `bluetoothctl` quede en espera al iniciar sesión en equipos sin Bluetooth.
- `./dotfiles login` activa GNOME Keyring en PAM para cifrar las credenciales de las aplicaciones y desbloquearlas al iniciar sesión. Incluye `libsecret` y Seahorse. [#3](https://github.com/fhuaquistoq/dotfiles/issues/3)
  - dd2e0d0fc0bc913dbd8482ac09cca7eaf986f104 feat(login): desbloquea GNOME Keyring al iniciar sesión
- Corrige el login Mocha: con escala fraccionaria el formulario se encogía, abrir el selector de sesión congelaba la pantalla, `Esc` no volvía al fondo y el avatar salía vacío. Hay que volver a ejecutar `./dotfiles login` y reiniciar. [#1](https://github.com/fhuaquistoq/dotfiles/issues/1)
  - b9fc3e9311077609df882d645a1de0ba6202799c fix(login): evita que el greeter se encoja o se congele
- Incluye el fondo personalizado en el repositorio para que se instale al aplicar los dotfiles en otro equipo. `local/wallpaper.png` sigue permitiendo elegir un fondo por equipo.
