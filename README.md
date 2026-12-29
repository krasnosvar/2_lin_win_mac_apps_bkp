# 🛡️ Offline App & OS Backup - "Doomsday" Kit

> **One script, four platforms, complete offline recovery.**
>
> Automated download of **720 app installers, Helm plugins, JDBC drivers &
> APKs** (Linux, macOS, Windows, Android), **269 Fedora repo packages** with all
> dependencies, **39 bootable Desktop, Server, CoreOS, Special & Rescue ISOs**
> (`amd64` + `arm64`), **27 VSCode extensions**, **60 exact-pinned multi-arch
> Docker images** (`amd64` + `arm64`, 120 `.tar` archives), **12 offline maps**
> (Georgia + Moscow/MO), **14 local AI model files** (GGUF + ONNX), **42 Python
> packages**, and **18 Go tools**.
>
> 📖 **See [CATALOG.md](CATALOG.md) for the complete offline manual describing
> every app, AI model, Android tool, map, ISO, and Docker service.**

---

## 📦 What's Inside

| Category | Count | Description |
|---|---|---|
| **App installers** | 720 entries | 199 tools across Lin, Mac, Win, Android |
| **Fedora repo** | 269 packages | Full dep tree + `repodata` local DNF mirror |
| **Ubuntu/Debian** | 37 packages | Optional, network/remote diagnostics focus |
| **Boot/server ISOs** | 39 images | Desktop, Server, CoreOS, Special, Rescue |
| **VSCode plugins** | 27 .vsix | Python, Go, C++, Rust, K8s, Terraform, AI |
| **Docker images** | 60 x 2 arch | Exact pinned versions (`amd64` + `arm64`) |
| **Offline maps** | 12 archives | Georgia + Moscow/MO (OsmAnd, OMaps, PBF) |
| **Local AI models** | 14 files | Qwen4, Gemma4, Coder, RAG, STT, Piper TTS |
| **Python packages** | 42 wheels | Web, ML, DevOps, Aider, Argos Translate |
| **Go tools** | 18 binaries | `dlv`, `gopls`, `golangci-lint`, `staticcheck` |

### App Categories

| Group | Apps | Examples |
|---|---|---|
| 🌐 Browsers | 32 | Chrome, Brave, Firefox, Vivaldi, Tor, Opera, Floorp |
| ☸️ Kubernetes | 84 | K3s, kind, minikube, talosctl, kubectl, ArgoCD, Flux |
| 🧩 Helm Plugins | 22 | diff, secrets, unittest, cm-push, helm-s3, helm-git |
| 🏗️ IaC | 29 | Terraform, OpenTofu, Terragrunt, TFLint, Packer, Pulumi |
| ☁️ Cloud CLIs | 15 | AWS CLI v2, Google Cloud CLI, rclone |
| 💬 Communications | 21 | Telegram, Slack, Zoom, Discord, Thunderbird |
| 🔒 Security | 47 | KeePassXC, Bitwarden, VeraCrypt, Vault, step, mkcert |
| 🌐 Network | 26 | Postman, Insomnia, HTTPie, Wireshark, Nmap, v2rayN |
| 🖥️ Remote Access | 24 | RustDesk, Tabby, PuTTY, WinSCP, Termius, TigerVNC |
| 🗄️ Database | 14 | DBeaver + 5 offline JDBC `.jar` drivers, SQLiteBrowser |
| 📐 CAD / 3D | 24 | FreeCAD, OrcaSlicer, LibreCAD, SweetHome3D, KiCad |
| 🗺️ GIS / Maps | 4 | QGIS, GPXSee, JOSM (+ QMapShack/Viking in Fedora RPMs) |
| 💻 Dev / IDEs | 31 | VSCode, VSCodium, Zed, PyCharm, IntelliJ, ImHex, Git |
| 🤖 Offline & AI | 80 | LM Studio, llama.cpp, Ollama, Hermes, AGY, Claude |
| 🔤 Languages | 30 | Python, uv, Go, Node.js, Rust, Java (Temurin 8/21) |
| 📦 Containers | 38 | Docker, Podman, nerdctl-full, Trivy, dive, lazydocker |
| 🎬 Media | 45 | OBS, Kdenlive, GIMP 3, Krita, Blender, FFmpeg, yt-dlp |
| 📝 Office & Text | 49 | LibreOffice, OnlyOffice, Obsidian, Helix, Sublime |
| 🔧 Utilities | 42 | LocalSend, Syncthing, Etcher, draw.io, 7-Zip, scrcpy |
| 🔌 Arduino | 12 | Arduino IDE/CLI, MicroPython Lab |
| 🖥️ Virtualization | 11 | VirtualBox, Vagrant |
| 📱 Mobile (APK) | 35 | OsmAnd~, Exclave, Amnezia, Shizuku, Aegis, Briar |
| 🗂️ Russian (`ru`) | 5 | Isolated `yc` CLI, `2gis` APK (+ `ru/mobile-pulled`) |

---

## 🚀 Quick Start

### Linux / macOS

