# ------------------------------
# Environment & Exports
# ------------------------------
# PATH and BROWSER live in .zshenv so non-interactive processes see them too.
# Fallback prompt for shells where starship isn't installed.
# PROMPT='%m:%~ %n %# '

autoload -Uz vcs_info
precmd() { vcs_info }

setopt PROMPT_SUBST

# Palette. One neon family: one channel pinned near 2e, the dominant channel
# at ff/f2, so every accent shares the same saturation and brightness and only
# the hue moves. Neutrals are the same hue slice as Indigo/Mauve, desaturated.
# The prompt (C_*) and the command-line highlighter at the bottom of this file
# both draw from here, so a swap in this table changes both.
typeset -A _pal
if [[ $COLORTERM == (truecolor|24bit) ]]; then
    _pal=(
        red     '#ff2e3d'   teal    '#2ef2d0'
        orange  '#ff7a2e'   cyan    '#2ed9ff'
        yellow  '#ffd52e'   blue    '#2e7dff'
        lime    '#b8f22e'   indigo  '#5b2eff'
        green   '#2ef27a'   mauve   '#8b2fe0'
                            magenta '#d42eff'
                            pink    '#ff2e9a'
        # Neutrals (purple-tinted, for backgrounds/text)
        base    '#12101a'   surface '#1c1826'   overlay '#2a2438'
        dim     '#6c6a80'   subtext '#a8a4bc'   text    '#e6e2f2'
    )
else
    # Nearest of the 16 ANSI colors; the terminal's own theme decides the look.
    _pal=(
        red red         teal cyan       orange yellow   cyan cyan
        yellow yellow   blue blue       lime green      indigo blue
        green green     mauve magenta   magenta magenta pink magenta
        base black      surface black   overlay black
        dim 8           subtext 7       text default
    )
fi
C_MAUVE="%F{${_pal[mauve]}}"
C_GREEN="%F{${_pal[green]}}"
C_PINK="%F{${_pal[pink]}}"
C_YELLOW="%F{${_pal[yellow]}}"
C_RESET='%f'

# Git status in the prompt: (branch+!?)
#   + staged changes   ! unstaged changes   ? untracked files
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:*' check-for-changes true
zstyle ':vcs_info:git:*' stagedstr "${C_GREEN}+${C_RESET}"
zstyle ':vcs_info:git:*' unstagedstr "${C_YELLOW}!${C_RESET}"
zstyle ':vcs_info:git:*' formats " ${C_MAUVE}(%b${C_RESET}%c%u%m${C_MAUVE})${C_RESET}"
zstyle ':vcs_info:git:*' actionformats " ${C_MAUVE}(%b|%a${C_RESET}%c%u%m${C_MAUVE})${C_RESET}"
zstyle ':vcs_info:git*+set-message:*' hooks git-untracked
# vcs_info has no built-in untracked check; %m is filled by this hook.
+vi-git-untracked() {
    if [[ -n $(git ls-files --others --exclude-standard 2>/dev/null | head -n1) ]]; then
        hook_com[misc]+="${C_PINK}?${C_RESET}"
    fi
}

if [[ -n $SSH_CONNECTION ]]; then
    PROMPT="${C_YELLOW}%n@%m${C_RESET} ${C_PINK}%~\${vcs_info_msg_0_} ${C_GREEN}>${C_RESET} "
else
    PROMPT="${C_PINK}%~\${vcs_info_msg_0_} ${C_GREEN}>${C_RESET} "
fi


# ------------------------------
# History
# ------------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt inc_append_history share_history hist_ignore_dups \
       hist_expire_dups_first hist_ignore_space hist_verify

# ------------------------------
# Completion
# ------------------------------
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'  # case-insensitive

# Standalone git aliases (port of omz's git plugin), sourced straight from the
# repo by resolving this file's real path through the ~/.zshrc symlink.
_dotfiles_zsh="${${(%):-%N}:A:h}"
[[ -f "$_dotfiles_zsh/git-aliases.zsh" ]] && source "$_dotfiles_zsh/git-aliases.zsh"
unset _dotfiles_zsh

