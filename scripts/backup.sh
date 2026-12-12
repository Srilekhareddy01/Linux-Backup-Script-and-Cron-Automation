#!/usr/bin/env bash
set -Eeuo pipefail

# Resolve paths from the repository so the project works after cloning.
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE_DIR="$PROJECT_DIR/data"
BACKUP_DIR="$PROJECT_DIR/backups"
LOG_DIR="$PROJECT_DIR/logs"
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

find "$BACKUP_DIR" -type f -name 'data-*.tar.gz' \
    -mtime "+$RETENTION_DAYS" -delete

log "INFO: Disk usage: $(df -h "$BACKUP_DIR" | tail -n 1)"
