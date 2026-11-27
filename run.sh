#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
WORK="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$WORK/config.env"
mkdir -p "$WORK/out" "$WORK/backups" "$WORK/logs"
LOG="$WORK/logs/run.log"
STAMP="$(date +%Y%m%d_%H%M%S)"
log() { printf '%s [%s] %s\n' "$(date -Is)" "$1" "$2" >> "$LOG"; }
trap 'rc=$?; log ERROR "exit=$rc"; exit "$rc"' ERR
db_query() {
"$CLIENT" --defaults-file="$AUTH" --batch --raw --skip-column-names --database="$DB" --execute="$1"
}
dump_db() {
"$DUMP" --defaults-file="$AUTH" --single-transaction --default-character-set=utf8mb4 --result-file="$1" "$DB"
}
run_task() {
if /usr/sbin/service "$DB_SERVICE" status >/dev/null 2>&1; then
log INFO "service already active"
else
/usr/sbin/service "$DB_SERVICE" start >> "$LOG" 2>&1
/usr/sbin/service "$DB_SERVICE" status >> "$LOG" 2>&1
log INFO "service started"
fi
}
log INFO "START db=$DB"
started_ms="$(date +%s%3N)"
run_task
finished_ms="$(date +%s%3N)"
log INFO "elapsed_ms=$((finished_ms - started_ms))"
log INFO "END result=OK"
exit 0
