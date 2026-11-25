# ------------------------------------------------------------
# Locale & Environment
# ------------------------------------------------------------
export LANG="en_US.UTF-8"
export EDITOR="nvim"
export VISUAL="nvim"
export REACT_EDITOR="nvim"

export ANDROID_SDK_ROOT="$HOME/Library/Android/sdk"
export ANDROID_HOME="$ANDROID_SDK_ROOT"
export ASDF_DATA_DIR="$HOME/.asdf"
export BUN_INSTALL="$HOME/.bun"

# Only select this Java installation when it is present.
if [[ -d "/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home" ]]; then
  export JAVA_HOME="/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home"
fi

# ------------------------------------------------------------
# Tooling Paths
# ------------------------------------------------------------
# Set PATH before loading plugins so they can find the tools they need.
# Keep asdf shims ahead of Homebrew to use asdf-managed Node.js.
# Retain standard system paths and any paths added by the login shell.
typeset -U path PATH
path=(
  "$ASDF_DATA_DIR/shims"
  "$HOME/.local/bin"                 # pipx and Antigravity CLI
  "$HOME/.railway/bin"               # Railway CLI
  "$BUN_INSTALL/bin"
  "$HOME/.opencode/bin"
  "$HOME/.orbstack/bin"
  "$HOME/.kiri/bin"
  "/opt/homebrew/bin"
  "/opt/homebrew/sbin"
  "/usr/local/bin"
  "/usr/local/sbin"
  "$ANDROID_HOME/emulator"
  "$ANDROID_HOME/tools"
  "$ANDROID_HOME/tools/bin"
  "$ANDROID_HOME/platform-tools"
  "$HOME/.fastlane/bin"
  "$HOME/.pub-cache/bin"
  "$HOME/.bun/bin
  $path
)
export PATH

# Homebrew OpenSSL build flags only when OpenSSL is installed.
if [[ -d "/opt/homebrew/opt/openssl@3" ]]; then
  export OPENSSL_PATH="/opt/homebrew/opt/openssl@3"
  path=("$OPENSSL_PATH/bin" $path)
  export LDFLAGS="-L$OPENSSL_PATH/lib"
  export CPPFLAGS="-I$OPENSSL_PATH/include"
  export PKG_CONFIG_PATH="$OPENSSL_PATH/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
fi

# ------------------------------------------------------------
# Plugin Manager (zplug)
# ------------------------------------------------------------
[[ -f "$HOME/.zplug/init.zsh" ]] && source "$HOME/.zplug/init.zsh"

# ------------------------------------------------------------
# OpenSpec completions (managed block)
# ------------------------------------------------------------
# Oh My Zsh handles completion initialization.
# OPENSPEC:START
fpath=("$HOME/.oh-my-zsh/custom/completions" $fpath)
# OPENSPEC:END

# ------------------------------------------------------------
# Oh My Zsh
# ------------------------------------------------------------
export ZSH="$HOME/.oh-my-zsh"
CASE_SENSITIVE=true

# Keep zsh-syntax-highlighting last.
plugins=(
  asdf
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
)

[[ -f "$ZSH/oh-my-zsh.sh" ]] && source "$ZSH/oh-my-zsh.sh"

# ------------------------------------------------------------
# History
# ------------------------------------------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=5000
SAVEHIST=5000

setopt share_history
setopt inc_append_history
setopt extended_history
setopt hist_expire_dups_first
setopt hist_ignore_dups
setopt hist_ignore_all_dups
setopt hist_find_no_dups
setopt hist_reduce_blanks
setopt hist_verify
setopt interactivecomments

bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

# ------------------------------------------------------------
# Shell Extras & CLI Helpers
# ------------------------------------------------------------
[[ -f "$HOME/lscolors.sh" ]] && source "$HOME/lscolors.sh"

if command -v rg >/dev/null 2>&1; then
  export FZF_DEFAULT_COMMAND='rg --files --hidden --follow --glob "!.git/*"'
