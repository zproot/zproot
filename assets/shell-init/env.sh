# Environment for zproot guests. Source this from the guest login shell.
export HOME="${HOME:-/root}"
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
export TERM="${TERM:-xterm-256color}"
export LANG="${LANG:-C.UTF-8}"
export PS1="${PS1:-zproot:\w\$ }"
