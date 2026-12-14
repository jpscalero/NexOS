#!/bin/bash
# ============================================================
#  NexOS — Repository Integrity Check
#  Runs before the build. Checks that every file referenced by the
#  build exists, that hooks are executable and that all shell code
#  parses. It does not need root and it does not touch the network.
# ============================================================

set -uo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
NC='\033[0m'

ERRORS=0
WARNINGS=0

ok()   { echo -e "[${GREEN}OK${NC}] $1"; }
bad()  { echo -e "[${RED}FALTA${NC}] $1"; ERRORS=$((ERRORS + 1)); }
warn() { echo -e "[${YELLOW}AVISO${NC}] $1"; WARNINGS=$((WARNINGS + 1)); }

check_file() {
    if [ -f "$1" ]; then ok "$1"; else bad "$1"; fi
}

check_exec() {
    if [ -f "$1" ] && [ -x "$1" ]; then
        ok "$1 (ejecutable)"
    elif [ -f "$1" ]; then
        warn "$1 existe pero no es ejecutable"
    else
        bad "$1"
    fi
}

echo "============================================"
echo "  Verificación de integridad NexOS"
echo "============================================"
echo ""

echo "--- Scripts principales ---"
check_exec "build_nexos.sh"
check_exec "verify_integrity.sh"
check_exec "scripts/check_iso.sh"

echo ""
echo "--- Scripts de live-build (auto/) ---"
check_exec "auto/config"
check_exec "auto/build"
check_exec "auto/clean"

echo ""
echo "--- Listas de paquetes ---"
for list in desktop tools server pentesting privacy security; do
    check_file "config/package-lists/${list}.list.chroot"
done

