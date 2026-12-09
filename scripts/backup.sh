#!/usr/bin/env bash
#
# backup.sh - one-file offline backup downloader.
#
# Downloads:
#   - app installers from apps.tsv for linux/macos/windows/android;
#   - Fedora repo RPM packages with resolved dependencies;
#   - Ubuntu/Debian repo DEB packages with dependencies when enabled;
#   - boot/rescue ISO images;
#   - VSCode extensions, Docker images, and Python/Go packages.
#
# Usage:
#   ./scripts/backup.sh
#   ./scripts/backup.sh --list
#   ./scripts/backup.sh --os android
#   ./scripts/backup.sh --portable
#   ./scripts/backup.sh --no-iso
#   ./scripts/backup.sh --no-fedora-repo
#   ./scripts/backup.sh --with-ubuntu-repo
#   ./scripts/backup.sh --fedora-releasever 44
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
APPS_MANIFEST="${APPS_MANIFEST:-${REPO_DIR}/apps.tsv}"
BACKUP_ROOT="${BACKUP_ROOT:-${REPO_DIR}/backup}"

FEDORA_VER="44"
UBUNTU_LTS="26.04"

LIST_ONLY=0
INSTALLERS_ONLY=1
DO_APPS=1
DO_ISO=1
DO_FEDORA_REPO=1
DO_UBUNTU_REPO=0
DO_VSCODE=1
DO_DOCKER=1
DO_PYTHON=1
DO_GOLANG=1
DO_MAPS=1
DO_AI_MODELS=1
FEDORA_RELEASEVER="${FEDORA_VER}"
APP_OS_LIST=(linux macos windows android)
APP_ARCH=""
FEDORA_LIST=""
FEDORA_INSTALLED=0
UBUNTU_LIST=""

usage() {
  cat <<'EOF'
backup.sh - one-file offline backup downloader.

Usage:
  ./scripts/backup.sh
  ./scripts/backup.sh --out /mnt/disk2/backup
  ./scripts/backup.sh --list
  ./scripts/backup.sh --os linux|macos|windows|android
  ./scripts/backup.sh --arch x64|arm64
  ./scripts/backup.sh --portable
  ./scripts/backup.sh --no-apps
  ./scripts/backup.sh --no-iso
  ./scripts/backup.sh --only-iso
  ./scripts/backup.sh --no-fedora-repo
  ./scripts/backup.sh --fedora-installed
  ./scripts/backup.sh --with-ubuntu-repo
  ./scripts/backup.sh --fedora-releasever 44
  ./scripts/backup.sh --no-vscode
  ./scripts/backup.sh --no-docker
  ./scripts/backup.sh --no-python
  ./scripts/backup.sh --no-golang
  ./scripts/backup.sh --no-maps
  ./scripts/backup.sh --no-ai-models

Main outputs:
  backup/apps/
  backup/repo-packages/
  backup/iso/
  backup/vscode-extensions/
  backup/docker-images/
  backup/python-packages/
  backup/golang-packages/
  backup/maps/
  backup/ai-models/
EOF
}

default_fedora_packages() {
  cat <<'EOF'
git
wget2-wget
gnupg2
lsb_release
apt
ca-certificates
curl
dnf-plugins-core
plasma-workspace
sysfsutils
sysstat
htop
fd-find
ripgrep
direnv
tree
byobu
tmux
screen
bat
rsync
lsof
strace
smartmontools
lm_sensors
radeontop
nvtop
gh
vim-enhanced
neovim
zsh
libreoffice
gimp
gimp-devel
libheif-freeworld
inkscape
blender
audacity
vlc
flameshot
telegram-desktop
librecad
kicad
kicad-packages3d
kicad-doc
ffmpeg-libs
obs-studio
mpv
ktorrent
pdftk-java
qemu-kvm
virt-install
virt-manager
virt-viewer
libvirt-daemon-kvm
libvirt-daemon-config-network
veracrypt
keepassxc
vivaldi-stable
chromium
fedora-workstation-repositories
google-chrome-stable
brave-browser
opera-stable
arp-scan
mtr
wireshark
wireshark-cli
traceroute
nmap
nmap-ncat
tcpdump
whois
bind-utils
socat
ethtool
iproute-tc
iw
wavemon
openconnect
NetworkManager-openconnect
openfortivpn
openvpn
NetworkManager-openvpn
wireguard-tools
net-tools
openssh-server
remmina
sshuttle
tigervnc
plasma-nm
postgresql
mariadb
mongocli
mongodb-atlas-cli
task
ansible
terraform
packer
tofu
docker-ce
docker-ce-cli
containerd.io
docker-buildx-plugin
docker-compose-plugin
k9s
age
yq
jq
awscli2
jsonnet
podman
skopeo
toolbox
nodejs
python3
golang
golangci-lint
protobuf-compiler
golang-google-protobuf
golang-google-grpc
graphviz
java-21-openjdk-devel
java-25-openjdk-devel
minicom
esptool
code
codium
cursor
antigravity
devin-desktop
warp-terminal
zoxide
git-delta
tealdeer
ruby
ruby-devel
rubygems
gcc
gcc-c++
make
openssl-devel
pkgconf-pkg-config
kdenlive
krita
freecad
sweethome3d
calibre
# Offline docs, local repo indexing & AppImage runtime
man-db
man-pages
info
pinfo
less
plocate
createrepo_c
fuse
fuse-libs
# Archives & shell utilities
tar
zip
unzip
bzip2
xz
zstd
7zip
7zip-standalone
cpio
dos2unix
file
bc
bash-completion
# Disks, filesystems, encryption & hardware recovery
cryptsetup
lvm2
mdadm
parted
gdisk
btrfs-progs
compsize
e2fsprogs
xfsprogs
dosfstools
exfatprogs
ntfs-3g
ntfsprogs
hfsplus-tools
hdparm
nvme-cli
pciutils
usbutils
efibootmgr
fwupd
testdisk
ddrescue
kde-partitionmanager
mediawriter
# Mobile, smartcards & GPG
android-tools
scrcpy
kde-connect
opensc
pcsc-lite
pcsc-lite-ccid
gnupg2-scdaemon
kleopatra
kgpg
# Extra network, VPN, shares & firewall
autossh
openssh-clients
rclone
httpie
dnsmasq
dante-server
iptstate
iptables-nft
iptables-utils
iproute
iputils
firewalld
firewall-config
cifs-utils
nfs-utils
samba-client
NetworkManager-openvpn-gnome
plasma-nm-openconnect
plasma-nm-openvpn
plasma-nm-l2tp
plasma-nm-pptp
plasma-nm-vpnc
plasma-nm-openswan
# Extra dev, VCS, desktop & media codecs
openbao
yamllint
pipx
subversion
mercurial
nasm
firefox
okular
ark
gwenview
kolourpaint
spectacle
konsole
dolphin
filelight
krdc
krfb
kcalc
qrca
skanpage
tesseract
tesseract-langpack-eng
tesseract-langpack-rus
ghostscript
libavcodec-freeworld
x265-libs
gstreamer1-plugin-libav
gstreamer1-plugin-openh264
gstreamer1-plugins-bad-freeworld
gstreamer1-plugins-ugly
v4l-utils
alsa-utils
pipewire-utils
HandBrake
HandBrake-gui
steam
qgis
gpxsee
qmapshack
viking
kate
pdfarranger
sqlitebrowser
EOF
}

