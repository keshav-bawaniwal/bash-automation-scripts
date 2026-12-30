#!/usr/bin/env bash
# Delete .log files older than a number of days.
# It only lists the files unless you add --delete.
# Usage: clean-logs.sh <folder> <days> [--delete]
set -euo pipefail

if [[ $# -lt 2 || $# -gt 3 ]]; then
  echo "Usage: $0 <folder> <days> [--delete]" >&2
  exit 2
fi

folder=$1
days=$2
mode=${3:-}

if [[ ! -d $folder ]]; then
  echo "Error: '$folder' is not a folder" >&2
  exit 1
fi
if [[ ! $days =~ ^[0-9]+$ ]]; then
  echo "Error: days must be a number" >&2
  exit 2
fi

if [[ $mode == "--delete" ]]; then
  find "$folder" -type f -name '*.log' -mtime +"$days" -print -delete
elif [[ -z $mode ]]; then
  echo "Dry run. These files would be deleted:"
  find "$folder" -type f -name '*.log' -mtime +"$days" -print
else
  echo "Error: unknown option '$mode'" >&2
  exit 2
fi
