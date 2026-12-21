#!/bin/bash
# WSL 用 rootfs のページ キャッシュ回収 (wsl-cache-reclaim) の判定を、値を差し替えて確かめる。
# 実際の memory.reclaim には書き込まない。root 権限も外部ネットワークも不要。
# 引数: 試験するスクリプト (既定: /usr/local/sbin/wsl-cache-reclaim)
set -euo pipefail
SCRIPT="${1:-/usr/local/sbin/wsl-cache-reclaim}"
test -x "${SCRIPT}"

WORK="$(mktemp -d /tmp/wsl-cache-reclaim-test.XXXXXX)"
trap 'rm -rf "${WORK}"' EXIT
GIB=1048576 # KiB
FAILURES=0

# 偽のルートを作る。引数: CPU 数、MemTotal (GiB)
setup() {
    ROOT="${WORK}/root-$((++CASE_NO))"
    mkdir -p "${ROOT}/proc" "${ROOT}/sys/fs/cgroup" "${ROOT}/etc/sysconfig"
    : > "${ROOT}/sys/fs/cgroup/memory.reclaim"
    NPROC="$1"
    MEM_TOTAL_KIB="$(awk -v g="$2" -v u="${GIB}" 'BEGIN { printf "%d", g * u }')"
    unset WRITER ARGS
    NOW_S=1000 # 起動からの秒数 (/proc/uptime)。run のたびに 60 秒 (タイマーの間隔) 進める
}
# 時刻を進める。引数: 秒数
advance() { NOW_S=$((NOW_S + $1)); }
# 静かな状態が 20 分 (IDLE_QUIET_MINUTES の既定) 続くように 2 回実行する。引数: ページ キャッシュ (GiB)、load5
quiet_20min() { run "$1" "$2"; advance $((1200 - 60)); run "$1" "$2"; }
CASE_NO=0

# 1 回実行する。引数: ページ キャッシュ (GiB)、load5
run() {
    local cache_kib half
    cache_kib="$(awk -v g="$1" -v u="${GIB}" 'BEGIN { printf "%d", g * u }')"
    half=$((cache_kib / 2))
    # /proc/meminfo には VM 全体の値として別の値 (+7 GiB) を与え、memory.stat の値だけで判定することを確かめる。
    printf 'MemTotal: %d kB\nCached: %d kB\nActive(file): %d kB\nInactive(file): %d kB\n' \
        "${MEM_TOTAL_KIB}" "$((cache_kib + 11 * GIB))" "$((half + 7 * GIB))" "$((cache_kib - half))" > "${ROOT}/proc/meminfo"
    printf 'anon %d\nfile %d\nshmem %d\ninactive_file %d\nactive_file %d\n' \
        "$((3 * GIB * 1024))" "$(((cache_kib + GIB) * 1024))" "$((GIB * 1024))" \
        "$(((cache_kib - half) * 1024))" "$((half * 1024))" > "${ROOT}/sys/fs/cgroup/memory.stat"
    echo "$2 $2 $2 1/100 1" > "${ROOT}/proc/loadavg"
    echo "${NOW_S}.42 99999.00" > "${ROOT}/proc/uptime"
    NOW_S=$((NOW_S + 60))
    if [ -e "${ROOT}/sys/fs/cgroup/memory.reclaim" ]; then : > "${ROOT}/sys/fs/cgroup/memory.reclaim"; fi
    set +e
    OUT="$(WSL_CACHE_RECLAIM_ROOT="${ROOT}" WSL_CACHE_RECLAIM_NPROC="${NPROC}" \
        WSL_CACHE_RECLAIM_WRITER="${WRITER:-}" "${SCRIPT}" ${ARGS:+"${ARGS}"} 2>&1)"
    RC=$?
    set -e
    WROTE="$(cat "${ROOT}/sys/fs/cgroup/memory.reclaim" 2>/dev/null || true)"
}

# 期待値と比べる。引数: 説明、終了コード、書き込まれる内容 (空なら書き込みなし)
expect() {
    if [ "${RC}" = "$2" ] && [ "${WROTE}" = "$3" ]; then
        echo "ok: $1"
    else
        echo "NG: $1: rc=${RC} (expected $2), wrote='${WROTE}' (expected '$3'), output: ${OUT}" >&2
        FAILURES=$((FAILURES + 1))
    fi
}
# 期待する書き込み。引数: ページ キャッシュ (GiB)、目標 (MemTotal に対する %)
excess() {
    local cache_kib
    cache_kib="$(awk -v g="$1" -v u="${GIB}" 'BEGIN { printf "%d", g * u }')"
    echo "$(((cache_kib - MEM_TOTAL_KIB * $2 / 100) * 1024)) swappiness=0"
}