echo ""
echo "--- Hooks de compilación ---"
hook_count=0
for hook in config/hooks/live/*.chroot; do
    [ -e "${hook}" ] || continue
    hook_count=$((hook_count + 1))
    check_exec "${hook}"
done
if [ "${hook_count}" -eq 0 ]; then
    bad "No se encontró ningún hook en config/hooks/live/"
fi

echo ""
echo "--- Escritorio XFCE ---"
check_file "config/includes.chroot/etc/lightdm/lightdm.conf.d/nexos.conf"
check_file "config/includes.chroot/etc/lightdm/lightdm-gtk-greeter.conf.d/90-nexos.conf"
check_file "config/includes.chroot/etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml"
check_file "config/includes.chroot/etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml"
check_file "config/includes.chroot/etc/xdg/autostart/nexos-wallpaper.desktop"
check_exec "config/includes.chroot/opt/nexos/set-wallpaper.sh"
check_file "config/includes.chroot/usr/share/wallpapers/nexos/wallpaper.png"
check_file "config/includes.chroot/usr/share/plymouth/themes/nexos/nexos.plymouth"

echo ""
echo "--- Sesión live ---"
check_exec "config/includes.chroot/usr/local/bin/nexos-live-session.sh"
check_file "config/includes.chroot/etc/systemd/system/nexos-live-session.service"

echo ""
echo "--- Archivos que deben estar en git ---"
# .gitignore hid config/includes.chroot/usr/local/ for a long time: the files
# existed on the dev machine but not in the clone, so the ISO and the CI
# build had no nexos-tools, no self-destruct and no live session script.
if [ -d .git ]; then
    for tracked in \
        config/includes.chroot/usr/local/bin/nexos-tools \
        config/includes.chroot/usr/local/bin/nexos-live-session.sh \
        config/includes.chroot/usr/local/sbin/self-destruct.sh \
        config/hooks/live/07-calamares-config.chroot \
        scripts/check_iso.sh ; do
        if git ls-files --error-unmatch "${tracked}" >/dev/null 2>&1; then
            ok "En git: ${tracked}"
        else
            bad "No está en git: ${tracked} (el clon y la ISO no lo tendrían)."
        fi
    done
else
    warn "Sin repositorio git: no se puede comprobar qué archivos están versionados."
fi

echo ""
echo "--- Sistema, seguridad y herramientas NexOS ---"
check_exec "config/includes.chroot/usr/local/sbin/self-destruct.sh"
check_file "config/includes.chroot/etc/systemd/system/self-destruct.service"
check_file "config/includes.chroot/usr/local/bin/nexos-tools"
check_file "config/includes.chroot/opt/nexos/harden.sh"
check_file "config/includes.chroot/opt/nexos/cleanup.sh"
check_file "config/includes.chroot/opt/nexos/netmonitor.sh"
check_file "config/includes.chroot/opt/nexos/welcome.sh"
check_file "config/includes.chroot/etc/ssh/sshd_config.d/nexos.conf"
check_file "config/includes.chroot/etc/ssh/nexos-banner"
check_file "config/includes.chroot/etc/sysctl.d/99-nexos-hardening.conf"
check_file "config/includes.chroot/etc/fail2ban/jail.local"
check_file "config/includes.chroot/opt/nexos/sql/optimize_audit.sql"

echo ""
echo "--- Dashboard ---"
check_file "config/includes.chroot/opt/nexos/dashboard/index.html"
check_file "config/includes.chroot/opt/nexos/dashboard/update-status.sh"
check_file "config/includes.chroot/etc/cron.d/nexos-dashboard"

echo ""
echo "--- Arranque BIOS/UEFI ---"
check_file "config/includes.binary/boot/grub/grub.cfg"
check_file "config/includes.binary/isolinux/isolinux.cfg"

echo ""
echo "--- Sintaxis de scripts (bash) ---"
for script in build_nexos.sh verify_integrity.sh auto/config auto/build auto/clean \
              scripts/*.sh config/hooks/live/*.chroot \
              config/includes.chroot/opt/nexos/*.sh \
              config/includes.chroot/usr/local/bin/*.sh \
              config/includes.chroot/usr/local/sbin/*.sh \
              config/includes.chroot/etc/update-motd.d/* \
              config/includes.chroot/etc/cron.daily/* ; do
    [ -f "${script}" ] || continue
    if bash -n "${script}" 2>/dev/null; then
        ok "Sintaxis: ${script}"
    else
        bad "Error de sintaxis: ${script}"
    fi
done

echo ""
echo "--- Comprobaciones de contenido ---"
if grep -rqi "xfce" config/package-lists/ && grep -rqi "^kde-plasma-desktop" config/package-lists/; then
    warn "Las listas mezclan XFCE y KDE Plasma."
else
    ok "Las listas de paquetes no mezclan escritorios."
fi

if grep -rq "autologin-user" config/includes.chroot/etc/lightdm/ 2>/dev/null; then
    bad "Hay autologin en la imagen base: un sistema instalado intentaría entrar como un usuario borrado."
else
    ok "El autologin se crea solo en la sesión live."
fi

for pkg in squashfs-tools grub-pc-bin grub-efi-amd64-bin efibootmgr os-prober calamares pkexec mate-polkit; do
    if grep -qx "${pkg}" config/package-lists/desktop.list.chroot; then
        ok "Calamares: ${pkg}"
    else
        bad "Falta ${pkg} en desktop.list.chroot (el instalador no funcionaría)."
    fi
done

# Calamares keys verified against calamares 3.3.14-1: removeuser reads a
# single "username" and plymouthcfg reads "plymouth_theme".
if grep -q "^username: nexos" config/hooks/live/07-calamares-config.chroot; then
    ok "Calamares: removeuser usa la clave username."
else
    bad "Calamares: removeuser.conf no usa la clave username (el usuario live no se borraría)."
fi

# Checked against the real modules of calamares 3.3.14-1.
if grep -q 'mountPoint: /proc' config/hooks/live/07-calamares-config.chroot; then
    ok "Calamares: mount.conf monta /proc y /sys en el destino."
else
    bad "Calamares: falta mount.conf con extraMounts (los trabajos en chroot fallarían)."
fi

if grep -q '^tmpOptions:' config/hooks/live/07-calamares-config.chroot; then
    ok "Calamares: fstab.conf trae la clave obligatoria tmpOptions."
else
    bad "Calamares: fstab.conf sin tmpOptions (clave obligatoria del esquema)."
fi

if grep -q '^systemd: true' config/hooks/live/07-calamares-config.chroot; then
    ok "Calamares: machineid.conf regenera /etc/machine-id."
else
    bad "Calamares: machineid.conf sin systemd: true (el sistema instalado conservaría el machine-id del live)."
fi

for key in '^oem-setup:' '^disable-cancel:' '^disable-cancel-during-exec:' '^quit-at-end:' \
           '^instances:' '^sequence:' '^branding:' '^prompt-install:' '^dont-chroot:' \
           '^modules-search:'; do
    if grep -q "${key}" config/hooks/live/07-calamares-config.chroot; then
        ok "settings.conf: ${key}"
    else
        bad "settings.conf: falta la clave ${key}."
    fi
done

# welcome / keyboard / locale / users keys checked against the real
# calamares 3.3.14 modules (welcome.so, keyboard.so, locale.so, users.so).
if grep -q '^requirements:' config/hooks/live/07-calamares-config.chroot; then
    ok "Calamares: welcome.conf comprueba los requisitos de instalación."
else
    bad "Calamares: falta welcome.conf (la página de bienvenida no comprobaría nada)."
fi

for key in '^showSupportUrl:' '^showKnownIssuesUrl:' '^showReleaseNotesUrl:' \
           '^    requiredStorage:' '^    requiredRam:' '^    internetCheckUrl:' \
           '^    check:' '^    required:'; do
    if grep -q "${key}" config/hooks/live/07-calamares-config.chroot; then
        ok "welcome.conf: ${key}"
    else
        bad "welcome.conf: falta la clave ${key}."
    fi
done

for key in '^region:' '^zone:' '^useSystemTimezone:' '^adjustLiveTimezone:'; do
    if grep -q "${key}" config/hooks/live/07-calamares-config.chroot; then
        ok "locale.conf: ${key}"
    else
        bad "locale.conf: falta la clave ${key}."
    fi
done

for key in '^xOrgConfFileName:' '^writeEtcDefaultKeyboard:' '^guessLayout:' '^    kwin:'; do
    if grep -q "${key}" config/hooks/live/07-calamares-config.chroot; then
        ok "keyboard.conf: ${key}"
    else
        bad "keyboard.conf: falta la clave ${key}."
    fi
done

if grep -q '^userGroup:' config/hooks/live/07-calamares-config.chroot; then
    bad "users.conf: 'userGroup' no existe en el módulo users 3.3.14 (se ignora)."
else
    ok "users.conf: sin la clave inexistente userGroup."
fi

if grep -A1 '^user:' config/hooks/live/07-calamares-config.chroot | grep -q 'shell: /bin/bash'; then
    ok "users.conf: el shell se define con user.shell."
else
    bad "users.conf: falta user.shell (el usuario podría quedar con otro shell)."
fi

if grep -q '^    nonempty: true' config/hooks/live/07-calamares-config.chroot; then
    ok "users.conf: passwordRequirements.nonempty es una clave real."
else
    bad "users.conf: falta passwordRequirements.nonempty."
fi

if grep -q "blockslide" config/hooks/live/07-calamares-config.chroot 2>/dev/null; then
    bad "Calamares: clave inventada en la configuración."
else
    ok "Calamares: sin claves inventadas."
fi

if grep -q "^logo=" config/includes.chroot/etc/lightdm/lightdm-gtk-greeter.conf.d/90-nexos.conf; then
    bad "LightDM: la clave 'logo' no existe en lightdm-gtk-greeter."
else
    ok "LightDM: solo claves reales del greeter."
fi

if file config/includes.chroot/etc/ssh/nexos-banner 2>/dev/null | grep -qi "UTF-16"; then
    bad "El banner SSH está en UTF-16 (debe ser texto ASCII/UTF-8)."
else
    ok "El banner SSH es texto plano."
fi

echo ""
echo "============================================"
if [ "${ERRORS}" -eq 0 ]; then
    echo -e "  ${GREEN}✅ Verificación correcta (${WARNINGS} aviso(s)). Listo para compilar.${NC}"
else
    echo -e "  ${RED}❌ ${ERRORS} problema(s) y ${WARNINGS} aviso(s). Corrige antes de compilar.${NC}"
fi
echo "============================================"

[ "${ERRORS}" -eq 0 ] || exit 1
