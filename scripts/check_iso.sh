#!/bin/bash
# ============================================================
#  NexOS — ISO content check
#  Opens the generated ISO, reads its live filesystem and checks
#  that the files the live system and Calamares need are inside.
#  It does not boot the ISO and it does not need root.
#
#  Requirements: xorriso, squashfs-tools
#  Usage: ./scripts/check_iso.sh [nexos-v1-amd64.iso]
# ============================================================

set -uo pipefail

ISO="${1:-nexos-v1-amd64.iso}"

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

ERRORS=0
ok()  { echo -e "[${GREEN}OK${NC}] $1"; }
bad() { echo -e "[${RED}FALTA${NC}] $1"; ERRORS=$((ERRORS + 1)); }

if [ ! -f "${ISO}" ]; then
    echo "ERROR: no existe la ISO ${ISO}"
    exit 1
fi

for tool in xorriso unsquashfs; do
    if ! command -v "${tool}" >/dev/null 2>&1; then
        echo "ERROR: falta ${tool} (paquetes xorriso y squashfs-tools)."
        exit 1
    fi
done

WORK=$(mktemp -d)
trap 'rm -rf "${WORK}"' EXIT

echo "============================================"
echo "  Contenido de ${ISO}"
echo "============================================"
echo ""

echo "--- Abriendo la ISO ---"
if ! xorriso -osirrox on -indev "${ISO}" \
        -extract /live/filesystem.squashfs "${WORK}/filesystem.squashfs" \
        >"${WORK}/xorriso.log" 2>&1; then
    tail -20 "${WORK}/xorriso.log"
    echo "ERROR: no se pudo extraer /live/filesystem.squashfs de la ISO."
    exit 1
fi
if [ ! -s "${WORK}/filesystem.squashfs" ]; then
    echo "ERROR: /live/filesystem.squashfs está vacío o no existe."
    exit 1
fi
ok "/live/filesystem.squashfs ($(du -h "${WORK}/filesystem.squashfs" | cut -f1))"

echo ""
echo "--- Listando el sistema de archivos live ---"
# -l prints one path per line: "squashfs-root/etc/..." 
# -ll adds the permissions, needed for the executable checks.
if ! unsquashfs -l -no-progress "${WORK}/filesystem.squashfs" >"${WORK}/list.txt" 2>"${WORK}/list.err"; then
    tail -20 "${WORK}/list.err"
    echo "ERROR: no se pudo leer el squashfs."
    exit 1
fi
unsquashfs -ll -no-progress "${WORK}/filesystem.squashfs" >"${WORK}/list-long.txt" 2>/dev/null || true

has_file() {
    if grep -Fxq "squashfs-root/$1" "${WORK}/list.txt"; then
        ok "Existe: /$1"
    else
        bad "No está en la ISO: /$1"
    fi
}

has_exec() {
    # Example line: -rwxr-xr-x root/root 5438 2026-12-14 20:39 squashfs-root/usr/local/bin/nexos-tools
    if grep -Eq "^-rwx[^ ]* .* squashfs-root/$1$" "${WORK}/list-long.txt"; then
        ok "Ejecutable: /$1"
    else
        bad "No es ejecutable en la ISO: /$1"
    fi
}

echo ""
echo "--- Instalador Calamares ---"
has_file "etc/calamares/settings.conf"
has_file "etc/calamares/branding/nexos/branding.desc"
for module in unpackfs removeuser users welcome locale keyboard bootloader \
              displaymanager mount fstab machineid grubcfg initramfs \
              services-systemd partition plymouthcfg; do
    has_file "etc/calamares/modules/${module}.conf"
done

echo ""
echo "--- Herramientas y sesión live de NexOS ---"
has_file "usr/local/bin/nexos-tools"
has_exec "usr/local/bin/nexos-tools"
has_file "usr/local/bin/nexos-live-session.sh"
has_exec "usr/local/bin/nexos-live-session.sh"
has_file "usr/local/sbin/self-destruct.sh"
has_exec "usr/local/sbin/self-destruct.sh"
has_file "etc/systemd/system/nexos-live-session.service"

echo ""
echo "============================================"
if [ "${ERRORS}" -eq 0 ]; then
    echo -e "  ${GREEN}✅ La ISO contiene todo lo necesario.${NC}"
else
    echo -e "  ${RED}❌ ${ERRORS} archivo(s) faltan o no son ejecutables.${NC}"
fi
echo "============================================"

[ "${ERRORS}" -eq 0 ] || exit 1
