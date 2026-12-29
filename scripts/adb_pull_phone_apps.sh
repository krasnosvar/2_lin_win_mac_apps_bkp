#!/usr/bin/env bash
#
# adb_pull_phone_apps.sh - pull OEM apps, general user-installed APK bundles
# (including split_config.*.apk), and isolated sensitive/regional packages from
# a connected Android device over USB ADB.
#
# Personal device model mappings, banking apps, crypto wallets, and regional
# carrier lists belong in gitignored scripts/private/phone_apps.private.sh
# (see scripts/private/phone_apps.private.sh.sample).
#
# Layout & separation rule:
#   - OEM camera/hardware/utility apps ->
#       backup/apps/mobile-pulled/<device>/oem/<package>/
#   - General international user apps ->
#       backup/apps/mobile-pulled/<device>/user/<package>/
#   - Banking, crypto wallets, payments & 2FA (mode 0700) ->
#       backup/apps/private-sensitive/<device>/<package>/
#   - Isolated regional (ru) non-financial apps ->
#       backup/apps/ru/mobile-pulled/<device>/<package>/
#
# Usage:
#   ./scripts/adb_pull_phone_apps.sh
#   ./scripts/adb_pull_phone_apps.sh --list
#   ./scripts/adb_pull_phone_apps.sh --phone <device-slug>
#   ./scripts/adb_pull_phone_apps.sh --serial <adb-serial>
#   ./scripts/adb_pull_phone_apps.sh --curated-only
#   ./scripts/adb_pull_phone_apps.sh --out /mnt/usb/bkp/backup
#   ./scripts/adb_pull_phone_apps.sh --restore-cmd [--phone <device-slug>]
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
BACKUP_ROOT="${BACKUP_ROOT:-${REPO_DIR}/backup}"
PRIVATE_CONF="${PRIVATE_CONF:-${SCRIPT_DIR}/private/phone_apps.private.sh}"
ADB_BIN="${ADB_BIN:-adb}"
LIST_ONLY=0
SHOW_RESTORE=0
CURATED_ONLY=0
PHONE_SLUG=""
SERIAL=""

usage() {
  sed -n '2,28p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

while [ $# -gt 0 ]; do
  case "$1" in
    --list) LIST_ONLY=1; shift ;;
    --out|--output-dir) BACKUP_ROOT="$2"; shift 2 ;;
    --phone) PHONE_SLUG="$2"; shift 2 ;;
    --serial|-s) SERIAL="$2"; shift 2 ;;
    --curated-only) CURATED_ONLY=1; shift ;;
    --restore-cmd) SHOW_RESTORE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "ERROR: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

# Default hooks (overridden when gitignored PRIVATE_CONF exists)
private_detect_phone_slug() { return 1; }
private_oem_packages() { :; }
private_sensitive_packages() { :; }
private_user_packages() { :; }
private_ru_packages() { :; }

if [ -f "$PRIVATE_CONF" ]; then
  # shellcheck disable=SC1090
  . "$PRIVATE_CONF"
fi

if [ "$SHOW_RESTORE" = 1 ]; then
  target_slug="${PHONE_SLUG:-<device-slug>}"
  cat <<EOF
