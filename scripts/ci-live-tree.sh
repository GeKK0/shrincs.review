#!/usr/bin/env bash
# The working tree already has the build inputs. Restore just the excluded record
# directories while Actions sets up the runtimes. A pipe carries the exit status
# across steps: none of the consumers may run on a partial tree.
set -euo pipefail

pipe="$RUNNER_TEMP/live-checkout"
log="$RUNNER_TEMP/live-checkout.log"
attempt_timeout="${CI_LIVE_ATTEMPT_TIMEOUT_S:-150}"
finish_timeout="${CI_LIVE_FINISH_TIMEOUT_S:-330}"
prefetch_batch_max="${CI_LIVE_PREFETCH_BATCH_MAX:-20000}"
shm_min_bytes="${CI_LIVE_SHM_MIN_BYTES:-15032385536}"
temp_min_bytes="${CI_LIVE_TEMP_MIN_BYTES:-6442450944}"

log_line() {
  printf '[%s] [ci-live-tree] %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*"
}

avail_bytes() {
  local val
  val=$(df -B1 --output=avail "$1" 2>/dev/null | tail -1 | tr -d '[:space:]')
  if [[ "$val" =~ ^[0-9]+$ ]]; then
    echo "$val"
  else
    echo 0
  fi
}

cleanup_worktree() {
  local dir="$1"
  if [[ -n "$dir" && "$dir" != "$PWD" ]]; then
    git worktree remove --force "$dir" >/dev/null 2>&1 || true
    rm -rf "$dir" >/dev/null 2>&1 || true
    git worktree prune >/dev/null 2>&1 || true
  fi
}

run_bounded() {
  local attempt="$1"
  local phase="$2"
  shift 2
  local now rem rc
  now=$(date +%s)
  rem=$(( attempt_deadline - now ))
  if [[ "$rem" -le 0 ]]; then
    log_line "attempt=$attempt phase=$phase timeout exit=124"
    return 124
  fi
  log_line "attempt=$attempt phase=$phase start"
  rc=0
  timeout -k 5 "$rem" "$@" || rc=$?
  log_line "attempt=$attempt phase=$phase done exit=$rc"
  return "$rc"
}

prefetch_missing_objects() {
  local attempt="$1"
  local head_sha="$2"
  local head_tree raw_missing missing_file missing_count now rem rc

  head_tree=$(GIT_NO_LAZY_FETCH=1 git rev-parse HEAD^{tree}) || return $?
  raw_missing=$(mktemp "$RUNNER_TEMP/live-raw-missing.XXXXXXXX")
  missing_file=$(mktemp "$RUNNER_TEMP/live-missing.XXXXXXXX")

  now=$(date +%s)
  rem=$(( attempt_deadline - now ))
  if [[ "$rem" -le 0 ]]; then
    rm -f "$raw_missing" "$missing_file"
    log_line "attempt=$attempt phase=prefetch timeout exit=124"
    return 124
  fi

  log_line "attempt=$attempt phase=prefetch enumerate start"
  rc=0
  GIT_NO_LAZY_FETCH=1 timeout -k 5 "$rem" git rev-list --objects --missing=print "$head_tree" > "$raw_missing" || rc=$?
  if [[ "$rc" -ne 0 ]]; then
    rm -f "$raw_missing" "$missing_file"
    log_line "attempt=$attempt phase=prefetch enumerate done exit=$rc"
    return "$rc"
  fi

  awk '/^\?[0-9a-f]+/ { sub(/^\?/, "", $1); print $1 }' "$raw_missing" > "$missing_file"
  rm -f "$raw_missing"
  missing_count=$(wc -l < "$missing_file" | tr -d '[:space:]')

  if [[ "$missing_count" -eq 0 ]]; then
    rm -f "$missing_file"
    log_line "attempt=$attempt phase=prefetch done exit=0 missing=0"
    return 0
  fi

  if [[ "$missing_count" -le "$prefetch_batch_max" ]]; then
    log_line "attempt=$attempt phase=prefetch batch missing=$missing_count"
    rc=0
    run_bounded "$attempt" "prefetch" \
      git -c protocol.version=2 -c fetch.negotiationAlgorithm=noop fetch --quiet --no-tags --no-write-fetch-head --recurse-submodules=no --no-filter --stdin origin \
      < "$missing_file" || rc=$?
    rm -f "$missing_file"
    return "$rc"
  fi

  rm -f "$missing_file"
  log_line "attempt=$attempt phase=prefetch refetch_fallback missing=$missing_count max=$prefetch_batch_max"
  run_bounded "$attempt" "prefetch" \
    git fetch --refetch --no-filter --no-tags --depth=1 origin "$head_sha"
}

