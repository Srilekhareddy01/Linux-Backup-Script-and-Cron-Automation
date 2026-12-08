# Linux Backup Script and Cron Automation

A beginner DevOps project that uses Bash to create compressed backups of a directory, record activity in a log, report disk usage, and remove old backup archives. Cron can run the script automatically on a schedule.

## What this project does

- Archives files from `~/devops-lab/data` into timestamped `.tar.gz` files in `~/backups`.
- Writes success and error messages to `~/devops-lab/logs/backup.log`.
- Reports the disk usage of the backup location in the log.
- Deletes matching backup archives older than seven days.
- Can be scheduled with cron.

## Requirements

- Ubuntu Server or another Linux distribution
- Bash
- `tar` and `find`
- `cron` (for scheduled runs)

On Ubuntu, install cron with:

```bash
sudo apt update
sudo apt install cron -y
sudo systemctl enable --now cron
```

## Setup

Create the practice directories and a sample file:

```bash
mkdir -p ~/devops-lab/data ~/devops-lab/logs ~/backups
echo "First practice file" > ~/devops-lab/data/notes.txt
```

Save the script as `~/devops-lab/backup.sh`:

```bash
#!/usr/bin/env bash
set -Eeuo pipefail

SOURCE_DIR="$HOME/devops-lab/data"
BACKUP_DIR="$HOME/backups"
LOG_DIR="$HOME/devops-lab/logs"
LOG_FILE="$LOG_DIR/backup.log"
RETENTION_DAYS=7

mkdir -p "$BACKUP_DIR" "$LOG_DIR"

log() {
    printf '%s %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" >> "$LOG_FILE"
}

if [[ ! -d "$SOURCE_DIR" ]]; then
    log "ERROR: Source directory not found: $SOURCE_DIR"
    exit 1
fi

ARCHIVE="$BACKUP_DIR/data-$(date '+%Y%m%d-%H%M%S').tar.gz"

if tar -czf "$ARCHIVE" -C "$SOURCE_DIR" .; then
    log "SUCCESS: Created $ARCHIVE"
else
    log "ERROR: Backup failed"
    exit 1
fi

find "$BACKUP_DIR" -type f -name 'data-*.tar.gz' \\
    -mtime "+$RETENTION_DAYS" -delete

log "INFO: Disk usage: $(df -h "$BACKUP_DIR" | tail -n 1)"
```

Make it executable and run it once:

```bash
chmod +x ~/devops-lab/backup.sh
~/devops-lab/backup.sh
```

## Verify a backup

List the archives and view the latest archive's contents:

```bash
ls -lh ~/backups
tar -tzf "$(ls -1t ~/backups/data-*.tar.gz | head -n 1)"
```

Read the log:

```bash
cat ~/devops-lab/logs/backup.log
```

## Schedule with cron

Edit the current user's crontab:

```bash
crontab -e
```

Run the backup every day at 8:00 PM (the VM's local time):

```cron
0 20 * * * /home/YOUR_USERNAME/devops-lab/backup.sh
```

Replace `YOUR_USERNAME` with the Linux account name shown by `whoami`. View the saved schedule with:

```bash
crontab -l
```

For a short test, you can temporarily use this schedule to run it every minute:

```cron
* * * * * /home/YOUR_USERNAME/devops-lab/backup.sh
```

After testing, edit the crontab and remove that line or replace it with the daily schedule. Cron does not automatically stop an every-minute job after ten minutes.

## Project structure

```text
~/devops-lab/
├── backup.sh
├── data/
│   └── notes.txt
└── logs/
    └── backup.log

~/backups/
└── data-YYYYMMDD-HHMMSS.tar.gz
```

## Skills practiced

- Linux files, directories, permissions, and disk usage
- Bash variables, functions, conditionals, and error handling
- Creating and inspecting compressed archives
- Reading logs and checking command exit status
- Scheduling recurring tasks with cron

## Possible improvements

- Add a configurable disk-space warning threshold.
- Send an alert when a backup fails.
- Copy backups to a separate disk or remote storage.
- Add a restore script and document a recovery test.