```bash
git clone https://github.com/krasnosvar/2_lin_win_mac_apps_bkp.git
cd 2_lin_win_mac_apps_bkp

# dry-run - see what will be downloaded
./scripts/backup.sh --list

# download only Android phone APKs
./scripts/backup.sh --os android --no-iso --no-fedora-repo \
  --no-vscode --no-docker --no-python --no-golang

# full download (add --fedora-installed to also mirror all host user RPMs)
sudo ./scripts/backup.sh
```

### Windows (PowerShell)

```powershell
git clone https://github.com/krasnosvar/2_lin_win_mac_apps_bkp.git
cd 2_lin_win_mac_apps_bkp

# dry-run
powershell -ExecutionPolicy Bypass -File .\scripts\backup.ps1 -List

# download Windows installers
powershell -ExecutionPolicy Bypass -File .\scripts\backup.ps1 -InstallersOnly

# download Android APKs on Windows
powershell -ExecutionPolicy Bypass -File .\scripts\backup.ps1 -Os android
```

### Home dir configs (Linux)

```bash
# from the repository root -> ~/homedir_configs_bkp-DD-MM-YYYY.zip
./scripts/homedir_configs_bkp.sh
./scripts/homedir_configs_bkp.sh --list          # show what will be archived
./scripts/homedir_configs_bkp.sh --no-etc        # skip /etc
./scripts/homedir_configs_bkp.sh --with-secrets  # ssh/gpg/aws/kube/docker/AI
```

---

## ⚙️ CLI Options

### backup.sh (Linux / macOS)

| Flag | Description |
|---|---|
| `--list` | Dry-run: show what would be downloaded |
| `--out DIR` | Write all downloads and temp caches into `DIR` |
| `--portable` | Include all formats (`--all-formats` alias) |
| `--os <os>` | Target `linux`, `macos`, `windows`, or `android` |
| `--arch <arch>` | Target `x64` or `arm64` |
| `--no-apps` | Skip app installer downloads |
| `--no-iso` | Skip ISO image downloads |
| `--only-iso` | Download ISOs only |
| `--no-fedora-repo` | Skip Fedora repo package mirroring (`--no-repo`) |
| `--fedora-releasever N` | Override Fedora version (default: 44) |
| `--fedora-installed` | Also mirror all `--userinstalled` RPMs on this host |
| `--fedora-list FILE` | Use external Fedora package list |
| `--with-ubuntu-repo` | Enable Ubuntu/Debian package mirror (off by default) |
| `--ubuntu-list FILE` | Use external Ubuntu package list |
| `--no-vscode` | Skip VSCode extension downloads |
| `--no-docker` | Skip Docker image tar backups |
| `--no-python` | Skip Python wheel downloads |
| `--no-golang` | Skip Go tool binary builds |
| `--no-maps` | Skip offline map downloads (Georgia + Moscow/MO) |
| `--no-ai-models` | Skip local GGUF/ONNX AI model downloads |

### backup.ps1 (Windows)

| Flag | Description |
|---|---|
| `-List` | Dry-run |
| `-Os windows\|android` | Target OS (default: `windows`) |
| `-Arch x64\|arm64` | Target architecture |
| `-InstallersOnly` | Only native installers (MSI/EXE/APK/etc.) |

---

## 📖 Offline Installation & Documentation Manual (Zero Internet)

Everything below assumes **zero internet access** and that this folder sits on
an external drive mounted at `/mnt/usb/bkp` (adjust paths as needed).

### 1. Verify Checksums Before Installing

```bash
# Verify a single downloaded file
cd backup/apps/k8s/helm/linux-x64 && sha256sum -c *.sha256

# Verify the entire Fedora RPM mirror
cd backup/repo-packages/fedora-44-x86_64 && sha256sum -c SHA256SUMS
```

### 2. Fedora RPM Mirror & Standalone `.rpm` Packages

Always pass `--disablerepo='*'` offline so `dnf` never hangs trying to reach
online mirrors.

```bash
# Option A: install specific RPMs directly from the folder
cd backup/repo-packages/fedora-44-x86_64
sudo dnf install --disablerepo='*' --nogpgcheck ./htop-*.rpm ./tmux-*.rpm

# Option B (recommended): index the folder into a local offline DNF repo
# (install createrepo_c from the same folder first if not on the system)
sudo dnf install --disablerepo='*' --nogpgcheck ./createrepo_c-*.rpm \
  ./createrepo_c-libs-*.rpm
createrepo_c /mnt/usb/bkp/backup/repo-packages/fedora-44-x86_64

sudo tee /etc/yum.repos.d/offline-local.repo >/dev/null <<'EOF'
[offline-local]
name=Offline Local Fedora Backup
baseurl=file:///mnt/usb/bkp/backup/repo-packages/fedora-44-x86_64
enabled=0
gpgcheck=0
EOF

# Now install ANY backed-up package with automatic dependency resolution:
sudo dnf --disablerepo='*' --enablerepo=offline-local install \
  git neovim tmux wireshark virt-manager podman android-tools

# Or without editing /etc/yum.repos.d (once repodata/ exists in the folder):
sudo dnf --disablerepo='*' \
  --repofrompath=offline,/mnt/usb/bkp/backup/repo-packages/fedora-44-x86_64 \
  --enablerepo=offline --nogpgcheck install git neovim ./any-vendor-app.rpm
```

**Standalone vendor `.rpm` & LibreOffice `.rpm.tar.gz`:**

