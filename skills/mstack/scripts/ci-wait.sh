#!/bin/sh
# Wait for CI on one commit, then print each check and, on failure, the failed jobs' log tails.
# usage: ci-wait.sh <repo> <commit> [timeout seconds, default 3600]
#   <repo>: a checkout (its origin decides the forge), github:<owner>/<name>, or gitea:<owner>/<name>
# Exit 0 = every check passed, 1 = a check failed, 2 = no check ran, 3 = timed out.
# GitHub goes through `gh` (logged in). Gitea needs GITEA_URL (e.g. http://host:3000) and a token with
# read:repository in GITEA_TOKEN or ~/.config/gitea/token.
set -eu
repo=$1 sha=$2 limit=${3:-3600}

case $repo in
github:* | gitea:*) forge=${repo%%:*} slug=${repo#*:} ;;
*)
    url=$(git -C "$repo" remote get-url origin)
    slug=$(printf '%s' "$url" | sed -E 's#\.git$##; s#.*[:/]([^/]+/[^/]+)$#\1#')
    case $url in *github.com*) forge=github ;; *) forge=gitea ;; esac
    sha=$(git -C "$repo" rev-parse "$sha")
    ;;
esac

if [ "$forge" = gitea ]; then
    : "${GITEA_URL:?set GITEA_URL, e.g. http://host:3000}"
    token=${GITEA_TOKEN:-$(cat ~/.config/gitea/token)}
fi

# Prints one "state<TAB>name<TAB>url" line per check; state is pending, success or failure.
checks() {
    if [ "$forge" = github ]; then
        gh api --paginate "repos/$slug/commits/$sha/check-runs?per_page=100" -q '.check_runs[] |
            [(if .status != "completed" then "pending" elif .conclusion == "success" or .conclusion == "skipped"
              then "success" else "failure" end), .name, .html_url] | @tsv'
    else
        curl -sf -H "Authorization: token $token" "$GITEA_URL/api/v1/repos/$slug/commits/$sha/status" |
            jq -r '(.statuses // [])[] | [(if .status == "success" then "success" elif .status == "pending"
              then "pending" else "failure" end), .context, .target_url] | @tsv'
    fi
}

failed_logs() {
    if [ "$forge" = github ]; then
        for run in $(gh api --paginate "repos/$slug/actions/runs?head_sha=$sha&per_page=100" -q '.workflow_runs[] | select(.conclusion == "failure") | .id'); do
            echo "== run $run"
            gh run view "$run" -R "$slug" --log-failed | tail -80
        done
    else
        # target_url is .../actions/runs/<run>/jobs/<n>
        for run in $(printf '%s\n' "$1" | awk -F'\t' '$1 == "failure" {print $3}' |
                sed -n 's|.*/actions/runs/\([0-9]*\).*|\1|p' | sort -u); do
            for job in $(curl -sf -H "Authorization: token $token" "$GITEA_URL/api/v1/repos/$slug/actions/runs/$run/jobs" |
                    jq -r '.jobs[] | select(.conclusion == "failure") | .id'); do
                echo "== run $run job $job"
                curl -sf -H "Authorization: token $token" "$GITEA_URL/api/v1/repos/$slug/actions/jobs/$job/logs" | tail -80
            done
        done
    fi
}

waited=0
while :; do
    out=$(checks)
    # A push takes a few seconds to start its checks, so none yet only means "none" after a minute.
    if [ -z "$out" ]; then
        [ "$waited" -ge 60 ] && { echo "no checks ran on $sha"; exit 2; }
    elif ! printf '%s\n' "$out" | grep -q '^pending'; then
        break
    fi
    [ "$waited" -ge "$limit" ] && { printf '%s\n' "$out"; echo "timed out after ${limit}s"; exit 3; }
    sleep 15
    waited=$((waited + 15))
done

printf '%s\n' "$out"
printf '%s\n' "$out" | grep -q '^failure' || exit 0
failed_logs "$out"
exit 1