fi
[[ -f "$HOME/.fzf.zsh" ]] && source "$HOME/.fzf.zsh"

if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

if command -v wt >/dev/null 2>&1; then
  eval "$(command wt config shell init zsh)"
fi

if [[ -s "$BUN_INSTALL/_bun" ]]; then
  source "$BUN_INSTALL/_bun"
elif [[ -s "$HOME/.oh-my-zsh/completions/_bun" ]]; then
  source "$HOME/.oh-my-zsh/completions/_bun"
fi

# ------------------------------------------------------------
# Theme (Dracula via zplug)
# ------------------------------------------------------------
if command -v zplug >/dev/null 2>&1; then
  zplug "dracula/zsh", as:theme
  # Never prompt for installations while starting a terminal.
  # Run 'zplug install' manually when needed.
  zplug load
fi

# ------------------------------------------------------------
# Integrations & Third-Party Tooling
# ------------------------------------------------------------
# >>> railway initialize >>>
[[ -f "$HOME/.railway/env" ]] && source "$HOME/.railway/env"
# <<< railway initialize <<<

# Kiri and Antigravity CLI directories are included above in PATH.

# >>> oh-my-opencode-slim background subagents >>>
export OPENCODE_EXPERIMENTAL_BACKGROUND_SUBAGENTS=true
export OPENCODE_ENABLE_EXA=1
# <<< oh-my-opencode-slim background subagents <<<

# ------------------------------------------------------------
# Aliases
# ------------------------------------------------------------
alias zshconfig='nvim ~/.zshrc'
alias ohmyzsh='nvim ~/.oh-my-zsh'

alias nv='nvim'
alias cl='clear'
alias getip='ipconfig getifaddr en0'
alias pb='pi-bolt'

alias rra='npx react-native run-android'
alias rri='npx react-native run-ios'
alias rre='npx expo run:ios'
alias rrea='npx expo run:android'
alias rrs='npx react-native start'
alias rrsr='rrs --reset-cache'

alias tt='npm test'
alias e2e='npm run test:e2e'
alias mr='npm run migration:run'
alias mrr='npm run migration:revert'
alias mg='npm run migration:generate'

alias tat='tmux attach -t'
alias tnew='tmux new -d -s'

alias cnm='rm -rf node_modules && npm i'
alias redis='/opt/homebrew/opt/redis/bin/redis-server /opt/homebrew/etc/redis.conf'

alias lg='lazygit'
alias wsc='wt switch --create'
alias wsm='wt switch main'
alias wr='wt remove'

# Do not break the standard 'ls' command if Homebrew's eza is missing.
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons=always'
  alias ll='eza -lah --icons=always'
  alias la='eza -la --icons=always'
  alias tree='eza --tree --icons=always'
else
  alias ll='ls -lah'
  alias la='ls -la'
fi

# ------------------------------------------------------------
# Functions
# ------------------------------------------------------------
cdev() {
  cd "$HOME/development" && tmux new -As projects
}

apk() {
  (cd android && ./gradlew clean && ./gradlew assembleRelease) &&
    open android/app/build/outputs/apk/release
}

bla() {
  (cd android && ./gradlew clean && ./gradlew bundleRelease) &&
    open android/app/build/outputs/bundle/release
}

# On-demand diagnostic: show which of your usual CLIs are available.
# This only checks command resolution; it cannot repair missing executables.
devcheck() {
  local cmd resolved
  for cmd in brew node npm npx bun pnpm pipx docker railway git nvim \
             rg eza fzf zoxide tmux asdf wt agy mosh pi; do
    resolved="$(command -v "$cmd" 2>/dev/null)"
    if [[ -n "$resolved" ]]; then
      printf 'OK      %-10s %s\n' "$cmd" "$resolved"
    else
      printf 'MISSING %s\n' "$cmd"
    fi
  done
}