```bash
# Single vendor RPM (Chrome, Brave, VSCode, DBeaver, VeraCrypt, v2rayN, etc.)
sudo dnf install --disablerepo='*' --nogpgcheck \
  backup/apps/browsers/google-chrome/linux-x64/*.rpm

# LibreOffice RPM bundle (.rpm.tar.gz)
mkdir -p /tmp/lo && tar -xzf \
  backup/apps/office/libreoffice/linux-x64/*_rpm.tar.gz -C /tmp/lo
sudo dnf install --disablerepo='*' --nogpgcheck /tmp/lo/LibreOffice_*/RPMS/*.rpm
```

### 3. Installing `.tar.gz`, `.tgz`, `.tar.xz`, and `.zip` on Fedora / Linux

Always inspect archive layout **before** extracting so files do not spill into
your current folder:

```bash
tar -tf archive.tar.gz | head -n 25     # works for .tar.gz, .tgz, .tar.xz
unzip -l archive.zip | head -n 25       # for .zip
```

Archives in `backup/apps/` fall into three patterns:

**Pattern A - Single CLI binary inside archive** (`helm`, `helmfile`,
`kustomize`, `k9s`, `istioctl`, `terragrunt`, `age`, `arduino-cli`, `uv`,
`terraform`, `packer`, `opentofu`, `tflint`, `7zip`):

```bash
mkdir -p /tmp/unpack
tar -xf backup/apps/k8s/k9s/linux-x64/k9s_Linux_amd64.tar.gz -C /tmp/unpack
# or: unzip backup/apps/iac/terraform/linux-x64/terraform_*.zip -d /tmp/pkg

# install binary with rwxr-xr-x permissions into /usr/local/bin
sudo install -m 0755 /tmp/unpack/k9s /usr/local/bin/k9s
rm -rf /tmp/unpack
```

> Note: `helm-*.tar.gz` unpacks into `linux-amd64/helm`, and `uv-*.tar.gz`
> unpacks into `uv-x86_64-unknown-linux-gnu/{uv,uvx}` - copy those binaries to
> `/usr/local/bin/`.

**Pattern B - Self-contained app directory or toolchain** (`firefox`, `floorp`,
`telegram`, `blender`, `pycharm-community`, `intellij-community`, `zed`,
`neovim`, `postman`, `scrcpy`, `golang`, `nodejs`, `openjdk-temurin`):

```bash
# Example 1: Go / Node.js / Neovim / JDK into /opt (or /usr/local)
sudo rm -rf /usr/local/go
sudo tar -C /usr/local -xzf \
  backup/apps/languages/golang/linux-x64/go*.linux-amd64.tar.gz
echo 'export PATH="/usr/local/go/bin:$PATH"' >> ~/.bashrc

# Example 2: GUI app (.tar.xz / .tar.gz) into /opt/<app> + symlink
sudo mkdir -p /opt/blender
sudo tar -xf backup/apps/media/blender/linux-x64/blender-*.tar.xz \
  --strip-components=1 -C /opt/blender
sudo ln -sf /opt/blender/blender /usr/local/bin/blender
```

To make an `/opt/<app>` GUI app appear in the Fedora desktop launcher, create
`~/.local/share/applications/<app>.desktop`:

```ini
[Desktop Entry]
Type=Application
Name=Blender
Exec=/opt/blender/blender
Icon=/opt/blender/blender.svg
Categories=Graphics;
Terminal=false
```

**Pattern C - Archive with its own installer / daemon binaries:**

```bash
# AWS CLI v2 (.zip)
unzip backup/apps/cloud/awscli/linux-x64/awscli-exe-linux-x86_64.zip -d /tmp
sudo /tmp/aws/install

# Static Docker Engine (.tgz) when RPM is not used
tar -xzf backup/apps/containers/docker-engine/linux-x64/docker-*.tgz -C /tmp
sudo cp /tmp/docker/* /usr/local/bin/
```

### 4. Running & Installing `.AppImage` on Fedora / Linux

(`Obsidian`, `KeePassXC`, `FreeCAD`, `OpenSCAD`, `Arduino IDE`, `Shotcut`,
`Audacity`, `OpenShot`, `CopyQ`, `Cursor`, `HTTPie`)

```bash
mkdir -p ~/Applications
cp backup/apps/security/keepassxc/linux-x64/KeePassXC-*.AppImage ~/Applications/
chmod +x ~/Applications/KeePassXC-*.AppImage
~/Applications/KeePassXC-*.AppImage
```

**Troubleshooting offline on Fedora (`dlopen(): error loading libfuse.so.2`):**
AppImages use FUSE 2, while clean Fedora ships FUSE 3 by default. Fix it in
either of two ways without internet:

```bash
# Way 1: install fuse-libs from the backed-up Fedora RPM mirror
sudo dnf install --disablerepo='*' --nogpgcheck \
  backup/repo-packages/fedora-44-x86_64/fuse-libs-*.rpm

# Way 2: run or unpack ANY AppImage with zero FUSE installed at all
~/Applications/KeePassXC-*.AppImage --appimage-extract-and-run

# Or extract permanently into /opt:
cd /tmp && ~/Applications/KeePassXC-*.AppImage --appimage-extract
sudo mv /tmp/squashfs-root /opt/keepassxc
sudo ln -sf /opt/keepassxc/AppRun /usr/local/bin/keepassxc
```

