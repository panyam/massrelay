#!/usr/bin/env bash
# All of CI, in one place, so GitHub's runs and local runs run the same commands
# (panyam/ci-actions local-ci). Each job in .github/workflows/ci.yml sets up tools and runs one
# `make ci-<group>`. `make ci` runs every group, one after another.
#
#   scripts/ci.sh go     go test
#   scripts/ci.sh ts     the workflows check, then in ts/: the versions check, install, typecheck,
#                        tests, build and pack check. The ts job sets up the Node and pnpm it checks.
#   scripts/ci.sh all    every group
#
# Each step's output goes to a log folder, and a failing step prints its tail. The run ends with a
# `local-ci-summary:` line, also written to $GITHUB_STEP_SUMMARY on GitHub.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
groups_all=(go ts)
group=${1:-all}
case " all ${groups_all[*]} " in *" $group "*) ;; *) echo "usage: $0 [all|${groups_all[*]// /|}]" >&2; exit 2 ;; esac

log_dir=${LOCAL_CI_ARTIFACTS:-$(mktemp -d)}
failed=0
# step <name> <command...>: runs it with its output in the log folder, and prints one line.
step() {
  local name=$1; shift
  echo "ci: $name start"
  local start=$SECONDS
  if "$@" >"$log_dir/$name.log" 2>&1; then
    echo "ci: $name pass, $((SECONDS - start))s"
  else
    echo "ci: $name FAIL, $((SECONDS - start))s. Log: $log_dir/$name.log" >&2
    { grep -E '^(FAIL|--- FAIL|panic:| *(FAIL|×) )' "$log_dir/$name.log" || tail -20 "$log_dir/$name.log"; } | head -20 | sed 's/^/  /' >&2
    # On GitHub the log folder goes away with the runner, so the whole log goes in the job output.
    [ -z "${GITHUB_ACTIONS:-}" ] || cat "$log_dir/$name.log" >&2
    failed=1
  fi
}

run_group() {
  case "$1" in
    go)
      step go-test go test -v ./...
      ;;
    ts)
      step workflows scripts/local-ci check-workflows
      step binaries scripts/local-ci check-binaries
      step versions scripts/check-versions.sh
      step ts-install bash -c 'cd ts && pnpm install --frozen-lockfile'
      step ts-typecheck bash -c 'cd ts && pnpm exec tsc --noEmit'
      step ts-test bash -c 'cd ts && pnpm test'
      step ts-build bash -c 'cd ts && pnpm run build'
      step ts-pack bash -c 'cd ts && pnpm run check:pack'
      ;;
  esac
}

echo "ci: $group (logs in $log_dir)"
if [ "$group" = all ]; then
  for g in "${groups_all[@]}"; do run_group "$g"; done
else
  run_group "$group"
fi

# make ci leaves the tracked files as it found them.
dirty=$(git status --porcelain)
if [ -n "$dirty" ]; then
  echo "ci: the run left the tree dirty:" >&2
  echo "$dirty" | sed 's/^/  /' >&2
  failed=1
fi

summary=()
if [ -f "$log_dir/go-test.log" ]; then
  tests=$(grep -cE '^--- PASS' "$log_dir/go-test.log" || true)
  pkgs=$(grep -cE '^ok[[:space:]]' "$log_dir/go-test.log" || true)
  summary+=("$tests Go tests in $pkgs packages")
fi
if [ -f "$log_dir/ts-test.log" ]; then
  ts_tests=$({ grep -E '^[[:space:]]*Tests[[:space:]]+[0-9]+ passed' "$log_dir/ts-test.log" || true; } | { grep -oE '[0-9]+ passed' || true; } | awk '{n += $1} END {print n + 0}')
  summary+=("$ts_tests TS tests")
fi
[ "$failed" = 0 ] || summary+=("FAILED")
line="local-ci-summary: $group: $(printf '%s, ' ${summary[@]+"${summary[@]}"} | sed 's/, $//; s/^$/no counts/')"
echo "$line"
[ -z "${GITHUB_STEP_SUMMARY:-}" ] || echo "$line" >>"$GITHUB_STEP_SUMMARY"
exit "$failed"
