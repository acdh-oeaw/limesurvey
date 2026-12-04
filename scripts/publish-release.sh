#!/usr/bin/env bash
set -euo pipefail

chart=charts/limesurvey
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
site=$1
: "${GH_REPO:?Set GH_REPO to the GitHub repository}"
: "${GITHUB_OUTPUT:?GITHUB_OUTPUT must be set by GitHub Actions}"

metadata=$(helm show chart "$chart")
chart_version=$(awk '/^version: / { print $2 }' <<< "$metadata")
app_version=$(awk '/^appVersion: / { gsub(/"/, "", $2); print $2 }' <<< "$metadata")
[[ $chart_version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
[[ $app_version =~ ^7\.[0-9]+\.[0-9]+(\.[0-9]+)?$ ]]
tag="limesurvey-$chart_version"
archive="$tag.tgz"

helm lint --strict "$chart"
helm lint --strict "$chart" \
    --set mariadb.enabled=false,externalDatabase.existingSecret=limesurvey-db
helm package "$chart" --destination "$work"

# Validate the package before advancing the source branch.
git add "$chart/Chart.yaml"
if ! git diff --cached --quiet; then
    git config user.name "github-actions[bot]"
    git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
    git commit -m "Update LimeSurvey image to $app_version (chart $chart_version)"
    git push origin HEAD:refs/heads/main
fi

releases=$(gh api --paginate --slurp "repos/$GH_REPO/releases?per_page=100")
release=$(jq -c --arg tag "$tag" '[.[][] | select(.tag_name == $tag)][0] // null' <<< "$releases")
if [[ $release == null ]]; then
    gh release create "$tag" --draft --target "$(git rev-parse HEAD)" \
        --title "LimeSurvey $chart_version" --notes "LimeSurvey image: \`adamzammit/limesurvey:$app_version\`."
    release='{"draft":true,"assets":[]}'
fi

if jq -e --arg archive "$archive" 'any(.assets[]; .name == $archive)' <<< "$release" >/dev/null; then
    # Compare packaged files, independent of archive timestamps.
    mkdir "$work/local" "$work/published"
    gh release download "$tag" --pattern "$archive" --dir "$work/published"
    tar -xzf "$work/$archive" -C "$work/local"
    tar -xzf "$work/published/$archive" -C "$work/published"
    if ! diff -qr "$work/local/limesurvey" "$work/published/limesurvey"; then
        printf 'Chart version %s already exists with different contents. Bump Chart.yaml version.\n' "$chart_version" >&2
        exit 1
    fi
else
    gh release upload "$tag" "$work/$archive"
fi

new_release=false
if jq -e .draft <<< "$release" >/dev/null; then
    gh release edit "$tag" --draft=false
    new_release=true
fi

if ! $new_release && [[ ${GITHUB_EVENT_NAME:-} != workflow_dispatch ]]; then
    pages_url=$(gh api "repos/$GH_REPO/pages" --jq '.html_url')
    if helm show chart --repo "$pages_url" limesurvey --version "$chart_version" >/dev/null &&
        curl -fsSL --max-time 20 "${pages_url%/}/" -o "$work/published-index.html" &&
        cmp -s pages/index.html "$work/published-index.html"; then
        echo 'publish_pages=false' >> "$GITHUB_OUTPUT"
        exit 0
    fi
fi

# Rebuild from all published chart releases so earlier versions remain installable.
mkdir -p "$site"
gh api --paginate --slurp "repos/$GH_REPO/releases?per_page=100" |
    jq -r '.[][] | select(.draft == false and .prerelease == false) |
        .tag_name | select(test("^limesurvey-[0-9]+\\.[0-9]+\\.[0-9]+$"))' > "$work/tags"
while IFS= read -r published; do
    gh release download "$published" --pattern "$published.tgz" --dir "$site"
done < "$work/tags"
[[ -s $site/$archive ]]
cp pages/index.html "$site/index.html"
helm repo index "$site"
echo 'publish_pages=true' >> "$GITHUB_OUTPUT"