default_ubuntu_packages() {
  cat <<'EOF'
arp-scan
mtr
wireshark
traceroute
arping
sngrep
nmap
netcat-openbsd
iperf3
tcpdump
whois
dnsutils
telnet
socat
ethtool
iproute2
iw
wavemon
aircrack-ng
sshpass
ldap-utils
openssh-server
remmina
sshuttle
tigervnc-viewer
filezilla
openconnect
network-manager-openconnect
network-manager-openconnect-gnome
openfortivpn
openvpn
network-manager-openvpn
wireguard-tools
net-tools
lsof
strace
smartmontools
EOF
}

vscode_extensions() {
  cat <<'EOF'
ms-python.python
golang.Go
redhat.java
mathiasfrohlich.kotlin
redhat.vscode-yaml
ms-azuretools.vscode-docker
ms-kubernetes-tools.vscode-kubernetes-tools
hashicorp.terraform
ms-vscode-remote.remote-containers
eamodio.gitlens
gitlab.gitlab-workflow
mtxr.sqltools
davidanson.vscode-markdownlint
domdomegg.markdown-inline-preview-vscode
tomoki1207.pdf
Codeium.codeium
github.copilot-chat
usernamehw.errorlens
Gruntfuggly.todo-tree
alefragnani.Bookmarks
humao.rest-client
esbenp.prettier-vscode
ms-vscode.cpptools
rust-lang.rust-analyzer
dbaeumer.vscode-eslint
oderwat.indent-rainbow
redhat.ansible
EOF
}

default_docker_images() {
  cat <<'EOF'
# OS & Base (exact pinned multi-arch amd64 + arm64)
ubuntu:26.04
debian:13.8-slim
alpine:3.25.0
rockylinux/rockylinux:10.3
busybox:1.38.0
# Languages & Runtimes
python:3.14.10-slim
golang:1.26.11-alpine
node:24.23.0-alpine
eclipse-temurin:21.0.13_9-jdk-alpine
rust:1.99.1-slim
ruby:4.0.10-slim
php:8.5.13-fpm-alpine
# Web, Reverse Proxies & Ingress
nginx:1.31.10-alpine
httpd:2.4.71-alpine
traefik:v3.8.1
caddy:2.11.9-alpine
haproxy:3.5.0-alpine
envoyproxy/envoy:v1.39.6
# Databases, Vector, Analytics & Caches
postgres:18.7-alpine
pgvector/pgvector:0.8.7-pg18
mysql:9.7.4
mariadb:12.3.4
mongo:8.3.17
redis:8.8.5-alpine
valkey/valkey:9.2.1-alpine
memcached:1.6.46-alpine
clickhouse/clickhouse-server:26.11.13-alpine
elasticsearch:9.5.7
# Message Brokers & Streaming
rabbitmq:4.4.1-management-alpine
nats:2.12.15-alpine
apache/kafka:4.4.0
# Self-Hosted Server Infra (Registry, S3, Git, IAM, DNS, Cloud, VPN, Ops)
registry:3.1.3
ghcr.io/project-zot/zot:v2.1.24
dxflrs/garage:v2.6.0
gitea/gitea:1.26.4
gitlab/gitlab-runner:v19.6.2
hashicorp/vault:1.21.4
quay.io/keycloak/keycloak:26.8.2
nextcloud:33.0.11-apache
rustdesk/rustdesk-server:1.1.16
coredns/coredns:1.14.7
adguard/adguardhome:v0.107.80
ghcr.io/wg-easy/wg-easy:15.5.0
portainer/portainer-ce:2.39.9-alpine
nicolaka/netshoot:v0.16
# Observability & Monitoring
prom/prometheus:v3.16.0
prom/node-exporter:v1.11.1
prom/alertmanager:v0.29.0
grafana/grafana:13.4.0
grafana/loki:3.7.11
victoriametrics/victoria-metrics:v1.139.0
louislam/uptime-kuma:2.5.13
# CI/CD, IaC & Local AI
jenkins/jenkins:2.580.3-lts-jdk21
sonarqube:26.12.0.136340-community
hashicorp/terraform:1.17.3
amazon/aws-cli:2.39.7
ollama/ollama:0.40.21
ghcr.io/open-webui/open-webui:v0.14.0
maptiler/tileserver-gl:v5.7.0
stirlingtools/stirling-pdf:3.5.0
EOF
}

default_python_packages() {
  cat <<'EOF'
# Web & APIs
django
flask
fastapi
uvicorn
gunicorn
sqlalchemy
pydantic
# Data Science & ML
numpy
pandas
scipy
matplotlib
scikit-learn
seaborn
jupyter
# Scraping & Automation
beautifulsoup4
scrapy
selenium
playwright
# DevOps & Cloud
ansible
paramiko
netmiko
docker
kubernetes
boto3
yamllint
esptool
# Utils & Dev Tools
requests
httpx
python-dotenv
pyyaml
click
pytest
coverage
black
flake8
mypy
pillow
jinja2
uv
virtualenv
aider-chat
argostranslate
EOF
}

default_golang_packages() {
  cat <<'EOF'
# Core Tools & Debugging
github.com/go-delve/delve/cmd/dlv@latest
golang.org/x/tools/gopls@latest
golang.org/x/tools/cmd/goimports@latest
github.com/golangci/golangci-lint/cmd/golangci-lint@latest
honnef.co/go/tools/cmd/staticcheck@latest
golang.org/x/vuln/cmd/govulncheck@latest
mvdan.cc/gofumpt@latest
# Testing, Mocking & Codegen
github.com/golang/mock/mockgen@latest
gotest.tools/gotestsum@latest
github.com/cweill/gotests/gotests@latest
github.com/oapi-codegen/oapi-codegen/v2/cmd/oapi-codegen@latest
google.golang.org/protobuf/cmd/protoc-gen-go@latest
google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest
# Web, API & Dev Experience
github.com/swaggo/swag/cmd/swag@latest
github.com/air-verse/air@latest
github.com/a-h/templ/cmd/templ@latest
# Terminal Utilities
github.com/jesseduffield/lazydocker@latest
github.com/charmbracelet/glow@latest
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --list) LIST_ONLY=1; shift ;;
    --out|--output-dir) BACKUP_ROOT="$2"; shift 2 ;;
    --portable|--all-formats) INSTALLERS_ONLY=0; shift ;;
    --os) APP_OS_LIST=("$2"); shift 2 ;;
    --arch) APP_ARCH="$2"; shift 2 ;;
    --no-apps) DO_APPS=0; shift ;;
    --no-iso) DO_ISO=0; shift ;;
    --only-iso) DO_APPS=0; DO_FEDORA_REPO=0; DO_UBUNTU_REPO=0; DO_VSCODE=0; DO_DOCKER=0; DO_PYTHON=0; DO_GOLANG=0; DO_MAPS=0; DO_AI_MODELS=0; DO_ISO=1; shift ;;
    --no-vscode) DO_VSCODE=0; shift ;;
    --no-docker) DO_DOCKER=0; shift ;;
    --no-python) DO_PYTHON=0; shift ;;
    --no-golang) DO_GOLANG=0; shift ;;
    --no-maps) DO_MAPS=0; shift ;;
    --no-ai-models) DO_AI_MODELS=0; shift ;;
    --no-fedora-repo|--no-repo) DO_FEDORA_REPO=0; shift ;;
    --fedora-releasever) FEDORA_RELEASEVER="$2"; shift 2 ;;
    --fedora-list) FEDORA_LIST="$2"; shift 2 ;;
    --fedora-installed) FEDORA_INSTALLED=1; shift ;;
    --with-ubuntu-repo) DO_UBUNTU_REPO=1; shift ;;
    --ubuntu-list) UBUNTU_LIST="$2"; DO_UBUNTU_REPO=1; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown option: $1" >&2; usage >&2; exit 1 ;;
  esac
done

