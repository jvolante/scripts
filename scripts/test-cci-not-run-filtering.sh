#!/usr/bin/env bash
set -euo pipefail

script_dir="$(dirname "${BASH_SOURCE[0]}")"
unset -f cci-curl 2>/dev/null || true
# shellcheck source=shellinit_rc/cci.sh
source "${script_dir}/../shellinit_rc/cci.sh"

export TEST_MODE=all-filtered

cci-curl() {
  case "$1" in
    v2/pipeline/pipeline-id)
      printf '%s\n' '{"number":55}'
      ;;
    v2/project/gh/imaging/kestrel/pipeline)
      printf '%s\n' '{"items":[{"vcs":{"revision":"commit-sha"},"id":"pipeline-id","number":55}]}'
      ;;
    v2/pipeline/pipeline-id/workflow)
      case "$TEST_MODE" in
        all-filtered)
          printf '%s\n' '{"items":[{"id":"filtered","name":"build-and-test","status":"not_run"}]}'
          ;;
        jobs-filtered)
          printf '%s\n' '{"items":[{"id":"jobs-filtered","name":"build-and-test","status":"success"}]}'
          ;;
        mixed)
          printf '%s\n' '{"items":[{"id":"completed","name":"build-and-test","status":"success"},{"id":"filtered","name":"optional","status":"not_run"}]}'
          ;;
      esac
      ;;
    v2/workflow/jobs-filtered/job)
      printf '%s\n' '{"items":[{"name":"lint","status":"not_run","started_at":null}]}'
      ;;
    v2/workflow/completed/job)
      printf '%s\n' '{"items":[{"name":"lint","status":"success","started_at":"2026-01-01T00:00:00Z"},{"name":"arm-build","status":"not_run","started_at":null}]}'
      ;;
    *)
      printf 'Unexpected test endpoint: %s\n' "$1" >&2
      return 2
      ;;
  esac
}

git() {
  case "$1 ${2:-} ${3:-}" in
    'rev-parse --git-dir ')
      printf '%s\n' '.git'
      ;;
    'rev-parse --verify refs/remotes/origin/feature/test')
      printf '%s\n' 'commit-sha'
      ;;
    *)
      command git "$@"
      ;;
  esac
}

sleep() {
  printf 'Waiter slept instead of completing on terminal not_run statuses\n' >&2
  return 1
}

assert_waiter_result() {
  local waiter="$1" mode="$2" expected_status="$3" output status
  TEST_MODE="$mode"
  if [[ "$waiter" == 'cci-wait-pipeline' ]]; then
    if output=$(cci-wait-pipeline pipeline-id --timeout 1 2>&1); then status=0; else status=$?; fi
  else
    if output=$(cci-wait-on-jobs gh/imaging/kestrel feature/test --timeout 1 2>&1); then status=0; else status=$?; fi
  fi

  if [[ "$status" -ne "$expected_status" ]]; then
    printf '%s in %s mode returned %s, expected %s:\n%s\n' \
      "$waiter" "$mode" "$status" "$expected_status" "$output" >&2
    exit 1
  fi
  case "$mode" in
    all-filtered)
      [[ "$output" == *'not_run workflow: build-and-test'* ]] &&
        [[ "$output" == *'No CI jobs ran'* ]]
      ;;
    jobs-filtered)
      [[ "$output" == *'not_run job: build-and-test / lint'* ]] &&
        [[ "$output" == *'No CI jobs ran'* ]]
      ;;
    mixed)
      [[ "$output" == *'not_run workflow: optional'* ]] &&
        [[ "$output" == *'not_run job: build-and-test / arm-build'* ]]
      ;;
  esac || {
    printf '%s in %s mode produced an unexpected summary:\n%s\n' "$waiter" "$mode" "$output" >&2
    exit 1
  }
}

for waiter in cci-wait-pipeline cci-wait-on-jobs; do
  assert_waiter_result "$waiter" all-filtered 1
  assert_waiter_result "$waiter" jobs-filtered 1
  assert_waiter_result "$waiter" mixed 0
done

printf 'CCI filtered-job waiter checks passed\n'
