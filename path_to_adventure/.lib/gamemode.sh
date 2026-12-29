#!/bin/bash

# Show only the part of the prompt path that starts at the game world.
# The world is normally a symlink to a temporary overlay directory.
function __pta_prompt_path {
    local current="$PWD"
    local world="${WORLD:-/World}"
    world="${world%/}"
    local label="/${world##*/}"

    # Preserve the logical path used by the player.
    case "$current" in
        "$world") printf '%s' "$label"; return;;
        "$world"/*) printf '%s/%s' "$label" "${current#"$world"/}"; return;;
    esac

    # Also support players who change to a physical directory (cd -P).
    local physical_world physical_current
    if physical_world=$(cd -P -- "$world" >/dev/null 2>&1 && pwd -P) &&
        physical_current=$(pwd -P 2>/dev/null); then
        case "$physical_current" in
            "$physical_world") printf '%s' "$label"; return;;
            "$physical_world"/*)
                printf '%s/%s' "$label" "${physical_current#"$physical_world"/}"
                return;;
        esac
    fi

    # Outside the world, retain the usual home-relative path display.
    if [[ -n ${HOME:-} && "$current" == "$HOME" ]]; then
        printf '~'
    elif [[ -n ${HOME:-} && "$current" == "$HOME/"* ]]; then
        printf '~/%s' "${current#"$HOME"/}"
    else
        printf '%s' "$current"
    fi
}


function set_mode {
    echo ""
    echo "Are you up for a challenge?"
    echo "Do you want to try this in HARD MODE?"
    select yn in "Yes" "No"; do
        case $yn in
            Yes ) hardmode; break;;
            No ) break;;
        esac
    done
}


function hardmode {
    export HARDMODE_PROMPT=$PROMPT_SCORE'\[${RESET}\][P2A] \[\e[1;33m\]\$\[\e[0m\] '
    export PS1=$HARDMODE_PROMPT
    export HARDMODE=1
    #Switch BOLD and RESET
    export BOLD=$'\e[0m'
    export RESET=$'\e[0m\e[1;31m'
    cat $RESOURCES/World/set-to-hardmode.md
}


function wah-wah {
    export PS1=$NORMALMODE_PROMPT
    export HARDMODE=0
    export BOLD=$'\e[1;31m'
    export RESET=$'\e[0m'
    cat $RESOURCES/World/abandon-hardmode.md
}