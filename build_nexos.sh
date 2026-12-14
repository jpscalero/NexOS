#!/bin/bash
# ============================================================
#  NexOS — Build Script
#  Builds the ISO with live-build. Configuration lives in auto/config.
#  Requires Debian 12/13 (or the debian:trixie container) and root.
# ============================================================

set -euo pipefail

BOLD='\033[1m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

banner() {
    echo -e "${CYAN}"
    echo "  ╔══════════════════════════════════════════╗"
    echo "  ║          ⚡  NexOS  Builder  ⚡           ║"
    echo "  ║     Debian 13 (Trixie) Custom Distro     ║"
    echo "  ║   Pentesting · Security · Privacy · Dev  ║"
    echo "  ╚══════════════════════════════════════════╝"
    echo -e "${NC}"
}

log() { echo -e "${BLUE}[NexOS]${NC} $1"; }
warn() { echo -e "${YELLOW}[AVISO]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

banner

if [ "${EUID}" -ne 0 ]; then
    error "Ejecuta el script como root (sudo ./build_nexos.sh)."
fi

export DEBIAN_FRONTEND=noninteractive
cd "$(dirname "$0")"

# 1. Build dependencies
log "Asegurando dependencias de compilación..."
apt-get update -qq
apt-get install -y -qq \
    live-build debootstrap curl \
    isolinux syslinux-common syslinux-efi syslinux-utils \
    grub-pc-bin grub-efi-amd64-bin grub-efi-amd64-signed shim-signed \
    mtools dosfstools \
    xorriso dos2unix \
    plymouth plymouth-themes \
    squashfs-tools coreutils sudo

# 2. Normalize line endings. A CRLF hook, unit, GRUB config or plymouth
#    script breaks the boot, so every text file under auto/, config/ and
#    scripts/ is converted (binaries are skipped).
log "Normalizando finales de línea..."
find ./auto ./config ./scripts -type f \
    ! -name "*.png" ! -name "*.jpg" ! -name "*.jpeg" ! -name "*.gif" ! -name "*.ico" \
    -exec dos2unix {} + 2>/dev/null || true
find . -maxdepth 1 -type f \( -name "*.sh" \) -exec dos2unix {} + 2>/dev/null || true

# 3. Permissions
chmod +x auto/config auto/build auto/clean
chmod +x config/hooks/live/*.chroot
find config/includes.chroot -type f \( -name "*.sh" \) -exec chmod +x {} + 2>/dev/null || true

# 4. Integrity check (fails fast instead of after 30 minutes)
log "Verificando la integridad del repositorio..."
./verify_integrity.sh

# 5. Clean previous build
log "Limpiando estado de compilación anterior..."
lb clean --all 2>/dev/null || true

# 6. Configure and build
log "Configurando live-build (auto/config)..."
lb config

log "Iniciando la compilación. Esto puede tardar 30-60 minutos..."
lb build 2>&1 | tee build.log

# 7. Rename the ISO and write checksums
GENERATED_ISO=$(find . -maxdepth 1 -name "*.iso" -printf "%f\n" 2>/dev/null | head -n 1 || true)

if [ -z "${GENERATED_ISO}" ]; then
    error "La ISO no fue generada. Revisa build.log."
fi

FINAL_NAME="nexos-v1-amd64.iso"
if [ "${GENERATED_ISO}" != "${FINAL_NAME}" ]; then
    mv "${GENERATED_ISO}" "${FINAL_NAME}"
fi

log "Generando checksums..."
sha256sum "${FINAL_NAME}" > "${FINAL_NAME}.sha256"
md5sum "${FINAL_NAME}" > "${FINAL_NAME}.md5"

ISO_SIZE=$(du -h "${FINAL_NAME}" | cut -f1)

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  ✅  ISO GENERADA CON ÉXITO              ║${NC}"
echo -e "${GREEN}╠══════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║  Archivo: ${BOLD}${FINAL_NAME}${NC}"
echo -e "${GREEN}║  Tamaño:  ${BOLD}${ISO_SIZE}${NC}"
echo -e "${GREEN}║  SHA256:  $(cut -c1-16 "${FINAL_NAME}.sha256")...${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════╝${NC}"
