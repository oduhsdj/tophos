# TophOS — bash
[[ $- != *i* ]] && return

PS1='\[\e[38;2;198;242;107m\]\u\[\e[0m\]@\[\e[38;2;230;199;122m\]\h\[\e[0m\] \w \$ '

alias ls='eza --icons --group-directories-first'
alias ll='eza -lh --icons --group-directories-first --git'
alias la='eza -lah --icons --group-directories-first --git'
alias cat='bat --paging=never'
alias grep='grep --color=auto'
alias ff='fastfetch'

export EDITOR=nano
export BROWSER=firefox
