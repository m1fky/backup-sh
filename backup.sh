#!/usr/bin/env bash
# backup.sh - archive /var/www to /backup and send an email report.

set -euo pipefail

SOURCE_DIR="${SOURCE_DIR:-/var/www}"
BACKUP_DIR="${BACKUP_DIR:-/backup}"
MAIL_TO="${MAIL_TO:-root@localhost}"
KEEP_DAYS="${KEEP_DAYS:-7}"
SEND_MAIL=1

usage() {
    cat <<EOF
Usage: ./backup.sh [options]

Options:
  -n, --no-mail   Do not send an email report
  -h, --help      Show this help and exit

Environment variables:
  SOURCE_DIR   Folder to back up            (default: /var/www)
  BACKUP_DIR   Folder for archives          (default: /backup)
  MAIL_TO      Email for the report         (default: root@localhost)
  KEEP_DAYS    Delete archives older than N days (default: 7)
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        -n|--no-mail) SEND_MAIL=0 ;;
        -h|--help)    usage; exit 0 ;;
        *)            echo "Error: unknown option '$1'" >&2; usage >&2; exit 1 ;;
    esac
    shift
done

send_report() {
    local subject="$1" body="$2"
    [ "$SEND_MAIL" -eq 1 ] || return 0
    if ! command -v mail >/dev/null 2>&1; then
        echo "Warning: 'mail' command not found, email not sent. Install mailutils." >&2
        return 0
    fi
    echo "$body" | mail -s "$subject" "$MAIL_TO"
}

on_error() {
    send_report "Backup FAILED on $(hostname)" "Backup of $SOURCE_DIR failed at $(date). Check the server."
}
trap on_error ERR

if [ ! -d "$SOURCE_DIR" ]; then
    echo "Error: source folder '$SOURCE_DIR' not found" >&2
    exit 1
fi

mkdir -p "$BACKUP_DIR"

name="$(basename "$SOURCE_DIR")"
archive="$BACKUP_DIR/${name}_$(date +%Y-%m-%d_%H-%M-%S).tar.gz"

tar -czf "$archive" -C "$(dirname "$SOURCE_DIR")" "$name"
size="$(du -h "$archive" | cut -f1)"

find "$BACKUP_DIR" -maxdepth 1 -name "${name}_*.tar.gz" -mtime +"$KEEP_DAYS" -delete

message="Backup OK: $archive ($size)"
echo "$message"
send_report "Backup OK on $(hostname)" "$message"
