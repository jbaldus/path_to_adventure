#!/bin/bash
# Exercise the prompt without the overlay mount or sudo used by the game.
set -u
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
tmp="${PTA_PROMPT_TEST_TMP:-}"
if [[ -z $tmp ]]; then
    tmp="$(mktemp -d)"
    trap 'rm -rf -- "$tmp"' EXIT
    mkdir -p "$tmp/real/world/forest/a room" "$tmp/Worldly" "$tmp/home/outside dir"
    ln -s "$tmp/real/world" "$tmp/World"
fi

export WORLD="$tmp/World"
export HOME="$tmp/home"
export RESOURCES="$tmp"
export PROMPT_SCORE='Score: 00\n'
# The mode commands display a story message; skip that unrelated I/O.
cat() { :; }

failures=0
expect_path() {
    local label="$1" expected="$2" rendered
    rendered="${PS1@P}"
    # Isolate the blue working directory; ignore Bash's nonprinting markers.
    rendered="${rendered//$'\001'/}"
    rendered="${rendered//$'\002'/}"
    rendered="${rendered#*$'\e[01;34m'}"
    rendered="${rendered%%$'\e[0m'*}"
    if [[ $rendered == "$expected" ]]; then
        printf 'PASS %s\n' "$label"
    else
        printf 'FAIL %s: expected %q, got %q\n' "$label" "$expected" "$rendered"
        ((failures+=1))
    fi
}

for startup in .init.sh .tests-init.sh; do
    # Only load the prompt assignment, not the privileged startup script.
    eval "$(grep '^export NORMALMODE_PROMPT=' "$root/path_to_adventure/$startup")"
    source "$root/path_to_adventure/.lib/gamemode.sh"
    export PS1="$NORMALMODE_PROMPT"
    cd -- "$WORLD"
    expect_path "$startup world root" /World
    cd -- "forest/a room"
    expect_path "$startup nested logical directory" "/World/forest/a room"
    cd -P -- "$WORLD/forest"
    expect_path "$startup nested physical directory" "/World/forest"
    cd -- "$tmp/Worldly"
    expect_path "$startup similar outside prefix" "$tmp/Worldly"
    cd -- "$HOME/outside dir"
    expect_path "$startup outside home-relative path" "~/outside dir"
    cd -- "$WORLD/forest"
    hardmode
    rendered="${PS1@P}"
    if [[ $rendered == *'[P2A]'* && $rendered != *'/World/forest'* ]]; then
        printf 'PASS %s hard mode hides path\n' "$startup"
    else
        printf 'FAIL %s hard mode reveals path\n' "$startup"
        ((failures+=1))
    fi
    wah-wah
    expect_path "$startup return to easy mode" "/World/forest"
done
printf '%d failures\n' "$failures"
((failures == 0))
