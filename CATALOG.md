# 📚 Complete Offline Catalog & Field Manual

This document explains **what every component in `backup/` is for** and **how to
use it when the internet is completely unavailable**. For general installation
commands (`dnf`, `tar`, `AppImage`, `man`), see `README.md`.

---

## 1. Local AI Models (`backup/ai-models/`)

Compact, open-weight GGUF and ONNX models covering every offline AI task
without cloud APIs:

- **`qwen4-35b-a3b/` (`Qwen4-35B-A3B-UD-Q4_K_M-00001/00002.gguf` + `mmproj`)**
  - *Purpose:* Flagship 3-in-1 model (general chat, deep `thinking` reasoning,
    and native image/diagram/OCR vision). Uses Mixture-of-Experts (35B total,
    only ~3B active per token), running fast on CPU or integrated/discrete GPUs
    on 48-64 GB+ RAM hosts with up to 1M token context.
- **`gemma4-12b/` (`gemma-4-12b-it-Q4_K_M.gguf` + `mmproj-F16.gguf`)**
  - *Purpose:* Lightweight multimodal fallback (~7.5 GB) with native vision and
    audio support. Fits comfortably on any backup laptop with 16 GB RAM.
- **`qwen3-coder-30b/` (`Qwen3-Coder-30B-A3B-Instruct-Q4_K_M.gguf`)**
  - *Purpose:* Fast MoE coding and DevOps specialist (~19 GB, 3.3B active
    params). Ideal for local code agents (`OpenCode`, `Goose`, `Aider`,
    `Hermes`) on 24-32 GB+ RAM machines.
- **`embedder/` (`Qwen3-Embedding-0.6B-Q8_0.gguf`)**
  - *Purpose:* Multilingual (Russian + English) semantic vector embedding model
    with a 32K context window for local RAG search over offline documentation.
- **`reranker/` (`qwen3-reranker-0.6b-q8_0.gguf`)**
  - *Purpose:* Second-stage cross-encoder reranker for RAG pipelines; scores
    candidate document chunks for high-precision answers.
- **`stt/` (`parakeet-tdt-0.6b-v3-Q8_0.gguf` + `whisper-large-v3-turbo`)**
  - *Purpose:* Offline speech-to-text transcription of voice memos and videos.
    `Parakeet v3` transcribes Russian & English 5-10x faster on CPU; `Whisper
    large-v3-turbo` covers 99 languages.
- **`tts-piper/` (`ru_RU-irina-medium.onnx` + `en_US-lessac-medium.onnx`)**
  - *Purpose:* Instant offline neural text-to-speech in Russian and English on
    any CPU via `piper-tts`.

### Offline AI Quick-Start Recipes (Zero Internet)

```bash
# 1. Serve a local GGUF model with llama.cpp (OpenAI-compatible API on :8080)
#    Unpack backup/apps/ai/llama-cpp/linux-x64/*.tar.gz (or openvino build)
./llama-server \
  -m backup/ai-models/gemma4-12b/gemma-4-12b-it-Q4_K_M.gguf \
  --mmproj backup/ai-models/gemma4-12b/mmproj-F16.gguf \
  -c 32768 --port 8080

#    For split 2-part Qwen4 GGUF, pass shard 00001 to -m (00002 loads auto):
MODEL_DIR="backup/ai-models"
./llama-server \
  -m "${MODEL_DIR}/qwen4-35b-a3b/Qwen4-35B-A3B-UD-Q4_K_M-00001-of-00002.gguf" \
  --mmproj "${MODEL_DIR}/qwen4-35b-a3b/mmproj-F16.gguf" \
  -c 32768 --port 8080

# 2. Import a backed-up GGUF into local Ollama without internet:
GGUF="${MODEL_DIR}/qwen3-coder-30b/Qwen3-Coder-30B-A3B-Instruct-Q4_K_M.gguf"
printf 'FROM %s\n' "$(realpath "$GGUF")" > /tmp/Modelfile
ollama create qwen3-coder-local -f /tmp/Modelfile
ollama run qwen3-coder-local

# 3. Serve embeddings offline on :8081:
./llama-server -m backup/ai-models/embedder/Qwen3-Embedding-0.6B-Q8_0.gguf \
  --embedding --port 8081

# 4. Synthesize speech to WAV offline with Piper TTS:
tar -xzf backup/apps/ai/piper-tts/linux-x64/piper_linux_x86_64.tar.gz -C /tmp
echo "Offline local speech synthesis test without internet." | \
  /tmp/piper/piper \
  --model backup/ai-models/tts-piper/en_US-lessac-medium.onnx \
  --output_file /tmp/speech.wav
```

