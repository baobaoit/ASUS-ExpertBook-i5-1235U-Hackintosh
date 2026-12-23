#!/bin/sh
# hctest.sh - check P-core/E-core scheduling (IntelHybridCores) on the i5-1235U.
# Contract: specs/004-intel-hybrid-cores/contracts/test-script.md
# Uses only programs included in macOS, needs no root and changes no setting.

LC_ALL=C
export LC_ALL

# Fixed work of the speed test. Changing it makes all earlier results invalid.
LOOPS=200000000

PIDS=''
NAP=''

usage() {
    echo 'usage: sh hctest.sh info | place | speed [seconds]' >&2
    exit 2
}

cannot() {
    echo "CANNOT MEASURE: $1"
    exit 3
}

# --- loads and waiting -------------------------------------------------------

stop_loads() {
    for pid in $PIDS; do kill "$pid" 2>/dev/null; done
    for pid in $PIDS; do wait "$pid" 2>/dev/null; done
    PIDS=''
}

cleanup() {
    trap '' HUP INT TERM # a second Ctrl-C must not stop the cleanup
    # The shell's own job list also has a load whose ID was not saved yet.
    for pid in $(jobs -p); do kill "$pid" 2>/dev/null; done
    stop_loads
    wait
}

trap cleanup EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

# "wait" can be interrupted, a foreground "sleep" cannot.
nap() {
    sleep "$1" &
    NAP=$!
    wait "$NAP" 2>/dev/null
    NAP=''
}

start_background() {
    n=0
    while [ "$n" -lt "$1" ]; do
        taskpolicy -c background yes >/dev/null &
        PIDS="$PIDS $!"
        n=$((n + 1))
    done
}

start_foreground() {
    yes >/dev/null &
    PIDS="$PIDS $!"
}

check_loads() {
    for pid in $PIDS; do
        kill -0 "$pid" 2>/dev/null || cannot 'a test load did not start or stopped early'
    done
}

# --- readings ----------------------------------------------------------------

value() { sysctl -n "$1" 2>/dev/null; }

state_of() { printf '%s\n' "$1" | sed -n 's/^state \([0-9][0-9]*\).*/\1/p'; }

need_ac() {
    pmset -g batt 2>/dev/null | grep -q "'AC Power'" || cannot 'connect the charger'
}

# Number of CPUs in a mask such as 0xff0.
bits() {
    m=$(($1))
    c=0
    while [ "$m" -gt 0 ]; do
        c=$((c + (m & 1)))
        m=$((m >> 1))
    done
    echo "$c"
}

# --- info --------------------------------------------------------------------

BAD=0

expect() { # label, value, expected; without the kext the value is only printed
    if [ -z "$STAT" ]; then
        echo "$1: ${2:-not reported}"
    elif [ "$2" = "$3" ]; then
        echo "$1: $2 ok"
    else
        echo "$1: ${2:-not reported} WRONG, expected $3"
        BAD=1
    fi
}