APP_OUT_DIR="${BACKUP_ROOT}/apps"
ISO_OUT_DIR="${BACKUP_ROOT}/iso"

is_installer_ext() {
  case "$1" in
    rpm|deb|rpm.tar.gz|deb.tar.gz|dmg|pkg|msi|exe|apk|jar|zip|tar.gz|tgz|tar.xz|tar.zst|AppImage|run|bin) return 0 ;;
    *) return 1 ;;
  esac
}

write_checksum() {
  local f="$1"
  if command -v sha256sum >/dev/null 2>&1; then
    ( cd "$(dirname "$f")" && sha256sum "$(basename "$f")" > "$(basename "$f").sha256" )
  elif command -v shasum >/dev/null 2>&1; then
    ( cd "$(dirname "$f")" && shasum -a 256 "$(basename "$f")" > "$(basename "$f").sha256" )
  fi
}

checksum_ok() {
  local f="$1"
  [ -s "$f" ] || return 1
  [ -s "$f.sha256" ] || return 1
  if command -v sha256sum >/dev/null 2>&1; then
    ( cd "$(dirname "$f")" && sha256sum -c "$(basename "$f").sha256" >/dev/null 2>&1 )
  elif command -v shasum >/dev/null 2>&1; then
    ( cd "$(dirname "$f")" && shasum -a 256 -c "$(basename "$f").sha256" >/dev/null 2>&1 )
  else
    return 1
  fi
}

sanitize_filename() {
  printf '%s\n' "$1" | sed -E 's#[/\\]#_#g; s/^[[:space:]]+//; s/[[:space:]]+$//'
}

url_path_filename() {
  local clean name
  clean="${1%%#*}"
  clean="${clean%%\?*}"
  clean="${clean%/download}"
  name="${clean##*/}"
  [ -n "$name" ] && [ "$name" != "$clean" ] || return 1
  name="${name//%20/ }"
  sanitize_filename "$name"
}

content_disposition_filename() {
  awk '
    BEGIN { IGNORECASE = 1 }
    /^content-disposition:/ { line = $0 }
    END {
      sub(/\r$/, "", line)
      if (match(line, /filename\*=UTF-8'\'''\''[^;]+/)) {
        name = substr(line, RSTART + 17, RLENGTH - 17)
        print name
      } else if (match(line, /filename="?[^";]+"?/)) {
        name = substr(line, RSTART + 9, RLENGTH - 9)
        gsub(/^"|"$/, "", name)
        print name
      }
    }
  '
}

remote_filename() {
  local url="$1" fallback="$2" ext="$3" name headers effective_url
  name="$(url_path_filename "$url" || true)"
  if [ -n "$name" ] && { [ "$ext" = "bin" ] || [ "$ext" = "run" ] || [[ "$name" == *".${ext}" ]] || [[ "$name" == *"_${ext}" ]]; }; then
    printf '%s\n' "$name"
    return 0
  fi

  headers="$(curl -fsSIL "$url" 2>/dev/null || true)"
  name="$(printf '%s\n' "$headers" | content_disposition_filename | tail -n1)"
  if [ -n "$name" ]; then
    name="${name//%20/ }"
    sanitize_filename "$name"
    return 0
  fi

  effective_url="$(curl -fsSIL -o /dev/null -w '%{url_effective}' "$url" 2>/dev/null || true)"
  name="$(url_path_filename "$effective_url" || true)"
  if [ -n "$name" ] && { [ "$ext" = "bin" ] || [ "$ext" = "run" ] || [[ "$name" == *".${ext}" ]] || [[ "$name" == *"_${ext}" ]]; }; then
    printf '%s\n' "$name"
    return 0
  fi

  printf '%s\n' "$fallback"
}

gh_latest_tag() {
  curl -sIL "https://github.com/$1/releases/latest" \
    | grep -i '^location:' | grep -oE 'tag/[^[:space:]]+' \
    | sed 's#tag/##' | tr -d '\r' | tail -n1
}

list_index() {
  curl -fsSL "$1" 2>/dev/null \
    | grep -oE 'href="[^"]+"' | sed -E 's/href="([^"]+)"/\1/' \
    | sed -E 's#^.*/([^/]+/?)$#\1#'
}

resolve_dir() {
  local url="$1" seg="$2"; shift 2
  local names; names="$(list_index "$url" | grep -E "$seg" | sort -Vr)"
  [ -z "$names" ] && return 1
  if [ $# -eq 0 ]; then
    printf '%s%s\n' "$url" "$(printf '%s\n' "$names" | head -n1)"
    return 0
  fi
  local d
  while IFS= read -r d; do
    [ -z "$d" ] && continue
    resolve_dir "${url%/}/${d%/}/" "$@" && return 0
  done <<< "$names"
  return 1
}

resolve_url() {
  local src="$1"
  case "$src" in
    gh:*)
      local body repo regex tag file
      body="${src#gh:}"; repo="${body%%:*}"; regex="${body#*:}"
      tag="$(gh_latest_tag "$repo")"
      if [ -n "$tag" ]; then
        file="$(curl -fsSL "https://github.com/${repo}/releases/expanded_assets/${tag}" \
          | grep -oE '/[^/]+/[^/]+/releases/download/[^"]+' \
          | sed 's#.*/##' | grep -E "$regex" | head -n1 || true)"
      fi
      if [ -z "${file:-}" ]; then
        tag="$(curl -fsSL "https://github.com/${repo}/releases" 2>/dev/null \
          | grep -oE "/${repo}/releases/tag/[^\"]+" | head -n1 | sed 's#.*/##' || true)"
        [ -z "$tag" ] && return 1
        file="$(curl -fsSL "https://github.com/${repo}/releases/expanded_assets/${tag}" \
          | grep -oE '/[^/]+/[^/]+/releases/download/[^"]+' \
          | sed 's#.*/##' | grep -E "$regex" | head -n1 || true)"
      fi
      [ -z "${file:-}" ] && return 1
      printf 'https://github.com/%s/releases/download/%s/%s\n' "$repo" "$tag" "$file"
      ;;
    verurl:*)
      local body vurl tmpl ver
      body="${src#verurl:}"; vurl="${body%%|*}"; tmpl="${body#*|}"
      ver="$(curl -fsSL "$vurl" 2>/dev/null | tr -d '[:space:]')"
      [ -z "$ver" ] && return 1
      printf '%s\n' "${tmpl//\{ver\}/$ver}"
      ;;
    ghtag:*)
      local body repo tmpl tag ver
      body="${src#ghtag:}"; repo="${body%%:*}"; tmpl="${body#*:}"
      tag="$(gh_latest_tag "$repo")"; [ -z "$tag" ] && return 1
      ver="${tag#v}"
      tmpl="${tmpl//\{tag\}/$tag}"; tmpl="${tmpl//\{ver\}/$ver}"
      printf '%s\n' "$tmpl"
      ;;
    dir:*)
      local body; body="${src#dir:}"
      local -a segs; IFS='|' read -r -a segs <<< "$body"
      resolve_dir "${segs[0]}" "${segs[@]:1}"
      ;;
    page:*)
      local body base regex
      body="${src#page:}"; base="${body%%|*}"; regex="${body#*|}"
      curl -fsSL "$base" 2>/dev/null \
        | grep -oE 'https?://[^"'"'"' <>)]+' \
        | grep -E "$regex" | head -n1
      ;;
    file:*)
      printf '%s\n' "${src#file:}"
      ;;
    http*://*)
      printf '%s\n' "$src"
      ;;
    *)
      return 1
      ;;
  esac
}

read_package_list() {
  sed -E 's/#.*$//; /^[[:space:]]*$/d; s/^[[:space:]]+//; s/[[:space:]]+$//'
}

