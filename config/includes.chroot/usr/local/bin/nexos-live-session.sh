#!/bin/bash
# ============================================================
#  NexOS — live session setup (runs only on the live system)
#  LightDM autologin is created at boot, not baked into the image,
#  so an installed system never tries to log in a user that the
#  installer removed.
#
#  Debian's /etc/pam.d/lightdm-autologin allows the login without a
#  password for any non-root user, so no extra group is needed.
# ============================================================
set -u

[ -d /run/live ] || exit 0

NEXOS_USER="nexos"

mkdir -p /etc/lightdm/lightdm.conf.d
cat > /etc/lightdm/lightdm.conf.d/90-nexos-live-autologin.conf <<EOF
[Seat:*]
autologin-user=${NEXOS_USER}
autologin-user-timeout=0
autologin-session=xfce
user-session=xfce
EOF

# Let the live user own the session files before the greeter starts
if [ -d "/home/${NEXOS_USER}" ]; then
    chown -R "${NEXOS_USER}:${NEXOS_USER}" "/home/${NEXOS_USER}" 2>/dev/null || true
fi

exit 0