### 5. Raw `.bin` Executables and `.run` Installers

```bash
# Raw binaries (kubectl, k3s, docker-compose, kops, sops, rustup-init)
sudo install -m 0755 \
  backup/apps/k8s/kubectl/linux-x64/kubectl /usr/local/bin/kubectl

# Air-gapped K3s Kubernetes cluster (zero internet, amd64 or arm64)
sudo install -m 0755 backup/apps/k8s/k3s/linux-x64/k3s /usr/local/bin/k3s
sudo mkdir -p /var/lib/rancher/k3s/agent/images
sudo cp backup/apps/k8s/k3s-airgap-images/linux-x64/*.tar.zst \
  /var/lib/rancher/k3s/agent/images/
# Start single-node offline Kubernetes server:  sudo k3s server &

# Offline Helm plugins (extract into ~/.local/share/helm/plugins/)
mkdir -p ~/.local/share/helm/plugins
for p in backup/apps/helm-plugins/*/linux-x64/*; do
  [[ "$p" == *.sha256 ]] && continue
  tar -xf "$p" -C ~/.local/share/helm/plugins/
done

# Generic Linux .run installer (VirtualBox)
chmod +x backup/apps/virtualization/virtualbox/linux-x64/VirtualBox-*.run
sudo backup/apps/virtualization/virtualbox/linux-x64/VirtualBox-*.run
```

### 6. Ubuntu/Debian, VSCode, Docker, Python, Go, Phone APKs & Configs

```bash
# Ubuntu / Debian .deb cache or standalone .deb
sudo dpkg -i backup/repo-packages/ubuntu-*/*.deb
sudo dpkg -i backup/apps/office/obsidian/linux-x64/obsidian_*.deb

# VSCode / VSCodium / Cursor offline .vsix extensions
for f in backup/vscode-extensions/*.vsix; do
  code --install-extension "$f"     # or: codium / cursor
done

# Docker / Podman offline images (.tar - pick amd64 or arm64 for the host!)
for f in backup/docker-images/amd64/*.tar; do
  docker load -i "$f"               # or: podman load -i "$f"
done

# Python packages offline (into a virtualenv, zero PyPI access)
python3 -m venv .venv && source .venv/bin/activate
pip install --no-index --find-links backup/python-packages/ fastapi pytest

# Pre-compiled Go tools
mkdir -p ~/go/bin
cp backup/golang-packages/* ~/go/bin/ && chmod +x ~/go/bin/*

# Android APKs: copy to phone via USB/OTG or install from PC via adb
adb devices
adb install -r backup/apps/mobile/osmand/android-arm64/*.apk

# Write a bootable ISO to USB (/dev/sdX - check lsblk twice, erases target!)
sudo dd if=backup/iso/fedora-workstation/*.iso of=/dev/sdX bs=4M \
  status=progress oflag=sync

# Or install multi-boot Ventoy onto USB, then just copy any .iso files onto it
tar -xzf backup/iso/ventoy-linux/ventoy-*-linux.tar.gz -C /tmp
sudo /tmp/ventoy-*/Ventoy2Disk.sh -i /dev/sdX

# Restore $HOME and /etc configs from homedir_configs_bkp-DD-MM-YYYY.zip
unzip -d "$HOME" ~/homedir_configs_bkp-*.zip -x 'etc/*'
sudo unzip -d / ~/homedir_configs_bkp-*.zip 'etc/*'
```

---

## 📚 How to Read Documentation Offline (Zero Internet)

When there is no internet, Linux packages carry extensive built-in manuals,
config references, and example files on disk.

### 1. Discover Docs & Configs Shipped Inside Any Package

```bash
# List ONLY documentation files installed by an RPM package:
rpm -qd openssh-server
rpm -qd nginx

# List ONLY configuration files belonging to an installed RPM package:
rpm -qc openssh-server

# List ALL files installed by an RPM package:
rpm -ql wireguard-tools

# Inspect an UNINSTALLED .rpm file directly inside backup/repo-packages/:
rpm -qpi backup/repo-packages/fedora-44-x86_64/dnsmasq-*.rpm   # summary
rpm -qpd backup/repo-packages/fedora-44-x86_64/dnsmasq-*.rpm   # doc file list
rpm -qpl backup/repo-packages/fedora-44-x86_64/dnsmasq-*.rpm   # all files

# Extract docs from an uninstalled .rpm into /tmp without installing it:
mkdir -p /tmp/rpmdocs && cd /tmp/rpmdocs
rpm2cpio /mnt/usb/.../dnsmasq-*.rpm | cpio -idmv './usr/share/doc/*' \
  './usr/share/man/*'

# Debian / Ubuntu equivalents:
dpkg -L openssh-server                 # installed package files
dpkg-deb -c ./package.deb              # uninstalled .deb contents
```

### 2. `man` Pages (Commands, Config Formats, System Daemons)

