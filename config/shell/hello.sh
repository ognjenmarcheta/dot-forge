# shellcheck shell=bash
# The ByteForge card (dot hello) at the first prompt of every new shell — a new
# window, tab or split. Narrow panes get one line; DOT_HELLO=0 turns it off.
# Never in shells that aren't yours to look at: no terminal, Claude Code and
# the night shift (CLAUDECODE / DOT_NIGHT), Neovim's :terminal, dumb terminals.
# Loaded by aliases.sh, before daily.sh, so the morning lines follow the card.
# WezTerm with persistent sessions reattaches to shells that are already
# running when you open it; it then sends the key bound below to panes idle at
# a prompt (events.lua, "gui-attached"), and the card shows there too.

[ -n "${DOT_HELLO_LOADED:-}" ] && return 0
DOT_HELLO_LOADED=1
_dot_hello_done=""
_dot_hello_at=0
[ -n "${ZSH_VERSION:-}" ] && zmodload zsh/datetime 2>/dev/null

_dot_hello() {
    local st=$?
    [ -n "$_dot_hello_done" ] && return $st
    _dot_hello_done=1
    [ "${DOT_HELLO:-}" = 0 ] && return $st
    [ -t 1 ] || return $st
    [ -n "${CLAUDECODE:-}${DOT_NIGHT:-}${NVIM:-}${INSIDE_EMACS:-}" ] && return $st
    case "${TERM:-dumb}" in dumb|"") return $st ;; esac
    [ -x "$HOME/.config/scripts/dot-hello" ] || return $st
    COLUMNS="${COLUMNS:-}" LINES="${LINES:-}" "$HOME/.config/scripts/dot-hello" --startup
    _dot_hello_at="${EPOCHSECONDS:-0}"
    # tells WezTerm this shell can show the card again (the widget below)
    [ "${TERM_PROGRAM:-}" = WezTerm ] && printf '\033]1337;SetUserVar=dot_hello=%s\007' "$(printf 1 | base64)"
    return $st
}

# first in line, so the card comes before the prompt marks and other hooks' output
if [ -n "${ZSH_VERSION:-}" ]; then
    # shellcheck disable=SC2206,SC2128  # zsh array
    precmd_functions=(_dot_hello $precmd_functions)
    # WezTerm reattached: show the card above the prompt (not twice when this
    # shell only just showed it — a fresh session server's first window)
    _dot_hello_widget() {
        [ $(( ${EPOCHSECONDS:-0} - _dot_hello_at )) -lt 15 ] && return 0
        zle -I
        _dot_hello_done=""
        _dot_hello
    }
    zle -N _dot_hello_widget
    for _dot_km in emacs viins vicmd; do bindkey -M "$_dot_km" $'\e[5999~' _dot_hello_widget; done
    unset _dot_km
elif [ -n "${bash_preexec_imported:-}${__bp_imported:-}" ]; then
    precmd_functions=(_dot_hello "${precmd_functions[@]}")
else
    PROMPT_COMMAND="_dot_hello${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
fi
