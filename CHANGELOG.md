# Registro de Cambios (Changelog) - NexOS

Todos los cambios notables en este proyecto serán documentados en este archivo siguiendo los estándares de [Keep a Changelog](https://keepachangelog.com/es-ES/1.0.0/).

## [1.0.1] - 2026-12-14
### Corregido
- **Compilación**: eliminados 21 paquetes que no existen en Debian 13 (`beef-xss`, `exploitdb`, `ghidra`, `seclists`, `wpscan`, `metasploit`, `responder`, `mimikatz`…). La lista de pentesting ahora solo usa paquetes reales de Trixie.
- **Escritorio**: unificado en **XFCE + LightDM** (la dirección que marcaba el último commit del repositorio). Antes convivían paquetes de XFCE con temas y hooks de SDDM/Plasma: la sesión, el login y el tamaño de la ISO no cuadraban. Se eliminaron los restos de KDE/SDDM.
- **Sesión live**: el autologin y el primer arranque ahora se crean **solo en el live** (`nexos-live-session`). Antes el autologin iba dentro de la imagen: el sistema instalado intentaba entrar como el usuario `nexos`, que Calamares borra, y quedaba en un bucle de login.
- **Build**: el hook `01-metasploit.chroot` ya no añade el repositorio de Rapid7 (no soporta Trixie) ni interrumpe la ISO.
- **Build**: creado `usr/local/sbin/self-destruct.sh`, que faltaba y hacía fallar el hook 05.
- **Build**: `auto/build` ya no oculta el código de error de `lb build`.
- **Instalador**: Calamares recibe `unpackfs.conf` con la ruta real del squashfs, además de `users`, `bootloader`, `partition`, `displaymanager` y `removeuser`. Antes la instalación producía un sistema inutilizable.
- **Instalador**: añadidos `mount.conf`, `fstab.conf`, `machineid.conf`, `grubcfg.conf`, `initramfs.conf`, `services-systemd.conf` y `plymouthcfg.conf`. Faltaban `mount.conf` (sin él no se monta `/proc` en el destino y falla `grub-install`), `fstab.conf` (`tmpOptions` es obligatorio en el esquema) y `machineid.conf` (sus valores por defecto son `false`: el sistema instalado repetía el `machine-id` del live).
- **Instalador**: la ISO incluye lo que el instalador ejecuta (`squashfs-tools`, `grub-pc-bin`, `grub-efi-amd64-bin`, `efibootmgr`, `os-prober`, `lvm2`) y un agente polkit (`mate-polkit`). Sin ellos, el paso del gestor de arranque fallaba y `pkexec` no pedía contraseña.
- **GRUB**: añadido `search --set=root --file /live/vmlinuz` para arrancar desde USB.
- **Hardening**: `su` se limita al grupo `sudo` (antes usaba `wheel`, inexistente en Debian); eliminadas las líneas de `/proc` y `/tmp` que se añadían a `/etc/fstab` y rompían el arranque.
- **Hardening**: quitado el sysctl `kernel.unprivileged_userns_clone`, que no existe en el kernel de Debian.
- **Hardening**: `self-destruct` ya no se activa por defecto y pide `ENABLED=yes`.
- **MariaDB**: eliminadas las variables del query cache, que impiden arrancar MariaDB 11.
- **SSH**: el banner estaba en UTF-16 (basura binaria); ahora es texto plano.
- **SDDM**: tema NexOS con `QtQuick 2.15` y un `sessionIndex` definido (antes lanzaba un `ReferenceError`).
- **Branding**: el tema SDDM y las fuentes usadas existen en la ISO (Inter, Papirus).
- **Limpieza**: se conservan páginas `man` y documentación de paquetes (antes se borraban).
- **apt**: ya no se purga `desktop-base`, que puede tener dependientes y dejaba `apt` roto.
- **Servicios**: `suricata` y `usbguard` ya no se activan por defecto (bloqueaban USB nuevos y fallaban sin interfaz).
- **Shell**: `fastfetch --logo small` daba error (opción inexistente).
- **Contraseña**: `user-password=nexos` no existe en live-config 11 (la clave del usuario live la fija live-config y es `live`). Quitado de `auto/config`, GRUB e ISOLINUX; la documentación ya dice la verdad.
- **Secure Boot**: la ISO arranca con Secure Boot activado (`--uefi-secure-boot enable`, `shim-signed`, `grub-efi-amd64-signed`).
- **Usuario live**: `user-setup` se instala explícitamente (live-config lo necesita para crear el usuario) y el hook 02 crea los grupos `docker` y `vboxusers` antes de que live-config añada el usuario.
- **Instalador (páginas de vista)**: auditados `welcome`, `summary`, `keyboard`, `locale` y `users` contra los módulos reales de `calamares 3.3.14-1`. Añadidos `welcome.conf` (requisitos de disco, RAM y root), `locale.conf` (región/zona y GeoIP desactivado) y `keyboard.conf` (escritura de `/etc/default/keyboard`). `summary` no necesita `summary.conf` (`noconfig: true` en su `module.desc`).
- **Instalador (usuarios)**: eliminada la clave `userGroup`, que **no existe** en el módulo `users` 3.3.14 y se ignoraba en silencio; el shell ahora se define con `user.shell` y el grupo `users` se declara en `defaultGroups`. `passwordRequirements.nonempty` sí es una clave real y se conserva.
- **Repositorio**: `.gitignore` ignoraba `local/` en cualquier nivel, así que **todo `config/includes.chroot/usr/local/` quedaba fuera de git**: la ISO no tenía `nexos-tools`, `self-destruct.sh` ni el script de la sesión live, y la GitHub Action fallaba al darles permisos. Ahora solo se ignoran las carpetas de live-build en la raíz y `verify_integrity.sh` comprueba que esos archivos están versionados.
- **Release**: GitHub no admite archivos de 2 GiB o más en un release y la ISO pesa 3,9 GiB, así que el release la publica en partes de 1900 MiB (`nexos-v1-amd64.iso.part-00`, `-01`, …) más los checksums, y explica cómo unirlas con `cat`. Antes el paso de release fallaba al subir la ISO.
- **CI**: nuevo paso `scripts/check_iso.sh` que **abre la ISO** antes de subirla, extrae `live/filesystem.squashfs` con `xorriso` y comprueba que existen `etc/calamares/settings.conf`, los 16 `.conf` de módulos, el branding, `nexos-tools`, `nexos-live-session.sh`, `self-destruct.sh` y la unidad de sesión live, y que los tres scripts son ejecutables. Si falta algo, el build falla antes del artefacto y del release.
- **Sesión live**: el hook 08 da permisos 755 a `nexos-live-session.sh`; systemd lo ejecuta directamente y sin el bit de ejecución el arranque fallaba.
- **CI**: el paso de instalación de dependencias se divide en varios pasos con nombre, para que un fallo de `apt` indique qué grupo de paquetes lo causa.
- **Verificación**: `verify_integrity.sh` comprueba las rutas reales, los permisos de los hooks, la sintaxis de todos los scripts y las claves nuevas de `welcome`, `locale`, `keyboard` y `users`.
- **CI**: la GitHub Action instala `grub-efi-amd64-bin`, `mtools` y `dosfstools`.

### Verificado contra los paquetes reales
Comprobado leyendo `calamares 3.3.14-1`, `calamares-settings-debian 13.0.13-1`,
`lightdm 1.32.0-6+b2` y `lightdm-gtk-greeter 2.0.9-1` de Debian 13:
- **`removeuser` lee la clave `username`** (un solo nombre), no una lista `users`. Con la lista, el usuario `nexos` **no se borraba** del sistema instalado y quedaba una cuenta con sudo y contraseña `live`.
- **`branding.desc`**: las claves de estilo son `SidebarBackground`, `SidebarText`, `SidebarTextCurrent` y `SidebarBackgroundCurrent`. Las que había (`sidebarTextSelect`…) no existen. Añadido `slideshowAPI: 2`, `sidebar: widget` y `navigation: widget`.
- **`bootloader.conf`**: `bootloader.schema.yaml` usa `additionalProperties: false`; las seis claves escritas están en el esquema.
- **`displaymanager.conf`**: el enum solo acepta `slim|sddm|lightdm|gdm|mdm|lxdm|greetd`; `lightdm` es válido.
- **`users.conf`**: las claves reales son `defaultGroups`, `autologinGroup`, `sudoersGroup`, `setRootPassword`, `doReusePassword`, `doAutoLogin`, `passwordRequirements` (`nonempty`, `minLength`, `maxLength`, `libpwquality`), `allowWeakPasswords`, `user.shell`, `hostname` y `presets`. **No existe `userGroup`.**
- **`welcome.conf`**: `showSupportUrl`, `showKnownIssuesUrl`, `showReleaseNotesUrl`, `requirements.requiredStorage`, `requiredRam`, `internetCheckUrl`, `check` (`storage`, `ram`, `power`, `root`) y `required`.
- **`locale.conf`**: `region`, `zone`, `useSystemTimezone`, `adjustLiveTimezone`, `localeGenPath` y `geoip`.
- **`keyboard.conf`**: `xOrgConfFileName`, `convertedKeymapPath`, `writeEtcDefaultKeyboard`, `useLocale1`, `guessLayout` y `configure.kwin`.
- **`unpackfs.conf`**: idéntico al archivo de Debian.
- **`mount.conf`**: el módulo lee `extraMounts`; sin ese archivo no se montan `/proc`, `/sys`, `/dev` ni `/run` dentro del sistema destino, y los trabajos en chroot (usuarios, locale, `grub-install`) fallan. Ahora se copia la lista real de Debian más `mountOptions` (con `options`, `ssdOptions` y `hddOptions`).
- **`fstab.conf`**: el esquema exige `tmpOptions`; se añade junto a `crypttabOptions`.
- **`machineid.conf`**: todos los valores por defecto del módulo son `false`. Sin este archivo el sistema instalado conservaba el `/etc/machine-id` del live. Se escribe con `systemd`, `dbus`, `dbus-symlink`, `entropy-copy` y `entropy-files`.
- **`grubcfg.conf`**: claves reales `overwrite`, `keep_distributor`, `prefer_grub_d`, `kernel_params`, `defaults`, `always_use_defaults`.
- **`initramfs.conf`**: el módulo solo lee `kernel` y `be_unsafe`.
- **`services-systemd.conf`**: la única clave es `units` (con `name`, `action`, `mandatory`).
- **Sin claves**: `initramfscfg`, `localecfg`, `networkcfg` y `hwclock` no leen ninguna clave de configuración (leen `globalstorage` o ejecutan comandos fijos).
- **`settings.conf`**: claves confirmadas en `Settings.cpp` de 3.3.14: `modules-search`, `instances`, `sequence`, `branding`, `prompt-install`, `dont-chroot`, `oem-setup`, `disable-cancel`, `disable-cancel-during-exec`, `hide-back-and-next-during-exec` y `quit-at-end`. El formato `instances: [{id, module, config}]` y la referencia `removeuser@removeuser` son válidos.
- **`users.conf`**: copiado de Debian 13 y añadidas `doAutoLogin` y `userShell`.
- **`partition.conf`**: todas las claves existen en el módulo; las elecciones iniciales pasan a `none` (valor por defecto documentado).
- **`settings.conf`**: añadidos `oem-setup`, `disable-cancel`, `disable-cancel-during-exec` y `quit-at-end`, que Calamares avisa si faltan.
- **Instalación más completa**: pasos `plymouthcfg` (`plymouth_theme: nexos`), `initramfscfg` e `initramfs`, para que el sistema instalado conserve el splash NexOS y su propio initramfs.
- **LightDM**: `lightdm-autologin` de Debian ya permite entrar sin contraseña a cualquier usuario que no sea root, así que sobra el grupo `nopasswdlogin` que había inventado. Quitado.
- **Greeter**: `logo` no es una opción de `lightdm-gtk-greeter`; `xft-hintstyle` solo acepta `none|slight|medium|hintfull` y `position` necesita dos valores. Corregido y renombrado a `90-nexos.conf` para que gane a `01_debian.conf`.

### Añadido
- `nexos-tools`: instalador a demanda de Metasploit, Ghidra, SecLists, rockyou, wpscan, theHarvester, enum4linux-ng y volatility3.
- Wordlists locales en `/usr/share/wordlists` (dirb + john), sin conexión.
- `metadata.json` del fondo NexOS para Plasma 6.
- Autostart del mensaje de bienvenida.

## [2.9] - 2026-04-11
### Añadido
- **Identidad Visual**: Nuevo Logo y Banner profesionales.
- **Gobernanza**: Plantillas de Issues, Política de Seguridad y Código de Conducta.
- **Documentación**: ROADMAP.md, CONTRIBUTING.md, CHANGELOG.md y Wiki completa.
- **Limpieza Agresiva**: Gancho `99-cleanup.chroot` para reducir el tamaño de la ISO.
### Cambiado
- **Optimización de Tamaño**: Versión "Ultra Diet" eliminando Chromium y LibreOffice para satisfacer el límite de 2GB de GitHub.
- **Compresión**: Activada compresión XZ extrema en SquashFS.
- **README 2.0**: Rediseño total con enfoque profesional.

## [2.4] - 2026-04-11
### Añadido
- Soporte inicial para GitHub Releases automáticas.
- Compresión XZ activada (estándar).

## [2.0] - 2026-04-11
### Añadido
- Entorno de compilación migrado a **Docker (debian:trixie)**.
- Mejora en la persistencia de usuarios y servicios.

## [1.0] - 2026-04-10
### Añadido
- Versión inicial del proyecto funcional para Debian 13.
- Selección básica de herramientas de pentesting.
- Entorno KDE Plasma por defecto.

---
El formato se basa en [Keep a Changelog](https://keepachangelog.com/es-ES/1.0.0/).
