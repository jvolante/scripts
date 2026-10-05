#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
TEST_REPO=$(mktemp -d)
trap 'rm -rf "${TEST_REPO}"' EXIT
git -C "${TEST_REPO}" init -q
git -C "${TEST_REPO}" config user.name Test
git -C "${TEST_REPO}" config user.email test@example.com
printf base > "${TEST_REPO}/file"
git -C "${TEST_REPO}" add file
git -C "${TEST_REPO}" commit -qm 'feat: base'
printf one > "${TEST_REPO}/file"
git -C "${TEST_REPO}" commit -qam 'wip: feat: partial'
printf two > "${TEST_REPO}/file"
git -C "${TEST_REPO}" commit -qam 'wip: feat: more'
printf final > "${TEST_REPO}/file"
git -C "${TEST_REPO}" commit -qam 'feat: complete'
printf 'y\n' | (cd "${TEST_REPO}" && "${SCRIPT_DIR}/git-squash-wip" --commits HEAD~3..HEAD)
[[ $(git -C "${TEST_REPO}" rev-list --count HEAD~1..HEAD) -eq 1 ]]
[[ $(git -C "${TEST_REPO}" show -s --format=%s HEAD) == 'feat: complete' ]]
[[ $(git -C "${TEST_REPO}" show HEAD:file) == final ]]
printf 'git-squash-wip test passed\n'
