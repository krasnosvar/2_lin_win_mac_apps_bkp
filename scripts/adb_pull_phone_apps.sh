#!/usr/bin/env bash
#
# adb_pull_phone_apps.sh - pull proprietary, banking, and OEM-exclusive APKs
# (including all split_config.*.apk bundles) directly from a connected Android
# phone via USB ADB.
#
# Separation rule:
#   - International & OEM hardware apps ->
#       backup/apps/mobile-pulled/<package>/
#   - Isolated regional (ru) apps ->
#       backup/apps/ru/mobile-pulled/<package>/
#
# Usage:
#   ./scripts/adb_pull_phone_apps.sh
#   ./scripts/adb_pull_phone_apps.sh --list
#   ./scripts/adb_pull_phone_apps.sh --out /mnt/usb/bkp/backup
#   ./scripts/adb_pull_phone_apps.sh --restore-cmd
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
BACKUP_ROOT="${BACKUP_ROOT:-${REPO_DIR}/backup}"
LIST_ONLY=0
SHOW_RESTORE=0

usage() {
  sed -n '2,18p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

while [ $# -gt 0 ]; do
  case "$1" in
    --list) LIST_ONLY=1; shift ;;
    --out|--output-dir) BACKUP_ROOT="$2"; shift 2 ;;
    --restore-cmd) SHOW_RESTORE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "ERROR: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

INTL_OUT="${BACKUP_ROOT}/apps/mobile-pulled"
RU_OUT="${BACKUP_ROOT}/apps/ru/mobile-pulled"

if [ "$SHOW_RESTORE" = 1 ]; then
  cat <<'EOF'