---

## 2. AI Runtimes, Agents & Editors (`backup/apps/ai/`)

- **`llama-cpp` & `llama-cpp-openvino`:** Reference C++ inference engine (`CPU`,
  `Vulkan`, and `OpenVINO` builds for AMD, NVIDIA, and Intel GPUs/CPUs). Zero
  dependencies; runs chat, vision, embeddings, and rerankers.
- **`lmstudio`:** Desktop GUI and local OpenAI server for `.gguf` models. Point
  its Models directory directly to `backup/ai-models/` for instant offline chat
  and PDF RAG.
- **`ollama`:** Local LLM daemon and CLI (`ollama serve` / `ollama run`), paired
  with the `open-webui` Docker container for a browser ChatGPT-like interface.
- **`jan`:** Lightweight offline ChatGPT-style desktop GUI with built-in GGUF
  loader.
- **`anythingllm`:** All-in-one desktop RAG workspace with embedded vector DB
  (LanceDB) - drop folders of PDFs/Markdown books and query them offline via
  local Ollama or LM Studio.
- **`hermes-agent`:** Autonomous self-improving CLI/gateway agent by Nous
  Research with persistent memory, local tool/shell execution, and native Ollama
  support.
- **`opencode`, `goose`, `aider-chat` (in `python-packages/`):** Offline-capable
  agentic coding assistants that edit code and run tests against your local
  `llama-server` or `ollama` (`OPENAI_API_BASE=http://127.0.0.1:8080/v1`).
- **`antigravity-ide` & `agy`:** Google Antigravity IDE and standalone CLI
  (including Linux, macOS, Windows, and Android Termux `arm64` builds).
- **`claude-code` & `codex`:** Anthropic Claude Code native standalone binaries
  and OpenAI Codex Rust CLI binaries (for hybrid/online recovery workstations).
- **`cursor` & `devin`:** AI-first code editors (VSCode-compatible forks;
  offline `.vsix` plugins install cleanly into both).
- **`buzz`:** Offline desktop GUI for audio/video transcription via Whisper.
- **`piper-tts`:** Standalone fast neural text-to-speech engine.

---

## 3. Offline Maps & Desktop GIS (`backup/maps/` & `backup/apps/gis/`)

### Map Files (`backup/maps/`)

1. **`maps/osmand/*.obf.zip`** (`World_basemap_2`, `Georgia_asia_2`,
   `Russia_moscow_asia_2`, `Russia_moskovskaya-oblast_asia_2`):
   - *Use:* Unzip `.obf` files into OsmAnd's storage folder on Android
     (`Android/data/net.osmand.plus/files/` or import via OsmAnd file manager).
2. **`maps/organicmaps/*.mwm`** (`World.mwm`, `WorldCoasts.mwm`, `Georgia.mwm`,
   `Russia_Moscow.mwm`, `Russia_Moscow_Oblast_East.mwm`,
   `Russia_Moscow_Oblast_West.mwm`):
   - *Use:* Copy `.mwm` files into Organic Maps folder on Android or Desktop
     Linux (`~/.local/share/OMaps/` or import directly inside the app).
3. **`maps/geofabrik/*.osm.pbf`** (`georgia-latest.osm.pbf`,
   `central-fed-district-latest.osm.pbf` covering Moscow & Moscow Oblast):
   - *Use:* Raw OpenStreetMap vector databases for desktop GIS analysis in
     `QGIS`, street-level editing/search in `JOSM`, or custom tile generation.

### Desktop GIS & GPS Tools (`backup/apps/gis/` + Fedora RPMs)

- **`qgis` (Fedora RPM + macOS `.dmg`):** Full desktop Geographic Information
  System - loads `.osm.pbf`, GeoTIFF satellite imagery, and SRTM elevation data
  (terrain profiles, line-of-sight radio coverage).
