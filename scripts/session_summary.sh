#!/bin/bash
# session_summary.sh — runs on Stop hook at end of every Claude Code session
# Appends a summary entry to state/log.json

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
LOG_FILE="state/log.json"

# Ensure log file exists
if [ ! -f "$LOG_FILE" ]; then
  echo "[]" > "$LOG_FILE"
fi

# Count published articles
PUBLISHED=$(ls content/published/*.md 2>/dev/null | wc -l | tr -d ' ')

# Get queue counts
QUEUE_PENDING=$(python3 -c "
import json
try:
    d = json.load(open('state/queue.json'))
    total = sum(len(v) for v in d.values() if isinstance(v, list))
    print(total)
except:
    print(0)
" 2>/dev/null)

# Append session log entry
python3 - <<EOF
import json, os
from datetime import datetime

log_file = "$LOG_FILE"
try:
    with open(log_file) as f:
        log = json.load(f)
except:
    log = []

entry = {
    "timestamp": "$TIMESTAMP",
    "published_articles": $PUBLISHED,
    "queue_items_remaining": $QUEUE_PENDING,
    "session": "completed"
}

log.append(entry)

# Keep last 100 entries
log = log[-100:]

with open(log_file, "w") as f:
    json.dump(log, f, indent=2)

print(f"SESSION_LOGGED: {$PUBLISHED} articles live, {$QUEUE_PENDING} items in queue")
EOF
