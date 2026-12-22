#!/bin/sh
# Installs or removes the chargelimit command and its start-up job. Needs no developer tools.
#   sudo sh install.sh install
#   sudo sh install.sh uninstall [--force]
# The kext and the SSDT are in the EFI and are not touched.
# Exit codes: 0 ok, 1 failed, 2 usage, 4 needs root; uninstall also passes on chargelimit's own code
LABEL=io.github.baobaoit.chargelimit
PROGRAM=/Library/PrivilegedHelperTools/$LABEL
LINK=/usr/local/bin/chargelimit
DAEMON=/Library/LaunchDaemons/$LABEL.plist
CHOICE=/Library/Preferences/$LABEL

fail() { echo "$1" >&2; exit "${2:-1}"; }

case "$#:$1:$2" in
    1:install: | 1:uninstall: | 2:uninstall:--force) ;;
    *) fail "usage: sudo sh install.sh install | uninstall [--force]" 2 ;;
esac
[ "$(id -u)" -eq 0 ] || fail "needs root: run with sudo" 4

job_loaded() { launchctl print "system/$LABEL" >/dev/null 2>&1; }

unload_job() {
    job_loaded || return 0
    launchctl bootout "system/$LABEL"
    # bootout can return before the job is gone
    tries=0
    while job_loaded; do
        tries=$((tries + 1))
        [ "$tries" -le 10 ] || fail "could not unload the job $LABEL"
        sleep 1
    done
}

do_install() {
    from=$(cd "$(dirname "$0")" && pwd) || fail "cannot find the script's folder"
    for file in "$from/chargelimit" "$from/$LABEL.plist"; do
        [ -f "$file" ] || fail "missing: $file"
    done

    unload_job
    for folder in /Library/PrivilegedHelperTools /Library/LaunchDaemons /usr/local /usr/local/bin; do
        [ -d "$folder" ] || install -d -o root -g wheel -m 755 "$folder" || fail "cannot create $folder"
    done
    install -o root -g wheel -m 755 "$from/chargelimit" "$PROGRAM" || fail "cannot install $PROGRAM"
    ln -sfn "$PROGRAM" "$LINK" || fail "cannot create $LINK"
    install -o root -g wheel -m 644 "$from/$LABEL.plist" "$DAEMON" || fail "cannot install $DAEMON"
    launchctl bootstrap system "$DAEMON" || fail "cannot load $DAEMON"
    echo "installed; the saved limit, if any, is applied now and at each start"
}

do_uninstall() {
    if [ "$1" = --force ]; then
        echo "warning: not setting 100% first; the battery controller may keep its last limit" >&2
    else
        [ -x "$PROGRAM" ] || fail "$PROGRAM is missing, so 100% cannot be set. Nothing removed; --force skips this step"
        "$PROGRAM" set 100 || fail "setting 100% failed. Nothing removed; --force skips this step" $?
    fi
    unload_job
    rm -f "$DAEMON" "$LINK" "$PROGRAM" "$CHOICE" "$CHOICE".?????? || fail "some files could not be removed"
    echo "removed; now disable the kext and SSDT entries in the EFI"
}

case $1 in
    install) do_install ;;
    uninstall) do_uninstall "$2" ;;
esac
