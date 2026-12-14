# NexOS — Herramientas incluidas y opcionales

NexOS solo empaqueta herramientas que existen en el archivo de Debian 13
(Trixie). Las herramientas que no están en Debian se instalan a demanda.

## Incluidas en la ISO

| Área | Herramientas |
| :--- | :--- |
| Red | `nmap`, `masscan`, `wireshark`, `tshark`, `tcpdump`, `netcat`, `hping3`, `netdiscover`, `ettercap-text-only`, `arpwatch`, `bettercap`, `dsniff`, `sshuttle` |
| Contraseñas | `john`, `hashcat`, `hydra`, `medusa`, `crunch`, `cewl` |
| Web | `sqlmap`, `nikto`, `dirb`, `gobuster`, `ffuf`, `wfuzz`, `whatweb`, `wafw00f`, `testssl.sh`, `sslscan` |
| Wi-Fi | `aircrack-ng`, `reaver`, `bully`, `pixiewps`, `wifite` |
| Forense | `foremost`, `scalpel`, `binwalk`, `testdisk`, `sleuthkit`, `dc3dd`, `autopsy`, `yara` |
| Enumeración | `smbclient`, `smbmap`, `nbtscan`, `onesixtyone`, `snmp`, `dnsrecon`, `dnsenum`, `recon-ng` |
| Explotación | `python3-impacket` |
| Auditoría | `lynis`, `aide`, `rkhunter`, `chkrootkit`, `clamav`, `debsecan`, `checksecurity` |
| Privacidad | `dnscrypt-proxy`, `tor`, `i2pd`, `obfs4proxy`, `wireguard-tools`, `macchanger`, `mat2`, `firejail`, `keepassxc`, `proxychains4` |

`nikto` está en la sección `non-free`, que `auto/config` ya habilita.

## Opcionales (no están en Debian 13)

Instálalas con:

```bash
sudo nexos-tools            # menú interactivo
sudo nexos-tools seclists    # una herramienta concreta
```

| Herramienta | Motivo | Método |
| :--- | :--- | :--- |
| `metasploit` | Solo en el repositorio de Kali y el instalador de Rapid7 (no soporta Trixie) | Instalador oficial de Rapid7; si falla, usa Docker o la VM oficial |
| `seclists`, `rockyou` | No empaquetadas en Debian | Descarga desde GitHub |
| `ghidra` | No empaquetada en Debian | Descarga desde GitHub (necesita Java) |
| `wpscan` | Gema de Ruby sin paquete Debian | `gem install wpscan` |
| `theHarvester` | Retirada de Debian | `pipx install theHarvester` |
| `enum4linux-ng` | No empaquetada en Debian | `pipx install enum4linux-ng` |
| `volatility3` | No empaquetada en Debian | `pipx install volatility3` |
| `radare2` | Retirada de Trixie | Compila desde el código fuente oficial |

## Notas

- **Wordlists locales:** `/usr/share/wordlists/` contiene enlaces a las listas de
  `dirb` y `john`. Funcionan sin conexión.
- **SSH:** puerto `2222`, sin login de root. El servicio está desactivado hasta que
  ejecutes `sudo nexos-harden`.
- **Servicios de servidor:** nginx, apache2, docker, mariadb, postgresql, redis,
  rabbitmq y bind9 están instalados pero parados.
- **Firewall:** UFW con política `deny incoming` y los puertos 2222, 80 y 443 abiertos.
