#!/usr/bin/env bash
set -euo pipefail
publisher="$(cd "$(dirname "$0")" && pwd)/publish_deploy_tag.sh"
task_tmp="$(mktemp -d)"
trap 'rm -rf "$task_tmp"' EXIT
git init --bare -q "$task_tmp/remote"
git init -q "$task_tmp/local"
cd "$task_tmp/local"
git config user.name Test
git config user.email test@example.com
git remote add origin "$task_tmp/remote"
git commit -q --allow-empty -m first
sha="$(git rev-parse HEAD)"
bash "$publisher" "$sha"
bash "$publisher" "$sha"
[[ "$(git ls-remote --refs origin "refs/tags/deploy-$sha" | cut -f1)" == "$sha" ]]
git commit -q --allow-empty -m second
other="$(git rev-parse HEAD)"
git push -q origin "$sha:refs/tags/deploy-$other"
if bash "$publisher" "$other"; then
  echo 'Accepted mismatched tag' >&2
  exit 1
fi
if bash "$publisher" "$sha"; then
  echo 'Accepted unvalidated checkout' >&2
  exit 1
fi
[[ "$(git ls-remote --refs origin "refs/tags/deploy-$other" | cut -f1)" == "$sha" ]]
echo 'Deployment tag publication tests passed'