# Restore all pulled single & split-APK bundles onto a connected phone:
for d in backup/apps/mobile-pulled/* backup/apps/ru/mobile-pulled/*; do
  [ -d "$d" ] || continue
  echo "Installing $(basename "$d")..."
  adb install-multiple -r "$d"/*.apk
done
EOF
  exit 0
fi

# Curated non-junk packages pulled directly off connected Android devices
intl_packages() {
  cat <<'EOF'
# OEM hardware & camera utilities
com.flir.myflir.pro
com.flir.myflir.s62
com.coosea.campingLight
# Calendar & productivity
io.github.krasnosvar.allyearcalendar.foss
io.github.krasnosvar.allyearcalendar.pro
# International banking, telecom, transport & logistics
ge.bog.mobilebank
com.icomvision.bsc.tbc
com.deel.app
com.mymagti
com.mediapark.silknet.release
com.azry.wandio.ttc.android
ge.inex.app
com.usa2georgia.usa2georgia
com.lemondo.tre
# Offline utilities, maps, sensors & printing
com.mapswithme.maps.pro
com.vitotechnology.StarWalk2Free
org.nixgame.bubblelevel
org.nixgame.ruler
jp.co.canon.bsd.ad.pixmaprint
com.blackmagicdesign.android.blackmagiccam
com.cpuid.cpu_z
com.ghisler.android.TotalCommander
# Work, SSH, VPN, eSIM & 2FA
com.server.auditor.ssh.client
com.sonelli.juicessh
com.grafana.oncall.prod
com.Slack
com.discord
com.microsoft.teams
com.microsoft.office.outlook
com.whatsapp
us.zoom.videomeetings
com.google.android.apps.authenticator2
com.ifreegroup.moesim
com.blancvpn.app
com.redshieldvpn.app
org.outline.android.client
com.mikrotik.android.tikapp
com.mikrotik.android.freevpn
org.zwanoo.android.speedtest
ee.mtakso.client
# Cloud AI assistants (for rapid restore after phone reset)
com.openai.chatgpt
com.anthropic.claude
ai.perplexity.app.android
com.deepseek.chat
com.tongyi.intl
ai.qwenlm.chat.android
com.moonshot.kimichat
EOF
}

# Russian packages kept strictly isolated under backup/apps/ru/mobile-pulled/
ru_packages() {
  cat <<'EOF'
# Russian banking, payments & Goskey
ru.sberbankmobile
com.idamob.tinkoff.android
ru.vtb24.mobilebanking.android
ru.alfabank.mobile.android.huawei
com.yandex.bank
ru.ozon.fintech.finance
su.atb.mobileapp
ru.nspk.mirpay
ru.cardsmobile.mw3
ru.gosuslugi.goskey
# Russian telecom, navigation, transport & work
ru.megafon.mlk
ru.tinkoff.mvno
ru.rostel
ru.yandex.yandexmaps
ru.yandex.yandexnavi
ru.yandex.translate
ru.yandex.taxi
ru.yandex.metro
ru.yandex.rasp
ru.yandex.disk
ru.yandex.mail
ru.dublgis.dgismobile
com.pachca.app
com.octopod.russianpost.client.android
by.advasoft.android.troika.app
ru.uec.strelka
EOF
}

clean_list() {
  sed -E 's/#.*$//; /^[[:space:]]*$/d; s/^[[:space:]]+//; s/[[:space:]]+$//'
}

command -v adb >/dev/null 2>&1 || { echo "ERROR: adb not found" >&2; exit 1; }

SERIAL="$(adb devices | awk 'NR>1 && $2=="device" {print $1; exit}')"
if [ -z "$SERIAL" ]; then
  if [ "$LIST_ONLY" = 1 ]; then
    echo "No active ADB phone attached; showing configured package targets:"
    echo "--- International / Hardware -> ${INTL_OUT} ---"
    intl_packages | clean_list | sed 's/^/  · /'
    echo "--- Russian (isolated) -> ${RU_OUT} ---"
    ru_packages | clean_list | sed 's/^/  · /'
    exit 0
  fi
  echo "ERROR: no authorized Android device found in 'adb devices'." >&2
  exit 1
fi

MODEL="$(adb -s "$SERIAL" shell getprop ro.product.model | tr -d '\r')"
echo "Connected phone: ${MODEL} (${SERIAL})"

INSTALLED="$(adb -s "$SERIAL" shell pm list packages | cut -d: -f2 | tr -d '\r')"

pull_group() {
  local label="$1" base_dir="$2" list_fn="$3"
  local ok=0 skip=0
  echo "==================== ${label} -> ${base_dir} ===================="
  while read -r pkg; do
    [ -z "$pkg" ] && continue
    if ! grep -qxF "$pkg" <<< "$INSTALLED"; then
      continue
    fi
    local dest="${base_dir}/${pkg}"
    if [ "$LIST_ONLY" != 1 ] && compgen -G "${dest}/*.apk" >/dev/null; then
      echo "  = OK    ${pkg} (already pulled)"
      skip=$((skip+1))
      continue
    fi
    mapfile -t paths < <(adb -s "$SERIAL" shell pm path "$pkg" \
      | cut -d: -f2 | tr -d '\r' | sed '/^$/d')
    [ "${#paths[@]}" -gt 0 ] || continue
    echo "  · ${pkg} (${#paths[@]} APK file(s))"
    [ "$LIST_ONLY" = 1 ] && continue
    mkdir -p "$dest"
    local p idx=0
    for p in "${paths[@]}"; do
      local fname
      fname="$(basename "$p")"
      if [ -e "${dest}/${fname}" ]; then
        fname="${idx}_${fname}"
      fi
      adb -s "$SERIAL" pull -q "$p" "${dest}/${fname}"
      idx=$((idx+1))
    done
    if command -v sha256sum >/dev/null 2>&1; then
      ( cd "$dest" && sha256sum ./*.apk > SHA256SUMS )
    fi
    ok=$((ok+1))
  done < <("$list_fn" | clean_list)
  echo "done ${label}: ${ok} pulled from ${MODEL}, ${skip} already saved"
}

pull_group "INTERNATIONAL / HARDWARE APPS" "$INTL_OUT" intl_packages
pull_group "RUSSIAN APPS (ISOLATED)" "$RU_OUT" ru_packages
