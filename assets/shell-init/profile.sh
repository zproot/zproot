# POSIX sh guest initialization sourced by an interactive login shell.
# Kept independent of bash so Alpine's /bin/sh works out of the box.

if [ -z "${ZPROOT_MOTD_SHOWN:-}" ]; then
    if [ -r /etc/zproot.motd ]; then
        cat /etc/zproot.motd
    fi
    ZPROOT_MOTD_SHOWN=1
    export ZPROOT_MOTD_SHOWN
fi

: "${TERM:=xterm-256color}"
: "${LANG:=C.UTF-8}"
export TERM LANG

case ":$PATH:" in
    *:/usr/local/sbin:*) ;;
    *) PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:$PATH" ;;
esac
export PATH

if [ -n "${BASH_VERSION:-}" ]; then
    PS1='\u@zproot:\w\$ '
else
    PS1='zproot:$PWD \$ '
fi
export PS1
