<p align="center">
  <img src="docs/img/banner.png" alt="NexOS Banner" width="100%">
</p>

# <p align="center">🚀 NexOS</p>

<p align="center">
  <strong>Distribución basada en Debian 13 (Trixie) para pentesting, servidores y aprendizaje.</strong>
  <br>
  <em>Arranque híbrido: BIOS/Legacy y UEFI.</em>
</p>

<p align="center">
  <a href="https://github.com/jpscalero/NexOS/actions/workflows/build_nexos.yml"><img src="https://github.com/jpscalero/NexOS/actions/workflows/build_nexos.yml/badge.svg" alt="Build Status"></a>
  <a href="https://www.gnu.org/licenses/gpl-3.0"><img src="https://img.shields.io/badge/License-GPLv3-blue.svg" alt="License: GPL v3"></a>
  <a href="https://github.com/jpscalero/NexOS/releases"><img src="https://img.shields.io/github/v/release/jpscalero/NexOS" alt="Release"></a>
  <a href="https://www.debian.org/releases/trixie/"><img src="https://img.shields.io/badge/Debian-13--Trixie-red.svg" alt="Debian Version"></a>
</p>

---

## 🌟 ¿Por qué NexOS?

NexOS parte de **Debian 13 (Trixie)** y añade un escritorio **XFCE** ligero
con identidad propia, herramientas de seguridad listas para usar y un
instalador gráfico (Calamares) para pasar del live al disco.

---

## ✨ Características

| 🛡️ Seguridad | 🌐 Servidores | 💻 Escritorio | 🤖 Automatización |
| :--- | :--- | :--- | :--- |
| **Nmap**, **Wireshark**, **Hashcat**, **Impacket** y más. | **Nginx**, **MariaDB**, **PostgreSQL**, **Docker**, **SSH**. | **XFCE**, LightDM, tema y Plymouth NexOS. | ISO automática con **GitHub Actions** y **GitLab CI**. |

---

## 📂 Documentación

- [Guía de compilación](docs/BUILD_GUIDE.md)
- [Herramientas incluidas y opcionales](docs/TOOLS_LIST.md)
- [Arquitectura](docs/ARCHITECTURE.md)
- [Registro de cambios](CHANGELOG.md)

---

## 🛠️ Inicio rápido

### 1. Obtener la ISO

- **GitHub Actions (recomendado):** descarga el artefacto `NexOS-ISO` o la
  versión de **[Releases](https://github.com/jpscalero/NexOS/releases)**.
- **Compilación propia:** `sudo ./scripts/setup_host.sh && sudo ./build_nexos.sh`
  en Debian 12/13 o en el contenedor `debian:trixie`. Windows no puede
  compilarla; usa Docker, WSL2 o la GitHub Action.

### 2. Credenciales por defecto (sesión live)

| Usuario | Contraseña | Hostname |
| :--- | :--- | :--- |
| `nexos` | `live` | `nexos` |

El live entra solo (autologin) y tiene `sudo` sin contraseña, así que no hace
falta escribir la contraseña. Si la pides con `passwd`, la clave del usuario
live es `live` (la fija live-config). El login de `root` está bloqueado. El
autologin existe **solo** en el live: un sistema instalado muestra la pantalla
de login normal. La ISO arranca también con **Secure Boot** activado.

### 3. Después de instalar

```bash
sudo nexos-harden     # asistente: SSH, firewall, servicios, Lynis
sudo nexos-tools      # herramientas opcionales (Metasploit, Ghidra, SecLists…)
sudo nexos-clean      # limpieza y privacidad
sudo nexos-netmon     # monitor de red
```

---

## 🚀 Hoja de ruta

- [ ] Soporte ARM64 (Raspberry Pi).
- [ ] Aplicación de bienvenida gráfica.
- [ ] Repositorio propio de paquetes `.deb`.

Ver **[ROADMAP.md](ROADMAP.md)**.

---

## 🤝 Comunidad

- 🐞 **¿Encontraste un error?** Abre un [Bug Report](https://github.com/jpscalero/NexOS/issues/new?template=bug_report.md).
- 💡 **¿Tienes una idea?** Envía una [Feature Request](https://github.com/jpscalero/NexOS/issues/new?template=feature_request.md).
- 🛡️ **Seguridad:** lee la [Política de Seguridad](SECURITY.md).
- 📜 **Conducta:** revisa el [Código de Conducta](CODE_OF_CONDUCT.md).

---

<p align="center">
  Hecho con ❤️ por la comunidad de NexOS.
  <br>
  <img src="docs/img/logo.png" alt="NexOS Logo" width="100">
</p>
