#!/usr/bin/env bash

set -euo pipefail

payload="$(cat)"
worktree_path="$(printf '%s' "$payload" | jq -r '.worktree_path // empty')"

if [[ -z "$worktree_path" || ! -e "$worktree_path" ]]; then
  exit 0
fi

git_dir="$(git -C "$worktree_path" rev-parse --path-format=absolute --git-dir 2>/dev/null || true)"
common_dir="$(git -C "$worktree_path" rev-parse --path-format=absolute --git-common-dir 2>/dev/null || true)"

if [[ -z "$git_dir" || "$git_dir" == "$common_dir" ]]; then
  printf 'WorktreeRemove hook: %s is not a linked git worktree\n' "$worktree_path" >&2
  exit 1
fi

main_root="$(git -C "$worktree_path" worktree list --porcelain | awk '/^worktree /{print substr($0, 10); exit}')"
branch="$(git -C "$worktree_path" branch --show-current 2>/dev/null || true)"

git -C "$main_root" worktree remove --force "$worktree_path" >&2

if [[ -n "$branch" && "$branch" == worktree-* ]]; then
  git -C "$main_root" branch -d "$branch" >&2 2>/dev/null || true
fi

wt_base="${XDG_DATA_HOME:-$HOME/.local/share}/worktrees"
if [[ "$worktree_path" == "$wt_base"/*/* ]]; then
  rmdir "$(dirname "$worktree_path")" 2>/dev/null || true
fi
