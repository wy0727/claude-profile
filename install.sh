#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_SRC="${PROJECT_DIR}/claude-profile"
SHELL_SRC="${PROJECT_DIR}/claude-profile.sh"

BIN_DST="${HOME}/.local/bin/claude-profile"
SHELL_DST="${HOME}/.claude/claude-profile.sh"

mkdir -p "${HOME}/.local/bin" "${HOME}/.claude" "${HOME}/.claude/profiles"

backup_if_exists() {
  local target="$1"
  if [ -e "$target" ] || [ -L "$target" ]; then
    local ts
    ts="$(date +%Y%m%d_%H%M%S)"
    cp -a "$target" "${target}.bak.${ts}"
    echo "Backed up: $target -> ${target}.bak.${ts}"
  fi
}

append_once() {
  local file="$1"
  local line="$2"
  mkdir -p "$(dirname "$file")"
  touch "$file"
  grep -Fqx "$line" "$file" || printf '\n%s\n' "$line" >> "$file"
}

if [ ! -f "${BIN_SRC}" ]; then
  echo "Missing source file: ${BIN_SRC}" >&2
  exit 1
fi

if [ ! -f "${SHELL_SRC}" ]; then
  echo "Missing source file: ${SHELL_SRC}" >&2
  exit 1
fi

backup_if_exists "${BIN_DST}"
backup_if_exists "${SHELL_DST}"

cp "${BIN_SRC}" "${BIN_DST}"
cp "${SHELL_SRC}" "${SHELL_DST}"

chmod +x "${BIN_DST}" "${SHELL_DST}"

append_once "${HOME}/.bashrc" 'source ~/.claude/claude-profile.sh'
append_once "${HOME}/.zshrc" 'source ~/.claude/claude-profile.sh'

"${BIN_DST}" init

echo
echo "Install complete."
echo "Initialized profiles: default, work, personal"
echo
echo "Reload your shell:"
echo "  source ~/.bashrc"
echo "  source ~/.zshrc"
echo
echo "Then verify:"
echo "  claude-profile list"
echo "  claude-profile validate"
