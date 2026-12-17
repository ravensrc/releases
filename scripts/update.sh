#!/usr/bin/env bash
set -euo pipefail

OWNER="${GITHUB_REPOSITORY_OWNER:-RavenSRC}"
MANIFEST="${MANIFEST:-latest.json}"
PRODUCTS=(panel:Panel wings:Wings ravenbin:Ravenbin)

[[ -f "$MANIFEST" ]] || echo '{}' > "$MANIFEST"
current=$(<"$MANIFEST")
jq -e 'type == "object"' <<<"$current" >/dev/null

updates='{}'
for entry in "${PRODUCTS[@]}"; do
  key=${entry%%:*}
  repo=${entry#*:}

  if ! releases=$(gh api "repos/$OWNER/$repo/releases?per_page=100"); then
    echo "Warning: Unable to retrieve releases for $OWNER/$repo; preserving existing version." >&2
    continue
  fi
  tag=$(jq -r '
    [.[] | select(.draft == false and .prerelease == false)]
    | sort_by(.published_at) | last | .tag_name // empty
  ' <<<"$releases")

  updates=$(jq --arg k "$key" --arg v "${tag#v}" \
    '. + {($k): (if $v == "" then null else $v end)}' <<<"$updates")
done

jq --indent 2 --argjson u "$updates" \
  '{panel: null, wings: null, ravenbin: null} + . + $u' <<<"$current" > "$MANIFEST.tmp"
mv "$MANIFEST.tmp" "$MANIFEST"
