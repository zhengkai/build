#!/usr/bin/env bash
set -o pipefail

lts=false
if [[ ${1:-} == --lts ]]; then
    lts=true
    shift
fi

if (( $# < 1 || $# > 2 )) || [[ ! $1 =~ ^[a-zA-Z0-9-]+/[a-zA-Z0-9._-]+$ || ( $lts == true && $1 != nodejs/node ) ]]; then
    echo "Usage: $0 OWNER/REPO [fallback-version] | $0 --lts nodejs/node [fallback-version]" >&2
    exit 2
fi

fetch() {
    curl -q -fsSL --max-time 15 "$1"
}

latest_tag() {
    local url redirect
    case "$1" in
        nodejs/node)
            fetch https://nodejs.org/dist/index.json |
                jq -er --argjson lts "$lts" '
                    [.[] | select(($lts == false) or .lts)
                        | .version | select(test("^v[0-9]+[.][0-9]+[.][0-9]+$"))]
                    | max_by(ltrimstr("v") | split(".") | map(tonumber)) // empty'
            ;;
        golang/go)
            fetch 'https://go.dev/dl/?mode=json' |
                jq -er 'first(.[] | select(.stable == true) | .version
                    | select(test("^go[0-9]+[.][0-9]+[.][0-9]+$")))'
            ;;
        python/cpython)
            fetch https://www.python.org/downloads/source/ |
                grep -oP 'Python \K3[.][0-9]+[.][0-9]+(?=<)' | sort -Vu | tail -n 1 | sed 's/^/v/'
            ;;
        *)
            url="https://github.com/$1/releases/latest"
            # Keep -q first so ~/.curlrc cannot follow the redirect before we read it.
            redirect=$(curl -q -fsSI --max-time 15 -o /dev/null -w '%{redirect_url}' "$url") || return 1
            if [[ $redirect =~ ^https://github\.com/[^/]+/[^/]+/releases/tag/(.+)$ ]]; then
                printf '%s\n' "${BASH_REMATCH[1]}"
            else
                echo "Unexpected redirect from $url: ${redirect:-none}" >&2
                return 1
            fi
            ;;
    esac
}

if version=$(latest_tag "$1" 2>&1) && [[ -n $version ]]; then
    printf '%s\n' "$version"
elif [[ -n ${2:-} ]]; then
    printf '%s\n' "$2"
else
    printf '%s\n' "${version:-Failed to get the latest release for $1}" >&2
    exit 1
fi