```bash
man tar                                # section 1: user command manual
man 5 fstab                            # section 5: config file syntax!
man 5 sshd_config                      # full sshd_config option reference
man 5 systemd.service                  # all systemd unit directives
man 8 cryptsetup                       # section 8: root/admin utilities

# Don't remember the exact command name? Search all offline man pages:
sudo mandb                             # rebuild local search index once
apropos partition                      # same as: man -k partition
man -f crontab                         # show which sections exist (1 and 5)

# Read a raw man page file unpacked from a .tar.gz or .rpm without installing:
man -l /tmp/rpmdocs/usr/share/man/man8/dnsmasq.8.gz
```

Inside `man` / `less`: `/` searches forward, `?` backward, `n` next match, `N`
previous match, `g` top, `G` bottom, `q` quit.

### 3. `/usr/share/doc/` & GNU `info` Full Manuals

```bash
# Package READMEs, changelogs, HTML manuals, and working example configs:
ls -la /usr/share/doc/
less /usr/share/doc/dnsmasq/dnsmasq.conf.example
zless /usr/share/doc/<pkg>/README.gz   # zless reads compressed .gz docs

# GNU tools (bash, tar, coreutils, find, grep, sed, gawk, make, gcc) keep their
# complete multi-chapter books in `info`, which has far more detail than `man`:
pinfo tar                              # hypertext reader (or: info tar)
info bash
```

### 4. Built-in Tool, DevOps & Language Offline Docs

```bash
# Subcommand help (works for almost every CLI binary in backup/apps/)
kubectl --help
kubectl create deployment --help
helm install --help
terraform plan -help

# Git carries its entire manual offline:
git help -a                            # list all git commands
git help rebase                        # full offline manual with examples
git help everyday                      # common workflows guide

# Ansible carries full offline docs + YAML snippets for every installed module:
ansible-doc -l                         # list all modules
ansible-doc ansible.builtin.copy       # parameters + copy-paste examples
ansible-doc -s ansible.builtin.systemd # generate a ready task snippet

# Python offline documentation for stdlib and any installed wheel:
pydoc3 json
pydoc3 fastapi
pydoc3 -p 8080                         # starts local doc web server on :8080!

# Go offline documentation for stdlib and cached modules:
go doc net/http
go doc net/http.ListenAndServe
```

---

## 📁 Repository Structure

```
2_lin_win_mac_apps_bkp/
├── README.md                  # this file + offline installation manual
├── CATALOG.md                 # full catalog: what every app, model & ISO does
├── apps.tsv                   # 720 app entries - the main download manifest
├── scripts/
│   ├── backup.sh              # Linux/macOS unified downloader
│   ├── backup.ps1             # Windows PowerShell downloader
│   ├── adb_pull_phone_apps.sh # USB ADB puller (isolates Russian apps to ru/)
│   └── homedir_configs_bkp.sh # zip $HOME and /etc configs
└── backup/                    # .gitignored - downloaded payload
    ├── apps/                  #   installers by group/app/os-arch/ (incl. ru/)
    ├── repo-packages/         #   Fedora/Ubuntu RPM/DEB caches + repodata
    │   └── fedora-44-x86_64/  #     full dependency tree
    ├── iso/                   #   Desktop, Server, CoreOS, Special, Rescue ISOs
    ├── vscode-extensions/     #   .vsix plugins for offline IDE setup
    ├── docker-images/         #   amd64/ & arm64/ exact-pinned .tar images
    ├── maps/                  #   OsmAnd, Organic Maps & Geofabrik map files
    ├── ai-models/             #   GGUF & ONNX weights (LLM, RAG, STT, TTS)
    ├── python-packages/       #   pip wheel/sdist cache
    └── golang-packages/       #   compiled Go CLI binaries
```

---

## 🔧 Manifest Format (`apps.tsv`)

Tab-separated, one row per downloadable file:

```
group    app    os    arch    ext    source
```

**Source types:**

| Prefix | Description | Example |
|---|---|---|
| `https://...` | Direct URL | `https://dl.google.com/...` |
| `gh:owner/repo:REGEX` | GitHub release asset | `gh:brave/brave-browser:...` |
| `ghtag:owner/repo:URL` | Tag in URL template | `ghtag:helm/helm:https://...` |
| `dir:BASE\|SEG\|FILE` | Newest dir index match | `dir:https://go.dev/dl/...` |
| `page:URL\|REGEX` | First match on page | `page:https://f-droid.org/...` |

---

## 💿 ISO Images (39 images - `amd64` + `arm64`)

Auto-downloaded by `backup.sh` (Desktop Linux restricted to full Fedora &
Ubuntu editions; Debian is included strictly as Server DVD/netinst):