- **`gpxsee` (Fedora RPM + Win + Mac):** Fast viewer for `.gpx`, `.kml`, and
  `.fit` GPS tracks overlaid on offline maps.
- **`qmapshack` & `viking` (Fedora RPMs):** Expedition route planners with
  offline topo maps and elevation profiles.
- **`josm` (`josm-tested.jar`):** Cross-platform Java OpenStreetMap viewer and
  editor (`java -jar backup/apps/gis/josm/linux-x64/josm-tested.jar`).
- **`maptiler/tileserver-gl` (in `docker-images/`):** Serves offline `.mbtiles`
  maps as an interactive web map across a local LAN.

---

## 4. Desktop & CLI Applications by Category (`backup/apps/`)

### `browsers/` - Web Browsers
- `google-chrome`, `brave`, `firefox`, `floorp` (privacy Firefox fork),
  `vivaldi`, `opera`, `tor-browser` (anonymous Onion/Tor routing).

### `office/` - Office Suites, Notes & Text/Code Editors
- `libreoffice` + `libreoffice-langpack-ru`: Full offline office suite (Writer,
  Calc, Impress, Draw).
- `onlyoffice`: High-compatibility DOCX/XLSX/PPTX desktop editors.
- `obsidian` & `joplin`: Local-first Markdown knowledge bases and encrypted
  note vaults.
- `neovim`: Extensible terminal modal editor.
- `helix` (`hx`): Zero-config Rust terminal IDE with built-in Treesitter and LSP
  (requires zero internet plugins to work out of the box).
- `micro`: Intuitive single-binary terminal editor with standard `Ctrl+S/C/V`
  shortcuts for quick server config edits.
- `sublime-text` & `notepad-plus-plus` (Win) & `kate` (Fedora RPM): Fast native
  GUI text/code editors capable of opening multi-gigabyte log files.

### `dev/` & `languages/` - IDEs, Binary Analysis & Toolchains
- `vscode`, `vscodium`, `zed`, `pycharm-community`, `intellij-community`, `git`:
  Core software engineering IDEs (pair with `backup/vscode-extensions/*.vsix`).
- `imhex`: Reverse-engineering HEX editor for inspecting firmware dumps, disk
  partitions, ELF/PE binaries, and binary protocols.
- `python`, `uv` (fast offline-capable Python project/venv manager), `golang`,
  `nodejs`, `openjdk-temurin` (JDK 21 & JDK 8), `rust` (`rustup-init`).

### `database/` - SQL Clients & Offline DBeaver JDBC Drivers
- `dbeaver`: Universal GUI client for PostgreSQL, MySQL, MariaDB, SQLite,
  ClickHouse, and more.
- `jdbc-postgresql`, `jdbc-mariadb`, `jdbc-mysql`, `jdbc-sqlite`,
  `jdbc-clickhouse` (`.jar` files):
  - *Why essential:* DBeaver Community does NOT bundle database `.jar` drivers
    and tries to fetch them from Maven Central on first connect!
  - *Offline setup in DBeaver:* `Database -> Driver Manager -> <DB> -> Edit ->
    Libraries -> Add File` -> pick the `.jar` from
    `backup/apps/database/jdbc-*/linux-x64/*.jar`.
- `sqlitebrowser`: Standalone visual editor for `.sqlite`, `.db`, and `.mbtiles`
  files (needs zero external drivers).

### `containers/`, `k8s/`, `helm-plugins/`, `iac/`, `cloud/`
- **Containers:** `docker-desktop`, `docker-engine` (static binaries),
  `docker-compose`, `podman-desktop`, `rancher-desktop`, `nerdctl-full`
  (standalone containerd + CNI + BuildKit bundle), `trivy` (vulnerability
  scanner), `dive` (image layer inspector), `lazydocker` (terminal Docker UI).
- **Kubernetes (`k8s/`):**
  - `k3s` + `k3s-airgap-images` (`amd64` & `arm64`): Complete single-binary CNCF
    Kubernetes cluster that boots 100% air-gapped without internet;
  - `kind` & `minikube`: Local dev Kubernetes clusters;
  - `talosctl`: CLI to bootstrap/manage immutable Talos Kubernetes OS nodes;
  - `kubectl`, `kustomize`, `helm`, `helmfile`, `k9s` (TUI), `stern` (multi-pod
    log tailing), `kubectx` & `kubens`, `cilium-cli`, `istioctl`, `argocd`,
    `flux`, `kops`.