# ------------------------------
# Key Bindings
# ------------------------------
bindkey -v
# Fallback only: `atuin init` at the bottom of this file rebinds ^R (and Up)
# when atuin is installed. This keeps ^R useful on machines without it.
bindkey '^R' history-incremental-search-backward

# ------------------------------
# Aliases: Editor
# ------------------------------
# Guarded: fresh workspaces may lack fzf/bat.
if command -v fzf >/dev/null && command -v bat >/dev/null; then
  alias inv='nvim $(fzf --preview="bat --color=always {}")'
fi
alias nv=nvim
alias n='nvim .'
alias e=emacs

# ------------------------------
# Aliases: Tmux
# ------------------------------
alias t=load_tmux
alias tls='tmux list-sessions'
alias tm=tmux
alias tks='tmux kill-server'
alias tns='tmux new -s'
alias ta='tmux a'
alias tat='tmux a -t'

# ------------------------------
# Aliases: Git
# ------------------------------
command -v fzf >/dev/null && \
  alias gbf='git branch | fzf | sed "s/^[* ]*//" | xargs git checkout'

# ------------------------------
# Aliases: File Listing
# ------------------------------
if command -v eza >/dev/null; then
  alias l="eza -l --icons --git -a --group-directories-first"
  alias lt="eza --tree --level=2 --long --icons --git"
  alias ltree="eza --tree --level=2  --icons --git"
  alias lsd="eza -lD --icons --git -a --group-directories-first"   # list directories only
  alias ls=exa
else
  alias l="ls -lA --color=auto --group-directories-first"
  alias lsd="ls -lAd --color=auto */ .*/ 2>/dev/null"
fi

# ------------------------------
# Aliases: Navigation
# ------------------------------
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias -- -='cd -'

# ------------------------------
# Aliases: Misc
# ------------------------------
alias nb='newsboat -r'
alias oc=opencode
alias ac='claude --permission-mode auto'
alias x=exit
alias q=exit
alias cl=clear
alias cls=clear
alias c=claude
alias cc='claude --continue'

# ------------------------------
# Functions
# ------------------------------
load_tmux() {
  if [[ -n "$TMUX" ]]; then
    local sessions="$(tmux list-sessions -F '#{session_name}: #{session_windows} windows (#{session_attached} attached)')"
    local choice="$(printf "+ New Session\n%s" "$sessions" | fzf --prompt="tmux> " --height=~50%)"
    [[ -z "$choice" ]] && return
    if [[ "$choice" == "+ New Session" ]]; then
      tmux new-session -d
      tmux switch-client -t "$(tmux list-sessions -F '#{session_name}' | tail -1)"
    else
      tmux switch-client -t "${choice%%:*}"
    fi
  else
    if ! tmux list-sessions &>/dev/null; then
      tmux
    else
      local sessions="$(tmux list-sessions -F '#{session_name}: #{session_windows} windows (#{session_attached} attached)')"
      local choice="$(printf "+ New Session\n%s" "$sessions" | fzf --prompt="tmux> " --height=~50%)"
      [[ -z "$choice" ]] && return
      if [[ "$choice" == "+ New Session" ]]; then
        tmux
      else
        tmux attach -t "${choice%%:*}"
      fi
    fi
  fi
}

