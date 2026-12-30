#
# Environment & paths - needed for non-interactive shells too
#
set -gx LANG en_US.UTF-8
set -gx XDG_CONFIG_HOME $HOME/.config
set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx BAT_THEME ansi
set -gx MOSH_SERVER_SIGNAL_TMOUT 60
set -gx MOSH_SERVER_NETWORK_TMOUT 2592000

# Point Docker clients at the rootless Podman socket
if not set -q DOCKER_HOST; and test -S "$XDG_RUNTIME_DIR/podman/podman.sock"
    set -gx DOCKER_HOST "unix://$XDG_RUNTIME_DIR/podman/podman.sock"
end

# SSH agent (needed for scripts)
## Client
if test -z "$SSH_TTY"; and test -S "$HOME/.ssh/proton-pass-ssh-agent.sock"
    set -gx SSH_AUTH_SOCK $HOME/.ssh/proton-pass-ssh-agent.sock
end
## Service (wins in priority)
if test -z "$SSH_TTY"; and test -S "$HOME/.ssh/proton-pass-agent.sock"
    set -gx SSH_AUTH_SOCK $HOME/.ssh/proton-pass-agent.sock
end

# Paths
fish_add_path ~/bin ~/.local/bin ~/.cargo/bin ~/go/bin ~/.asdf/shims /usr/local/bin /opt/homebrew/bin /home/linuxbrew/.linuxbrew/bin

#
# Stop here if not interactive
#
status is-interactive; or return

set -g fish_greeting

# Git prompt config (built-in, no plugins)
set -g __fish_git_prompt_showdirtystate yes
set -g __fish_git_prompt_showstashstate yes
set -g __fish_git_prompt_showuntrackedfiles yes
set -g __fish_git_prompt_showupstream informative
set -g __fish_git_prompt_char_dirtystate '!'
set -g __fish_git_prompt_char_stagedstate '+'
set -g __fish_git_prompt_char_untrackedfiles '?'
set -g __fish_git_prompt_char_stashstate '$'
set -g __fish_git_prompt_char_upstream_ahead '↑'
set -g __fish_git_prompt_char_upstream_behind '↓'

# Fix tmux&direnv
alias tmux "direnv exec / tmux"

# Basic Abbreviations
abbr --add cl clear
abbr --add hcd "homeshick cd"
abbr --add htrack "homeshick track"
abbr --add l eza
abbr --add la "eza -a"
abbr --add ll "eza -l"
abbr --add lla "eza -la"
abbr --add ls eza
abbr --add lsusb "cyme --lsusb"
abbr --add nv nvim
abbr --add o "pass-cli run --"
abbr --add tree "eza --tree"
abbr --add t task
abbr --add to tomat
abbr --add tt taskwarrior-tui

# pretty things
abbr --add --position anywhere -- --help '--help 2>&1 | bat --language=help --plain'
abbr --add man batman
abbr --add jbat "bat -l json"

# Git abbreviations
abbr --add g git
abbr --add lg lazygit
abbr --add grs "git remote set-url origin"
abbr --add gs "git switch"
abbr --add gsc "git switch --force-create"
abbr --add gsm "git switch main; and git pull"
abbr --add gv "lazygit --path=$HOME/Documents/Obsidian/Vault/"

# workstuff
abbr --add c claude
abbr --add cc "claude --continue"
abbr --add http xh
abbr --add https xhs
abbr --add plan "tofu plan -out=tfplan | bat"
abbr --add wm workmux
abbr --add wpr "workmux add --open-if-exists --prompt '/ponytail:ponytail-review pr' --pr"
abbr --add wrm "workmux rm --force"

# Shell In Abbreviations
abbr --add tp "mosh piper.bunni.biz -- fish --command tm"

# Brewpaths
if type -q brew
    brew shellenv | source
    set -x HOMEBREW_BUNDLE_FILE ~/.config/Brewfile

    ## brew --prefix is way too slow in 4.0 so hardcode
    function _brew_prefix
        printf "$HOMEBREW_PREFIX/opt/$1"
    end

    ## Brew overlays
    set -l apps whois curl libpq
    for app in $apps
        fish_add_path "(_brew_prefix app)/bin"
    end
end

# Tool init
if type -q fzf
    fzf --fish | source
    set -gx FZF_DEFAULT_COMMAND 'fd --follow --hidden --type f'
    set -gx FZF_CTRL_T_COMMAND 'fd --follow --hidden'
    set -gx FZF_ALT_C_COMMAND 'fd --follow --hidden --type d'

    # ANSI colors only. The terminal palette sets the theme.
    set -gx FZF_DEFAULT_OPTS '--color=base16,bg+:0,fg+:-1:bold,gutter:-1,hl:2,hl+:2:bold,pointer:1,marker:5,prompt:4,info:8,spinner:8,border:8,separator:8,scrollbar:8,header:6'

    # FZF preview options
    set -gx FZF_CTRL_T_OPTS '--preview "bat --color=always --style=numbers --line-range=:500 {} 2>/dev/null || eza -la --color=always {}"'
    set -gx FZF_ALT_C_OPTS '--preview "eza --tree --level=2 --color=always {}"'
end
type -q zoxide; and zoxide init fish | source
type -q direnv; and direnv hook fish | source

# Homeshick
test -f ~/.homesick/repos/homeshick/homeshick.fish; and source ~/.homesick/repos/homeshick/homeshick.fish

# OrbStack (macOS)
test -f ~/.orbstack/shell/init2.fish; and source ~/.orbstack/shell/init2.fish

test -n "$TMUX"; or fastfetch
