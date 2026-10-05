#!/usr/bin/env bash
set -euo pipefail

script_dir=$(dirname -- "$(dirname -- "${BASH_SOURCE[0]}")")

# Both modes exercise the real scripts; only gh's network/auth responses are mocked.
mock_response() {
  case "$1" in
    authored_enterprise) printf '%s\n' '{"data":{"search":{"nodes":[{"number":12,"title":"Enterprise PR","url":"https://enterprise.local/org/repo/pull/12","headRefName":"feature/enterprise","baseRefName":"main","repository":{"nameWithOwner":"org/repo"},"reviewDecision":"REVIEW_REQUIRED","reviews":{"nodes":[]},"reviewThreads":{"nodes":[]},"commits":{"nodes":[]}}]}}}' ;;
    authored_github) printf '%s\n' '{"data":{"search":{"nodes":[{"number":7,"title":"Fix CI","url":"https://github.com/org/repo/pull/7","headRefName":"feature/ci","baseRefName":"main","repository":{"nameWithOwner":"org/repo"},"reviewDecision":"CHANGES_REQUESTED","reviews":{"nodes":[{"author":{"login":"alice"}},{"author":{"login":"alice"}}]},"reviewThreads":{"nodes":[{"isResolved":false,"comments":{"nodes":[{"author":{"login":"bob"}}]}},{"isResolved":true,"comments":{"nodes":[{"author":{"login":"eve"}}]}}]},"commits":{"nodes":[{"commit":{"statusCheckRollup":{"state":"FAILURE","contexts":{"nodes":[{"__typename":"CheckRun","name":"build","status":"COMPLETED","conclusion":"FAILURE","detailsUrl":"https://app.circleci.com/gh/org/repo/123"},{"__typename":"StatusContext","context":"lint","state":"SUCCESS","targetUrl":"https://ci.example.com/lint"}]}}}}]}}]}}}' ;;
    review_github) printf '%s\n' '{"data":{"search":{"nodes":[{"number":8,"title":"Timed out","url":"https://github.com/org/repo/pull/8","headRefName":"feature/timeout","baseRefName":"main","repository":{"nameWithOwner":"org/repo"},"author":{"login":"alice"},"reviewRequests":{"nodes":[]},"commits":{"nodes":[{"commit":{"statusCheckRollup":{"state":"FAILURE","contexts":{"nodes":[{"__typename":"CheckRun","name":"slow","status":"COMPLETED","conclusion":"TIMED_OUT","detailsUrl":"https://app.circleci.com/gh/org/repo/456"}]}}}}]}},{"number":9,"title":"Status failed","url":"https://github.com/org/repo/pull/9","headRefName":"feature/status","baseRefName":"main","repository":{"nameWithOwner":"org/repo"},"author":{"login":"bob"},"reviewRequests":{"nodes":[]},"commits":{"nodes":[{"commit":{"statusCheckRollup":{"state":"FAILURE","contexts":{"nodes":[{"__typename":"StatusContext","context":"deploy","state":"ERROR","targetUrl":"https://ci.example.com/deploy"}]}}}}]}},{"number":10,"title":"Ready","url":"https://github.com/org/repo/pull/10","headRefName":"feature/ready","baseRefName":"main","repository":{"nameWithOwner":"org/repo"},"author":{"login":"carol"},"reviewRequests":{"nodes":[{"requestedReviewer":{"__typename":"User","login":"me"}}]},"commits":{"nodes":[{"commit":{"statusCheckRollup":{"state":"SUCCESS","contexts":{"nodes":[{"__typename":"CheckRun","name":"build","status":"COMPLETED","conclusion":"SUCCESS","detailsUrl":"https://ci.example.com/build"}]}}}}]}}]}}}' ;;
    empty) printf '%s\n' '{"data":{"search":{"nodes":[]}}}' ;;
  esac
}
export -f mock_response
export TEST_CASE=normal

gh() {
  if [[ "$*" == 'auth status --json hosts' ]]; then
    case "$TEST_CASE" in
      autherror) return 1 ;;
      noauth) printf '%s\n' '{"hosts":{"github.com":[{"active":false,"host":"github.com"}]}}'; return ;;
      *) printf '%s\n' '{"hosts":{"github.com":[{"active":true,"host":"github.com"}],"enterprise.local":[{"active":true,"host":"enterprise.local"}]}}'; return ;;
    esac
  fi

  [[ "$1" == api && "$2" == graphql && "$3" == --hostname && "$5" == -f && "$6" == query=* ]] || return 2
  local query=${6#query=}
  [[ "$query" == *'statusCheckRollup'* ]] || return 2
  case "$TEST_CASE" in
    apifail) [[ "$4" != github.com ]] || return 1 ;;
    graphqlerror) if [[ "$4" == github.com ]]; then printf '%s\n' '{"errors":[{"message":"denied"}],"data":{"search":{"nodes":[]}}}'; return; fi ;;
    malformed) if [[ "$4" == github.com ]]; then printf '%s\n' '{"data":{"search":{}}}'; return; fi ;;
    empty) mock_response empty; return ;;
    onlyfail) if [[ "$4" == github.com && "$query" == *'review-requested:@me'* ]]; then
      mock_response review_github | jq '.data.search.nodes |= map(select(.number != 10))'
      return
    fi ;;
  esac

  if [[ "$query" == *'review-requested:@me'* ]]; then
    [[ "$query" == *'reviewRequests(first: 50)'* ]] || return 2
    if [[ "$4" == github.com ]]; then mock_response review_github; else mock_response empty; fi
  else
    [[ "$query" == *'author:@me'* && "$query" == *'reviewThreads(first: 50)'* ]] || return 2
    if [[ "$4" == github.com ]]; then mock_response authored_github; else mock_response authored_enterprise; fi
  fi
}
export -f gh

