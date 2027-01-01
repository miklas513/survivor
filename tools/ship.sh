#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

BASE_BRANCH=master
MERGE_STATE_ATTEMPTS=30
MERGE_STATE_DELAY_SECONDS=${MERGE_STATE_DELAY_SECONDS:-10}

stop() {
	echo "NOT MERGED: $1" >&2
	exit 1
}

find_gh() {
	command -v gh || ls "/c/Program Files/GitHub CLI/gh.exe" 2>/dev/null || true
}

require_ready_branch() {
	[ -n "$GH" ] || stop "GitHub CLI is missing. Install it with: winget install GitHub.cli"
	"$GH" auth status >/dev/null 2>&1 || stop "GitHub CLI is not signed in. Run: gh auth login"
	[ -n "$BRANCH" ] || stop "no branch is checked out"
	[ "$BRANCH" != "$BASE_BRANCH" ] || stop "create a branch first, $BASE_BRANCH is never shipped directly"
	[ -z "$(git status --porcelain)" ] || stop "there are uncommitted changes"
	git fetch --quiet origin "$BASE_BRANCH"
	git merge-base --is-ancestor "origin/$BASE_BRANCH" HEAD ||
		stop "the branch is behind $BASE_BRANCH, merge origin/$BASE_BRANCH into it first"
	[ "$(git rev-list --count "origin/$BASE_BRANCH..HEAD")" -gt 0 ] || stop "the branch has no new commits"
}

open_pull_request() {
	git push --quiet --set-upstream origin "$BRANCH"
	PR_NUMBER=$("$GH" pr list --head "$BRANCH" --base "$BASE_BRANCH" --state open --json number --jq '.[0].number // empty')
	if [ -z "$PR_NUMBER" ]; then
		"$GH" pr create --base "$BASE_BRANCH" --head "$BRANCH" --title "$TITLE" --body "$BODY"
		PR_NUMBER=$("$GH" pr view "$BRANCH" --json number --jq .number)
	fi
}

wait_for_ci() {
	local run_id="" attempt
	for ((attempt = 0; attempt < MERGE_STATE_ATTEMPTS && ${#run_id} == 0; attempt++)); do
		[ "$attempt" -eq 0 ] || sleep "$MERGE_STATE_DELAY_SECONDS"
		run_id=$("$GH" run list --workflow ci.yml --event pull_request --commit "$TESTED_COMMIT" \
			--limit 1 --json databaseId --jq '.[0].databaseId // empty')
	done
	[ -n "$run_id" ] || stop "CI did not start for pull request $PR_NUMBER"
	"$GH" run watch "$run_id" --exit-status --interval 10 >/dev/null ||
		stop "CI failed, see: gh run view $run_id --log-failed"
}

adopt_automatic_fixes() {
	git fetch --quiet origin "$BRANCH"
	[ "$(git rev-parse FETCH_HEAD)" != "$TESTED_COMMIT" ] || return 0
	echo "CI pushed formatting fixes, testing them locally"
	git merge --quiet --ff-only FETCH_HEAD
	TESTED_COMMIT=$(git rev-parse HEAD)
	tools/run_tests.sh || stop "tests failed after the automatic fixes"
	git commit --quiet --allow-empty --message "Run CI on the automatically formatted code"
	TESTED_COMMIT=$(git rev-parse HEAD)
	git push --quiet origin "$BRANCH"
	wait_for_ci
}

wait_until_clean() {
	local state=UNKNOWN attempt
	for ((attempt = 0; attempt < MERGE_STATE_ATTEMPTS; attempt++)); do
		state=$("$GH" pr view "$PR_NUMBER" --json mergeStateStatus --jq .mergeStateStatus)
		case "$state" in
		CLEAN) return ;;
		DIRTY) stop "pull request $PR_NUMBER has conflicts with $BASE_BRANCH" ;;
		esac
		sleep "$MERGE_STATE_DELAY_SECONDS"
	done
	stop "pull request $PR_NUMBER is not clean, GitHub reports $state"
}

require_no_open_review() {
	local decision threads
	decision=$("$GH" pr view "$PR_NUMBER" --json reviewDecision --jq .reviewDecision)
	[ "$decision" != CHANGES_REQUESTED ] || stop "a reviewer requested changes on pull request $PR_NUMBER"
	threads=$("$GH" api graphql -F owner='{owner}' -F repo='{repo}' -F number="$PR_NUMBER" \
		-f query='query($owner: String!, $repo: String!, $number: Int!) {
			repository(owner: $owner, name: $repo) {
				pullRequest(number: $number) { reviewThreads(first: 100) { nodes { isResolved } } }
			}
		}' --jq '[.data.repository.pullRequest.reviewThreads.nodes[] | select(.isResolved | not)] | length')
	[ "$threads" = 0 ] || stop "pull request $PR_NUMBER has $threads open review comments"
}

merge_and_clean_up() {
	"$GH" pr merge "$PR_NUMBER" --merge --match-head-commit "$TESTED_COMMIT"
	git switch --quiet "$BASE_BRANCH"
	git pull --quiet --ff-only origin "$BASE_BRANCH"
	git branch --delete "$BRANCH"
	if git ls-remote --exit-code --heads origin "$BRANCH" >/dev/null; then
		git push --quiet origin --delete "$BRANCH"
	fi
	git fetch --quiet --prune origin
}

GH=$(find_gh)
BRANCH=$(git branch --show-current)
TITLE=${1:-$(git log -1 --format=%s)}
BODY=${2:-$(git log "origin/$BASE_BRANCH..HEAD" --reverse --format='- %s')}

require_ready_branch
TESTED_COMMIT=$(git rev-parse HEAD)
tools/run_tests.sh || stop "tests failed"
open_pull_request
wait_for_ci
adopt_automatic_fixes
wait_until_clean
require_no_open_review
merge_and_clean_up
echo "MERGED: pull request $PR_NUMBER, branch $BRANCH deleted"