checkout_attempt() {
  local attempt="$1"
  local pack_hit="${PACK_HIT:-false}"
  local partial_filter promisor head_sha fetch_target root rc shm_avail temp_avail

  attempt_deadline=$(( $(date +%s) + attempt_timeout ))
  partial_filter=$(git config --get remote.origin.partialclonefilter 2>/dev/null || true)
  promisor=$(git config --bool --get remote.origin.promisor 2>/dev/null || true)
  head_sha=$(GIT_NO_LAZY_FETCH=1 git rev-parse HEAD) || return $?
  fetch_target="${GITHUB_SHA:-$head_sha}"

  log_line "attempt=$attempt phase=attempt_start pack_hit=$pack_hit partial_filter=${partial_filter:-none} promisor=${promisor:-false}"

  if [[ "$pack_hit" != true ]]; then
    # A cold partial clone would otherwise request 200,000 blobs by ID.
    run_bounded "$attempt" "prefetch" \
      git fetch --refetch --no-filter --no-tags --depth=1 origin "$fetch_target" || return $?
  elif [[ "$partial_filter" == tree:0 ]]; then
    # Prefetch HEAD's trees in one round-trip, then batch-fetch any blobs absent from the restored pack cache.
    run_bounded "$attempt" "prefetch" \
      git fetch --refetch --no-tags --quiet --depth=1 --filter=blob:none origin "$head_sha" || return $?
    prefetch_missing_objects "$attempt" "$head_sha" || return $?
  elif [[ "$partial_filter" == blob:none || "$promisor" == true ]]; then
    # Warm partial clone: enumerate and fetch all missing HEAD objects in one bounded batch before materialization.
    prefetch_missing_objects "$attempt" "$head_sha" || return $?
  else
    log_line "attempt=$attempt phase=prefetch skipped exit=0"
  fi

  # Keep record writes off the volume being used for dependency installation.
  # A linked checkout also keeps the live tests' git grep on the complete tree.
  # Only place 230k+ record files in /dev/shm on >=32 GiB runners (>14 GiB tmpfs free);
  # on 16 GiB ubuntu-24.04 runners, use $RUNNER_TEMP on NVMe SSD so tmpfs never pins ~4 GiB RAM.
  root="$PWD"
  shm_avail=$([[ -d /dev/shm ]] && avail_bytes /dev/shm || echo 0)
  temp_avail=$([[ -n "${RUNNER_TEMP:-}" && -d "$RUNNER_TEMP" ]] && avail_bytes "$RUNNER_TEMP" || echo 0)

  if [[ -d /dev/shm && "${shm_avail:-0}" -gt "$shm_min_bytes" ]]; then
    root=$(mktemp -d /dev/shm/records.XXXXXXXX)
  elif [[ -n "${RUNNER_TEMP:-}" && -d "$RUNNER_TEMP" && "${temp_avail:-0}" -gt "$temp_min_bytes" ]]; then
    root=$(mktemp -d "$RUNNER_TEMP/records.XXXXXXXX")
  fi

  if [[ "$root" != "$PWD" ]]; then
    rc=0
    run_bounded "$attempt" "worktree add" \
      env GIT_NO_LAZY_FETCH=1 git worktree add --detach --no-checkout "$root" HEAD || rc=$?
    if [[ "$rc" -ne 0 ]]; then
      cleanup_worktree "$root"
      return "$rc"
    fi

    rc=0
    run_bounded "$attempt" "read-tree" \
      env GIT_NO_LAZY_FETCH=1 git -C "$root" -c core.sparseCheckout=false -c checkout.workers=0 read-tree --reset -u HEAD || rc=$?
    if [[ "$rc" -ne 0 ]]; then
      cleanup_worktree "$root"
      return "$rc"
    fi
  else
    run_bounded "$attempt" "sparse-checkout disable" \
      env GIT_NO_LAZY_FETCH=1 git -c checkout.workers=0 sparse-checkout disable || return $?
  fi

  echo "$root" > "$RUNNER_TEMP/live-root"
  log_line "attempt=$attempt phase=attempt_done exit=0 root=$root"
  return 0
}

checkout() {
  local rc=0
  rm -f "$RUNNER_TEMP/live-root"
  if checkout_attempt 1; then
    return 0
  else
    rc=$?
  fi
  log_line "attempt=1 phase=retry exit=$rc"
  rm -f "$RUNNER_TEMP/live-root"
  if checkout_attempt 2; then
    return 0
  else
    rc=$?
  fi
  rm -f "$RUNNER_TEMP/live-root"
  log_line "attempt=2 phase=failed exit=$rc"
  return "$rc"
}

case "${1:-}" in
  start)
    rm -f "$pipe" "$RUNNER_TEMP/live-root"
    mkfifo "$pipe"
    (
      wrote_pipe=0
      finish_bg() {
        local rc=$?
        if [[ "$wrote_pipe" -eq 0 ]]; then
          wrote_pipe=1
          log_line "phase=done exit=$rc"
          printf '%s\n' "$rc" > "$pipe"
        fi
      }
      trap finish_bg EXIT
      checkout
    ) > "$log" 2>&1 < /dev/null &
    ;;
  finish)
    rc=0
    result=$(timeout "$finish_timeout" cat "$pipe") || rc=$?
    if [[ "$rc" -ne 0 ]]; then
      log_line "phase=finish timeout exit=$rc" >> "$log"
      cat "$log"
      exit 1
    fi
    cat "$log"
    [[ "$result" == "0" ]] || exit 1
    if [[ "${2:-}" == unit ]]; then
      root=$(cat "$RUNNER_TEMP/live-root")
      if [[ "$root" != "$PWD" ]]; then
        for dir in . checker site infra/lambdas; do
          if [[ -d "$dir/node_modules" ]]; then ln -s "$PWD/$dir/node_modules" "$root/$dir/node_modules"; fi
        done
      fi
      echo "LIVE_ROOT=$root" >> "$GITHUB_ENV"
    fi
    ;;
  *) exit 2 ;;
esac
