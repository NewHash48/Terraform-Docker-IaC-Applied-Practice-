#!/bin/sh
set -eu

if [ "$#" -gt 1 ]; then
    echo "Usage: ./test.sh [expected-build-revision]" >&2
    exit 2
fi

project_dir=$(CDPATH= cd -P "$(dirname "$0")" && pwd)
revision=${1:-$(git -C "$project_dir" rev-parse HEAD 2>/dev/null || printf 'local')}
docker exec study-planner-checks sh -c \
    'printf "Testing %s from study-planner-checks\n" "$PLANNER_URL"
     exec python /checks/verify.py "$PLANNER_URL" "$1"' sh "$revision"
printf '%s\n' 'PASS: health, revision, session calculation, and invalid input.'