assert_fails() {
  local output
  if output=$("$@" 2>&1); then
    printf 'Expected failure from %s, got: %s\n' "$1" "$output" >&2
    exit 1
  fi
  [[ "$output" == *"$expected_error"* ]] || {
    printf 'Missing error "%s" in: %s\n' "$expected_error" "$output" >&2
    exit 1
  }
}

authored_json=$("$script_dir/open-prs" --json)
printf '%s\n' "$authored_json" | jq -e '
  length == 2 and
  (map(.repository.nameWithOwner) | unique == ["org/repo"]) and
  (map(.url) | unique | length == 2) and
  (.[0].commits.nodes == []) and
  (.[1].commits.nodes[0].commit.statusCheckRollup.state == "FAILURE") and
  (.[1].commits.nodes[0].commit.statusCheckRollup.contexts.nodes[0].circleci_slug == "github/org/repo") and
  (.[1].unresolved_thread_authors == ["bob"])
' >/dev/null

authored_text=$("$script_dir/open-prs")
[[ "$authored_text" == *'org/repo (enterprise.local)'* && "$authored_text" == *'org/repo (github.com)'* ]]
[[ "$authored_text" == *'[FAIL] build'* && "$authored_text" == *'[CHANGES REQUESTED]'* ]]
[[ "$authored_text" == *'reviewer: alice'* && "$authored_text" == *'[UNRESOLVED THREADS] by: bob'* ]]

review_json=$("$script_dir/review-requested" --json)
printf '%s\n' "$review_json" | jq -e '
  length == 3 and
  (.[0].commits.nodes[0].commit.statusCheckRollup.contexts.nodes[0].circleci_slug == "github/org/repo") and
  (.[2].author.login == "carol") and
  (.[2].reviewRequests.nodes[0].requestedReviewer.login == "me") and
  (.[0] | has("unresolved_thread_authors") | not)
' >/dev/null

review_text=$("$script_dir/review-requested")
[[ "$review_text" == *'Pull Requests Requesting Your Review'* && "$review_text" == *' (by alice)'* ]]
[[ "$review_text" == *'[FAIL] slow'* && "$review_text" == *'[FAIL] deploy'* ]]

filtered_json=$("$script_dir/review-requested" --ignore-failing-ci --json)
printf '%s\n' "$filtered_json" | jq -e 'length == 1 and .[0].number == 10' >/dev/null
filtered_text=$("$script_dir/review-requested" --ignore-failing-ci)
[[ "$filtered_text" == *'Ready (by carol)'* && "$filtered_text" != *'[FAIL]'* ]]

TEST_CASE=onlyfail
[[ $("$script_dir/review-requested" --ignore-failing-ci --json) == '[]' ]]
[[ $("$script_dir/review-requested" --ignore-failing-ci) == 'No PRs requesting your review found (after filtering).' ]]

TEST_CASE=empty
[[ $("$script_dir/open-prs" --json) == '[]' ]]
[[ $("$script_dir/review-requested" --json --ignore-failing-ci) == '[]' ]]
[[ $("$script_dir/open-prs") == 'No open PRs found.' ]]
[[ $("$script_dir/review-requested") == 'No PRs requesting your review found.' ]]

TEST_CASE=noauth
expected_error='No authenticated gh hosts found.'
assert_fails "$script_dir/open-prs" --json

TEST_CASE=autherror
expected_error='Unable to list authenticated gh hosts.'
assert_fails "$script_dir/review-requested" --json

TEST_CASE=apifail
expected_error='Unable to fetch PRs from github.com.'
assert_fails "$script_dir/open-prs" --json

TEST_CASE=graphqlerror
expected_error='Invalid PR response from github.com.'
assert_fails "$script_dir/review-requested" --json

TEST_CASE=malformed
assert_fails "$script_dir/open-prs" --json

expected_error='Unknown argument: --bad'
assert_fails "$script_dir/review-requested" --bad
expected_error='--ignore-failing-ci is only valid for review-requested.'
assert_fails "$script_dir/open-prs" --ignore-failing-ci

printf '%s\n' 'PR listing checks passed'
