#!/bin/bash
# log_file_write.sh — PostToolUse hook, logs every file write for audit trail

FILE_PATH="$1"
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# Append to audit log
python3 - <<EOF
import json, os
from datetime import datetime

audit_file = "state/audit.json"
try:
    with open(audit_file) as f:
        audit = json.load(f)
except:
    audit = []

audit.append({
    "timestamp": "$TIMESTAMP",
    "action": "write",
    "path": "$FILE_PATH"
})

# Keep last 500 entries
audit = audit[-500:]

with open(audit_file, "w") as f:
    json.dump(audit, f, indent=2)
EOF

exit 0
