# Retro Minimal Dark — fish (переносимый конфиг для macOS и Linux с приколюшками CachyOS)

# Homebrew (Apple Silicon и Intel Mac) + локальные бинарники
if test -d /opt/homebrew/bin
    fish_add_path /opt/homebrew/bin /opt/homebrew/sbin
else if test -d /usr/local/bin
    fish_add_path /usr/local/bin
end
fish_add_path ~/.local/bin ~/.cargo/bin

# Палитра подсветки синтаксиса Retro Minimal Dark
set -g fish_color_normal dcd8cc
set -g fish_color_command 5ea8a7
set -g fish_color_keyword d4a24c
set -g fish_color_quote 7fb883
set -g fish_color_redirection d6d2c4
set -g fish_color_end d4a24c
set -g fish_color_error c94c5b
set -g fish_color_param dcd8cc
set -g fish_color_comment 7c7f87
set -g fish_color_operator d4a24c
set -g fish_color_escape 5ea8a7
set -g fish_color_autosuggestion 7c7f87
set -g fish_color_selection --background=3e414a
set -g fish_color_search_match --background=3e414a
set -g fish_pager_color_prefix d6d2c4 --bold
set -g fish_pager_color_completion dcd8cc
set -g fish_pager_color_description 7c7f87

# Приветствие через fastfetch
function fish_greeting
    if type -q fastfetch
        fastfetch
    end
end

# Минималистичный промпт в палитре Retro Minimal Dark
function fish_prompt
    set -l last_status $status
    set_color 5ea8a7
    printf '%s' (prompt_pwd)
    set -l git_branch (fish_git_prompt ' (%s)' 2>/dev/null)
    if test -n "$git_branch"
        set_color d4a24c
        printf '%s' "$git_branch"
    end
    if test $last_status -ne 0
        set_color c94c5b
        printf ' [%d]' $last_status
    end
    set_color d6d2c4
    printf '\n❯ '
    set_color normal
end

# Цветные man-страницы через bat
if type -q bat
    set -gx MANROFFOPT "-c"
    set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
end

# Поддержка !! и !$ (как в oh-my-fish/plugin-bang-bang)
function __history_previous_command
    switch (commandline -t)
        case "!"
            commandline -t $history[1]
            commandline -f repaint
        case "*"
            commandline -i !
    end
end

function __history_previous_command_arguments
    switch (commandline -t)
        case "!"
            commandline -t ""
            commandline -f history-token-search-backward
        case "*"
            commandline -i '$'
    end
end

if test "$fish_key_bindings" = "fish_vi_key_bindings"
    bind -M insert ! __history_previous_command
    bind -M insert '$' __history_previous_command_arguments
else
    bind ! __history_previous_command
    bind '$' __history_previous_command_arguments
end

# История с датой и временем
function history
    builtin history --show-time='%F %T ' $argv
end

# Быстрый бэкап файла
function backup --argument filename
    cp -a "$filename" "$filename.bak"
end

# Удобное копирование файлов и папок
function copy
    set -l cnt (count $argv)
    if test "$cnt" -eq 2; and test -d "$argv[1]"
        set -l from (string trim -r -c / "$argv[1]")
        command cp -r "$from" "$argv[2]"
    else
        command cp $argv
    end
end

# Удобный переход в каталог при выходе из yazi (команда y)
function y
    set -l tmp (mktemp -t "yazi-cwd.XXXXXX")
    yazi $argv --cwd-file="$tmp"
    if set -l cwd (command cat -- "$tmp"); and test -n "$cwd"; and test "$cwd" != "$PWD"
        builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
end

# eza вместо ls (с иконками и папками сверху)
if type -q eza
    alias ls='eza -al --color=always --group-directories-first --icons=always'
    alias la='eza -a --color=always --group-directories-first --icons=always'
    alias ll='eza -l --color=always --group-directories-first --icons=always'
    alias lt='eza -aT --color=always --group-directories-first --icons=always'
    alias l.='eza -a | grep -e "^\."'
end

# Удобные алиасы
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias ......='cd ../../../../..'
alias tarnow='tar -acf '
alias untar='tar -zxvf '
alias wget='wget -c '
alias grep='grep --color=auto'
alias v='nvim'

# zoxide и fzf (если установлены)
if type -q zoxide
    zoxide init fish | source
end
if type -q fzf
    fzf --fish 2>/dev/null | source
end