fedora_packages() {
  if [ -n "$FEDORA_LIST" ]; then
    read_package_list < "$FEDORA_LIST"
  elif [ "$FEDORA_INSTALLED" = 1 ] && command -v dnf >/dev/null 2>&1; then
    {
      default_fedora_packages | read_package_list
      dnf -q repoquery --userinstalled --qf '%{name}\n' 2>/dev/null
    } | sort -u
  else
    default_fedora_packages | read_package_list
  fi
}

ubuntu_packages() {
  if [ -n "$UBUNTU_LIST" ]; then
    read_package_list < "$UBUNTU_LIST"
  else
    default_ubuntu_packages | read_package_list
  fi
}

download_apps_for_os() {
  local os="$1" ok=0 skip=0 fail=0
  echo "==================== APPS: ${os} ===================="
  if [ "$INSTALLERS_ONLY" = 1 ]; then
    echo "OS=${os}  ARCH=${APP_ARCH:-all}  TYPES=installers  ->  ${APP_OUT_DIR}"
  else
    echo "OS=${os}  ARCH=${APP_ARCH:-all}  TYPES=all  ->  ${APP_OUT_DIR}"
  fi

  while IFS=$'\t' read -r group app m_os m_arch ext source; do
    [ -z "${group:-}" ] && continue
    case "$group" in \#*) continue ;; esac
    [ "$m_os" = "$os" ] || continue
    if [ -n "$APP_ARCH" ] && [ "$m_arch" != "$APP_ARCH" ]; then continue; fi
    if [ "$INSTALLERS_ONLY" = 1 ] && ! is_installer_ext "$ext"; then
      skip=$((skip+1))
      continue
    fi

    url="$(resolve_url "$source" || true)"
    if [ -z "$url" ]; then
      echo "  ! SKIP  ${group}/${app} ${m_os}-${m_arch} (could not resolve: ${source})"
      fail=$((fail+1))
      continue
    fi

    dest_name="$(remote_filename "$url" "${m_os}-${m_arch}.${ext}" "$ext")"
    dest_dir="${APP_OUT_DIR}/${group}/${app}/${m_os}-${m_arch}"
    dest="${dest_dir}/${dest_name}"

    if [ "$LIST_ONLY" != 1 ] && checksum_ok "$dest"; then
      echo "  = OK    ${group}/${app} ${m_os}-${m_arch}/${dest_name} (checksum ok)"
      skip=$((skip+1))
      continue
    fi

    echo "  · ${group}/${app} ${m_os}-${m_arch}/${dest_name}  <-  ${url}"
    if [ "$LIST_ONLY" = 1 ]; then
      continue
    fi

    mkdir -p "$dest_dir"
    if curl -fL --retry 3 --retry-delay 2 -C - -o "$dest" "$url"; then
      write_checksum "$dest"
      ok=$((ok+1))
    else
      echo "    !! failed: ${url}" >&2
      fail=$((fail+1))
    fi
  done < "$APPS_MANIFEST"

  echo "done ${os}: ${ok} downloaded, ${skip} skipped, ${fail} failed/unresolved"
}

iso_entries() {
  cat <<EOF
# Desktop Linux (ONLY Ubuntu & Fedora full versions, amd64 + arm64)
fedora-workstation	dir:https://download.fedoraproject.org/pub/fedora/linux/releases/${FEDORA_VER}/Workstation/x86_64/iso/|Fedora-Workstation-Live-.*x86_64.*\.iso$
fedora-workstation-arm64	dir:https://download.fedoraproject.org/pub/fedora/linux/releases/${FEDORA_VER}/Workstation/aarch64/iso/|Fedora-Workstation-Live-.*aarch64.*\.iso$
fedora-kde-desktop	dir:https://download.fedoraproject.org/pub/fedora/linux/releases/${FEDORA_VER}/KDE/x86_64/iso/|Fedora-KDE-Desktop-Live-.*x86_64.*\.iso$
fedora-kde-desktop-arm64	dir:https://download.fedoraproject.org/pub/fedora/linux/releases/${FEDORA_VER}/KDE/aarch64/iso/|Fedora-KDE-Desktop-Live-.*aarch64.*\.iso$
ubuntu-desktop-lts	dir:https://releases.ubuntu.com/${UBUNTU_LTS}/|ubuntu-${UBUNTU_LTS}.*-desktop-amd64\.iso$
ubuntu-desktop-lts-arm64	dir:https://cdimage.ubuntu.com/releases/${UBUNTU_LTS}/release/|ubuntu-${UBUNTU_LTS}.*-desktop-arm64\.iso$
# Special-Purpose Distros (Pentest, Hypervisor, NAS, K8s OS, Router)
kali-installer	dir:https://cdimage.kali.org/current/|kali-linux-[0-9.]+-installer-amd64\.iso$
kali-installer-arm64	dir:https://cdimage.kali.org/current/|kali-linux-[0-9.]+-installer-arm64\.iso$
proxmox-ve	dir:https://enterprise.proxmox.com/iso/|proxmox-ve_[0-9]+\\.[0-9]+-[0-9]+\\.iso$
proxmox-ve-arm64	dir:https://enterprise.proxmox.com/iso/|proxmox-ve_[0-9]+\\.[0-9]+-[0-9]+-arm64\\.iso$
truenas-scale	file:https://download.sys.truenas.net/TrueNAS-SCALE-Fangtooth/25.04.2.6/TrueNAS-SCALE-25.04.2.6.iso
talos-amd64	gh:siderolabs/talos:^metal-amd64\.iso$
talos-arm64	gh:siderolabs/talos:^metal-arm64\.iso$
openwrt-x64	dir:https://downloads.openwrt.org/releases/|^[0-9]+\.[0-9]+\.[0-9]+/$|targets/|x86/|64/|openwrt-[0-9.]+-x86-64-generic-ext4-combined-efi\.img\.gz$
openwrt-arm64	dir:https://downloads.openwrt.org/releases/|^[0-9]+\.[0-9]+\.[0-9]+/$|targets/|armsr/|armv8/|openwrt-[0-9.]+-armsr-armv8-generic-ext4-combined-efi\.img\.gz$
# Server & Container OS (amd64 + arm64)
debian-dvd	dir:https://cdimage.debian.org/debian-cd/current/amd64/iso-dvd/|debian-[0-9.]+-amd64-DVD-1\.iso$
debian-dvd-arm64	dir:https://cdimage.debian.org/debian-cd/current/arm64/iso-dvd/|debian-[0-9.]+-arm64-DVD-1\.iso$
debian-netinst	dir:https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/|debian-[0-9].*-amd64-netinst\.iso$
debian-netinst-arm64	dir:https://cdimage.debian.org/debian-cd/current/arm64/iso-cd/|debian-[0-9].*-arm64-netinst\.iso$
ubuntu-server-lts	dir:https://releases.ubuntu.com/${UBUNTU_LTS}/|ubuntu-${UBUNTU_LTS}.*-live-server-amd64\.iso$
ubuntu-server-lts-arm64	dir:https://cdimage.ubuntu.com/releases/${UBUNTU_LTS}/release/|ubuntu-${UBUNTU_LTS}.*-live-server-arm64\.iso$
fedora-server	dir:https://download.fedoraproject.org/pub/fedora/linux/releases/${FEDORA_VER}/Server/x86_64/iso/|Fedora-Server-dvd-x86_64-.*\.iso$
fedora-server-arm64	dir:https://download.fedoraproject.org/pub/fedora/linux/releases/${FEDORA_VER}/Server/aarch64/iso/|Fedora-Server-dvd-aarch64-.*\.iso$
fedora-coreos	page:https://builds.coreos.fedoraproject.org/streams/stable.json|https://builds\.coreos\.fedoraproject\.org/prod/streams/stable/builds/[^"]+x86_64/fedora-coreos-[^"]+-live-iso\.x86_64\.iso$
fedora-coreos-arm64	page:https://builds.coreos.fedoraproject.org/streams/stable.json|https://builds\.coreos\.fedoraproject\.org/prod/streams/stable/builds/[^"]+aarch64/fedora-coreos-[^"]+-live-iso\.aarch64\.iso$
rocky-server	dir:https://download.rockylinux.org/pub/rocky/10/isos/x86_64/|Rocky-10\.[0-9]+-[0-9.]+-x86_64-minimal\.iso$
rocky-server-arm64	dir:https://download.rockylinux.org/pub/rocky/10/isos/aarch64/|Rocky-10\.[0-9]+-[0-9.]+-aarch64-minimal\.iso$
alpine-server	dir:https://dl-cdn.alpinelinux.org/alpine/latest-stable/releases/x86_64/|alpine-standard-[0-9.]+-x86_64\.iso$
alpine-server-arm64	dir:https://dl-cdn.alpinelinux.org/alpine/latest-stable/releases/aarch64/|alpine-standard-[0-9.]+-aarch64\.iso$
# Rescue & Multi-Boot Tools (amd64 + arm64)
hirens-bootcd-pe	file:https://www.hirensbootcd.org/files/HBCD_PE_x64.iso
rescuezilla	gh:rescuezilla/rescuezilla:rescuezilla-.*\.iso$
ventoy-linux	gh:ventoy/Ventoy:ventoy-.*-linux\.tar\.gz$
ventoy-windows	gh:ventoy/Ventoy:ventoy-.*-windows\.zip$
gparted-live	page:https://sourceforge.net/projects/gparted/rss?path=/gparted-live-stable|https://sourceforge\.net/projects/gparted/files/gparted-live-stable/[0-9.-]+/gparted-live-[0-9.-]+-amd64\.iso/download
clonezilla-live	page:https://sourceforge.net/projects/clonezilla/rss?path=/clonezilla_live_stable|https://sourceforge\.net/projects/clonezilla/files/clonezilla_live_stable/[0-9.-]+/clonezilla-live-[0-9.-]+-amd64\.iso/download
systemrescue	page:https://sourceforge.net/projects/systemrescuecd/rss?path=/sysresccd-x86|https://sourceforge\.net/projects/systemrescuecd/files/sysresccd-x86/[0-9.-]+/systemrescue-[0-9.-]+-amd64\.iso/download
fedora-rescue-arm64	dir:https://download.fedoraproject.org/pub/fedora/linux/releases/${FEDORA_VER}/Everything/aarch64/iso/|Fedora-Everything-netinst-aarch64-.*\.iso$
redorescue	page:https://sourceforge.net/projects/redobackup/rss?limit=20|https://sourceforge\.net/projects/redobackup/files/redorescue-[0-9.]+\.iso/download
ubcd	dir:https://mirror.koddos.net/ubcd/|ubcd[0-9]+\.iso$
EOF
}

