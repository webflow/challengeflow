#!/usr/bin/env bash
set -euo pipefail

fail() { printf 'start-interview: %s\n' "$*" >&2; exit 1; }
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
[[ $# == 1 && $1 =~ ^[A-Za-z0-9_-]{1,128}$ ]] || fail 'Usage: bash start-interview.sh SESSION_CODE'
code=$1
[[ $(git symbolic-ref --quiet --short HEAD 2>/dev/null) == main ]] || fail 'Run this from a clone on main.'
[[ -f .interview-language ]] || fail 'Run setup first.'
language=$(<.interview-language)
[[ $language == typescript ]] || fail 'Run setup to select a supported language.'

origin=$(git config --local --get remote.origin.url 2>/dev/null) || fail 'No origin remote is configured.'
if ! public=$(git config --local --get interview.skeletonRemote); then
  public=$origin
  git config --local interview.skeletonRemote "$public" || fail 'Could not save the skeleton remote.'
fi
if [[ $origin == "$public" ]]; then
  printf '%s\n' 'Updating the skeleton and discarding pre-interview changes (ignored files are kept).'
  git fetch --no-tags origin refs/heads/main >/dev/null 2>&1 || fail 'Could not fetch the public skeleton. Check your connection and try again.'
  git reset --hard FETCH_HEAD >/dev/null 2>&1 || fail 'Could not reset to the public skeleton.'
  git clean -fd >/dev/null 2>&1 || fail 'Could not clean the working tree.'
fi

endpoint=${INTERVIEW_REDEEM_URL:-}
if [[ -z $endpoint && -f interview.env ]]; then
  while IFS= read -r line || [[ -n $line ]]; do
    if [[ $line == INTERVIEW_REDEEM_URL=* ]]; then
      endpoint=${line#*=}
      break
    fi
  done < interview.env
fi
secure_url() {
  [[ $1 =~ ^https://[^[:space:][:cntrl:]]+$ || $1 =~ ^http://(127\.0\.0\.1|localhost)(:[0-9]+)?/[^[:space:][:cntrl:]]*$ ]]
}
secure_url "$endpoint" || fail 'No valid HTTPS redeem endpoint is configured.'
# Never print the response body or Git diagnostics: the remote contains a write token.
response=$(printf '{"code":"%s","language":"%s"}' "$code" "$language" | curl -q --silent --connect-timeout 10 --max-time 120 --header 'Content-Type: application/json' --data-binary @- --write-out $'\n%{http_code}' -- "$endpoint") || fail 'Could not reach the redeem service. Check your connection and try again.'
status=${response##*$'\n'}
case $status in
  200) ;;
  409|422) fail 'The session could not be opened for this language. Check with your interviewer.' ;;
  *) fail 'Could not redeem the code. Check it with your interviewer and try again.' ;;
esac
remote=${response%$'\n'*}
remote=${remote%$'\n'}
remote=${remote%$'\r'}
secure_url "$remote" || fail 'The redeem service returned an invalid remote URL.'
git remote set-url origin "$remote" >/dev/null 2>&1 || fail 'Could not set the session remote.'
git pull --ff-only --no-tags origin main >/dev/null 2>&1 || fail 'Could not fast-forward to the session. If you have already started, keep your work and ask your interviewer for help.'
printf '%s\n' "Challenge ready. Open challenges/$language/ for instructions. Commit and push your solution to main when finished."
