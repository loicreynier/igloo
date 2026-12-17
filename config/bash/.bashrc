#!/usr/bin/env bash

# ~/.bashrc

# shellcheck disable=SC1090,SC1091 # Sourced files

# == SYSTEM-SPECIFIC INITIALIZATION ================================================================

case "$SYSTEM" in
HPCC_Vesta)
  if [[ -f "/nfs/mesonet/sw/profile/bashrc.default" ]]; then
    echo "Sourcing '/nfs/mesonet/sw/profile/bashrc.default'"
    source "/nfs/mesonet/sw/profile/bashrc.default"
  fi
  ;;
HPCC_Turpan)
  if [[ -n $VNCDESKTOP ]]; then
    [[ -z $__HOME_PROFILE_SOURCED ]] && source "$HOME/.bash_profile"
  fi
  ;;
esac

# == GLOBAL INIT ===================================================================================

[[ $- == *i* ]] || return

if [[ -z $__HOME_PROFILE_SOURCED && -e "$HOME/.profile" ]]; then
  source "$HOME/.profile"
fi

if [[ -n $__HOME_BASHRC_SOURCED ]]; then return; fi
__HOME_BASHRC_SOURCED=1

if [[ -f "/etc/bashrc" ]]; then
  echo "Sourcing '/etc/bashrc'"
  source "/etc/bashrc"
fi

# == UTILITY FUNCTIONS AND VARIABLES ===============================================================

declare -A HAS

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}"
data_dirs=(
  "$HOME/.nix-profile/share"
  "${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles/profile/share"
  "${XDG_DATA_HOME:-$HOME/.local/share}"
)
profile_dirs=(
  "$HOME/.nix-profile/etc/profile.d"
  "$HOME/.local/etc/profile.d"
)

# == BASH OPTIONS ==================================================================================

HISTFILE="$state_dir/bash_history"
HISTCONTROL=ignoredups:ignorespace:erasedups
HISTFILESIZE=10000
HISTIGNORE='?:??:pwd:clear:tree:file:type:history:rmhist:exit:pass*:file=*'

shopt -s "autocd"     # Treat command as `cd` argument if command is a path
shopt -s "cdspell"    # Fix spelling while `cd`-ing
shopt -s "checkjobs"  # Prevent exiting if jobs are running
shopt -s "direxpand"  # Expand `~` paths and more during completion
shopt -s "dirspell"   # Fix dir names during completion
shopt -s "dotglob"    # Globbing also includes dotfiles
shopt -s "extglob"    # Enable advanced pattern matching
shopt -s "globstar"   # Enable `**` for subdirectory globbing
shopt -s "histappend" # Append to history file instead of overwriting it

# == ALIASES =======================================================================================

alias mv="mv -i"
alias cp="cp -i"
# alias rm="rm -i"

alias ls="ls --color=auto"
alias l="l -lha"
alias ll="ls -lh"
alias la="ls -a"
alias lla="ls -lha"
alias l.="ls -d .*"
alias ll.="ls -lhd .*"
alias lrt="ls -rt"
alias llrt="ls -lhrt"
alias lt="tree"

alias ..2="cd ../.."
alias ..3="cd ../../.."
alias ..4="cd ../../../.."
alias ..5="cd ../../../../.."
alias ..6="cd ../../../../../.."

# shellcheck disable=SC2290,2285
alias +="pushd"
alias -- -="popd"
alias +1="pushd +1"
alias +2="pushd +2"
alias +3="pushd +3"

case "$SYSTEM" in
"ONERA_workstation")
  if [[ ${HAS[pass]+_} ]]; then
    alias ssh-olympe="pass -c srv/olympe && ssh -X olympe"
    alias ssh-topaze="PASSWORD_STORE_CLIP_TIME=60 pass -c srv/topaze && ssh -X topaze"
  fi
  ;;
"HPCC_Vesta")
  alias salloc="salloc -A m23003 -p mn-grant"
  alias salloc2g="salloc --gres=gpu:2"
  ;;
esac

# == CUSTOM FUNCTIONS ==============================================================================

printpath() {
  # IFS = Internal Field Separator
  local IFS=':'
  local -a path_array

  local var="PATH"
  if [[ ${1:-} == "--ld" ]]; then
    var="LD_LIBRARY_PATH"
    shift
  fi

  # ${1:-${!var:-}}: first argument otherwise the value of the variable named by `$var`
  read -r -a path_array <<<"${1:-${!var:-}}"

  for element in "${path_array[@]}"; do
    echo "$element"
  done
}

rmhist() {
  history -d $((HISTCMD))
}

