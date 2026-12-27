#!/usr/bin/env bash
set -Eeuo pipefail

repo_root="$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)"
state_dir="${XDG_STATE_HOME:-${HOME}/.local/state}/obsidian-vault"
log_file="${state_dir}/daily-commit-push.log"
mkdir -p "$state_dir"

log() {
  printf '%s %s\n' "$(TZ=Asia/Tokyo date '+%Y-%m-%dT%H:%M:%S%z')" "$*" | tee -a "$log_file"
}

run_logged() {
  log "RUN: $*"
  set +e
  "$@" 2>&1 | tee -a "$log_file"
  local pipeline_status=("${PIPESTATUS[@]}")
  set -e
  local command_status=${pipeline_status[0]}
  if (( command_status != 0 )); then
    log "COMMAND_FAILED status=${command_status}: $*"
    return "$command_status"
  fi
}

trap 'status=$?; log "SCRIPT_FAILED status=${status} line=${LINENO}"' ERR

mode="${1:-run}"
if [[ "$mode" != run && "$mode" != --diagnose ]]; then
  log "ERROR unknown mode: $mode (use --diagnose for a non-mutating push check)"
  exit 2
fi

log "START mode=${mode} host=$(hostname) user=$(id -un) repo=${repo_root}"
log "HEAD=$(git -C "$repo_root" rev-parse --short HEAD) branch=$(git -C "$repo_root" branch --show-current)"

# Prevent overlapping runs if a previous push is still in progress.
exec 9>"${TMPDIR:-/tmp}/obsidian-vault-daily-commit-push.lock"
if ! flock -n 9; then
  log 'SKIP another run holds the lock'
  exit 0
fi

if [[ "$mode" == --diagnose ]]; then
  log 'DIAGNOSE: leave the worktree and index unchanged; check push with --dry-run'
  run_logged git -C "$repo_root" push --dry-run
  log 'DIAGNOSE_OK push --dry-run completed'
  exit 0
fi

run_logged git -C "$repo_root" add -A -- general

if ! git -C "$repo_root" diff --cached --quiet -- general; then
  commit_date="$(TZ=Asia/Tokyo date +%Y-%m-%d)"
  run_logged git -C "$repo_root" commit --only -m "Daily update ${commit_date}" -- general
else
  log 'NO_COMMIT no staged changes under general/'
fi

run_logged git -C "$repo_root" push
log 'SUCCESS commit/push run completed'