download_isos() {
  local ok=0 fail=0
  echo "==================== ISO IMAGES ===================="
  while IFS=$'\t' read -r name source; do
    [ -z "${name:-}" ] && continue
    case "$name" in \#*) continue ;; esac
    url="$(resolve_url "$source" || true)"
    if [ -z "$url" ]; then
      echo "  ! SKIP  ${name} (could not resolve: ${source})"
      fail=$((fail+1))
      continue
    fi
    fname="$(url_path_filename "$url" || printf '%s.iso' "$name")"
    echo "  · ${name}: ${fname}  <-  ${url}"
    if [ "$LIST_ONLY" = 1 ]; then
      continue
    fi
    mkdir -p "${ISO_OUT_DIR}/${name}"
    dest="${ISO_OUT_DIR}/${name}/${fname}"
    if checksum_ok "$dest"; then
      echo "    = checksum ok"
      continue
    fi
    if curl -fL --retry 3 --retry-delay 2 -C - -o "$dest" "$url"; then
      write_checksum "$dest"
      ok=$((ok+1))
    else
      echo "    !! failed: ${url}" >&2
      fail=$((fail+1))
    fi
  done < <(iso_entries)
  echo "done isos: ${ok} downloaded, ${fail} failed/unresolved"
}

download_fedora_repo() {
  echo "==================== FEDORA REPO PACKAGES ===================="
  if ! command -v dnf >/dev/null 2>&1; then
    echo "dnf not found; skipping Fedora repo packages. Use --no-fedora-repo on non-Fedora hosts."
    return 0
  fi

  local releasever="$FEDORA_RELEASEVER"
  local arch; arch="$(rpm -E %_arch 2>/dev/null || uname -m)"
  local out_dir="${BACKUP_ROOT}/repo-packages/fedora-${releasever}-${arch}"
  mapfile -t packages < <(fedora_packages)

  echo "Fedora release: ${releasever}  arch: ${arch}"
  echo "Packages: ${#packages[@]}  ->  ${out_dir}"
  if [ "$LIST_ONLY" = 1 ]; then
    printf '  · %s\n' "${packages[@]}"
    echo "dry-run only; no RPMs downloaded"
    return 0
  fi

  mkdir -p "$out_dir" "${BACKUP_ROOT}/.tmp/dnf-cache"
  local fail_log="${out_dir}/FAILED.txt"
  : > "$fail_log"
  local ok=0 fail=0 pkg
  for pkg in "${packages[@]}"; do
    echo "  > ${pkg}"
    if dnf -y --nogpgcheck --releasever="$releasever" --forcearch="$arch" \
      --setopt=cachedir="${BACKUP_ROOT}/.tmp/dnf-cache" \
      --setopt=gpgcheck=0 --setopt=repo_gpgcheck=0 \
      download --resolve --alldeps --arch="$arch" --arch=noarch \
      --skip-unavailable --exclude="*.i686" --destdir "$out_dir" "$pkg"; then
      ok=$((ok+1))
    else
      echo "$pkg" >> "$fail_log"
      fail=$((fail+1))
    fi
  done

  if command -v createrepo_c >/dev/null 2>&1; then
    createrepo_c --update "$out_dir"
  elif command -v rpm2cpio >/dev/null 2>&1 && command -v cpio >/dev/null 2>&1 \
    && compgen -G "${out_dir}/createrepo_c-[0-9]*.rpm" >/dev/null; then
    local cr_tmp="${BACKUP_ROOT}/.tmp/createrepo"
    mkdir -p "$cr_tmp"
    (
      cd "$cr_tmp"
      for r in "${out_dir}"/createrepo_c*.rpm "${out_dir}"/drpm*.rpm; do
        [ -f "$r" ] && rpm2cpio "$r" | cpio -idm 2>/dev/null
      done
      LD_LIBRARY_PATH="${cr_tmp}/usr/lib64:${cr_tmp}/usr/lib" \
        "${cr_tmp}/usr/bin/createrepo_c" --update "$out_dir"
    ) || echo "WARN: portable createrepo_c indexing skipped" >&2
  fi
  if command -v sha256sum >/dev/null 2>&1; then
    ( cd "$out_dir" && find . -maxdepth 1 -type f -name '*.rpm' -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS )
  fi
  echo "done fedora repo: ${ok} package requests ok, ${fail} failed; RPMs -> ${out_dir}"
  [ "$fail" -eq 0 ] || echo "failed package names -> ${fail_log}"
}