_motd() {
  # Every tmux pane starts a new shell; only a fresh terminal gets the motd
  # (the task/tmux calls here are the slowest part of shell startup).
  [[ -n "$TMUX" ]] && return

  # Palette comes from the generated neu tokens (bin/neu-colors.sh) so the motd
  # can't drift from the rest of the desktop. The old hardcoded Catppuccin
  # escapes are the fallback if the theme isn't installed.
  local sapphire text peach overlay0 reset
  if [[ -r "$HOME/.local/bin/neu-colors.sh" ]]; then
    source "$HOME/.local/bin/neu-colors.sh"
    sapphire=$NEU_ACCENT; text=$NEU_TEXT; peach=$NEU_WARNING
    overlay0=$NEU_DIM;    reset=$NEU_RESET
  else
    sapphire='\033[38;2;116;199;236m'
    text='\033[38;2;205;214;244m'
    peach='\033[38;2;250;179;135m'
    overlay0='\033[38;2;108;112;134m'
    reset='\033[0m'
  fi

  local date_str
  date_str=$(date +"%a %b %d")
  printf '%b\n' "${sapphire}  ${date_str}${reset}"

  if command -v tmux &>/dev/null; then
    local tmux_names
    tmux_names=$(tmux list-sessions -F '#{session_name}' 2>/dev/null)
    if [[ -n "$tmux_names" ]]; then
      local tmux_joined=""
      local tmux_first=1
      while IFS= read -r name; do
        [[ -z "$name" ]] && continue
        if (( tmux_first )); then
          tmux_first=0
        else
          tmux_joined+="${overlay0}, ${reset}"
        fi
        tmux_joined+="${text}${name}${reset}"
      done <<< "$tmux_names"
      printf '%b\n' " ${sapphire}tmux sessions:${reset} ${tmux_joined}"
    fi
  fi

  if command -v task &>/dev/null; then
    local tasks_today
    tasks_today=$(task rc.verbose=nothing \
      rc.report._motd.columns=id,description.truncated,due.relative \
      rc.report._motd.labels=,,  \
      rc.report._motd.sort=due+ \
      rc.report._motd.filter='due.before:+24h status:pending' \
      rc.defaultwidth=60 \
      _motd 2>/dev/null)
    if [[ -n "$tasks_today" ]]; then
      printf '%b\n' " ${sapphire}󰄲 due within 24h${reset}"
      while IFS= read -r line; do
        [[ -z "$line" ]] && continue
        printf '%b\n' "   ${text}${line}${reset}"
      done <<< "$tasks_today"
    fi

    local overdue_count
    overdue_count=$(task +OVERDUE status:pending count 2>/dev/null)
    if [[ -n "$overdue_count" ]] && (( overdue_count > 0 )); then
      printf '%b\n' " ${peach} ${overdue_count} overdue${reset}"
    fi
  fi
}

# ------------------------------
# External Sources
# ------------------------------
if [ -d "$HOME/.rgtv" ]; then
    source "$HOME/.rgtv/.rgtv.sh"
fi
if [[ -f ~/.config/tms/tmux-session-manager.sh ]]; then
  source ~/.config/tms/tmux-session-manager.sh
  alias tt=tmux-session-manager
  alias ttv=tmux-session-manager-tv
fi

# ------------------------------
# Machine-Specific Config
# ------------------------------
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# ------------------------------
# Shell Init & MOTD
# ------------------------------
_motd
# Background and silent, so a slow or unreachable sync server never delays the
# prompt. Runs after the motd, so pulled changes show up in the next shell's.
# Like the motd, only fresh terminals sync, not every tmux pane.
if [[ -z "$TMUX" ]] && command -v task &>/dev/null; then
  task rc.confirmation=off sync </dev/null &>/dev/null &!
fi
# command -v starship >/dev/null && eval "$(starship init zsh)"
command -v zoxide   >/dev/null && eval "$(zoxide init zsh)"
# command -v tv       >/dev/null && eval "$(tv init zsh)"
# Last: atuin rebinds ^R and Up, so it must load after the Key Bindings block.
if command -v atuin >/dev/null 2>&1; then
    # Prefer the self-hosted fleet sync server (jwbla-infra ROADMAP.md M5,
    # live 2026-09-04 at 192.168.1.114), fall back to local-only. Probed once
    # per shell: guarded on ATUIN_SYNC_ADDRESS being unset, and exported, so
    # a tmux pane or subshell spawned from this one inherits the answer
    # instead of re-probing. Two curl attempts capped at 150ms each -> at
    # most ~300ms added to shell startup, never an unbounded hang on a
    # server that's down or a LAN that's slow. Name first
    # (atuin.h.jwbla.com — not in pihole yet, so this leg is expected to
    # fail today, but it starts working for free the day the operator pushes
    # that DNS fragment), IP second, then the unauthenticated local default.
    # config.toml's sync_address stays commented out on purpose: atuin reads
    # ATUIN_SYNC_ADDRESS over the file, so a static value there would only
    # ever be wrong half the time.
    if [[ -z "$ATUIN_SYNC_ADDRESS" ]] && command -v curl >/dev/null 2>&1; then
        if curl -fsS --max-time 0.15 --connect-timeout 0.15 \
            http://atuin.h.jwbla.com:8888/healthz >/dev/null 2>&1; then
            export ATUIN_SYNC_ADDRESS="http://atuin.h.jwbla.com:8888"
        elif curl -fsS --max-time 0.15 --connect-timeout 0.15 \
            http://192.168.1.114:8888/healthz >/dev/null 2>&1; then
            export ATUIN_SYNC_ADDRESS="http://192.168.1.114:8888"
        else
            export ATUIN_SYNC_ADDRESS="http://127.0.0.1:8888"
        fi
    fi
    eval "$(atuin init zsh)"
