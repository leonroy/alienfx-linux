# From the repository root, run this in an interactive Bash shell:
#   source ./alienfx_aliases.sh
#
# IMPORTANT: Do not add/use `alienfx_cli probe` with this build. It can detach
# the internal keyboard's USB driver (https://github.com/tr1xem/alienfx-linux/issues/13).

_AFX_CLI=/usr/local/sbin/alienfx_cli

_afx() {
    sudo "$_AFX_CLI" "$@"
}

alias afx-status='_afx status'
alias afx-reset='_afx reset'

# Device 0: Dell/Alienware keyboard (API v5 global effects).
alias afx-keyboard-rainbow='_afx setglobal 0 3 0'
# API v5 setglobal currently swaps red and blue in Afx_colorcode, so BGR input
# (0 0 255) is required here to produce visible red.
alias afx-keyboard-nightrider='_afx setglobal 0 10 0 0 0 255'
alias afx-keyboard-red='_afx setglobal 0 1 0 0 0 255'
alias afx-keyboard-green='_afx setglobal 0 1 0 0 255 0'
alias afx-keyboard-blue='_afx setglobal 0 1 0 255 0 0'
alias afx-keyboard-off='_afx setglobal 0 0 0'

# Arbitrary visible RGB, with red/blue reordered for API v5 setglobal.
afx-keyboard() {
    if (( $# != 3 )); then
        printf 'usage: afx-keyboard R G B\n' >&2
        return 2
    fi
    _afx setglobal 0 1 0 "$3" "$2" "$1"
}

# Device 1: AW-ELC. Confirmed IDs: 0=trackpad, 2=lid, 4=power button.
alias afx-trackpad-red='_afx setone 1 0 255 0 0'
alias afx-trackpad-green='_afx setone 1 0 0 255 0'
alias afx-trackpad-blue='_afx setone 1 0 0 0 255'
alias afx-trackpad-off='_afx setone 1 0 0 0 0'

alias afx-lid-red='_afx setone 1 2 255 0 0'
alias afx-lid-green='_afx setone 1 2 0 255 0'
alias afx-lid-blue='_afx setone 1 2 0 0 255'
alias afx-lid-off='_afx setone 1 2 0 0 0'

# Turn decorative lighting off without changing the power-button light.
afx-all-off() {
    _afx setone 1 0 0 0 0 &&
        _afx setone 1 2 0 0 0 &&
        _afx setglobal 0 0 0
}

# Alienware blue (visible RGB 0,200,255) everywhere. The keyboard uses BGR
# input; the AW-ELC zones use RGB. Matching power-state colors prevent the
# power button from alternating between different AC and battery colors.
afx-defaults() {
    _afx setone 1 0 0 200 255 &&
        _afx setone 1 2 0 200 255 &&
        _afx setpower 1 4 0 200 255 0 200 255 &&
        _afx setone 1 4 0 200 255 &&
        _afx setglobal 0 1 0 255 200 0
}

# Arbitrary RGB helpers, e.g. `afx-trackpad 255 80 0`.
afx-trackpad() {
    _afx setone 1 0 "$@"
}

afx-lid() {
    _afx setone 1 2 "$@"
}