info() {
    STAT=$(value debug.hc_stat)
    echo "macOS: $(sw_vers -productVersion) ($(sw_vers -buildVersion))"
    echo "CPU name: $(value machdep.cpu.brand_string)"
    expect 'performance cores' "$(value hw.perflevel0.physicalcpu)" 2
    expect 'performance threads' "$(value hw.perflevel0.logicalcpu)" 4
    expect 'efficiency cores' "$(value hw.perflevel1.physicalcpu)" 8
    expect 'efficiency threads' "$(value hw.perflevel1.logicalcpu)" 8
    expect 'total cores' "$(value hw.physicalcpu)" 10
    expect 'total threads' "$(value hw.logicalcpu)" 12

    if [ -z "$STAT" ]; then
        echo 'feature: not loaded'
        exit 0
    fi

    SELFTEST=$(value debug.hc_selftest)
    STATE=$(state_of "$STAT")
    PMASK=$(printf '%s\n' "$STAT" | sed -n 's/^[^|]* P \(0x[0-9a-f]*\) E 0x.*/\1/p')
    EMASK=$(printf '%s\n' "$STAT" | sed -n 's/^[^|]* E \(0x[0-9a-f]*\) .*/\1/p')
    if [ -n "$PMASK" ] && [ -n "$EMASK" ]; then
        expect "CPUs in performance mask $PMASK" "$(bits "$PMASK")" 4
        expect "CPUs in efficiency mask $EMASK" "$(bits "$EMASK")" 8
        expect 'CPUs in both masks' "$(bits $((PMASK & EMASK)))" 0
    else
        echo 'core masks: not reported WRONG'
        BAD=1
    fi

    echo "hc_stat: $STAT"
    echo "hc_selftest: $SELFTEST"
    echo 'hc_log:'
    value debug.hc_log

    case $STATE in
    1) echo 'state 1: scheduling active' ;;
    6) echo 'state 6: E-cores appear as secondary threads. CpuTopologyRebuild is still on: fix the config, start again' ;;
    4) echo 'state 4: core types not found. Record, roll back, report upstream' ;;
    3 | 7) echo "state $STATE: kernel layout not recognised. Record, roll back, report upstream" ;;
    2 | 5) echo "state $STATE: kernel symbols not found, or hook failed. Record, roll back, report upstream" ;;
    0) echo 'state 0: setup did not reach a result. Record, roll back, report upstream' ;;
    *) echo "state ${STATE:-missing}: unknown. Record, roll back, report upstream" ;;
    esac
    [ "$STATE" = 1 ] || BAD=1
    case $SELFTEST in
    ok*) ;;
    *)
        echo 'selftest: not ok. Record, roll back, report upstream'
        BAD=1
        ;;
    esac

    if [ "$BAD" = 0 ]; then
        echo 'feature: active, all checks passed'
    else
        echo 'feature: FAILED, see above'
    fi
    exit "$BAD"
}

# --- place -------------------------------------------------------------------

# Sample all CPUs for 20 s. Sets P, H (both threads of a P-core busy) and E in
# hundredths of a CPU.
sample() {
    sysctl debug.hc_stat=20 >/dev/null 2>&1 || cannot 'the sample could not be started'
    nap 20
    tries=0
    while :; do
        nap 1
        text=$(value debug.hc_stat)
        case $text in
        *'occ running'*) ;;
        *) break ;;
        esac
        tries=$((tries + 1))
        [ "$tries" -lt 15 ] || cannot 'the sample did not end'
    done
    # Only the part after "| occ" counts; P and E also appear earlier in the line.
    # shellcheck disable=SC2046
    set -- $(printf '%s\n' "$text" | sed -n \
        's/.* | occ [0-9]* smp: P \([0-9]*\)\.\([0-9][0-9]\)\/[0-9]* (HT pair \([0-9]*\)\.\([0-9][0-9]\)) E \([0-9]*\)\.\([0-9][0-9]\)\/.*/\1\2 \3\4 \5\6/p')
    [ $# -eq 3 ] || cannot 'no sample in debug.hc_stat'
    P=$1
    H=$2
    E=$3
}

show_sample() {
    awk -v n="$1" -v p="$P" -v h="$H" -v e="$E" 'BEGIN {
        printf "%s: busy CPUs on P-cores %.2f, on E-cores %.2f\n", n, (p + h) / 100, e / 100 }'
}

# name, busy on the right core type, busy in total, target in %
judge_share() {
    awk -v n="$1" -v x="$2" -v t="$3" -v goal="$4" 'BEGIN {
        if (t == 0) exit 3
        r = "ok"; code = 0
        if (100 * x < goal * t) r = "BELOW TARGET"
        if (100 * x <= 50 * t) { r = "FAILED, 50 % or less blocks the feature"; code = 1 }
        printf "%s: %.1f %% (target %d %%) %s\n", n, 100 * x / t, goal, r
        exit code }'
    case $? in
    0) ;;
    1) BAD=1 ;;
    *) cannot 'the sample shows no load' ;;
    esac
}