fi

# ------------------------------
# Command-Line Highlighting
# ------------------------------
# Both are distro packages (PKGS_CLI in install.sh). Sourced last on purpose:
# zsh-syntax-highlighting wraps every ZLE widget, so everything that defines
# one (compinit, the Key Bindings block, atuin init) has to run before it.
# Missing packages are silently skipped; the shell just stays uncolored.
_zsh_plugin() {  # <name>: source <name>.zsh from wherever pacman/apt/brew put it
    local d
    for d in /usr/share/zsh/plugins /usr/share \
             "${HOMEBREW_PREFIX:-/opt/homebrew}/share" /usr/local/share; do
        [[ -r "$d/$1/$1.zsh" ]] && { source "$d/$1/$1.zsh"; return 0; }
    done
    return 1
}

# Ghost text from history, accepted with Right or End.
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=${_pal[dim]}"
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
_zsh_plugin zsh-autosuggestions

if _zsh_plugin zsh-syntax-highlighting; then
    ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)
    typeset -A ZSH_HIGHLIGHT_STYLES
    # Loud colors for signals, Mauve for structure, same rule as the prompt.
    ZSH_HIGHLIGHT_STYLES=(
        default                         none
        unknown-token                   "fg=${_pal[red]}"
        # things that run
        command                         "fg=${_pal[green]}"
        hashed-command                  "fg=${_pal[green]}"
        builtin                         "fg=${_pal[green]}"
        function                        "fg=${_pal[green]}"
        alias                           "fg=${_pal[green]}"
        suffix-alias                    "fg=${_pal[green]}"
        global-alias                    "fg=${_pal[green]}"
        precommand                      "fg=${_pal[green]},underline"
        autodirectory                   "fg=${_pal[cyan]}"
        # structure
        reserved-word                   "fg=${_pal[mauve]}"
        commandseparator                "fg=${_pal[mauve]}"
        redirection                     "fg=${_pal[mauve]}"
        named-fd                        "fg=${_pal[mauve]}"
        numeric-fd                      "fg=${_pal[mauve]}"
        command-substitution-delimiter  "fg=${_pal[mauve]}"
        process-substitution-delimiter  "fg=${_pal[mauve]}"
        back-quoted-argument-delimiter  "fg=${_pal[mauve]}"
        # arguments
        path                            "fg=${_pal[cyan]}"
        path_prefix                     "fg=${_pal[subtext]}"
        single-hyphen-option            "fg=${_pal[subtext]}"
        double-hyphen-option            "fg=${_pal[subtext]}"
        single-quoted-argument          "fg=${_pal[yellow]}"
        double-quoted-argument          "fg=${_pal[yellow]}"
        dollar-quoted-argument          "fg=${_pal[yellow]}"
        rc-quote                        "fg=${_pal[yellow]}"
        dollar-double-quoted-argument   "fg=${_pal[orange]}"
        back-double-quoted-argument     "fg=${_pal[orange]}"
        back-dollar-quoted-argument     "fg=${_pal[orange]}"
        globbing                        "fg=${_pal[orange]}"
        history-expansion               "fg=${_pal[orange]}"
        assign                          "fg=${_pal[magenta]}"
        comment                         "fg=${_pal[dim]}"
        # brackets highlighter: nesting depth cycles through four hues
        bracket-error                   "fg=${_pal[red]}"
        bracket-level-1                 "fg=${_pal[mauve]}"
        bracket-level-2                 "fg=${_pal[cyan]}"
        bracket-level-3                 "fg=${_pal[yellow]}"
        bracket-level-4                 "fg=${_pal[magenta]}"
        cursor-matchingbracket          "standout"
    )
fi
unset -f _zsh_plugin
unset _pal
true
