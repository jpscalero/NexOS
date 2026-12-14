# NexOS Build Guide

Esta guía explica cómo compilar la ISO de NexOS (Debian 13 "Trixie").

## Requisitos

- **Sistema:** Debian 12/13, Ubuntu 24.04+, o el contenedor `debian:trixie`.
- **Privilegios:** root (live-build monta sistemas de archivos).
- **Disco:** 20 GB libres como mínimo.
- **Memoria:** 4 GB recomendados.
- **Red:** necesaria para descargar paquetes.

> **Windows:** no se puede compilar la ISO directamente. Usa la GitHub Action,
> Docker Desktop con el contenedor `debian:trixie`, o WSL2 con Debian.
> Clona el repositorio dentro del sistema de archivos de Linux, no en `/mnt/c`.

## Opción 1 — GitHub Actions (recomendado)

1. Haz push a `main` o crea un tag `v*`.
2. Descarga la ISO desde **Actions → NexOS-ISO** o desde **Releases**.
3. Comprueba la descarga:

```bash
sha256sum -c nexos-v1-amd64.iso.sha256
```

## Opción 2 — Docker

```bash
git clone https://github.com/jpscalero/NexOS.git
cd NexOS

docker run --privileged --rm -it \
  -v "$PWD":/build -w /build debian:trixie bash -c \
  "apt-get update && apt-get install -y git && \
   git config --global --add safe.directory /build && \
   ./scripts/setup_host.sh && ./build_nexos.sh"
```

## Opción 3 — Host Debian 13

```bash
sudo ./scripts/setup_host.sh   # instala dependencias y verifica el repo
sudo ./build_nexos.sh          # compila (30-60 minutos)
```

## Qué hace el script

1. Instala las dependencias (`live-build`, `grub-efi`, `syslinux`, `xorriso`…).
2. Normaliza los finales de línea (el repo se edita en Windows).
3. Ejecuta `verify_integrity.sh`; si falta un archivo, se detiene aquí.
4. Limpia el estado anterior con `lb clean --all`.
5. Ejecuta `lb config` (lee `auto/config`) y `lb build`.
6. Renombra la ISO a `nexos-v1-amd64.iso` y genera `.sha256` y `.md5`.

## Resultado

| Archivo | Contenido |
| :--- | :--- |
| `nexos-v1-amd64.iso` | Imagen híbrida BIOS + UEFI |
| `nexos-v1-amd64.iso.sha256` | Checksum SHA-256 |
| `nexos-v1-amd64.iso.md5` | Checksum MD5 |
| `build.log` | Registro completo de la compilación |

## Arranque

La ISO es híbrida: arranca en BIOS y en UEFI, también con **Secure Boot**
activado (`--uefi-secure-boot enable`, con `shim-signed` y
`grub-efi-amd64-signed`). El live entra con autologin; la contraseña del
usuario `nexos` es `live`.

Cuidado: el **sistema instalado** arranca con Secure Boot desactivado, porque
Calamares instala GRUB sin firmar. Para la ISO del live no hay problema.

## Tamaño de la ISO

La ISO incluye KDE Plasma 6, LibreOffice, las herramientas de seguridad y los
servidores, así que pesa entre 3 y 5 GB. **GitHub Releases rechaza archivos de
más de 2 GB.** Para publicar una ISO tan grande usa el artefacto de Actions,
un servidor propio o divide la imagen. Si necesitas una ISO pequeña, quita de las
listas de paquetes lo que no uses (`libreoffice-*`, `docker.io`, `thunderbird`).

## Problemas frecuentes

- **`lb build` falla buscando un paquete:** revisa `config/package-lists/*.list.chroot`.
  Todos los nombres deben existir en Debian 13; `verify_integrity.sh` no consulta
  la red, así que comprueba con `apt-cache show <paquete>` dentro del contenedor.
- **Compilación interrumpida:** ejecuta `sudo lb clean --all` antes de reintentar.
- **Falta espacio:** `lb build` necesita unos 12 GB de espacio temporal.
- **Probarla:** usa el script `crear_vm.ps1` (Hyper-V) o `qemu-system-x86_64 -m 4G -cdrom nexos-v1-amd64.iso`.
