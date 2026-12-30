# Bash Automation Scripts

[![CI](https://github.com/keshav-bawaniwal/bash-automation-scripts/actions/workflows/ci.yml/badge.svg)](https://github.com/keshav-bawaniwal/bash-automation-scripts/actions/workflows/ci.yml)

Three small scripts for everyday Linux jobs, made to practise Bash.

## Scripts

| Script | What it does |
|---|---|
| `scripts/backup.sh` | Compresses a folder into a dated `.tar.gz` file |
| `scripts/disk-check.sh` | Warns when a disk is fuller than a limit |
| `scripts/clean-logs.sh` | Finds old `.log` files and can delete them |

## Technologies

Bash, `tar`, `df`, `awk`, `find`, ShellCheck, GitHub Actions.

## Run them

You need Linux or WSL.

```bash
git clone https://github.com/keshav-bawaniwal/bash-automation-scripts.git
cd bash-automation-scripts

bash scripts/backup.sh ~/Documents ~/backups
bash scripts/disk-check.sh 80 /
bash scripts/clean-logs.sh /path/to/logs 7            # only lists files
bash scripts/clean-logs.sh /path/to/logs 7 --delete   # deletes them
```

Deleted files cannot be recovered, so always do the dry run first.

To run the disk check every day at 9:00, add this line with `crontab -e`:

```
0 9 * * * /full/path/scripts/disk-check.sh 80 / >> $HOME/disk-check.log 2>&1
```

For cron, make the script executable first: `chmod +x scripts/*.sh`.

## Tests

```bash
bash tests/run-tests.sh
```

GitHub Actions runs ShellCheck and these tests on every push to `main` and every pull request.

## Files

| File | Purpose |
|---|---|
| `scripts/` | The three scripts |
| `tests/run-tests.sh` | Tests, run in a temporary folder |
| `.github/workflows/ci.yml` | The pipeline |
| `.gitattributes` | Keeps Linux line endings, also on Windows |

## Problems you might see

- **`$'\r': command not found`**: the file has Windows line endings.
- **`Permission denied`**: run it with `bash script.sh`, or use `chmod +x`.
- **Cron job does nothing**: cron needs full paths.

## Interview questions

**What does `set -euo pipefail` do?**
Stop when a command fails (`-e`), treat unset variables as errors (`-u`), and fail a pipeline if any part of it fails (`pipefail`).

**Why put quotes around `"$folder"`?**
So a folder name with spaces stays as one value.

**What are exit codes?**
`0` means success. Anything else means a problem. Here `2` means the script was used wrongly.

**Why is there a dry run?**
To see what will be deleted before deleting it.

**What does `-mtime +7` match?**
Files last changed at least 8 days ago, because `find` counts whole days.

## Ideas to improve

- Keep only the last 5 backups.
- Send the disk warning by email.
