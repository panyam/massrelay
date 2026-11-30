#!/usr/bin/env bash
# massrelay and @panyam/massrelay share one version: the release tag, and the
# version in ts/package.json. Given a tag (v0.2.4), fails when package.json
# says otherwise. publish-npm.yml runs it with the tag before publishing; CI
# runs it without one to check that package.json has a version.
#
#   scripts/check-versions.sh [tag]
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
got=$(node -p "require('$root/ts/package.json').version")
[ -n "$got" ] || { echo "ts/package.json has no version" >&2; exit 1; }

if [ $# -gt 0 ] && [ "${1#v}" != "$got" ]; then
  echo "tag $1 doesn't match ts/package.json's $got" >&2
  exit 1
fi
echo "all at $got"
