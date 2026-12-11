#!/usr/bin/env bash
# MySQL 논리 백업 생성 및 7일이 지난 백업 정리
set -euo pipefail
umask 077

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="${BACKUP_DIR:-$APP_DIR/backups}"
TARGET="$BACKUP_DIR/today_eng-$(date +%Y%m%d-%H%M%S).sql.gz"

mkdir -p "$BACKUP_DIR"
trap 'rm -f "$TARGET.tmp"' EXIT

docker compose --project-directory "$APP_DIR" -f "$APP_DIR/docker-compose.prod.yml" \
  exec -T mysql sh -c \
  'MYSQL_PWD="$MYSQL_PASSWORD" exec mysqldump --single-transaction --no-tablespaces -u"$MYSQL_USER" "$MYSQL_DATABASE"' \
  | gzip > "$TARGET.tmp"

mv "$TARGET.tmp" "$TARGET"
find "$BACKUP_DIR" -name 'today_eng-*.sql.gz' -mtime +7 -delete
echo "Backup created: $TARGET"