download_ubuntu_repo() {
  echo "==================== UBUNTU/DEBIAN REPO PACKAGES ===================="
  if ! command -v apt-get >/dev/null 2>&1; then
    echo "apt-get not found; skipping Ubuntu/Debian repo packages."
    return 0
  fi
  local codename arch out_dir
  codename="$(. /etc/os-release && printf '%s' "${VERSION_CODENAME:-unknown}")"
  arch="$(dpkg --print-architecture)"
  out_dir="${BACKUP_ROOT}/repo-packages/ubuntu-${codename}-${arch}"
  mapfile -t packages < <(ubuntu_packages)

  echo "Ubuntu/Debian codename: ${codename}  arch: ${arch}"
  echo "Packages: ${#packages[@]}  ->  ${out_dir}"
  if [ "$LIST_ONLY" = 1 ]; then
    printf '  · %s\n' "${packages[@]}"
    echo "dry-run only; no DEBs downloaded"
    return 0
  fi

  mkdir -p "$out_dir"
  apt-get update
  apt-get install --download-only --reinstall \
    -o Dir::Cache::archives="$out_dir" \
    -o Dir::Cache::archives::partial="${out_dir}/partial" \
    -y "${packages[@]}"
  rm -rf "${out_dir}/partial" "${out_dir}/lock"
  if command -v dpkg-scanpackages >/dev/null 2>&1; then
    ( cd "$out_dir" && dpkg-scanpackages . /dev/null | gzip -9c > Packages.gz )
  fi
  if command -v sha256sum >/dev/null 2>&1; then
    ( cd "$out_dir" && sha256sum ./*.deb > SHA256SUMS )
  fi
  echo "done ubuntu/debian repo: DEBs -> ${out_dir}"
}

download_vscode_extensions() {
  local ext_dir="${BACKUP_ROOT}/vscode-extensions"
  local ok=0 skip=0 fail=0
  
  echo "==================== VSCODE EXTENSIONS ===================="
  if [ "$LIST_ONLY" = 1 ]; then
    echo "Planned VSCode extensions -> ${ext_dir}"
    vscode_extensions | sed 's/^/  · /'
    echo "dry-run only; no extensions downloaded"
    return 0
  fi

  mkdir -p "$ext_dir"
  
  while read -r ext; do
    [ -z "$ext" ] && continue
    case "$ext" in \#*) continue ;; esac
    
    local pub="${ext%%.*}"
    local name="${ext#*.}"
    
    local platforms=("")
    local ver="latest"
    case "$ext" in
      rust-lang.rust-analyzer|ms-vscode.cpptools)
        platforms=("linux-x64" "linux-arm64" "win32-x64" "win32-arm64" "darwin-x64" "darwin-arm64")
        ver="$(curl -fsSL -X POST "https://marketplace.visualstudio.com/_apis/public/gallery/extensionquery" \
          -H "Content-Type: application/json" -H "Accept: application/json;api-version=3.0-preview.1" \
          -d "{\"filters\":[{\"criteria\":[{\"filterType\":7,\"value\":\"${ext}\"}]}],\"flags\":514}" \
          | grep -oE '"version":"[0-9.]+"' | head -n1 | cut -d'"' -f4 || true)"
        [ -n "$ver" ] || ver="latest"
        ;;
    esac

    for plat in "${platforms[@]}"; do
      local dest
      local url
      if [ -z "$plat" ]; then
        dest="${ext_dir}/${ext}.vsix"
        url="https://marketplace.visualstudio.com/_apis/public/gallery/publishers/${pub}/vsextensions/${name}/latest/vspackage"
      else
        dest="${ext_dir}/${ext}-${plat}.vsix"
        url="https://marketplace.visualstudio.com/_apis/public/gallery/publishers/${pub}/vsextensions/${name}/${ver}/vspackage?targetPlatform=${plat}"
      fi

      if [ -s "$dest" ]; then
        echo "  = OK    ${ext} ${plat} (already exists)"
        skip=$((skip+1))
        continue
      fi
      
      echo "  · ${ext} ${plat} <- ${url}"
      if curl -fsSL -o "${dest}.tmp" "$url"; then
        mv "${dest}.tmp" "$dest"
        ok=$((ok+1))
      else
        echo "    !! failed: ${url}" >&2
        rm -f "${dest}.tmp"
        fail=$((fail+1))
      fi
    done
  done < <(vscode_extensions)
  
  echo "done vscode: ${ok} downloaded, ${skip} skipped, ${fail} failed"
}

print_plan() {
  if [ "$DO_APPS" = 1 ]; then
    echo "Planned app files from apps.tsv:"
    awk -F '\t' '
      NF >= 6 && $1 !~ /^#/ { count[$3]++ }
      END {
        printf "  linux:   %d entries\n", count["linux"] + 0
        printf "  macos:   %d entries\n", count["macos"] + 0
        printf "  windows: %d entries\n", count["windows"] + 0
        printf "  android: %d entries\n", count["android"] + 0
      }
    ' "$APPS_MANIFEST"
  fi

  if [ "$DO_FEDORA_REPO" = 1 ]; then
    local repo_count
    repo_count="$(fedora_packages | read_package_list | wc -l | tr -d ' ')"
    echo "Planned Fedora ${FEDORA_RELEASEVER} repo packages: ${repo_count} package requests; dependencies resolved into one folder"
  fi
  if [ "$DO_UBUNTU_REPO" = 1 ]; then
    local ubuntu_count
    ubuntu_count="$(ubuntu_packages | read_package_list | wc -l | tr -d ' ')"
    echo "Planned Ubuntu/Debian repo packages: ${ubuntu_count} package requests; dependencies resolved into one folder"
  fi
  if [ "$DO_VSCODE" = 1 ]; then
    local vscode_count
    vscode_count="$(vscode_extensions | read_package_list | wc -l | tr -d ' ')"
    echo "Planned VSCode extensions: ${vscode_count} extensions -> backup/vscode-extensions/"
  fi
  if [ "$DO_DOCKER" = 1 ]; then
    local dcount; dcount="$(default_docker_images | read_package_list | wc -l | tr -d ' ')"
    echo "Planned Docker images: ${dcount} exact-pinned images x 2 arches (amd64 + arm64) -> backup/docker-images/"
  fi
  if [ "$DO_PYTHON" = 1 ]; then
    local pcount; pcount="$(default_python_packages | read_package_list | wc -l | tr -d ' ')"
    echo "Planned Python packages: ${pcount} packages -> backup/python-packages/"
  fi
  if [ "$DO_GOLANG" = 1 ]; then
    local gcount; gcount="$(default_golang_packages | read_package_list | wc -l | tr -d ' ')"
    echo "Planned Golang packages: ${gcount} packages -> backup/golang-packages/"
  fi
  if [ "$DO_MAPS" = 1 ]; then
    local mcount; mcount="$(map_entries | read_package_list | wc -l | tr -d ' ')"
    echo "Planned Offline Maps (Georgia + Moscow/MO): ${mcount} map files -> backup/maps/"
  fi
  if [ "$DO_AI_MODELS" = 1 ]; then
    local acount; acount="$(ai_model_entries | read_package_list | wc -l | tr -d ' ')"
    echo "Planned Local AI Models (GGUF + ONNX): ${acount} files -> backup/ai-models/"
  fi
  echo
}

map_entries() {
  local omaps_dir
  omaps_dir="$(curl -fsSL "https://omaps.webfreak.org/maps/" 2>/dev/null \
    | grep -oE '[0-9]{6}/' | sort -Vr | head -n1 || printf '261206/')"
  [ -n "$omaps_dir" ] || omaps_dir="261206/"
  cat <<EOF
# OsmAnd (.obf.zip - World basemap + Georgia + Moscow + Moscow Oblast)
osmand	World_basemap_2.obf.zip	https://download.osmand.net/download?standard=yes&file=World_basemap_2.obf.zip
osmand	Georgia_asia_2.obf.zip	https://download.osmand.net/download?standard=yes&file=Georgia_asia_2.obf.zip
osmand	Russia_moscow_asia_2.obf.zip	https://download.osmand.net/download?standard=yes&file=Russia_moscow_asia_2.obf.zip
osmand	Russia_moskovskaya-oblast_asia_2.obf.zip	https://download.osmand.net/download?standard=yes&file=Russia_moskovskaya-oblast_asia_2.obf.zip
# Organic Maps (.mwm - works on BOTH Android and Desktop Organic Maps)
organicmaps	World.mwm	https://omaps.webfreak.org/maps/${omaps_dir}World.mwm
organicmaps	WorldCoasts.mwm	https://omaps.webfreak.org/maps/${omaps_dir}WorldCoasts.mwm
organicmaps	Georgia.mwm	https://omaps.webfreak.org/maps/${omaps_dir}Georgia.mwm
organicmaps	Russia_Moscow.mwm	https://omaps.webfreak.org/maps/${omaps_dir}Russia_Moscow.mwm
organicmaps	Russia_Moscow_Oblast_East.mwm	https://omaps.webfreak.org/maps/${omaps_dir}Russia_Moscow%20Oblast_East.mwm
organicmaps	Russia_Moscow_Oblast_West.mwm	https://omaps.webfreak.org/maps/${omaps_dir}Russia_Moscow%20Oblast_West.mwm
# Geofabrik raw OpenStreetMap (.osm.pbf - for QGIS, JOSM, TileServer)
geofabrik	georgia-latest.osm.pbf	https://download.geofabrik.de/europe/georgia-latest.osm.pbf
geofabrik	central-fed-district-latest.osm.pbf	https://download.geofabrik.de/russia/central-fed-district-latest.osm.pbf
EOF
}

download_maps() {
  local out_root="${BACKUP_ROOT}/maps" ok=0 skip=0 fail=0
  echo "==================== OFFLINE MAPS ===================="
  while IFS=$'\t' read -r subdir fname url; do
    [ -z "${subdir:-}" ] && continue
    case "$subdir" in \#*) continue ;; esac
    local dest_dir="${out_root}/${subdir}"
    local dest="${dest_dir}/${fname}"
    if [ "$LIST_ONLY" != 1 ] && checksum_ok "$dest"; then
      echo "  = OK    maps/${subdir}/${fname} (checksum ok)"
      skip=$((skip+1))
      continue
    fi
    echo "  · maps/${subdir}/${fname}  <-  ${url}"
    [ "$LIST_ONLY" = 1 ] && continue
    mkdir -p "$dest_dir"
    if curl -fL --retry 3 --retry-delay 2 -C - -o "$dest" "$url"; then
      write_checksum "$dest"
      ok=$((ok+1))
    else
      echo "    !! failed: ${url}" >&2
      fail=$((fail+1))
    fi
  done < <(map_entries)
  echo "done maps: ${ok} downloaded, ${skip} skipped, ${fail} failed"
}

ai_model_entries() {
  cat <<'EOF'
# 1. Flagship All-in-One MoE (Chat + Reasoning + Vision, 35B total / 3B active)
qwen4-35b-a3b	Qwen4-35B-A3B-UD-Q4_K_M-00001-of-00002.gguf	https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-Q4_K_M/Qwen4-35B-A3B-UD-Q4_K_M-00001-of-00002.gguf
qwen4-35b-a3b	Qwen4-35B-A3B-UD-Q4_K_M-00002-of-00002.gguf	https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-Q4_K_M/Qwen4-35B-A3B-UD-Q4_K_M-00002-of-00002.gguf
qwen4-35b-a3b	mmproj-F16.gguf	https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/mmproj-F16.gguf
# 2. Compact 16GB-RAM Multimodal Fallback (Chat + Vision + Audio)
gemma4-12b	gemma-4-12b-it-Q4_K_M.gguf	https://huggingface.co/unsloth/gemma-4-12b-it-GGUF/resolve/main/gemma-4-12b-it-Q4_K_M.gguf
gemma4-12b	mmproj-F16.gguf	https://huggingface.co/unsloth/gemma-4-12b-it-GGUF/resolve/main/mmproj-F16.gguf
# 3. Coding & DevOps MoE LLM (30B total / 3.3B active)
qwen3-coder-30b	Qwen3-Coder-30B-A3B-Instruct-Q4_K_M.gguf	https://huggingface.co/unsloth/Qwen3-Coder-30B-A3B-Instruct-GGUF/resolve/main/Qwen3-Coder-30B-A3B-Instruct-Q4_K_M.gguf
# 4. Multilingual 32K RAG Embedder (RU + EN)
embedder	Qwen3-Embedding-0.6B-Q8_0.gguf	https://huggingface.co/Qwen/Qwen3-Embedding-0.6B-GGUF/resolve/main/Qwen3-Embedding-0.6B-Q8_0.gguf
# 5. Multilingual 32K RAG Reranker (RU + EN)
reranker	qwen3-reranker-0.6b-q8_0.gguf	https://huggingface.co/ggml-org/Qwen3-Reranker-0.6B-Q8_0-GGUF/resolve/main/qwen3-reranker-0.6b-q8_0.gguf
# 6. Speech-to-Text (fast CPU Parakeet v3 RU/EN + 99-lang Whisper Turbo)
stt	parakeet-tdt-0.6b-v3-Q8_0.gguf	https://huggingface.co/handy-computer/parakeet-tdt-0.6b-v3-gguf/resolve/main/parakeet-tdt-0.6b-v3-Q8_0.gguf
stt	whisper-large-v3-turbo-Q8_0.gguf	https://huggingface.co/handy-computer/whisper-large-v3-turbo-gguf/resolve/main/whisper-large-v3-turbo-Q8_0.gguf
# 7. Piper Offline Text-to-Speech Voices (Russian + English ONNX)
tts-piper	ru_RU-irina-medium.onnx	https://huggingface.co/rhasspy/piper-voices/resolve/main/ru/ru_RU/irina/medium/ru_RU-irina-medium.onnx
tts-piper	ru_RU-irina-medium.onnx.json	https://huggingface.co/rhasspy/piper-voices/resolve/main/ru/ru_RU/irina/medium/ru_RU-irina-medium.onnx.json
tts-piper	en_US-lessac-medium.onnx	https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/lessac/medium/en_US-lessac-medium.onnx
tts-piper	en_US-lessac-medium.onnx.json	https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/lessac/medium/en_US-lessac-medium.onnx.json
EOF
}

download_ai_models() {
  local out_root="${BACKUP_ROOT}/ai-models" ok=0 skip=0 fail=0
  echo "==================== LOCAL AI MODELS ===================="
  while IFS=$'\t' read -r subdir fname url; do
    [ -z "${subdir:-}" ] && continue
    case "$subdir" in \#*) continue ;; esac
    local dest_dir="${out_root}/${subdir}"
    local dest="${dest_dir}/${fname}"
    if [ "$LIST_ONLY" != 1 ] && checksum_ok "$dest"; then
      echo "  = OK    ai-models/${subdir}/${fname} (checksum ok)"
      skip=$((skip+1))
      continue
    fi
    echo "  · ai-models/${subdir}/${fname}  <-  ${url}"
    [ "$LIST_ONLY" = 1 ] && continue
    mkdir -p "$dest_dir"
    if curl -fL --retry 3 --retry-delay 2 -C - -o "$dest" "$url"; then
      write_checksum "$dest"
      ok=$((ok+1))
    else
      echo "    !! failed: ${url}" >&2
      fail=$((fail+1))
    fi
  done < <(ai_model_entries)
  echo "done ai-models: ${ok} downloaded, ${skip} skipped, ${fail} failed"
}

download_docker_images() {
  local out_dir="${BACKUP_ROOT}/docker-images"
  echo "==================== DOCKER IMAGES ===================="
  local use_skopeo=0
  if command -v skopeo >/dev/null 2>&1; then
    use_skopeo=1
  elif ! command -v docker >/dev/null 2>&1; then
    echo "neither skopeo nor docker found; skipping docker images."
    return 0
  fi
  if [ "$LIST_ONLY" = 1 ]; then
    echo "Planned Docker images -> ${out_dir}"
    default_docker_images | read_package_list | sed 's/^/  · /'
    echo "dry-run only; no images downloaded"
    return 0
  fi

  mkdir -p "$out_dir/amd64" "$out_dir/arm64" "${BACKUP_ROOT}/.tmp/skopeo"
  local ok=0 fail=0 skip=0
  local -a d_archs=("amd64" "arm64")
  if [ "$APP_ARCH" = "x64" ]; then d_archs=("amd64"); fi
  if [ "$APP_ARCH" = "arm64" ]; then d_archs=("arm64"); fi

  while read -r img; do
    [ -z "$img" ] && continue
    local tar_name="${img//\//_}"
    tar_name="${tar_name//:/_}.tar"

    local d_arch
    for d_arch in "${d_archs[@]}"; do
      local dest="${out_dir}/${d_arch}/${tar_name}"
      if [ -s "$dest" ]; then
        echo "  = OK    [${d_arch}] ${img} (already exists)"
        skip=$((skip+1))
        continue
      fi

      if [ "$use_skopeo" = 1 ]; then
        local src_ref="$img"
        case "$src_ref" in
          *.*/*) ;;
          */*)   src_ref="docker.io/${src_ref}" ;;
          *)     src_ref="docker.io/library/${src_ref}" ;;
        esac
        echo "  · Copying [${d_arch}] ${img} -> ${d_arch}/${tar_name}"
        if skopeo --override-os linux --override-arch "$d_arch" \
          --tmpdir "${BACKUP_ROOT}/.tmp/skopeo" copy \
          "docker://${src_ref}" "docker-archive:${dest}:${img}"; then
          ok=$((ok+1))
        else
          echo "    !! failed to copy [${d_arch}]: ${img}" >&2
          rm -f "$dest"
          fail=$((fail+1))
        fi
      else
        echo "  · Pulling [${d_arch}] ${img}..."
        if docker pull --platform "linux/${d_arch}" "$img" >/dev/null 2>&1; then
          echo "  · Saving [${d_arch}] ${img} -> ${d_arch}/${tar_name}"
          if docker save "$img" -o "$dest"; then
            ok=$((ok+1))
          else
            echo "    !! failed to save [${d_arch}]: ${img}" >&2
            rm -f "$dest"
            fail=$((fail+1))
          fi
        else
          echo "    !! failed to pull [${d_arch}]: ${img}" >&2
          fail=$((fail+1))
        fi
      fi
    done
  done < <(default_docker_images | read_package_list)

  echo "done docker: ${ok} downloaded, ${skip} skipped, ${fail} failed"
}

download_python_packages() {
  local out_dir="${BACKUP_ROOT}/python-packages"
  echo "==================== PYTHON PACKAGES ===================="
  if ! command -v pip3 >/dev/null 2>&1 && ! command -v pip >/dev/null 2>&1; then
    echo "pip/pip3 not found; skipping python packages."
    return 0
  fi
  local pip_cmd="pip3"
  command -v pip3 >/dev/null 2>&1 || pip_cmd="pip"

  if [ "$LIST_ONLY" = 1 ]; then
    echo "Planned Python packages -> ${out_dir}"
    default_python_packages | read_package_list | sed 's/^/  · /'
    echo "dry-run only; no packages downloaded"
    return 0
  fi

  mkdir -p "$out_dir" "${BACKUP_ROOT}/.tmp/pip"
  mapfile -t pkgs < <(default_python_packages | read_package_list)
  
  echo "  · Downloading python packages to ${out_dir}..."
  if TMPDIR="${BACKUP_ROOT}/.tmp/pip" \
    $pip_cmd download --no-cache-dir -d "$out_dir" "${pkgs[@]}"; then
    echo "done python: all packages downloaded successfully"
  else
    echo "!! some python packages failed to download" >&2
  fi
}

download_golang_packages() {
  local out_dir="${BACKUP_ROOT}/golang-packages"
  echo "==================== GOLANG PACKAGES ===================="
  if ! command -v go >/dev/null 2>&1; then
    echo "go not found; skipping golang packages."
    return 0
  fi

  if [ "$LIST_ONLY" = 1 ]; then
    echo "Planned Golang packages (compiled to bin) -> ${out_dir}"
    default_golang_packages | read_package_list | sed 's/^/  · /'
    echo "dry-run only; no packages compiled"
    return 0
  fi

  mkdir -p "$out_dir" "${BACKUP_ROOT}/.tmp/go" "${BACKUP_ROOT}/.tmp/gomod" \
    "${BACKUP_ROOT}/.tmp/gobuild"
  export GOBIN="$(cd "$out_dir" && pwd)"
  local ok=0 fail=0

  while read -r pkg; do
    [ -z "$pkg" ] && continue
    local bname="${pkg%%@*}"
    bname="${bname##*/}"
    if [ -s "${out_dir}/${bname}" ]; then
      echo "  = OK    ${bname} (already exists)"
      continue
    fi
    echo "  · go install ${pkg} -> ${out_dir}"
    if TMPDIR="${BACKUP_ROOT}/.tmp/go" \
      GOMODCACHE="${BACKUP_ROOT}/.tmp/gomod" \
      GOCACHE="${BACKUP_ROOT}/.tmp/gobuild" \
      GOTOOLCHAIN=auto \
      go install "$pkg"; then
      ok=$((ok+1))
    else
      echo "    !! failed: ${pkg}" >&2
      fail=$((fail+1))
    fi
  done < <(default_golang_packages | read_package_list)

  echo "done golang: ${ok} compiled, ${fail} failed"
}