| Image | Arch | Purpose |
|---|---|---|
| **Fedora Workstation Live** | amd64, arm64 | Full GNOME desktop Linux |
| **Fedora KDE Desktop Live** | amd64, arm64 | Full KDE Plasma desktop Linux |
| **Ubuntu Desktop 26.04 LTS** | amd64, arm64 | Full Ubuntu LTS desktop |
| **Kali Linux Installer** | amd64, arm64 | Full offline security distro |
| **Proxmox VE** | amd64, arm64 | Bare-metal virtualization OS |
| **TrueNAS SCALE** | amd64 | ZFS storage & NAS appliance OS |
| **Talos Linux** | amd64, arm64 | Immutable Kubernetes server OS |
| **OpenWrt EFI** | amd64, arm64 | Router & firewall OS image |
| **Debian Server DVD/netinst** | amd64, arm64 | Offline Debian Server install |
| **Ubuntu Server 26.04 LTS** | amd64, arm64 | Ubuntu LTS live-server |
| **Fedora Server 44 DVD** | amd64, arm64 | Full offline Fedora Server |
| **Fedora CoreOS Live** | amd64, arm64 | Immutable container/Docker OS |
| **Rocky Linux 10 Minimal** | amd64, arm64 | Enterprise RHEL-compatible OS |
| **Alpine Linux Standard** | amd64, arm64 | Lightweight Docker host & CLI |
| **Fedora Rescue / Netinst** | arm64 | Linux rescue & chroot for ARM |
| **Hiren's BootCD PE** | amd64 | Windows PE rescue & diagnostics |
| **Rescuezilla / Redo Rescue** | amd64 | GUI disk backup, restore, clone |
| **GParted / Clonezilla Live** | amd64 | Partitioning & disk imaging |
| **SystemRescue / UBCD** | amd64 | Linux & BIOS rescue toolkits |
| **Ventoy (Linux + Windows)** | amd64, arm64 | Multi-boot USB creator |

### ⚠️ Manual Download Required

These ISOs cannot be scripted (session-bound links / personal cloud):

| Image | URL |
|---|---|
| Windows 11 | https://www.microsoft.com/software-download/windows11 |
| Sergei Strelec's WinPE | https://sergeistrelec.name/ |

Save manually into `backup/iso/windows11/` and `backup/iso/strelec-winpe/`.

---

## ✅ Offline Readiness Checklist (Manual & Extra Data)

Use this checklist to close remaining offline gaps that depend on your hardware,
personal phones, or large data archives:

### 1. Local AI Models (`backup/ai-models/` - one compact model per role)

`./scripts/backup.sh` automatically downloads these 14 `.gguf` / `.onnx` files
(pass `--no-ai-models` to skip) so `llama.cpp`, `lmstudio`, `ollama`, and `jan`
work with zero internet:

- [ ] **Flagship All-in-One (Chat + Reasoning + Vision, 64 GB RAM):**
      `qwen4:35b-a3b-q4_K_M` (`unsloth/Qwen4-35B-A3B-GGUF`, ~36 GB; MoE with
      only 3B active params per token - fast on CPU/iGPU, 1M context)
- [ ] **Compact Multimodal Fallback (fits any 16 GB RAM laptop):**
      `gemma4:12b` (~7.5 GB, native vision + audio) or `qwen3.5:9b` (~6.6 GB)
- [ ] **Coding & DevOps MoE LLM (fits 24-32 GB RAM):**
      `qwen3-coder:30b-a3b-q4_K_M` (~19 GB, 3.3B active MoE) or `devstral:24b`
- [ ] **Embeddings (32K context multilingual RAG RU/EN):**
      `qwen3-embedding:0.6b-q8_0` (~639 MB) or `qwen3-embedding:4b-q4_K_M`
- [ ] **Reranker (second-stage RAG accuracy RU/EN):**
      `ggml-org/Qwen3-Reranker-0.6B-Q8_0-GGUF` (~640 MB) or `4B` (~2.5 GB)
- [ ] **Speech-to-Text (fast CPU voice/video transcription RU/EN):**
      `parakeet-tdt-0.6b-v3-gguf` (~650 MB) or `whisper-large-v3-turbo-gguf`
- [ ] **Text-to-Speech (offline voice synthesis):** `Piper TTS` binary + `ru_RU`
      and `en_US` `.onnx` voices (~150 MB)
- [ ] **Offline Machine Translation:** `Argos Translate` or `NLLB-200-600M`
      (`ru <-> en` packages, ~1.2 GB)

### 2. Android Phone Apps Audit & Direct `adb` Pull

- [ ] **Export user-installed app list from each phone over USB:**
      ```bash
      adb devices
      adb shell pm list packages -3 | cut -d: -f2 | sort > phone_apps.txt
      ```
- [ ] **Add clean FOSS / vendor-hosted apps** from `phone_apps.txt` to
      `apps.tsv` (GitHub/GitLab Releases, official vendor APKs, F-Droid,
      IzzyOnDroid, or Aptoide single-APK API; avoid Cloudflare-gated mirrors
      like APKMirror/APKPure in automated scripts).
- [ ] **Pull OEM hardware/camera, user, and sensitive split-APK apps directly
      from each connected Android device** using
      `./scripts/adb_pull_phone_apps.sh` (personal device mappings and private
      banking/crypto lists live in gitignored
      `scripts/private/phone_apps.private.sh`; OEM apps land in
      `backup/apps/mobile-pulled/<device>/oem/`, general user apps in
      `backup/apps/mobile-pulled/<device>/user/`, banking/crypto/2FA apps in
      `0700` `backup/apps/private-sensitive/<device>/`, and regional `ru` apps
      in `backup/apps/ru/mobile-pulled/<device>/`):
      ```bash
      ./scripts/adb_pull_phone_apps.sh --list
      ./scripts/adb_pull_phone_apps.sh --out backup
      ```

