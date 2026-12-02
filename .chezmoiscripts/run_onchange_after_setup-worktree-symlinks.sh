#!/usr/bin/env bash

set -euo pipefail

target="${XDG_DATA_HOME:-$HOME/.local/share}/worktrees"
mkdir -p "$target"

ensure_symlink() {
  local link="$1"

  mkdir -p "$(dirname "$link")"

  if [[ -L "$link" ]]; then
    if [[ "$(readlink "$link")" == "$target" ]]; then
      return 0
    fi
    ln -sfn "$target" "$link"
    return 0
  fi

  if [[ -d "$link" ]]; then
    if rmdir "$link" 2>/dev/null; then
      ln -s "$target" "$link"
    else
      printf 'Warning: %s is a non-empty directory; skipping worktree symlink\n' "$link" >&2
    fi
    return 0
  fi

  if [[ -e "$link" ]]; then
    printf 'Warning: %s already exists and is not a symlink; skipping\n' "$link" >&2
    return 0
  fi

  ln -s "$target" "$link"
}

ensure_symlink "$HOME/.t3/worktrees"
ensure_symlink "$HOME/.codex/worktrees"
ensure_symlink "$HOME/.herdr/worktrees"
ensure_symlink "${XDG_DATA_HOME:-$HOME/.local/share}/opencode/worktree"
