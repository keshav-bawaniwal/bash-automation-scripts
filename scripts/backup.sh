#!/usr/bin/env bash
# Make a compressed backup of a folder.
# Usage: backup.sh <folder-to-back-up> <folder-for-backups>
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <source-folder> <backup-folder>" >&2
  exit 2
fi

source_dir=$1
backup_dir=$2

if [[ ! -d $source_dir ]]; then
  echo "Error: '$source_dir' is not a folder" >&2
  exit 1
fi

mkdir -p "$backup_dir"

# Example: documents-20260101-153000.tar.gz
name="$(basename "$source_dir")-$(date +%Y%m%d-%H%M%S).tar.gz"

tar -czf "$backup_dir/$name" -C "$(dirname "$source_dir")" "$(basename "$source_dir")"
echo "Backup created: $backup_dir/$name"