### 3. Offline Maps, Knowledge Bases, Caches & Secrets

- [ ] **Manual ISOs:** Windows 11 (`backup/iso/windows11/`) and Sergei Strelec
      WinPE (`backup/iso/strelec-winpe/`).
- [ ] **Extra Offline Maps:** `backup.sh` auto-downloads **Georgia** and
      **Moscow + Moscow Oblast** (`--no-maps` to skip); add any extra regions
      (`.obf.zip`, `.mwm`, `.osm.pbf`, `.mbtiles`) into `backup/maps/`.
- [ ] **Offline Knowledge (Kiwix `.zim` archives):** Wikipedia (RU/EN),
      ArchWiki, StackOverflow, DevDocs, and iFixit into `backup/zim/`.
- [ ] **Security & CLI caches:** Trivy offline vulnerability DB (`trivy image
      --download-db-only --cache-dir backup/trivy-db`) and `tldr --update`.
- [ ] **Workstation configs & credentials:** run
      `./scripts/homedir_configs_bkp.sh --with-secrets`, plus back up `.kdbx`
      password databases and offline 2FA recovery codes onto encrypted media.

---

## 📦 Fedora Repo Packages (269 packages)

System-level packages backed up via `dnf download --resolve --alldeps`, not
standalone installers. Pass `--fedora-installed` to also include every
`--userinstalled` package currently present on the Fedora host.

<details>
<summary>Full package list (click to expand)</summary>

**System, docs & archives:**
`git` `wget2-wget` `gnupg2` `lsb_release` `apt` `ca-certificates` `curl`
`dnf-plugins-core` `sysfsutils` `sysstat` `htop` `fd-find` `ripgrep`
`direnv` `tree` `byobu` `tmux` `screen` `bat` `rsync` `lsof` `strace`
`smartmontools` `lm_sensors` `radeontop` `nvtop` `gh` `vim-enhanced`
`neovim` `zsh` `zoxide` `git-delta` `tealdeer` `man-db` `man-pages` `info`
`pinfo` `less` `plocate` `createrepo_c` `fuse` `fuse-libs` `tar` `zip`
`unzip` `bzip2` `xz` `zstd` `7zip` `7zip-standalone` `cpio` `dos2unix`
`file` `bc` `bash-completion`

**Disks, filesystems & hardware rescue:**
`cryptsetup` `lvm2` `mdadm` `parted` `gdisk` `btrfs-progs` `compsize`
`e2fsprogs` `xfsprogs` `dosfstools` `exfatprogs` `ntfs-3g` `ntfsprogs`
`hfsplus-tools` `hdparm` `nvme-cli` `pciutils` `usbutils` `efibootmgr`
`fwupd` `testdisk` `ddrescue` `kde-partitionmanager` `mediawriter`

**Desktop, KDE, OCR, GIS & media:**
`plasma-workspace` `libreoffice` `gimp` `gimp-devel`
`libheif-freeworld` `inkscape` `blender` `audacity` `vlc` `flameshot`
`telegram-desktop` `librecad` `kicad` `kicad-packages3d` `kicad-doc`
`ffmpeg-libs` `obs-studio` `mpv` `ktorrent` `pdftk-java` `kdenlive`
`krita` `freecad` `sweethome3d` `calibre` `okular` `ark` `gwenview`
`kolourpaint` `spectacle` `konsole` `dolphin` `filelight` `krdc` `krfb`
`kcalc` `qrca` `skanpage` `tesseract` `tesseract-langpack-eng`
`tesseract-langpack-rus` `ghostscript` `libavcodec-freeworld` `x265-libs`
`gstreamer1-plugin-libav` `gstreamer1-plugin-openh264`
`gstreamer1-plugins-bad-freeworld` `gstreamer1-plugins-ugly` `v4l-utils`
`alsa-utils` `pipewire-utils` `HandBrake` `HandBrake-gui` `steam` `qgis`
`gpxsee` `qmapshack` `viking` `kate` `pdfarranger` `sqlitebrowser`

**Mobile, smartcards & GPG:**
`android-tools` `scrcpy` `kde-connect` `opensc` `pcsc-lite`
`pcsc-lite-ccid` `gnupg2-scdaemon` `kleopatra` `kgpg`

**Virtualization:**
`qemu-kvm` `virt-install` `virt-manager` `virt-viewer`
`libvirt-daemon-kvm` `libvirt-daemon-config-network`

**Security & browsers:**
`veracrypt` `keepassxc` `firefox` `vivaldi-stable` `chromium`
`fedora-workstation-repositories` `google-chrome-stable` `brave-browser`
`opera-stable`

**Networking, VPN, shares & firewall:**
`arp-scan` `mtr` `wireshark` `wireshark-cli` `traceroute` `nmap`
`nmap-ncat` `tcpdump` `whois` `bind-utils` `socat` `ethtool` `iproute-tc`
`iw` `wavemon` `openconnect` `NetworkManager-openconnect` `openfortivpn`
`openvpn` `NetworkManager-openvpn` `NetworkManager-openvpn-gnome`
`wireguard-tools` `net-tools` `openssh-server` `openssh-clients` `autossh`
`remmina` `sshuttle` `tigervnc` `plasma-nm` `plasma-nm-openconnect`
`plasma-nm-openvpn` `plasma-nm-l2tp` `plasma-nm-pptp` `plasma-nm-vpnc`
`plasma-nm-openswan` `rclone` `httpie` `dnsmasq` `dante-server` `iptstate`
`iptables-nft` `iptables-utils` `iproute` `iputils` `firewalld`
`firewall-config` `cifs-utils` `nfs-utils` `samba-client`

