# Loaded by every zsh invocation (interactive, non-interactive, login).
# Put env vars here that must be visible to processes launched outside a login
# shell (e.g. waybar widgets started by Hyprland).

# typeset -U keeps $path duplicate-free even though .zshenv runs for every
# nested shell.
typeset -U path
# ~/.npm-global: npm's prefix where global installs must not need root (zsh does
# not read ~/.profile, which is where bash finds it). ~/.atuin: install.sh's
# bootstrap. Folders that do not exist are harmless here.
path=("$HOME/.local/bin" "$HOME/.cargo/bin" "$HOME/.opencode/bin"
      "$HOME/.atuin/bin" "$HOME/.npm-global/bin" $path)
export PATH

export BROWSER=librewolf
# nvim, unless this machine has none (Ubuntu's is too old to install): git and
# friends fail outright on an editor that is not there. The Homebrew folders are
# checked by hand because a Mac may add them to PATH only after this file.
export EDITOR=nvim
if ! command -v nvim >/dev/null && [[ ! -x /opt/homebrew/bin/nvim && ! -x /usr/local/bin/nvim ]]; then
  if command -v vim >/dev/null; then EDITOR=vim
  elif command -v vi >/dev/null; then EDITOR=vi
  fi
fi

# Share one Cargo build target dir across all Rust projects on this machine.
# Cargo's fingerprinting isolates per-crate artifacts inside this dir.
# It grows to tens of GB, so it lives on the data drive where there is one.
if [[ -d /data/cargo-target ]]; then
  export CARGO_TARGET_DIR="/data/cargo-target"
else
  export CARGO_TARGET_DIR="$HOME/.cache/cargo-target"
fi

# Pull in private env (API keys, etc.) from the rgtv-domain repo if installed.
# Graceful no-op on machines without the private repo stowed.
[[ -f "$HOME/.rgtv/.rgtv.env" ]] && source "$HOME/.rgtv/.rgtv.env"
