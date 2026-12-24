#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)"

# Prevent overlapping runs if a previous push is still in progress.
exec 9>"${TMPDIR:-/tmp}/obsidian-vault-daily-commit-push.lock"
flock -n 9 || exit 0

git -C "$repo_root" add -A -- general

if ! git -C "$repo_root" diff --cached --quiet -- general; then
  commit_date="$(TZ=Asia/Tokyo date +%Y-%m-%d)"
  git -C "$repo_root" commit --only -m "Daily update ${commit_date}" -- general
fi

git -C "$repo_root" push