**Databases:**
`postgresql` `mariadb` `mongocli` `mongodb-atlas-cli`

**DevOps & containers:**
`task` `ansible` `terraform` `packer` `tofu` `openbao` `yamllint`
`docker-ce` `docker-ce-cli` `containerd.io` `docker-buildx-plugin`
`docker-compose-plugin` `k9s` `age` `yq` `jq` `awscli2` `jsonnet` `podman`
`skopeo` `toolbox`

**Languages, VCS & build:**
`nodejs` `python3` `pipx` `golang` `golangci-lint` `protobuf-compiler`
`golang-google-protobuf` `golang-google-grpc` `graphviz`
`java-21-openjdk-devel` `java-25-openjdk-devel` `minicom` `esptool` `ruby`
`ruby-devel` `rubygems` `gcc` `gcc-c++` `make` `nasm` `openssl-devel`
`pkgconf-pkg-config` `subversion` `mercurial`

**Editors & AI tools:**
`code` `codium` `cursor` `antigravity` `devin-desktop` `warp-terminal`

</details>

---

## 🧩 VSCode Extensions (27 plugins)

Backed up as `.vsix` files from the Microsoft Marketplace for offline
installation across VSCode, VSCodium, Cursor, Windsurf, and compatible forks.

<details>
<summary>Extension list (click to expand)</summary>

| Extension ID | Purpose |
|---|---|
| `ms-python.python` | Python language support |
| `golang.Go` | Go language support |
| `redhat.java` | Java language support |
| `mathiasfrohlich.kotlin` | Kotlin language support |
| `rust-lang.rust-analyzer` | Rust language server |
| `ms-vscode.cpptools` | C/C++ IntelliSense & debugging |
| `dbaeumer.vscode-eslint` | JavaScript/TypeScript linter |
| `esbenp.prettier-vscode` | Code formatter |
| `redhat.vscode-yaml` | YAML support |
| `ms-azuretools.vscode-docker` | Docker integration |
| `ms-kubernetes-tools.vscode-kubernetes-tools` | Kubernetes support |
| `hashicorp.terraform` | Terraform / HCL |
| `redhat.ansible` | Ansible playbook support |
| `ms-vscode-remote.remote-containers` | Dev Containers |
| `eamodio.gitlens` | Advanced Git integration |
| `gitlab.gitlab-workflow` | GitLab CI/CD integration |
| `mtxr.sqltools` | SQL client |
| `davidanson.vscode-markdownlint` | Markdown linting |
| `domdomegg.markdown-inline-preview-vscode` | Inline Markdown preview |
| `tomoki1207.pdf` | PDF viewer |
| `Codeium.codeium` | AI code completion |
| `github.copilot-chat` | GitHub Copilot Chat |
| `usernamehw.errorlens` | Inline error highlighting |
| `Gruntfuggly.todo-tree` | TODO/FIXME tree view |
| `alefragnani.Bookmarks` | Code bookmarks |
| `humao.rest-client` | HTTP client |
| `oderwat.indent-rainbow` | Indentation visualization |

</details>

---

## 🔄 Runtime Policy

| Runtime | Policy |
|---|---|
| **Python** | System `python3` via Fedora repos; installer for Win/macOS |
| **Java** | OpenJDK 21 + 25 in Fedora; Temurin 8 + 21 cross-platform |
| **Node.js** | Latest release from nodejs.org |
| **Go** | Current stable upstream toolchain |
| **Rust** | `rustup-init` bootstrap binary |

---

## 🖥️ Platform Notes

- **Linux**: Kernel/desktop tools (`iproute-tc`, `ethtool`, KVM/libvirt,
  NetworkManager plugins) are in the Fedora repo backup, not standalone files.
  Third-party Fedora packages (`code`, `cursor`, `docker-ce`, `terraform`,
  etc.) require their `.repo` files enabled on the host running `backup.sh`.
- **macOS**: `backup.sh` works for app installers, APKs, ISOs, and VSCode
  plugins. Fedora RPM mirroring is skipped automatically when `dnf` is absent.
- **Windows**: `backup.ps1` handles `apps.tsv` downloads (including `-Os
  android`). Linux tools map to Windows equivalents: `strace` -> Sysinternals
  Process Monitor, `mtr` -> WinMTR, `traceroute` -> `tracert`.
- **Android**: Saved `.apk` files land under `backup/apps/mobile/<app>/` and
  can be sideloaded directly or installed over USB via `adb install`.

---

## 📋 Requirements

- **Linux**: `bash`, `curl`, `sha256sum`; optional `dnf`, `skopeo` (or
  `docker`), `pip3`, `go`, `createrepo_c`, `zip` (for `homedir_configs_bkp.sh`)
- **macOS**: `bash`, `curl`, `shasum`
- **Windows**: PowerShell 5.1+

---

## 📄 License

MIT
