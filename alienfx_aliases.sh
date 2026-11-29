#!/usr/bin/bash
# From the repository root, run this in an interactive Bash shell:
#   source ./alienfx_aliases.sh
#
# IMPORTANT: Do not add/use `alienfx_cli probe` with this build. It can detach
# the internal keyboard's USB driver (https://github.com/tr1xem/alienfx-linux/issues/13).

_AFX_CLI=/usr/local/sbin/alienfx_cli

_afx() {
    if (( EUID == 0 )); then
        "$_AFX_CLI" "$@"
    else
        sudo "$_AFX_CLI" "$@"
    fi
}

alias afx-status='_afx status'
alias afx-reset='_afx reset'

_afx_lighting() {
    _afx --no-init-brightness "$@"
}

_afx_device_index() {
    local status=$1 vendor=$2 product=$3
    local line index=''
    local pattern="^Device #([0-9]+) - .*, VID#0x0*${vendor}, PID#0x0*${product}, APIv[0-9]+, [0-9]+ lights$"

    while IFS= read -r line; do
        if [[ ${line,,} =~ ${pattern,,} ]]; then
            if [[ -n ${index:-} ]]; then
                printf 'Multiple active AlienFX controllers match %s:%s.\n' "$vendor" "$product" >&2
                return 1
            fi
            index=${BASH_REMATCH[1]}
        fi
    done <<< "$status"

    if [[ -z ${index:-} ]]; then
        printf 'No active AlienFX controller matches %s:%s.\n' "$vendor" "$product" >&2
        return 1
    fi
    printf '%s\n' "$index"
}

_afx_keyboard_effect() {
    local status keyboard
    status=$(_afx_lighting status) &&
        keyboard=$(_afx_device_index "$status" d62 d2b1) &&
        _afx_lighting setglobal "$keyboard" "$@"
}

_afx_chassis_light() {
    local status chassis
    status=$(_afx_lighting status) &&
        chassis=$(_afx_device_index "$status" 187c 551) &&
        _afx_lighting setone "$chassis" "$@"
}

alias afx-keyboard-rainbow='_afx_keyboard_effect 3 0'
alias afx-keyboard-nightrider='_afx_keyboard_effect 10 0 0 0 255'
alias afx-keyboard-red='afx-keyboard 255 0 0'
alias afx-keyboard-green='afx-keyboard 0 255 0'
alias afx-keyboard-blue='afx-keyboard 0 0 255'
alias afx-keyboard-off='_afx_keyboard_effect 0 0'

# API v5 takes static colors in BGR order.
afx-keyboard() {
    if (( $# != 3 )); then
        printf 'usage: afx-keyboard R G B\n' >&2
        return 2
    fi
    _afx_keyboard_effect 1 0 "$3" "$2" "$1"
}

alias afx-trackpad-red='afx-trackpad 255 0 0'
alias afx-trackpad-green='afx-trackpad 0 255 0'
alias afx-trackpad-blue='afx-trackpad 0 0 255'
alias afx-trackpad-off='afx-trackpad 0 0 0'

alias afx-lid-red='afx-lid 255 0 0'
alias afx-lid-green='afx-lid 0 255 0'
alias afx-lid-blue='afx-lid 0 0 255'
alias afx-lid-off='afx-lid 0 0 0'

_afx_preset() {
    local attempts=$1 effect=$2
    shift 2
    local status keyboard chassis
    while true; do
        if status=$(_afx_lighting status) &&
            keyboard=$(_afx_device_index "$status" d62 d2b1) &&
            chassis=$(_afx_device_index "$status" 187c 551); then
            break
        fi
        if (( --attempts == 0 )); then
            return 1
        fi
        sleep 1
    done

    _afx_lighting setglobal "$keyboard" "$effect" 0 &&
        _afx_lighting setone "$chassis" 0 "$@" &&
        _afx_lighting setone "$chassis" 2 "$@"
}

afx-all-off() {
    _afx_preset 1 0 0 0 0
}

afx-defaults() {
    _afx_preset 15 3 0 200 255
}

afx-trackpad() {
    _afx_chassis_light 0 "$@"
}

afx-lid() {
    _afx_chassis_light 2 "$@"
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    afx-defaults
fi