- **Helm Plugins (`helm-plugins/`):** `helm-diff` (required by `helmfile`),
  `helm-secrets` (SOPS/age encrypted values), `helm-unittest`, `helm-cm-push`,
  `helm-s3`, `helm-git`.
- **IaC (`iac/`):** `terraform`, `opentofu`, `terragrunt`, `tflint`, `packer`,
  `pulumi`.
- **Cloud (`cloud/`):** `awscli` v2, `gcloud` SDK, `rclone` (Swiss-army sync for
  S3, SFTP, WebDAV, SMB, and encrypted backups).

### `security/`, `network/`, `remote/`, `comms/`
- **Security:** `keepassxc` & `bitwarden` (offline/self-hosted password
  managers), `veracrypt` (disk/container encryption), `sops` & `age` (GitOps
  file encryption), `vault` & `openbao` (secrets servers/CLIs), `step-cli`
  (private offline Root CA & TLS certificate generator), `mkcert` (1-command
  local HTTPS certs).
- **Network:** `wireshark` (Win/Mac + Fedora RPM), `nmap` (Win/Mac + Fedora
  RPM), `winmtr`, `postman`, `insomnia`, `httpie-desktop`, `wireguard`,
  `v2rayn` (Xray/Sing-box GUI proxy client).
- **Remote Access:** `rustdesk` (self-hosted open-source remote desktop client,
  pairs with `rustdesk-server` Docker image on LAN!), `tabby` & `termius` &
  `putty` & `teraterm` (SSH/Serial terminals), `winscp` (SFTP), `tigervnc`.
- **Communications:** `telegram`, `slack`, `zoom`, `discord`, `thunderbird`
  (full offline IMAP/POP3/PGP email & calendar client).

### `media/`, `cad/`, `arduino/`, `virtualization/`, `utils/`
- **Media:** `obs-studio`, `kdenlive`, `shotcut`, `openshot` (video editing &
  recording); `gimp`, `krita`, `blender` (2D/3D graphics); `audacity` (audio);
  `vlc`, `handbrake`, `ffmpeg` (static builds), `yt-dlp`, `k-lite-codec-pack`,
  `pdfarranger` (Fedora RPM) & `stirling-pdf` (Docker).
- **CAD / 3D Printing:** `freecad` (parametric 3D CAD), `openscad` (scripted
  CAD), `librecad` (2D DWG/DXF), `sweethome3d` (interior/floor planning),
  `kicad` (electronics schematic & PCB design), `orcaslicer` (3D printer G-code
  slicer).
- **Arduino / Embedded:** `arduino-ide`, `arduino-cli`,
  `arduino-lab-micropython` (plus `esptool` & `minicom` in Fedora/Python).
- **Virtualization:** `virtualbox`, `vagrant` (plus `qemu-kvm` & `virt-manager`
  in Fedora RPMs).
- **Utilities:** `localsend` (zero-internet LAN file transfer across Linux, Win,
  Mac, and Android), `syncthing` (continuous P2P folder sync across devices),
  `scrcpy` (control Android phone screen over USB), `rufus` & `balena-etcher`
  (USB flashers), `drawio` (architecture diagrams), `7zip`, `copyq` & `maccy`,
  `qbittorrent`, `sysinternals-suite`, `steam`.

### `ru/` - Isolated Russian Software Folder (`backup/apps/ru/`)
Kept strictly isolated in a single directory for clean separation:
- `yc`: Yandex Cloud CLI (`linux`, `macos`, `windows`).
- `2gis`: 2GIS offline city directory & navigator Android `.apk`.
- `ru/mobile-pulled/<device>/`: Per-device destination used by
  `scripts/adb_pull_phone_apps.sh` for regional non-financial navigation,
  transit, and utility APK bundles.

---

## 5. Android Phone Toolkit (`backup/apps/mobile/` & `mobile-pulled/`)