place() {
    [ "$(state_of "$(value debug.hc_stat)")" = 1 ] || cannot 'scheduling is not active, run: sh hctest.sh info'
    need_ac

    echo 'Idle sample, 20 s...'
    sample
    show_sample 'idle'
    awk -v p="$P" -v h="$H" -v e="$E" 'BEGIN { exit !(p + h + e <= 50) }' ||
        cannot 'the laptop is not idle (more than 0.5 CPUs busy), close other apps'

    echo '4 background loads, 20 s...'
    start_background 4
    nap 2
    check_loads
    sample
    check_loads
    stop_loads
    show_sample 'background'
    judge_share 'E share' "$E" "$(awk -v p="$P" -v h="$H" -v e="$E" 'BEGIN { print p + h + e }')" 70

    echo 'Rest, 30 s...'
    nap 30

    echo '1 foreground load, 20 s...'
    start_foreground
    nap 2
    check_loads
    sample
    check_loads
    stop_loads
    show_sample 'foreground'
    judge_share 'P share' "$(awk -v p="$P" -v h="$H" 'BEGIN { print p + h }')" \
        "$(awk -v p="$P" -v h="$H" -v e="$E" 'BEGIN { print p + h + e }')" 80
    exit "$BAD"
}

# --- speed -------------------------------------------------------------------

need_idle() {
    cpus=$(value hw.logicalcpu)
    # The first of the two samples does not cover the 5 s, so use the last line.
    idle=$(top -l 2 -s 5 -n 0 2>/dev/null | awk '/^CPU usage:/ { v = ""
        for (i = 2; i <= NF; i++) if ($i ~ /^idle/) { v = $(i - 1); sub(/%/, "", v) } }
        END { print v }')
    [ -n "$cpus" ] && [ -n "$idle" ] || cannot 'no idle value from top'
    busy=$(awk -v i="$idle" -v n="$cpus" 'BEGIN { printf "%.4f", (100 - i) / 100 * n }')
    echo "idle check: $busy CPUs busy"
    awk -v b="$busy" 'BEGIN { exit !(b <= 0.5) }' ||
        cannot 'the laptop is not idle (more than 0.5 CPUs busy), close other apps'
}

speed() {
    BASE=$1
    need_ac
    need_idle
    state=$(state_of "$(value debug.hc_stat)")
    if [ -n "$state" ]; then echo "setup: IntelHybridCores, state $state"; else echo 'setup: feature not loaded'; fi

    TIMES=''
    run=1
    while [ "$run" -le 3 ]; do
        if [ "$run" -gt 1 ]; then nap 60; fi
        start_background 8
        nap 5
        check_loads
        out=$({ command time -p awk -v n="$LOOPS" \
            'BEGIN { for (i = 0; i < n; i++) x += i % 7; print x }' >/dev/null; } 2>&1)
        check_loads
        stop_loads
        t=$(printf '%s\n' "$out" | awk '$1 == "real" && $2 ~ /^[0-9]+\.[0-9]+$/ { print $2 }')
        [ -n "$t" ] || cannot "no time measured: $out"
        echo "run $run: $t s"
        TIMES="$TIMES $t"
        run=$((run + 1))
    done

    # shellcheck disable=SC2086
    MEDIAN=$(printf '%s\n' $TIMES | sort -n | sed -n 2p)
    echo "median: $MEDIAN s"
    if [ -z "$BASE" ]; then
        # shellcheck disable=SC2086
        printf '%s\n' $TIMES | awk '$1 < 10 { s = 1 } END { exit !s }' &&
            echo 'TOO SHORT: a run took less than 10 s. Raise LOOPS and measure again'
        exit 0
    fi
    # Compare whole hundredths of a second, so that exactly +5 % passes.
    awk -v m="$MEDIAN" -v b="$BASE" 'BEGIN {
        mi = int(m * 100 + 0.5); bi = int(b * 100 + 0.5)
        bad = 100 * mi > 105 * bi
        printf "difference: %+.2f %% (limit +5 %%) %s\n", 100 * (mi - bi) / bi, bad ? "FAILED, blocks the feature" : "ok"
        exit bad }'
    exit $?
}

# --- main --------------------------------------------------------------------

case ${1-} in
info | place)
    [ $# -eq 1 ] || usage
    "$1"
    ;;
speed)
    [ $# -le 2 ] || usage
    if [ $# -eq 2 ]; then
        printf '%s\n' "$2" | awk '!/^[0-9]+(\.[0-9]+)?$/ || $1 < 0.01 { bad = 1 } END { exit bad }' || usage
    fi
    speed "${2-}"
    ;;
*) usage ;;
esac
