#!/bin/bash
# ============================================================
#  NexOS — Welcome message (first login of each user)
#  /opt/nexos/welcome.sh
# ============================================================

FLAG="$HOME/.config/nexos-welcomed"
[ -f "${FLAG}" ] && exit 0

MESSAGE="¡Bienvenido a NexOS 1.0 (Vanguard)!
Un sistema basado en Debian 13 (Trixie).

🔒 Seguridad activa
  • Firewall UFW (deny incoming, puertos 2222, 80 y 443)
  • Fail2ban (protección anti-fuerza bruta)
  • AppArmor (control de acceso obligatorio)
  • ClamAV (escaneo diario) y AIDE (integridad de archivos)
  • Kernel endurecido con sysctl

🕵️ Privacidad disponible
  • dnscrypt-proxy, Tor, I2P y proxychains4
  • MAC aleatoria en cada conexión WiFi
  • Firefox con anti-rastreo y HTTPS obligatorio
  • Firejail y KeePassXC

🖥️ Servidores (parados por defecto)
  • SSH, Nginx, Apache, Docker, PostgreSQL, Redis, MariaDB
  • Actívalos con: sudo nexos-harden

🛠️ Comandos
  • nexos-harden  Asistente de seguridad
  • nexos-clean   Limpieza y privacidad
  • nexos-netmon  Monitor de red
  • nexos-tools   Metasploit, Ghidra, SecLists y más

⚡ Pentesting incluido: Nmap, Wireshark, Hashcat, Hydra,
   SQLMap, Aircrack-ng, Bettercap, Impacket…

📊 Auditoría: sudo lynis audit system"

if command -v zenity >/dev/null 2>&1; then
    zenity --info --title="NexOS" --width=560 --text="${MESSAGE}" 2>/dev/null
elif command -v xmessage >/dev/null 2>&1; then
    xmessage -center "${MESSAGE}" 2>/dev/null
fi

mkdir -p "$(dirname "${FLAG}")"
touch "${FLAG}"
