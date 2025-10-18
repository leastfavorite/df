#!/bin/zsh

PROMPT_SSH_PREFIX=""
if [ -n "$SSH_CLIENT" ] || [ -n "$SSH_TTY" ]; then
    PROMPT_SSH_PREFIX='%F{8}%M %b%f%F{red} '
fi

cycle_prompt_colors() {
    _PCOLS=(210 216 222 228 192 156 120 121 122 123 117 111 105 141 177 213 212 211)
    _PCOLN=${#_PCOLS[@]} # len(_PCOLS)
    _PCOL_IDX=${_PCOL_IDX:-$(( $RANDOM % $_PCOLN ))} # by default, grab random color
    _PCOL_IDX=$(( $_PCOL_IDX % $_PCOLN + 1 ))
    _PCOL=$_PCOLS[$_PCOL_IDX]

    FAST_HIGHLIGHT_STYLES[command]="fg=$_PCOL"
    FAST_HIGHLIGHT_STYLES[builtin]="fg=$_PCOL"
    FAST_HIGHLIGHT_STYLES[alias]="fg=$_PCOL"
    FAST_HIGHLIGHT_STYLES[function]="fg=$_PCOL"

    zstyle ':fzf-tab:*' fzf-flags "--prompt" "» " "--color=prompt:blue,info:yellow,gutter:-1,pointer:$_PCOL,hl:$_PCOL,hl+:$_PCOL:bold,header:gray:italic"
    zstyle ':fzf-tab:*' fzf-bindings 'focus:transform-header(
        {_FTB_INIT_} {
          print -P "completing %B%F{"'$_PCOL'"}$group%b%f..."
        }
    )'

}

prompt_precmd() {
    RETVAL="$?"

    PROMPT_DIR="%F{3}%B%~ %b%f"

    cycle_prompt_colors

    PROMPT_RETVAL=
    if [ $RETVAL -ne 0 ]; then
        PROMPT_RETVAL="%F{red}« %B$RETVAL%b%f"
    fi

    CURRENT_GIT_BRANCH=`git rev-parse --abbrev-ref HEAD 2>/dev/null`
    PROMPT_GIT=
    if [ -n "$CURRENT_GIT_BRANCH" ]; then
        PROMPT_GIT="%F{5} $CURRENT_GIT_BRANCH%f"
    fi

    PROMPT_TIME="%F{7}  %D{%L:%M:%S}%f"

    export RPROMPT="$PROMPT_RETVAL$PROMPT_TIME"
    export PROMPT="$PROMPT_SSH_PREFIX$PROMPT_DIR$PROMPT_GIT"$'\n'"%B%F{$_PCOL}%n%b %F{blue}»%f "
}

autoload -Uz add-zsh-hook
add-zsh-hook -d precmd prompt_precmd
add-zsh-hook precmd prompt_precmd