# CPU 数と MemTotal の組ごとに、平常時の上限 (25%) と強い解放の下限 (5%) を確かめる。
for combo in "4 4" "8 8" "16 16" "72 62.7"; do
    read -r n mem <<< "${combo}"
    setup "${n}" "${mem}"
    limit="$(awk -v m="${mem}" 'BEGIN { print m * 0.25 }')"
    over="$(awk -v l="${limit}" 'BEGIN { print l + 1 }')"
    normal="$(excess "${over}" 25)"
    idle="$(excess "${over}" 5)"
    busy="${n}" # load5 = CPU 数 (作業中)

    run "${limit}" "${busy}"
    expect "${n} cores ${mem} GiB: no write at the limit" 0 ""
    run "$(awk -v l="${limit}" 'BEGIN { print l + 0.05 }')" "${busy}"
    expect "${n} cores ${mem} GiB: no write below 64 MiB of excess" 0 ""
    run "${over}" "${busy}"
    expect "${n} cores ${mem} GiB: reclaim the excess over the limit" 0 "${normal}"
    run "${over}" 1.0
    expect "${n} cores ${mem} GiB: load5 1.0 is busy" 0 "${normal}"
    run "${over}" 0
    expect "${n} cores ${mem} GiB: first quiet check is not idle yet" 0 "${normal}"
    advance $((1140 - 60 - 1)) # 静かになってから 18 分 59 秒後
    run "${over}" 0
    expect "${n} cores ${mem} GiB: quiet for less than 20 minutes is not idle" 0 "${normal}"
    advance 1 # 静かになってから 20 分後
    run "${over}" 0
    expect "${n} cores ${mem} GiB: quiet for 20 minutes reclaims down to the floor" 0 "${idle}"
    run "${over}" 0
    expect "${n} cores ${mem} GiB: strong reclaim is not repeated while quiet" 0 "${normal}"
    run "${over}" "${busy}"
    quiet_20min "${over}" 0
    expect "${n} cores ${mem} GiB: strong reclaim again after busy" 0 "${idle}"
done

# 作業中を挟むと、静かな時間は数え直しになる
setup 8 8
run 4 0; advance 900; run 4 8; run 4 0; advance 360; run 4 0
expect "busy in between restarts the quiet time" 0 "$(excess 4 25)"
advance 840; run 4 0
expect "quiet for 20 minutes after the restart reclaims down to the floor" 0 "$(excess 4 5)"
# 確認の間隔によらず、時間で判定する (10 分おきなら 3 回目、10 秒おきでも 20 分後)
setup 8 8
run 4 0; advance 540; run 4 0
expect "10-minute interval: 10 minutes quiet is not idle" 0 "$(excess 4 25)"
advance 540; run 4 0
expect "10-minute interval: 20 minutes quiet is idle" 0 "$(excess 4 5)"
setup 8 8
run 4 0
for _ in $(seq 1 118); do advance -50; run 1 0; done # 10 秒おきに 118 回 (19 分 40 秒)
advance -50; run 4 0
expect "10-second interval: 19 minutes 50 seconds quiet is not idle" 0 "$(excess 4 25)"
advance -50; run 4 0
expect "10-second interval: 20 minutes quiet is idle" 0 "$(excess 4 5)"
# /proc/uptime が読めない場合
setup 8 8
run 4 0
rm "${ROOT}/proc/uptime"
echo "4 4 4 1/100 1" > "${ROOT}/proc/loadavg"
set +e
OUT="$(WSL_CACHE_RECLAIM_ROOT="${ROOT}" WSL_CACHE_RECLAIM_NPROC=8 "${SCRIPT}" 2>&1)"; RC=$?
set -e
if [ "${RC}" = 1 ] && grep -q 'cannot read' <<< "${OUT}"; then
    echo "ok: missing /proc/uptime fails"
else
    echo "NG: missing /proc/uptime: rc=${RC} ${OUT}" >&2; FAILURES=$((FAILURES + 1))
fi

# 閾値: 4 コアは 0.4、16 コア以上は 1.0 (CPU 数 x 0.1 と 1.0 の小さいほう)
setup 4 8
quiet_20min 4 0.39
expect "4 cores: load5 0.39 is quiet" 0 "$(excess 4 5)"
setup 4 8
quiet_20min 4 0.4
expect "4 cores: load5 0.4 is busy" 0 "$(excess 4 25)"
setup 72 64
quiet_20min 20 0.99
expect "72 cores: load5 0.99 is quiet" 0 "$(excess 20 5)"
setup 72 64
quiet_20min 20 7.0
expect "72 cores: load5 7.0 is busy" 0 "$(excess 20 25)"

