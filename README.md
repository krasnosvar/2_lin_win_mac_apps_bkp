# 🛡️ Offline App & OS Backup - "Doomsday" Kit

> **One script, four platforms, complete offline recovery.**
>
> Automated download of **361 app installers & APKs** (Linux, macOS, Windows,
> Android), **259 Fedora repo packages** with all dependencies, **14 bootable
> ISO images**, **27 VSCode extensions**, **31 Docker images**, **40 Python
> packages**, and **18 Go tools** - everything needed to rebuild a workstation
> and phone toolkit with zero internet access.

---

## 📦 What's Inside

| Category | Count | Description |
|---|---|---|
| **App installers** | 361 entries | RPM, DEB, DMG, PKG, MSI, EXE, APK, zip |
| **Fedora repo** | 259 packages | Full dep tree via `dnf download --resolve` |
| **Ubuntu/Debian** | 37 packages | Optional, network/remote diagnostics focus |
| **Boot/rescue ISOs** | 14 images | Fedora, Ubuntu, Debian, Kali, Arch, PE |
| **VSCode plugins** | 27 .vsix | Python, Go, Docker, K8s, Terraform, AI tools |
| **Docker images** | 31 .tar | Base OS, runtimes, DBs, proxies, Ollama |
| **Python packages** | 40 wheels | Web, data science, scraping, DevOps, CLI |
| **Go tools** | 18 binaries | `dlv`, `gopls`, `golangci-lint`, `staticcheck` |

### App Categories

| Group | Apps | Examples |
|---|---|---|
| 🌐 Browsers | 24 | Chrome, Brave, Firefox, Vivaldi, Tor, Opera, Floorp |
| 🛠️ DevOps / K8s | 72 | Terraform, Helm, Helmfile, Kustomize, kubectl, k9s |
| 💬 Communications | 15 | Telegram, Slack, Zoom, Discord |
| 🔒 Security | 10 | KeePassXC, VeraCrypt |
| 🌐 Network | 24 | Postman, Insomnia, Wireshark, Nmap, WinMTR, v2rayN |
| 🗄️ Database | 5 | DBeaver |
| 📐 CAD / EDA | 11 | FreeCAD, OpenSCAD, KiCad |
| 💻 Dev / IDEs | 36 | VSCode, VSCodium, Zed, Cursor, PyCharm, IntelliJ |
| 🔤 Languages | 30 | Python, uv, Go, Node.js, Rust, Java (Temurin 8/21) |
| 📦 Containers | 18 | Docker Desktop/Engine, Podman, Rancher Desktop |
| 🎬 Media | 25 | OBS, Shotcut, Audacity, HandBrake, VLC, GIMP, Blender |
| 📝 Office | 23 | LibreOffice + RU, Obsidian, Neovim, Notepad++ |
| 🔧 Utilities | 41 | Rufus, Etcher, draw.io, 7-Zip, scrcpy, Steam |
| 🔌 Arduino | 12 | Arduino IDE/CLI, MicroPython Lab |
| 🖥️ Virtualization | 11 | VirtualBox, Vagrant |
| 📱 Mobile (APK) | 4 | OsmAnd~, CPU X, WiFiman, eSIM-On-SIM |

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
# verify a single downloaded file
cd backup/apps/devops/helm/linux-x64 && sha256sum -c *.sha256

# verify the entire Fedora RPM mirror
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
tar -xf backup/apps/devops/k9s/linux-x64/k9s_Linux_amd64.tar.gz -C /tmp/unpack
# or: unzip backup/apps/devops/terraform/linux-x64/terraform_*.zip -d /tmp/pkg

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
unzip backup/apps/devops/awscli/linux-x64/awscli-exe-linux-x86_64.zip -d /tmp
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
# Raw binaries (kubectl, docker-compose, kops, sops, rustup-init)
sudo install -m 0755 \
  backup/apps/devops/kubectl/linux-x64/kubectl /usr/local/bin/kubectl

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

# Docker / Podman offline images (.tar)
for f in backup/docker-images/*.tar; do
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
├── README.md                  # this file + offline recovery manual
├── apps.tsv                   # 361 app entries - the main download manifest
├── scripts/
│   ├── backup.sh              # Linux/macOS unified downloader
│   ├── backup.ps1             # Windows PowerShell downloader
│   └── homedir_configs_bkp.sh # zip $HOME and /etc configs
└── backup/                    # .gitignored - downloaded payload
    ├── apps/                  #   installers by group/app/os-arch/
    ├── repo-packages/         #   Fedora/Ubuntu RPM/DEB caches
    │   └── fedora-44-x86_64/  #     full dependency tree
    ├── iso/                   #   bootable OS and rescue images
    ├── vscode-extensions/     #   .vsix plugins for offline IDE setup
    ├── docker-images/         #   docker save .tar archives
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

## 💿 ISO Images

Auto-downloaded by `backup.sh`:

| Image | Purpose |
|---|---|
| **Fedora Workstation** | Main desktop Linux |
| **Ubuntu Desktop LTS** | Ubuntu 26.04 LTS desktop |
| **Debian netinst** | Minimal Debian stable installer |
| **Kali Linux** | Security / pentest distro |
| **Arch Linux** | Rolling-release Linux |
| **Hiren's BootCD PE** | Windows PE rescue & diagnostics |
| **Rescuezilla** | GUI backup / restore / clone |
| **Ventoy** | Multi-boot USB creator (Linux + Windows builds) |
| **GParted Live** | Partition management live CD |
| **Clonezilla Live** | Disk imaging & cloning |
| **SystemRescue** | Advanced Linux system rescue toolkit |
| **Redo Rescue** | Easy GUI backup and recovery |
| **UBCD** | Legacy BIOS diagnostic tool collection |

### ⚠️ Manual Download Required

These ISOs cannot be scripted (session-bound links / personal cloud):

| Image | URL |
|---|---|
| Windows 11 | https://www.microsoft.com/software-download/windows11 |
| Sergei Strelec's WinPE | https://sergeistrelec.name/ |

Save manually into `backup/iso/windows11/` and `backup/iso/strelec-winpe/`.

---

## 📦 Fedora Repo Packages (259 packages)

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

**Desktop, KDE, OCR & media:**
`plasma-workspace-x11` `libreoffice` `gimp` `gimp-devel`
`libheif-freeworld` `inkscape` `blender` `audacity` `vlc` `flameshot`
`telegram-desktop` `librecad` `kicad` `kicad-packages3d` `kicad-doc`
`ffmpeg-libs` `obs-studio` `mpv` `ktorrent` `pdftk-java` `kdenlive`
`krita` `freecad` `sweethome3d` `calibre` `okular` `ark` `gwenview`
`kolourpaint` `spectacle` `konsole` `dolphin` `filelight` `krdc` `krfb`
`kcalc` `qrca` `skanpage` `tesseract` `tesseract-langpack-eng`
`tesseract-langpack-rus` `ghostscript` `libavcodec-freeworld` `x265-libs`
`gstreamer1-plugin-libav` `gstreamer1-plugin-openh264`
`gstreamer1-plugins-bad-freeworld` `gstreamer1-plugins-ugly` `v4l-utils`
`alsa-utils` `pipewire-utils`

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

- **Linux**: `bash`, `curl`, `sha256sum`; optional `dnf`, `docker`, `pip3`,
  `go`, `zip` (for `homedir_configs_bkp.sh`)
- **macOS**: `bash`, `curl`, `shasum`
- **Windows**: PowerShell 5.1+

---

## 📄 License

MIT
