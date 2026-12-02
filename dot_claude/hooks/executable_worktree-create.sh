#!/usr/bin/env bash

set -euo pipefail

payload="$(cat)"
cwd="$(printf '%s' "$payload" | jq -r '.cwd // empty')"
name="$(printf '%s' "$payload" | jq -r '.name // empty')"

cwd="${cwd:-$PWD}"
if [[ -z "$name" ]]; then
  printf 'WorktreeCreate hook: missing worktree name\n' >&2
  exit 1
fi

safe_name="${name//\//-}"
safe_name="${safe_name//../-}"
if [[ -z "$safe_name" || "$safe_name" == "." || "$safe_name" == ".." ]]; then
  printf 'WorktreeCreate hook: invalid worktree name: %s\n' "$name" >&2
  exit 1
fi

main_root="$(git -C "$cwd" worktree list --porcelain 2>/dev/null | awk '/^worktree /{print substr($0, 10); exit}')"
if [[ -z "$main_root" ]]; then
  printf 'WorktreeCreate hook: %s is not inside a git repository\n' "$cwd" >&2
  exit 1
fi

repo_name="$(basename "$main_root")"
wt_base="${XDG_DATA_HOME:-$HOME/.local/share}/worktrees"
wt_path="${wt_base}/${repo_name}/claude-${safe_name}"

if [[ -e "$wt_path/.git" ]]; then
  printf '%s\n' "$wt_path"
  exit 0
fi

mkdir -p "${wt_base}/${repo_name}"

branch="worktree-${name}"
if git -C "$cwd" show-ref --verify --quiet "refs/heads/$branch"; then
  git -C "$cwd" worktree add "$wt_path" "$branch" >&2
else
  git -C "$cwd" worktree add -b "$branch" "$wt_path" >&2
fi

if command -v mise >/dev/null 2>&1; then
  mise trust "$wt_path" >&2 2>/dev/null || true
fi

printf '%s\n' "$wt_path"