# --idle: 負荷によらず下限まで回収し、判定の状態を変えない
setup 8 8
ARGS=--idle
run 4 5
expect "--idle reclaims down to the floor while busy" 0 "$(excess 4 5)"
test ! -e "${ROOT}/run/wsl-cache-reclaim/state" || { echo "NG: --idle wrote the state" >&2; FAILURES=$((FAILURES + 1)); }
run 0.3 5
expect "--idle does nothing within the floor" 0 ""
grep -q 'within the floor' <<< "${OUT}" || { echo "NG: --idle within the floor message: ${OUT}" >&2; FAILURES=$((FAILURES + 1)); }
echo 'IDLE_CACHE_FLOOR_PERCENT=0' > "${ROOT}/etc/sysconfig/wsl-cache-reclaim"
run 4 5
expect "--idle does nothing when the floor is 0" 0 ""
grep -q 'strong reclaim is disabled' <<< "${OUT}" || { echo "NG: --idle floor 0 message: ${OUT}" >&2; FAILURES=$((FAILURES + 1)); }
rm "${ROOT}/etc/sysconfig/wsl-cache-reclaim"
ARGS=--unknown
run 4 5
expect "unknown option exits 2" 2 ""
ARGS=--help
run 4 5
expect "--help exits 0" 0 ""
grep -q '^Usage: wsl-cache-reclaim' <<< "${OUT}" || { echo "NG: --help output: ${OUT}" >&2; FAILURES=$((FAILURES + 1)); }
# --idle の後も、タイマーからの判定は続きから進む
setup 8 8
ARGS=
run 4 0
ARGS=--idle
run 4 0
ARGS=
advance $((1200 - 120))
run 4 0
expect "timer state is kept across --idle" 0 "$(excess 4 5)"
unset ARGS

# 設定ファイル
setup 8 8
echo 'IDLE_CACHE_FLOOR_PERCENT=0' > "${ROOT}/etc/sysconfig/wsl-cache-reclaim"
quiet_20min 4 0; run 4 0
expect "floor 0 disables strong reclaim" 0 "$(excess 4 25)"
setup 8 8
printf 'CACHE_LIMIT_PERCENT=50\nIDLE_QUIET_MINUTES=1\n' > "${ROOT}/etc/sysconfig/wsl-cache-reclaim"
run 5 5
expect "custom limit" 0 "$(excess 5 50)"
run 5 0
expect "custom IDLE_QUIET_MINUTES: just quiet is not idle" 0 "$(excess 5 50)"
run 5 0
expect "custom IDLE_QUIET_MINUTES: 1 minute quiet is idle" 0 "$(excess 5 5)"
for bad in CACHE_LIMIT_PERCENT=0 CACHE_LIMIT_PERCENT=101 CACHE_LIMIT_PERCENT=25% \
    IDLE_CACHE_FLOOR_PERCENT=25 IDLE_CACHE_FLOOR_PERCENT=-1 IDLE_LOAD_PER_CPU=0 \
    IDLE_LOAD_PER_CPU=abc IDLE_LOAD_MAX=0 IDLE_QUIET_MINUTES=0 IDLE_QUIET_MINUTES=1.5; do
    setup 8 8
    echo "${bad}" > "${ROOT}/etc/sysconfig/wsl-cache-reclaim"
    run 4 0
    expect "invalid config ${bad} fails without writing" 1 ""
done

# memory.reclaim がない場合、EINVAL・EAGAIN・その他の失敗
setup 8 8
rm "${ROOT}/sys/fs/cgroup/memory.reclaim"
run 4 5
expect "no memory.reclaim" 0 ""
grep -q 'not available' <<< "${OUT}" || { echo "NG: no memory.reclaim message: ${OUT}" >&2; FAILURES=$((FAILURES + 1)); }
for err in "Invalid argument:0:does not accept" "Resource temporarily unavailable:0:reclaimed partially" "No such device:1:failed"; do
    IFS=: read -r msg want_rc want_text <<< "${err}"
    setup 8 8
    printf '#!/bin/sh\necho "write error: %s" >&2\nexit 1\n' "${msg}" > "${WORK}/writer-${CASE_NO}"
    chmod +x "${WORK}/writer-${CASE_NO}"
    WRITER="${WORK}/writer-${CASE_NO}"
    run 4 5
    expect "writer error '${msg}'" "${want_rc}" ""
    grep -q "${want_text}" <<< "${OUT}" || { echo "NG: writer error '${msg}' message: ${OUT}" >&2; FAILURES=$((FAILURES + 1)); }
done

# 回収しない実行は何も出力しない
setup 8 8
run 1 5
test -z "${OUT}" || { echo "NG: silent when nothing to do: ${OUT}" >&2; FAILURES=$((FAILURES + 1)); }

if [ "${FAILURES}" -ne 0 ]; then
    echo "${FAILURES} check(s) failed" >&2
    exit 1
fi
echo "all wsl-cache-reclaim checks passed"
