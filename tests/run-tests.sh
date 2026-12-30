#!/usr/bin/env bash
# Simple tests. Everything happens in a temporary folder.
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
failed=0

# expect <wanted-exit-code> <test-name> <command...>
expect() {
  local wanted=$1 name=$2 got
  shift 2
  "$@" >/dev/null 2>&1
  got=$?
  if [[ $got -eq $wanted ]]; then
    echo "PASS: $name"
  else
    echo "FAIL: $name (wanted $wanted, got $got)"
    failed=1
  fi
}

mkdir -p "$tmp/data folder" "$tmp/logs"
echo "hello" >"$tmp/data folder/file.txt"
touch -d '10 days ago' "$tmp/logs/old.log" "$tmp/logs/old.txt"
touch "$tmp/logs/new.log"

expect 0 "backup works with a space in the name" bash scripts/backup.sh "$tmp/data folder" "$tmp/backups"
expect 0 "backup contains the file" bash -c "tar -tzf '$tmp'/backups/*.tar.gz | grep -q file.txt"
expect 1 "backup fails for a missing folder" bash scripts/backup.sh "$tmp/missing" "$tmp/backups"
expect 2 "backup shows usage without arguments" bash scripts/backup.sh

expect 0 "disk check passes under the limit" bash scripts/disk-check.sh 100 "$tmp"
expect 1 "disk check warns over the limit" bash scripts/disk-check.sh 0 "$tmp"
expect 2 "disk check rejects a bad limit" bash scripts/disk-check.sh abc

expect 0 "dry run works" bash scripts/clean-logs.sh "$tmp/logs" 7
expect 0 "dry run keeps the old log" test -f "$tmp/logs/old.log"
expect 0 "delete works" bash scripts/clean-logs.sh "$tmp/logs" 7 --delete
expect 1 "old log is gone" test -f "$tmp/logs/old.log"
expect 0 "new log is kept" test -f "$tmp/logs/new.log"
expect 0 "other files are kept" test -f "$tmp/logs/old.txt"
expect 2 "a wrong option is rejected" bash scripts/clean-logs.sh "$tmp/logs" 7 --remove

exit "$failed"
