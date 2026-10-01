#!/usr/bin/env bash
# Called only after validation on main; tags are lightweight and never moved.
set -euo pipefail
sha="${1:?Usage: publish_deploy_tag.sh <full commit SHA>}"
[[ "$sha" =~ ^[0-9a-f]{40}$ ]] || { echo 'Expected full lowercase commit SHA' >&2; exit 1; }
[[ "$(git rev-parse HEAD)" == "$sha" ]] || { echo 'Checkout does not match validated SHA' >&2; exit 1; }
ref="refs/tags/deploy-${sha}"
existing="$(git ls-remote --refs origin "$ref")"
if [[ -n "$existing" ]]; then
  [[ "${existing%%[[:space:]]*}" == "$sha" ]] || { echo "Mismatched deployment tag: $ref" >&2; exit 1; }
  echo "Already published $ref"
  exit 0
fi
# Push the commit directly: no local tag, annotation, or force update.
if ! git push origin "${sha}:${ref}"; then
  # A concurrent publisher may have won the race. Accept only the same SHA.
  existing="$(git ls-remote --refs origin "$ref")"
  [[ "${existing%%[[:space:]]*}" == "$sha" ]] || exit 1
fi