_setup_bash_functions() {
  for file in "${XDG_CONFIG_HOME:-$HOME/.config}/bash/functions"/*.bash; do
    [ -f "$file" ] && source "$file"
  done
}

# == SOFTWARE SETUP ================================================================================

_setup_bash_completion() {
  if [[ ! -v BASH_COMPLETION_VERSINFO ]]; then
    for profile_dir in "${profile_dirs[@]}"; do
      source="$profile_dir/bash_completion.sh"
      [[ -f $source ]] && source "$source"
      break
    done
  fi
}

_setup_bash_command_not_found() {
  for profile_dir in "${profile_dirs[@]}"; do
    source="$profile_dir/command-not-found.sh"
    [[ -f $source ]] && source "$source"
    if [[ ${HAS[comma]+_} ]]; then
      source="$profile_dir/comma-command-not-found.sh"
      [[ -f $source ]] && source "$source"
    fi
    break
  done
}

_setup_bash_git() {
  alias groot='cd $(git rev-parse --show-toplevel)'
}

_setup_bash_difft() {
  export GIT_EXTERNAL_DIFF=difft
}

_setup_bash_vim() {
  alias vi="vim"
}

_setup_bash_nvim() {
  alias vim="nvim"
}

_setup_bash_eza() {
  unset LS_COLORS
  eza_flags="--git --color=auto --icons=auto"
  if [[ $SYSTEM == "HPCC_Turpan" ]] && [[ -n $VNCDESKTOP ]]; then
    eza_flags="--git --color=auto"
  fi
  # shellcheck disable=2139
  alias eza="eza $eza_flags"
  alias ls="eza"
  alias l="ls -lba"
  alias l1="ls -1"
  alias ll="ls -lb"
  alias la="ls -a"
  alias lla="ls -lba"
  alias l.="ls -d .*"
  alias ll.="ls -lbd .*"
  alias lrt="ls -snew"
  alias llrt="ls -lbsnew"
  alias lt="ls --tree"
  alias tree="ls --tree"
  unset eza_flags
}

_setup_bash_bat() {
  alias bat='bat --theme=${BAT_THEME:-base16}'
  alias cat='bat --style=plain --paging=never'
}

_setup_bash_fd() {
  alias fd="fd --hidden --follow" # Can be ignored with `--no-hidden` and `--no-follow`
}

_setup_bash_python3() {
  alias python="python3"
  alias pip-install-offline="python3 -m pip install --user --no-index --no-build-isolation"
  alias pip-uninstall-all='python3 -m pip freeze --user --exclude-editable \
    | cut -d "@" -f1 \
    | xargs pip uninstall -y'
}

_setup_bash_stowsh() {
  alias stowsh-local='stowsh -t $HOME/.local'
}

_setup_bash_just() {
  alias j="just"
  alias ji="just --choose"
}

_setup_bash_fzf() {
  if [[ :$SHELLOPTS: =~ :(vi|emacs): ]]; then
    eval "$(command fzf --bash)"
  fi

  local fzf_preview_files
  local fzf_preview_dirs
  local fzf_preview_cmd

  if [[ ${HAS[bat]+_} ]]; then
    fzf_preview_files="bat --color=always --style=plain"
  else
    fzf_preview_files="head -n 50"
  fi
  if [[ ${HAS[eza]+_} ]]; then
    fzf_preview_dirs="eza -a \
    --icons --no-quotes --group-directories-first \
    --color=always --color-scale-mode=fixed"
  else
    fzf_preview_dirs="ls -al"
  fi

  # fzf options cannot be configured in `.profile` otherwise they are overwritten
  export FZF_DEFAULT_OPTS="--prompt='❯ '
  --height 40%
  --bind='f1:toggle-header'
  --bind='f2:toggle-preview'
  --bind 'alt-u:preview-page-up,alt-d:preview-page-down'
  --color header:italic"
  if [[ ${HAS[fd]+_} ]]; then
    export FZF_DEFAULT_COMMAND="fd --type f --hidden --follow --strip-cwd-prefix"
    export FZF_ALT_C_COMMAND="fd --type d --hidden --follow --exclude .git"
    export FZF_CTRL_T_COMMAND="fd --type f --hidden --follow --strip-cwd-prefix"
  fi
  export FZF_CTRL_T_OPTS="--reverse --multi --preview '${fzf_preview_files} {}'"
  export FZF_ALT_C_OPTS="--reverse --preview '${fzf_preview_dirs} {}'"
  export FZF_CTRL_R_OPTS="--preview 'echo {}'
  --preview-window down:3:hidden:wrap
  --reverse
  --header 'Command history'"

  if [ -n "${SYSTEM_CMD_COPY}" ]; then
    FZF_CTRL_R_OPTS="$FZF_CTRL_R_OPTS \
      --bind \"ctrl-y:execute-silent(echo -n {2..} | $SYSTEM_CMD_COPY)+abort\""
  fi

  export FZF_TAB_COMPLETION_PROMPT="❯ "
  export FZF_COMPLETION_AUTO_COMMON_PREFIX=true

  for data_dir in "${data_dirs[@]}"; do
    source="$data_dir/fzf-tab-completion/bash/fzf-bash-completion.sh"
    if [[ -f $source ]]; then
      source "$source"
      _fzf_bash_completion_loading_msg() { echo "$FZF_TAB_COMPLETION_PROMPT"; }
      bind -x '"\t": fzf_bash_completion'
      break
    fi
  done

  export _ZO_FZF_OPTS="$FZF_DEFAULT_OPTS $FZF_ALT_C_OPTS
  --no-multi --no-sort --scheme=path --exit-0 --select-1
  --preview '${fzf_preview_dirs} {2..}'"

  if [[ ${HAS[bat]+_} ]]; then
    fzf_preview_cmd="just --show {} | ${fzf_preview_files} --language=Just"
  else
    fzf_preview_cmd="just --show {}"
  fi
  export JUST_CHOOSER="fzf --reverse --preview '${fzf_preview_cmd}' || false"
}

_setup_bash_direnv() {
  eval "$(command direnv hook bash)"
}

_setup_bash_pyenv() {
  eval "$(command pyenv init -)" && eval "$(command pyenv virtualenv-init -)"
}

_setup_bash_pyenv_from_lazy() {
  unset -f pyenv python python3 pip pip3
  _setup_bash_pyenv
}

_setup_bash_pyenv_lazy() {
  # Unfortunately `shfmt` doesn't let me write them as one-liners...
  pyenv() {
    _setup_bash_pyenv_from_lazy
    pyenv "$@"
  }

  python() {
    _setup_bash_pyenv_from_lazy
    python "$@"
  }

  python3() {
    _setup_bash_pyenv_from_lazy
    python3 "$@"
  }

  pip() {
    _setup_bash_pyenv_from_lazy
    pip "$@"
  }

  pip3() {
    _setup_bash_pyenv_from_lazy
    pip3 "$@"
  }
}

_setup_bash_mise() {
  if [[ ${__mise_wrapper:-0} -eq 1 ]] && declare -F __mise_activate_wrapper >/dev/null; then
    __mise_activate_wrapper
  else
    eval "$(command mise activate bash)"
    eval "$(command mise completion bash)"
  fi
}

_setup_bash_starship() {
  [[ $TERM != "dumb" ]] && eval "$(command starship init bash)"
}

_setup_bash_starship_from_lazy() {
  # Starship init overrides `$PROMPT_COMMAND`
  PROMPT_COMMAND="${PROMPT_COMMAND/_setup_bash_starship_from_lazy;/}"
  PROMPT_COMMAND="${PROMPT_COMMAND//_setup_bash_starship_from_lazy/}"
  local prompt_cmd_bak=$PROMPT_COMMAND
  _setup_bash_starship
  [[ -n $prompt_cmd_bak ]] && PROMPT_COMMAND="${PROMPT_COMMAND:+$PROMPT_COMMAND';'}$prompt_cmd_bak"
}

_setup_bash_starship_lazy() {
  PROMPT_COMMAND="_setup_bash_starship_from_lazy${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
}

_setup_bash_zoxide() {
  eval "$(command zoxide init bash)"
}

_setup_bash_zoxide_lazy() {

  z() {
    unset -f z zi
    _setup_bash_zoxide
    __zoxide_hook_ok=1
    z "$@"
    zoxide add -- "$PWD"
  }

  zi() {
    unset -f z zi
    _setup_bash_zoxide
    __zoxide_hook_ok=1
    zi "$@"
    zoxide add -- "$PWD"
  }
}

_setup_bash_atuin() {
  for data_dir in "${data_dirs[@]}"; do
    source="$data_dir/bash/bash-preexec.sh"
    if [[ -f $source ]]; then
      source "$source"
      eval "$(ATUIN_NOBIND=1 command atuin init "bash")"
      bind -x '"\C-x\C-a": __atuin_history'
      if declare -F __fzf_atuin_hist_widget >/dev/null; then
        bind -x '"\C-x\C-r": __fzf_atuin_hist_widget'
      fi
      break
    fi
  done
}

_setup_bash_uv_lazy() {
  _setup_bash_uv_from_lazy() {
    local completion
    local status
    completion="$(uv generate-shell-completion bash 2>&1)" || {
      status=$?
      echo "Error: uv init failed: could not generate completion"
      return $status
    }
    eval "$completion" || {
      status=$?
      echo "Error: uv init failed: could not load completion"
      return $status
    }
  }

  _setup_bash_uvx_from_lazy() {
    local completion
    local status
    completion="$(uvx --generate-shell-completion bash 2>&1)" || {
      status=$?
      echo "Error: uvx init failed: could not generate completion"
      return $status
    }
    eval "$completion" || {
      status=$?
      echo "Error: uvx init failed: could not load completion"
      return $status
    }
  }

  uv() {
    unset -f uv
    _setup_bash_uv_from_lazy
    uv "$@"
  }

  uvx() {
    unset -f uvx
    _setup_bash_uvx_from_lazy
    uvx "$@"
  }

  _uv_lazy() {
    unset -f uv
    unset -f _uv_lazy
    _setup_bash_uv_from_lazy || return 1
    _uv "$@"
  }

  _uvx_lazy() {
    unset -f uvx
    unset -f _uvx_lazy
    _setup_bash_uvx_from_lazy || return 1
    _uvx "$@"
  }

  complete -F _uv_lazy uv
  complete -F _uvx_lazy uvx
}

_setup_bash_typst_lazy() {
  _setup_bash_typst_from_lazy() {
    local completion
    local status
    completion="$(typst completions bash 2>&1)" || {
      status=$?
      echo "Error: Typst init failed: could not generate completion"
      return $status
    }
    eval "$completion" || {
      status=$?
      echo "Error: Typst init failed: could not load completion"
      return $status
    }
  }

  typst() {
    unset -f typst
    _setup_bash_typst_from_lazy
    typst "$@"
  }

  _typst_lazy() {
    unset -f typst
    unset -f _typst_lazy
    _setup_bash_typst_from_lazy || return 1
    _typst "$@"
  }

  complete -F _typst_lazy typst
}

# First, check for commands whose integration may add commands to `$PATH`
for cmd in mise pyenv; do
  command -v "$cmd" >/dev/null && HAS[$cmd]=1
done

[[ ${HAS[mise]+_} ]] && _setup_bash_mise
[[ ${HAS[pyenv]+_} ]] && _setup_bash_pyenv_lazy

# Then, check for other commands
for cmd in bat comma direnv difft eza fd fzf git just nvim \
  pass python3 starship stowsh typst uv vim zoxide; do
  command -v "$cmd" >/dev/null && HAS[$cmd]=1
  # printf 'HAS[%s]=%s\n' "$cmd" "${HAS[$cmd]}"
done

[[ ${HAS[git]+_} ]] && _setup_bash_git
[[ ${HAS[difft]+_} ]] && _setup_bash_difft
[[ ${HAS[vim]+_} ]] && _setup_bash_vim
[[ ${HAS[nvim]+_} ]] && _setup_bash_nvim
[[ ${HAS[eza]+_} ]] && _setup_bash_eza
[[ ${HAS[bat]+_} ]] && _setup_bash_bat
[[ ${HAS[fd]+_} ]] && _setup_bash_fd
[[ ${HAS[python3]+_} ]] && _setup_bash_python3
[[ ${HAS[stowsh]+_} ]] && _setup_bash_stowsh
[[ ${HAS[just]+_} ]] && _setup_bash_just
[[ ${HAS[fzf]+_} ]] && _setup_bash_fzf
[[ ${HAS[direnv]+_} ]] && _setup_bash_direnv
[[ ${HAS[uv]+_} ]] && _setup_bash_uv_lazy
[[ ${HAS[typst]+_} ]] && _setup_bash_typst_lazy
# FIXME: `atuin init bash || echo $?` returns 1 on Latios (not tested elsewhere)
# Atuin preexec setup may be incompatible with other loaded
# [[ ${HAS[atuin]+_} ]] && _setup_bash_atuin

# Starship should always be loaded last, except from Zoxide
# See: https://github.com/starship/starship/blob/master/src/init/starship.bash
[[ ${HAS[starship]+_} ]] && _setup_bash_starship

# Zoxide should always be loaded last
# See: https://github.com/ajeetdsouza/zoxide/pull/1136 for interaction with Starship
[[ ${HAS[zoxide]+_} ]] && _setup_bash_zoxide_lazy

_setup_bash_functions
_setup_bash_completion
_setup_bash_command_not_found

# == CLEANING ======================================================================================

unset file state_dir data_dirs data_dir profile_dirs profile_dir source