print_plan

if [ "$DO_APPS" = 1 ]; then
  for os in "${APP_OS_LIST[@]}"; do
    download_apps_for_os "$os"
  done
fi

if [ "$DO_ISO" = 1 ]; then
  download_isos
fi

if [ "$DO_FEDORA_REPO" = 1 ]; then
  download_fedora_repo
fi

if [ "$DO_UBUNTU_REPO" = 1 ]; then
  download_ubuntu_repo
fi

if [ "$DO_VSCODE" = 1 ]; then
  download_vscode_extensions
fi

if [ "$DO_DOCKER" = 1 ]; then
  download_docker_images
fi

if [ "$DO_PYTHON" = 1 ]; then
  download_python_packages
fi

if [ "$DO_GOLANG" = 1 ]; then
  download_golang_packages
fi

if [ "$DO_MAPS" = 1 ]; then
  download_maps
fi

if [ "$DO_AI_MODELS" = 1 ]; then
  download_ai_models
fi

if [ "$LIST_ONLY" != 1 ] && [ -d "${BACKUP_ROOT}/.tmp" ]; then
  chmod -R u+w "${BACKUP_ROOT}/.tmp" 2>/dev/null || true
  rm -rf "${BACKUP_ROOT}/.tmp"
fi

echo "==================== ALL DONE ===================="
echo "apps -> ${APP_OUT_DIR}    repo packages -> ${BACKUP_ROOT}/repo-packages    isos -> ${ISO_OUT_DIR}"
