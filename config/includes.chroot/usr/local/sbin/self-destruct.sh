#!/bin/bash
# ============================================================
#  NexOS — Optional self-destruct at shutdown
#  This file was referenced by self-destruct.service and by the
#  build hook, but it did not exist, so the build failed.
#  It does nothing unless ENABLED=yes in /etc/nexos/self-destruct.conf.
# ============================================================
set -u

CONF="/etc/nexos/self-destruct.conf"
[ -r "${CONF}" ] && . "${CONF}"

if [ "${ENABLED:-no}" != "yes" ]; then
    exit 0
fi

log() { logger -t nexos-self-destruct "$*" 2>/dev/null || true; }

if [ "$(id -u)" -ne 0 ]; then
    echo "self-destruct: se necesita root" >&2
    exit 1
fi

log "Inicio de la limpieza de apagado"

# 1. Securely erase the files listed in PATHS
for pattern in ${PATHS:-}; do
    for file in ${pattern}; do
        if [ -f "${file}" ]; then
            shred -u -z "${file}" 2>/dev/null || rm -f "${file}"
            log "Borrado: ${file}"
        fi
    done
done

# 2. Wipe swap devices (never zram or loop devices)
if [ "${WIPE_SWAP:-no}" = "yes" ]; then
    swapoff -a 2>/dev/null || true
    for dev in $(blkid -t TYPE=swap -o device 2>/dev/null); do
        case "${dev}" in
            *zram*|*loop*|/dev/mapper/*) continue ;;
        esac
        if [ -b "${dev}" ]; then
            dd if=/dev/urandom of="${dev}" bs=1M count=64 status=none 2>/dev/null || true
            mkswap "${dev}" >/dev/null 2>&1 || true
            log "Swap sobrescrita: ${dev}"
        fi
    done
    swapoff -a 2>/dev/null || true
fi

# 3. Temporary files
rm -rf /tmp/* /var/tmp/* 2>/dev/null || true

sync
log "Limpieza de apagado terminada"
exit 0