# Restore pulled split-APK bundles for ${target_slug}:
for d in \\
  backup/apps/mobile-pulled/${target_slug}/user/* \\
  backup/apps/mobile-pulled/${target_slug}/oem/* \\
  backup/apps/private-sensitive/${target_slug}/* \\
  backup/apps/ru/mobile-pulled/${target_slug}/*; do
  [ -d "\$d" ] || continue
  echo "Installing \$(basename "\$d")..."
  adb install-multiple -r "\$d"/*.apk
done
EOF
  exit 0
fi

clean_list() {
  sed -E 's/#.*$//; /^[[:space:]]*$/d; s/^[[:space:]]+//; s/[[:space:]]+$//'
}

oem_packages() {
  cat <<'EOF'
com.android.camera
com.android.deskclock
com.android.soundrecorder
EOF
  private_oem_packages
}

intl_packages() {
  cat <<'EOF'
# Productivity, office & cloud storage
com.todoist
com.microsoft.office.officehubrow
com.microsoft.office.outlook
com.microsoft.skydrive
com.google.android.apps.docs
com.google.android.apps.subscriptions.red
com.google.android.apps.docs.editors.docs
com.google.android.apps.docs.editors.sheets
com.google.android.apps.nbu.files
com.google.android.apps.translate
com.google.android.apps.youtube.creator
com.google.android.calendar
# Photo, video, audio & media tools
com.adobe.lrmobile
com.adobe.premiere
com.blackmagicdesign.android.blackmagiccam
com.astrapaging.vff
com.instagram.basel
com.lemon.lvoverseas
com.wondershare.filmorago
com.shazam.android
org.videolan.vlc
net.sourceforge.opencamera
# Offline maps, sensors, diagnostics & printing
net.osmand.plus
app.organicmaps
com.mapswithme.maps.pro
com.vitotechnology.StarWalk2Free
org.nixgame.bubblelevel
org.nixgame.ruler
jp.co.canon.bsd.ad.pixmaprint
com.cpuid.cpu_z
com.abs.cpu_z_advance
com.ytheekshana.deviceinfo
com.chartcross.gpstest
com.android.gpstest
com.ubnt.usurvey
com.ghisler.android.TotalCommander
# DevOps, SSH, rootless tools, VPN & browsers
com.termux
org.fdroid.fdroid
moe.shizuku.privileged.api
me.timschneeberger.shizustore
io.github.samolego.canta
com.server.auditor.ssh.client
com.sonelli.juicessh
com.grafana.oncall.prod
com.Slack
com.discord
com.microsoft.teams
com.whatsapp
us.zoom.videomeetings
com.blancvpn.app
com.redshieldvpn.app
org.outline.android.client
com.wireguard.android
de.blinkt.openvpn
com.github.dyhkwong.sagernet
su.happ.proxyutility
com.mikrotik.android.tikapp
com.mikrotik.android.freevpn
org.zwanoo.android.speedtest
com.brave.browser
com.duckduckgo.mobile.android
com.microsoft.emmx
com.opera.browser
com.vivaldi.browser
org.mozilla.firefox
# Cloud AI assistants
com.openai.chatgpt
com.anthropic.claude
ai.mistral.chat
ai.perplexity.app.android
com.deepseek.chat
com.tongyi.intl
ai.qwenlm.chat.android
com.moonshot.kimichat
kling.ai.video.chat
com.google.android.apps.labs.language.tailwind
EOF
  private_user_packages
}

sensitive_packages() {
  private_sensitive_packages
}

ru_packages() {
  private_ru_packages
}

# Vendor/partner bloatware excluded from automatic "-3" user-app discovery
is_bloatware_pkg() {
  case "$1" in
    cn.wps.*|com.mi.global.shop|com.miui.android.fashiongallery|\
    com.mi.globalbrowser|com.miui.player|com.miui.videoplayer|\
    com.xiaomi.mipicks|com.xiaomi.discover|com.xiaomi.glgm|\
    com.mi.appfinder|com.mi.globalminusscreen|com.miui.msa.*|\
    com.miui.analytics|com.miui.securityadd|com.facebook.*|\
    com.microsoft.appmanager|com.zhiliaoapp.musically|com.booking|\
    com.einnovation.temu|com.amazon.mShop.*|com.linkedin.android|\
    pin.android|com.dobest.*|com.easycontrol.*|com.prize.*|com.pri.*|\
    com.google.android.safetycore|com.google.android.apps.carrier.carrierwifi|\
    com.google.android.youtube|com.google.android.apps.youtube.music|\
    com.google.android.videos|com.google.android.apps.tachyon|\
    com.google.android.apps.wellbeing|com.google.android.apps.safetyhub|\
    com.google.android.projection.gearhead|com.google.android.marvin.talkback|\
    com.google.android.contactkeys)
      return 0 ;;
    *)
      return 1 ;;
  esac
}

# Generic + private detection for banking, crypto wallets, payments, and 2FA
is_sensitive_pkg() {
  local p="$1" low="${1,,}"
  if sensitive_packages | clean_list | grep -qxF "$p"; then
    return 0
  fi
  case "$low" in
    *bank*|*fintech*|*wallet*|*crypto*|*bitcoin*|*metamask*|*phantom*|\
    *rabby*|*ledger*|*trezor*|*tangem*|*safepal*|*exodus*|*electrum*|\
    *monero*|*tonkeeper*|*ton_keeper*|*mytonwallet*|*solflare*|*keplr*|\
    *uniswap*|*oneinch*|*1inch*|*binance*|*bybit*|*okex*|*okx*|\
    *coinbase*|*kraken*|*kucoin*|*bitget*|*mexc*|*trustapp*|\
    *authenticator*|*aegis*|*bitwarden*|*keepass*|*1password*)
      return 0 ;;
    *)
      return 1 ;;
  esac
}

is_ru_pkg() {
  local p="$1"
  case "$p" in
    ru.*|com.yandex.*) return 0 ;;
  esac
  ru_packages | clean_list | grep -qxF "$p"
}

detect_phone_slug() {
  local brand market model device key raw
  brand="$("$ADB_BIN" -s "$SERIAL" shell getprop ro.product.brand \
    | tr -d '\r')"
  market="$("$ADB_BIN" -s "$SERIAL" shell getprop ro.product.marketname \
    | tr -d '\r')"
  model="$("$ADB_BIN" -s "$SERIAL" shell getprop ro.product.model \
    | tr -d '\r')"
  device="$("$ADB_BIN" -s "$SERIAL" shell getprop ro.product.device \
    | tr -d '\r')"

  key="${brand,,}:${market,,}:${model,,}:${device,,}"
  if private_detect_phone_slug "$key"; then
    return
  fi

  raw="${market:-${brand}-${model}}"
  raw="$(printf '%s' "$raw" | tr '[:upper:]' '[:lower:]' \
    | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')"
  echo "${raw:-android-phone}"
}

command -v "$ADB_BIN" >/dev/null 2>&1 || {
  echo "ERROR: $ADB_BIN not found" >&2
  exit 1
}

if [ -z "$SERIAL" ]; then
  SERIAL="$("$ADB_BIN" devices | awk 'NR>1 && $2=="device" {print $1; exit}')"
fi

if [ -z "$SERIAL" ]; then
  if [ "$LIST_ONLY" = 1 ]; then
    slug="${PHONE_SLUG:-<device-slug>}"
    echo "No active ADB phone attached; configured layout for ${slug}:"
    echo "--- OEM -> ${BACKUP_ROOT}/apps/mobile-pulled/${slug}/oem ---"
    oem_packages | clean_list | sed 's/^/  * /'
    echo "--- User -> ${BACKUP_ROOT}/apps/mobile-pulled/${slug}/user ---"
    intl_packages | clean_list | sed 's/^/  * /'
    echo "--- Sensitive -> ${BACKUP_ROOT}/apps/private-sensitive/${slug} ---"
    echo "  (mode 0700; configured via gitignored PRIVATE_CONF + heuristics)"
    echo "--- Russian -> ${BACKUP_ROOT}/apps/ru/mobile-pulled/${slug} ---"
    ru_packages | clean_list | sed 's/^/  * /'
    exit 0
  fi
  echo "ERROR: no authorized Android device found in 'adb devices'." >&2
  exit 1
fi

if [ -z "$PHONE_SLUG" ]; then
  PHONE_SLUG="$(detect_phone_slug)"
fi

BRAND="$("$ADB_BIN" -s "$SERIAL" shell getprop ro.product.brand | tr -d '\r')"
MARKET="$("$ADB_BIN" -s "$SERIAL" shell getprop ro.product.marketname \
  | tr -d '\r')"
MODEL="$("$ADB_BIN" -s "$SERIAL" shell getprop ro.product.model | tr -d '\r')"
REL="$("$ADB_BIN" -s "$SERIAL" shell getprop ro.build.version.release \
  | tr -d '\r')"

PHONE_BASE="${BACKUP_ROOT}/apps/mobile-pulled/${PHONE_SLUG}"
OEM_OUT="${PHONE_BASE}/oem"
USER_OUT="${PHONE_BASE}/user"
SENS_ROOT="${BACKUP_ROOT}/apps/private-sensitive"
SENS_OUT="${SENS_ROOT}/${PHONE_SLUG}"
RU_OUT="${BACKUP_ROOT}/apps/ru/mobile-pulled/${PHONE_SLUG}"

echo "Connected phone: ${BRAND} ${MARKET:-$MODEL} (${MODEL}, Android ${REL})"
echo "Target slug:     ${PHONE_SLUG}"

INSTALLED_ALL="$("$ADB_BIN" -s "$SERIAL" shell pm list packages --user 0 \
  | cut -d: -f2 | tr -d '\r' | sort -u)"
INSTALLED_3RD="$("$ADB_BIN" -s "$SERIAL" shell pm list packages -3 --user 0 \
  | cut -d: -f2 | tr -d '\r' | sort -u)"
INSTALLED_VER="$("$ADB_BIN" -s "$SERIAL" shell \
  pm list packages --show-versioncode --user 0 | tr -d '\r')"

OEM_LIST="$(oem_packages | clean_list | while read -r p; do
  [ -n "$p" ] && grep -qxF "$p" <<< "$INSTALLED_ALL" && echo "$p" || true
done | sort -u)"

SENS_CANDIDATES="$(
  {
    sensitive_packages | clean_list
    if [ "$CURATED_ONLY" != 1 ]; then
      while read -r p; do
        [ -n "$p" ] && is_sensitive_pkg "$p" && echo "$p" || true
      done <<< "$INSTALLED_3RD"
    fi
  } | sort -u
)"
SENS_LIST="$(while read -r p; do
  [ -z "$p" ] && continue
  grep -qxF "$p" <<< "$INSTALLED_ALL" || continue
  grep -qxF "$p" <<< "$OEM_LIST" && continue
  is_bloatware_pkg "$p" && continue
  echo "$p"
done <<< "$SENS_CANDIDATES")"

RU_CANDIDATES="$(
  {
    ru_packages | clean_list
    if [ "$CURATED_ONLY" != 1 ]; then
      while read -r p; do
        [ -n "$p" ] && is_ru_pkg "$p" && echo "$p" || true
      done <<< "$INSTALLED_3RD"
    fi
  } | sort -u
)"
RU_LIST="$(while read -r p; do
  [ -z "$p" ] && continue
  grep -qxF "$p" <<< "$INSTALLED_ALL" || continue
  grep -qxF "$p" <<< "$OEM_LIST" && continue
  grep -qxF "$p" <<< "$SENS_LIST" && continue
  is_bloatware_pkg "$p" && continue
  is_sensitive_pkg "$p" && continue
  echo "$p"
done <<< "$RU_CANDIDATES")"

USER_CANDIDATES="$(
  {
    intl_packages | clean_list
    if [ "$CURATED_ONLY" != 1 ]; then
      echo "$INSTALLED_3RD"
    fi
  } | sort -u
)"
USER_LIST="$(while read -r p; do
  [ -z "$p" ] && continue
  grep -qxF "$p" <<< "$INSTALLED_ALL" || continue
  grep -qxF "$p" <<< "$OEM_LIST" && continue
  grep -qxF "$p" <<< "$SENS_LIST" && continue
  grep -qxF "$p" <<< "$RU_LIST" && continue
  is_bloatware_pkg "$p" && continue
  is_sensitive_pkg "$p" && continue
  is_ru_pkg "$p" && continue
  echo "$p"
done <<< "$USER_CANDIDATES")"

if [ "$LIST_ONLY" != 1 ]; then
  mkdir -p "$PHONE_BASE" "$SENS_ROOT"
  chmod 0700 "$SENS_ROOT"
  mkdir -p "$SENS_OUT"
  chmod 0700 "$SENS_OUT"
  printf '%s\n' "$INSTALLED_ALL" > "${PHONE_BASE}/packages_user0.txt"
  MANIFEST="${PHONE_BASE}/MANIFEST.tsv"
  printf 'category\tpackage\tversion_code\tapk_files\tsize_bytes\n' \
    > "$MANIFEST"
fi

get_vcode() {
  local pkg="$1"
  grep -E "^package:${pkg} versionCode:" <<< "$INSTALLED_VER" \
    | head -n 1 | awk -F'versionCode:' '{print $2}' | tr -d '[:space:]'
}

pull_list() {
  local category="$1" label="$2" base_dir="$3" pkg_list="$4"
  local ok=0 skip=0
  echo "========== ${label} -> ${base_dir} =========="
  while read -r pkg; do
    [ -z "$pkg" ] && continue
    local vcode dest
    vcode="$(get_vcode "$pkg")"
    vcode="${vcode:-0}"
    dest="${base_dir}/${pkg}"

    if [ "$LIST_ONLY" != 1 ] && compgen -G "${dest}/*.apk" >/dev/null \
      && [ -f "${dest}/VERSION" ] \
      && [ "$(cat "${dest}/VERSION")" = "$vcode" ]; then
      local cnt bytes
      cnt="$(find "$dest" -maxdepth 1 -name '*.apk' | wc -l)"
      bytes="$(du -sb "$dest"/*.apk | awk '{s+=$1} END {print s+0}')"
      printf '%s\t%s\t%s\t%s\t%s\n' \
        "$category" "$pkg" "$vcode" "$cnt" "$bytes" >> "$MANIFEST"
      echo "  = OK    ${pkg} (v${vcode}, already pulled)"
      skip=$((skip + 1))
      continue
    fi

    mapfile -t paths < <("$ADB_BIN" -s "$SERIAL" shell pm path --user 0 \
      "$pkg" </dev/null | cut -d: -f2 | tr -d '\r' | sed '/^$/d')
    [ "${#paths[@]}" -gt 0 ] || continue
    echo "  + PULL  ${pkg} (v${vcode}, ${#paths[@]} APK file(s))"
    [ "$LIST_ONLY" = 1 ] && continue

    rm -rf "$dest"
    mkdir -p "$dest"
    if [ "$category" = "sensitive" ]; then
      chmod 0700 "$dest"
    fi
    local p idx=0
    for p in "${paths[@]}"; do
      local fname
      fname="$(basename "$p")"
      if [ -e "${dest}/${fname}" ]; then
        fname="${idx}_${fname}"
      fi
      "$ADB_BIN" -s "$SERIAL" pull -q "$p" "${dest}/${fname}" </dev/null
      idx=$((idx + 1))
    done
    printf '%s\n' "$vcode" > "${dest}/VERSION"
    if command -v sha256sum >/dev/null 2>&1; then
      ( cd "$dest" && sha256sum ./*.apk > SHA256SUMS )
    fi
    local bytes
    bytes="$(du -sb "$dest"/*.apk | awk '{s+=$1} END {print s+0}')"
    printf '%s\t%s\t%s\t%s\t%s\n' \
      "$category" "$pkg" "$vcode" "${#paths[@]}" "$bytes" >> "$MANIFEST"
    ok=$((ok + 1))
  done <<< "$pkg_list"
  echo "done ${label}: ${ok} pulled, ${skip} up-to-date"
}

pull_list "oem"       "OEM APPS (${PHONE_SLUG})"       "$OEM_OUT"  "$OEM_LIST"
pull_list "user"      "USER APPS (${PHONE_SLUG})"      "$USER_OUT" "$USER_LIST"
pull_list "sensitive" "SENSITIVE APPS (${PHONE_SLUG})" "$SENS_OUT" "$SENS_LIST"
pull_list "ru"        "RUSSIAN APPS (${PHONE_SLUG})"   "$RU_OUT"   "$RU_LIST"
