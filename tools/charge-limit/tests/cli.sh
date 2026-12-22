#!/bin/sh
# Checks the exit codes of chargelimit on a Mac WITHOUT the kext (the build runner).
# Usage: sh tests/cli.sh <path to chargelimit>   (as a normal user with sudo)
CHOICE=/Library/Preferences/io.github.baobaoit.chargelimit
CLI=$1
failed=0

refuse() { echo "refusing to run: $1" >&2; exit 1; }

[ -x "$CLI" ] || refuse "no program at '$CLI'"
[ "$(id -u)" -ne 0 ] || refuse "run as a normal user; the script calls sudo itself"
command -v ioreg >/dev/null || refuse "ioreg not found, cannot tell if the kext is running"
# Never touch a real limit or a real saved choice
[ -z "$(ioreg -r -c BBAsusChargeLimit)" ] || refuse "BBAsusChargeLimit.kext is running"
if [ -e "$CHOICE" ] || [ -L "$CHOICE" ]; then refuse "$CHOICE exists"; fi
sudo -n true || refuse "sudo needs a password"

out=$(mktemp) || exit 1
trap 'rm -f "$out"; sudo -n rm -f "$CHOICE"' EXIT
trap 'exit 1' HUP INT TERM

# check <expected exit code> <command...>: every case here must also leave stdout empty
check() {
    want=$1
    shift
    "$@" >"$out"
    got=$?
    if [ "$got" -ne "$want" ]; then
        echo "FAIL: $* -> exit $got, expected $want"
        failed=1
    elif [ -s "$out" ]; then
        echo "FAIL: $* -> stdout not empty: $(cat "$out")"
        failed=1
    else
        echo "ok:   $* -> $got"
    fi
}

# choice <printf format>: writes the saved choice
choice() {
    # shellcheck disable=SC2059
    printf "$1" | sudo -n tee "$CHOICE" >/dev/null || { echo "FAIL: cannot write $CHOICE"; failed=1; }
    echo "saved choice: '$1'"
}

check 2 "$CLI"

# set
check 2 "$CLI" set
for value in 79 85 101 abc 080 +80 ' 80' '80 ' ''; do
    check 2 "$CLI" set "$value"
done
check 4 "$CLI" set 80
check 3 sudo -n "$CLI" set 80

# get
check 3 "$CLI" get
check 3 "$CLI" get --json
check 3 sudo -n "$CLI" get
check 3 sudo -n "$CLI" get --json
check 2 "$CLI" get --bad

# apply
check 4 "$CLI" apply
check 0 sudo -n "$CLI" apply
for text in '' '85' '80 extra\n' '80\n85\n' '80\n\n' '80\000'; do
    choice "$text"
    check 1 sudo -n "$CLI" apply
done
choice '80\n'
check 3 sudo -n "$CLI" apply    # after waiting 30 s for the kext

[ "$failed" -eq 0 ] && echo "all CLI checks passed"
exit "$failed"
