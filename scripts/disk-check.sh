#!/usr/bin/env bash
# Warn when a disk is getting full.
# Usage: disk-check.sh [limit-percent] [path]
set -euo pipefail

limit=${1:-80}
path=${2:-/}

if [[ ! $limit =~ ^[0-9]+$ ]] || ((10#$limit > 100)); then
  echo "Error: limit must be a number from 0 to 100" >&2
  exit 2
fi

# df -P prints one line per disk. Column 5 is the used percentage.
used=$(df -P "$path" | awk 'NR==2 {gsub("%", "", $5); print $5}')

if ((used > 10#$limit)); then
  echo "WARNING: $path is ${used}% full (limit ${limit}%)"
  exit 1
fi

echo "OK: $path is ${used}% full (limit ${limit}%)"