### Auto-Downloaded Clean APKs (`backup/apps/mobile/` - 35 international apps)
- **Offline Navigation & GPS:** `osmand` (full F-Droid OsmAnd~ build with
  unlimited offline `.obf` maps), `organicmaps` (fast offline `.mwm` maps &
  hiking trails), `gpstest` (GNSS satellite diagnostics).
- **Zero-Internet & Encrypted Comms:** `briar` (peer-to-peer encrypted messaging
  over Bluetooth and local Wi-Fi with zero internet or cell towers!),
  `telegram-android` (direct vendor APK without Play Store censorship).
- **LAN File Sync & Remote Control:** `localsend` (offline LAN AirDrop to PC),
  `syncthing-fork` (P2P folder sync with PC), `rustdesk` (remote desktop over
  LAN), `ardp` (RDP client).
- **Passwords & 2FA:** `keepassdx` (opens desktop KeePassXC `.kdbx` vaults
  offline), `bitwarden-android`, `aegis` (open-source 2FA authenticator with
  encrypted offline backup export).
- **eSIM, Hardware, Diagnostics & System:** `esim-on-sim` (manage eSIM profiles
  on physical removable eUICC cards without vendor cloud lock-in), `shizuku`
  (ADB system API bridge used by `esim-on-sim` and `canta`), `canta` (remove
  bloatware offline without root), `termux` (full Linux shell on Android; pairs
  with `backup/apps/ai/agy/android-arm64/`!), `cpux` (hardware specs), `wifiman`
  (Wi-Fi spectrum/LAN scanner), `haven` (turns a spare phone into an offline
  motion/sound/light security sensor), `opencamera`, `vlc-android`, `rar`,
  `fdroid`, `droidify`.
- **VPN, Proxy & Censorship Bypass:** `wireguard`, `openvpn`, `amneziavpn`,
  `exclave` (SagerNet/Sing-box), `v2rayng`, `happ`, `ceno` (P2P browser),
  `brave-android`, `vivaldi-android`, `fennec` (Firefox F-Droid), `duckduckgo`.

### Phone-Pulled Split & Vendor APKs (`scripts/adb_pull_phone_apps.sh`)
Pulls exact signed single & split APKs (`base.apk` + `split_config.*.apk`),
`SHA256SUMS`, and `MANIFEST.tsv` directly from connected Android devices into
per-device directories over USB without touching Play Store or Cloudflare
mirrors (personal device slugs and private package lists live in gitignored
`scripts/private/phone_apps.private.sh`; see `.sample`):
- `backup/apps/mobile-pulled/<device>/oem/`: Vendor camera, gallery, IR/sensor,
  and hardware utility apps.
- `backup/apps/mobile-pulled/<device>/user/`: Non-bloatware user-installed
  (`pm list packages -3`) international productivity, media, map, diagnostic,
  printing, SSH/VPN, browser, and AI apps.
- `backup/apps/private-sensitive/<device>/` (mode `0700`): Isolated local vault
  for banking, payment, crypto-wallet, hardware-wallet, carrier, and 2FA apps.
- `backup/apps/ru/mobile-pulled/<device>/`: Isolated regional non-financial
  navigation, transit, and utility split-APK bundles.

---

## 6. Bootable OS, Server, Special & Rescue ISOs (`backup/iso/` - 39 images)

- **Desktop Linux (`amd64` + `arm64`, full editions only):**
  `fedora-workstation` (GNOME), `fedora-kde-desktop` (KDE Plasma),
  `ubuntu-desktop-lts` (26.04 LTS).
- **Server & Immutable Container OS (`amd64` + `arm64`):**
  `fedora-coreos` (immutable container host), `fedora-server` (full offline
  DVD), `ubuntu-server-lts`, `debian-dvd` (full offline DVD-1) +
  `debian-netinst`, `rocky-server` (RHEL-compatible Rocky 10), `alpine-server`
  (ultra-light RAM/Docker OS).
- **Special-Purpose Appliances:** `proxmox-ve` (`amd64` + `arm64` bare-metal
  KVM/LXC hypervisor), `truenas-scale` (`amd64` ZFS NAS), `talos` (`amd64` +
  `arm64` immutable Kubernetes OS), `openwrt` (`x64` + `arm64` EFI router &
  firewall), `kali-installer` (`amd64` + `arm64` security auditing).
