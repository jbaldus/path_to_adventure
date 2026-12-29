#!/bin/bash

source ~/.bashrc

export DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

# Add a link to the root directory to make it easier to find.
export WORLD="${WORLD:-/World}"
sudo ln -sf "$DIR/world" "$WORLD"
export RESOURCES="${RESOURCES:-$DIR/resources}"
mkdir -p "$RESOURCES"

# Our `cat` is not the `realcat`
ln -s "$(PATH=/usr/bin:/bin command -v cat)" "$DIR/realcat"

export BOLD=$'\e[1;31m'
export EMPHASIS=$'\e[3;1;33m'
export INVERT=$'\e[7m'
export RESET=$'\e[0m'

export HARDMODE=0

# PROMPT_SCORE moves the cursor all the way to the right, and then back 8 
#  spaces and prints "Score: <score>". Then the "\n" prints a newline 
# If we want the score to be on the right side of the SAME line as the 
#  player types their commands, replace the "\n" with "\[\e[600D\]".
export PROMPT_SCORE='\[\e[600C\e[8D\]$(__pta_style-score)\n'
export NORMALMODE_PROMPT=$PROMPT_SCORE'\[\e[01;32m\]\u\[\e[0m\]:\[\e[01;34m\]$(__pta_prompt_path)\[\e[0m\] \[\e[01;33m\]\$\[\e[0m\] '
export PS1=$NORMALMODE_PROMPT


source .lib/utils.sh
source .lib/gather-resources.sh
source .lib/setup-world.sh
source .lib/help.sh
source .lib/gamemode.sh
source .lib/welcome.sh
source .lib/instant-responses.sh
source .lib/tests.sh

# This makes sure we use our custom `cat` and `score`
# Don't move it before the importing of scripts
export PATH="$DIR:$PATH"

########################
##   START THE GAME   ##
########################

__pta_extract_resources
__pta_load_phase setup 
__pta_load_phase preexec
__pta_load_phase tests
cd "$WORLD"

