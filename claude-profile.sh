export PATH="$HOME/.local/bin:$PATH"

claudep() {
  local profile="$1"
  shift || true
  if [[ -z "${profile:-}" ]]; then
    echo "Usage: claudep <profile> [claude args...]" >&2
    return 1
  fi
  "$HOME/.local/bin/claude-profile" exec "${profile}" -- claude "$@"
}

claudecurrent() {
  "$HOME/.local/bin/claude-profile" current
}

claudeuse() {
  local profile="$1"
  if [[ -z "${profile:-}" ]]; then
    echo "Usage: claudeuse <profile>" >&2
    return 1
  fi
  "$HOME/.local/bin/claude-profile" use "${profile}"
}

_claude_profile_list() {
  "$HOME/.local/bin/claude-profile" list 2>/dev/null
}

if [[ -n "${BASH_VERSION:-}" ]]; then
  _claude_profile_completion() {
    local cur prev
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"

    local commands profiles
    commands="init list current create clone rename delete use exec edit describe show validate path print-env help"
    profiles="$(_claude_profile_list)"

    case "${COMP_CWORD}" in
      1)
        COMPREPLY=( $(compgen -W "${commands}" -- "${cur}") )
        return 0
        ;;
    esac

    case "${prev}" in
      use|exec|edit|delete|path|print-env|show|describe|validate)
        COMPREPLY=( $(compgen -W "${profiles}" -- "${cur}") )
        return 0
        ;;
      clone)
        COMPREPLY=( $(compgen -W "${profiles}" -- "${cur}") )
        return 0
        ;;
    esac

    if [[ "${COMP_WORDS[1]:-}" == "edit" && "${COMP_CWORD}" -eq 3 ]]; then
      COMPREPLY=( $(compgen -W "${profiles}" -- "${cur}") )
      return 0
    fi

    if [[ "${COMP_WORDS[1]:-}" == "edit" && "${COMP_CWORD}" -eq 4 ]]; then
      COMPREPLY=( $(compgen -W "settings env desc" -- "${cur}") )
      return 0
    fi

    if [[ "${COMP_WORDS[1]:-}" == "rename" && "${COMP_CWORD}" -eq 2 ]]; then
      COMPREPLY=( $(compgen -W "${profiles}" -- "${cur}") )
      return 0
    fi

    if [[ "${COMP_WORDS[1]:-}" == "clone" && "${COMP_CWORD}" -eq 2 ]]; then
      COMPREPLY=( $(compgen -W "${profiles}" -- "${cur}") )
      return 0
    fi

    if [[ "${COMP_WORDS[0]}" == "claudep" && "${COMP_CWORD}" -eq 1 ]]; then
      COMPREPLY=( $(compgen -W "${profiles}" -- "${cur}") )
      return 0
    fi

    if [[ "${COMP_WORDS[0]}" == "claudeuse" && "${COMP_CWORD}" -eq 1 ]]; then
      COMPREPLY=( $(compgen -W "${profiles}" -- "${cur}") )
      return 0
    fi
  }

  complete -F _claude_profile_completion claude-profile
  complete -F _claude_profile_completion claudep
  complete -F _claude_profile_completion claudeuse
fi

if [[ -n "${ZSH_VERSION:-}" ]]; then
  autoload -Uz compinit 2>/dev/null || true

  _claude_profile_zsh() {
    local -a commands
    local -a profiles

    commands=(
      'init:initialize default profiles'
      'list:list profiles'
      'current:show current profile'
      'create:create profile'
      'clone:clone profile'
      'rename:rename profile'
      'delete:delete profile'
      'use:switch profile'
      'exec:run command with profile'
      'edit:edit profile file'
      'describe:show or update description'
      'show:show profile summary'
      'validate:validate profile'
      'path:show profile paths'
      'print-env:print profile env'
      'help:help'
    )

    profiles=("${(@f)$(_claude_profile_list)}")

    if (( CURRENT == 2 )); then
      _describe 'command' commands
      return
    fi

    case "${words[2]}" in
      use|exec|edit|delete|path|print-env|show|describe|validate)
        if (( CURRENT == 3 )); then
          _describe 'profile' profiles
          return
        fi
        ;;
      clone|rename)
        if (( CURRENT == 3 )); then
          _describe 'profile' profiles
          return
        fi
        ;;
    esac

    if [[ "${words[2]}" == "edit" && CURRENT -eq 4 ]]; then
      _values 'target' settings env desc
      return
    fi
  }

  _claudep_zsh() {
    local -a profiles
    profiles=("${(@f)$(_claude_profile_list)}")
    if (( CURRENT == 2 )); then
      _describe 'profile' profiles
      return
    fi
    _files
  }

  _claudeuse_zsh() {
    local -a profiles
    profiles=("${(@f)$(_claude_profile_list)}")
    _describe 'profile' profiles
  }

  compdef _claude_profile_zsh claude-profile
  compdef _claudep_zsh claudep
  compdef _claudeuse_zsh claudeuse
fi
