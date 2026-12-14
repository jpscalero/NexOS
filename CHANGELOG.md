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
- **Verificación**: `verify_integrity.sh` comprueba las rutas reales, los permisos de los hooks y la sintaxis de todos los scripts.
- **CI**: la GitHub Action instala `grub-efi-amd64-bin`, `mtools` y `dosfstools`.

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
