# Linux Backup Script and Cron Automation

A beginner DevOps project that uses Bash to create compressed backups of a directory, log activity, report disk usage, and remove old backup archives. Cron can run the script automatically.

## Project structure

```text
linux-backup-cron/
├── .gitignore
├── README.md
├── backups/                 # Generated archives (ignored by Git)
├── data/
│   └── sample.txt           # Example source file
├── logs/                    # Generated logs (ignored by Git)
└── scripts/
    └── backup.sh
```

## Requirements

- Ubuntu Server or another Linux distribution
- Bash, `tar`, and `find`
- `cron` for scheduled runs

Install and start cron on Ubuntu:

```bash
sudo apt update
sudo apt install cron -y
sudo systemctl enable --now cron
```

## Run the backup

Clone or copy this project to the Linux VM, then enter its directory:

```bash
cd linux-backup-cron
chmod +x scripts/backup.sh
./scripts/backup.sh
```

The script stores timestamped compressed archives in `backups/`, logs in `logs/backup.log`, and backs up files from `data/`. It retains the most recent seven days of matching archives.

## Verify it

List generated archives:

```bash
ls -lh backups/
```

Inspect the newest archive:

```bash
tar -tzf "$(ls -1t backups/data-*.tar.gz | head -n 1)"
```

View the log:

```bash
cat logs/backup.log
```

Add another source file and run the script again:

```bash
echo "A second practice file" > data/todo.txt
./scripts/backup.sh
```

## Schedule with cron

From the project directory, get its absolute path:

```bash
pwd
```

Edit your user crontab:

```bash
crontab -e
```

Add a daily run at 8:00 PM, replacing `/absolute/path/to/linux-backup-cron` with the path printed by `pwd`:

```cron
0 20 * * * /absolute/path/to/linux-backup-cron/scripts/backup.sh
```

For a short test, temporarily use this line to run every minute:

```cron
* * * * * /absolute/path/to/linux-backup-cron/scripts/backup.sh
```

After the test, edit the crontab and remove that line or replace it with the daily schedule. Cron will continue running an every-minute job until you remove or change it.

View your current schedule with:

```bash
crontab -l
```

## Skills practiced

- Linux files, directories, permissions, and disk usage
- Bash variables, functions, conditionals, and error handling
- Compressed archives and retention cleanup
- Logging and checking command results
- Scheduling recurring tasks with cron

## Ideas to extend the project

- Warn when disk usage passes a chosen threshold.
- Add a restore script and document a recovery test.
- Send an alert when a backup fails.
- Copy backups to a separate disk or remote storage.
