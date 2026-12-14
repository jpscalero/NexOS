#!/bin/bash
# ============================================================
#  NexOS — Host setup
#  Prepares a Debian 12/13 host (or WSL2) to build the ISO.
# ============================================================
set -euo pipefail

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log()   { echo -e "${BLUE}[NexOS-Setup]${NC} $1"; }
warn()  { echo -e "${YELLOW}[AVISO]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

if [ "${EUID}" -ne 0 ]; then
    error "Ejecuta este script como root (sudo ./scripts/setup_host.sh)."
fi

cd "$(dirname "$0")/.."

log "Comprobando recursos..."

FREE_DISK=$(df -BG . | awk 'NR==2 {gsub("G","",$4); print $4}')
if [ "${FREE_DISK}" -lt 20 ]; then
    warn "Quedan ${FREE_DISK} GB libres. Se recomiendan 20 GB."
else
    log "Disco correcto: ${FREE_DISK} GB libres."
fi

TOTAL_RAM=$(free -g | awk '/^Mem:/{print $2}')
if [ "${TOTAL_RAM}" -lt 4 ]; then
    warn "Hay ${TOTAL_RAM} GB de RAM. La compilación será lenta."
else
    log "Memoria correcta: ${TOTAL_RAM} GB."
fi

log "Instalando dependencias..."
apt-get update -qq
apt-get install -y -qq \
    live-build debootstrap curl git dos2unix xz-utils \
    isolinux syslinux-common syslinux-efi syslinux-utils \
    grub-pc-bin grub-efi-amd64-bin grub-efi-amd64-signed shim-signed \
    mtools dosfstools \
    xorriso squashfs-tools plymouth plymouth-themes

log "Configurando permisos..."
chmod +x build_nexos.sh verify_integrity.sh auto/config auto/build auto/clean
chmod +x config/hooks/live/*.chroot

log "Normalizando finales de línea..."
find . -type f \( -name "*.sh" -o -name "*.chroot" \) -exec dos2unix {} + 2>/dev/null || true

log "Comprobando la integridad del repositorio..."
./verify_integrity.sh

log "${GREEN}Entorno listo.${NC}"
log "Compila con: ${GREEN}sudo ./build_nexos.sh${NC}"
