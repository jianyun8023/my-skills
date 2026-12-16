#!/usr/bin/env bash
# Keep the installed CLI as the source of truth. Never retry a mutation.
set -euo pipefail

if [[ ${1-} == guide ]]; then
    otty skill show | awk -v key="${2-}" '
        /^## / {
            if (!length(key)) print
            show = length(key) && index(tolower($0), tolower(key))
            if (show) found = 1
        }
        show { print }
        END {
            if (length(key) && !found) {
                print "No matching section. Run guide without a keyword." > "/dev/stderr"
                exit 1
            }
        }'
    exit
fi

case "${1-} ${2-}" in
    'window list') fields='[.id,.index,.focused,.tab_count,.pane_count,.title]' ;;
    'tab list')    fields='[.id,.window_id,.index,.active,.pane_count,.title]' ;;
    'pane list')   fields='[.id,.tab_id,.index,.active,.process,.agent,.agent_state]' ;;
    'window new'|'tab new'|'pane split') filter='.data.id // error("missing id")' ;;
    'pane exec') filter='.data | if .exit_code == null then error("missing exit code") else {exit_code,stdout,stderr,truncated} end' ;;
    *) echo 'Use guide [keyword], window/tab/pane list, window/tab new, pane split or pane exec.' >&2; exit 2 ;;
esac

cmd=("$1" "$2")
shift 2
if ! command -v jq >/dev/null; then
    if [[ ${cmd[1]} == list ]]; then
        exec otty "${cmd[@]}" "$@"
    fi
    exec otty "${cmd[@]}" --json "$@"
fi

if [[ ${cmd[1]} == list ]]; then
    # Empty lists are valid. @tsv escapes embedded tabs, newlines and backslashes.
    filter=".data[] | $fields | @tsv"
fi
otty "${cmd[@]}" --json "$@" | jq -rc "
    if .ok == true then $filter else error(tostring) end"