- **Rescue & Disk Recovery:** `systemrescue`, `gparted-live`, `clonezilla-live`,
  `rescuezilla`, `redorescue`, `hirens-bootcd-pe` (Windows PE repair), `ubcd`
  (BIOS/hardware diagnostics), `fedora-rescue-arm64` (ARM64 Linux rescue &
  chroot), `ventoy-linux` & `ventoy-windows` (multi-ISO bootable USB creator).

---

## 7. Multi-Arch Server Docker Stack (`backup/docker-images/` - 60 x 2 arches)

Every image is saved with an **exact immutable version tag** in both `amd64/`
and `arm64/` subdirectories (`docker load -i <file.tar>`):

- **Base OS:** `ubuntu:26.04`, `debian:13.8-slim`, `alpine:3.25.0`,
  `rockylinux:10.3`, `busybox:1.38.0`.
- **Language Runtimes:** `python:3.14.10-slim`, `golang:1.26.11-alpine`,
  `node:24.23.0-alpine`, `eclipse-temurin:21.0.13_9-jdk-alpine`,
  `rust:1.99.1-slim`, `ruby:4.0.10-slim`, `php:8.5.13-fpm-alpine`.
- **Web & Reverse Proxies:** `nginx:1.31.10-alpine`, `httpd:2.4.71-alpine`,
  `traefik:v3.8.1`, `caddy:2.11.9-alpine`, `haproxy:3.5.0-alpine`,
  `envoyproxy/envoy:v1.39.6`.
- **Databases, Vector, Analytics & Caches:** `postgres:18.7-alpine`,
  `pgvector/pgvector:0.8.7-pg18` (AI vector DB), `mysql:9.7.4`,
  `mariadb:12.3.4`, `mongo:8.3.17`, `redis:8.8.5-alpine`,
  `valkey/valkey:9.2.1-alpine`, `memcached:1.6.46-alpine`,
  `clickhouse-server:26.11.13-alpine`, `elasticsearch:9.5.7`.
- **Messaging & Event Streaming:** `rabbitmq:4.4.1-management-alpine`,
  `nats:2.12.15-alpine`, `apache/kafka:4.4.0` (KRaft mode).
- **Self-Hosted LAN Services:**
  - `registry:3.1.3` & `project-zot/zot:v2.1.24`: Local Docker & Helm OCI
    registries so LAN servers can `docker pull` offline;
  - `dxflrs/garage:v2.6.0`: Lightweight S3-compatible object storage;
  - `gitea/gitea:1.26.4`: Self-hosted Git + CI server;
  - `hashicorp/vault:1.21.4` & `keycloak:26.8.2`: Secrets management & SSO/OIDC;
  - `nextcloud:33.0.11-apache`: Private LAN file cloud & collaborative docs;
  - `rustdesk/rustdesk-server:1.1.16`: Private LAN remote-desktop relay (`hbbs`
    + `hbbr`) for all desktop/mobile RustDesk clients;
  - `coredns:1.14.7` & `adguardhome:v0.107.80`: Local LAN DNS & ad-blocking;
  - `wg-easy:15.5.0`: WireGuard VPN server with web admin UI;
  - `maptiler/tileserver-gl:v5.7.0`: Offline LAN web map server;
  - `stirlingtools/stirling-pdf:3.5.0`: Offline browser PDF editor, merger &
    OCR suite;
  - `portainer-ce:2.39.9-alpine` & `nicolaka/netshoot:v0.16`: Docker GUI &
    network diagnostics container.
- **Observability, CI/CD & Local AI:** `prometheus:v3.16.0`,
  `node-exporter:v1.11.1`, `alertmanager:v0.29.0`, `grafana:13.4.0`,
  `loki:3.7.11`, `victoria-metrics:v1.139.0`, `uptime-kuma:2.5.13`,
  `jenkins:2.580.3-lts-jdk21`, `sonarqube:26.12.0.136340-community`,
  `gitlab-runner:v19.6.2`, `terraform:1.17.3`, `aws-cli:2.39.7`,
  `ollama:0.40.21`, `open-webui:v0.14.0` (browser ChatGPT UI for local Ollama).
