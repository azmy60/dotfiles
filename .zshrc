# zsh-autocomplete remembers recent dirs here but won't create the folder on a fresh account.
mkdir -p "${XDG_DATA_HOME:-$HOME/.local/share}/zsh"
zstyle ':chpwd:*' recent-dirs-file "${XDG_DATA_HOME:-$HOME/.local/share}/zsh/chpwd-recent-dirs"

# Starts zsh's completion itself, so it must come first and replace compinit.
if [ -f "/usr/share/zsh/plugins/zsh-autocomplete/zsh-autocomplete.plugin.zsh" ]; then
  source /usr/share/zsh/plugins/zsh-autocomplete/zsh-autocomplete.plugin.zsh
elif [ -f "/opt/homebrew/share/zsh-autocomplete/zsh-autocomplete.plugin.zsh" ]; then
  source /opt/homebrew/share/zsh-autocomplete/zsh-autocomplete.plugin.zsh
fi

HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt share_history hist_ignore_dups

export PATH="$HOME/.local/bin:$PATH"
export PROMPT='%n %1~ %# '

eval "$(mise activate zsh)"

# start-hyprland restarts Hyprland if it crashes, and wraps it in nixGL since it comes from nix.
alias start='start-hyprland'
alias ls='eza'
alias vim='nvim'
if command -v systemctl &> /dev/null && [[ -o login && -z $WAYLAND_DISPLAY ]]; then
  if systemctl is-failed --quiet nix-setup; then
    echo "Installing the nix packages failed. See: journalctl -u nix-setup"
  else
    echo "Type 'start' to launch Hyprland."
  fi
  if systemctl is-failed --quiet llama-setup; then
    echo "Installing llama failed. See: journalctl -u llama-setup"
  fi
fi

alias ai-completion="HIP_VISIBLE_DEVICES=0 llama serve \
  --hf-repo ggml-org/Qwen2.5-Coder-1.5B-IQ3_XXS-GGUF --hf-file qwen2.5-coder-1.5b-iq3_xxs-imat.gguf \
  --host 0.0.0.0 --port 8012 -ngl 99 -fa on -dt 0.1 \
  --ubatch-size 512 --batch-size 1024 \
  --ctx-size 0 --cache-reuse 256"

# First-boot setup runs before anyone logs in, so its failures would otherwise go unnoticed.
failed_units=$(systemctl --failed --type=service --no-legend --plain 2>/dev/null | awk '{print $1}')
if [[ -n $failed_units ]]; then
  print -P "%F{red}Failed services:%f"
  for unit in ${(f)failed_units}; do
    print -P "  %F{red}$unit%f  (journalctl -b -u $unit)"
  done
fi
unset failed_units

# --- zsh plugins that must be sourced last ---
if [ -f "/usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ]; then
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
elif [ -f "/opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]; then
  source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

if [ -f "/usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]; then
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
elif [ -f "/opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]; then
  source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
