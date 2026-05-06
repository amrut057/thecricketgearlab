#!/bin/bash
# check_queue.sh — runs on every Claude Code session start
# Reports queue status so the Orchestrator knows what needs doing

QUEUE_FILE="state/queue.json"

if [ ! -f "$QUEUE_FILE" ]; then
  echo "Queue file not found. Run /setup to initialise."
  exit 0
fi

echo "=== Cricket Affiliate Queue Status ==="
echo ""

# Count items in each queue stage
research=$(python3 -c "import json; d=json.load(open('$QUEUE_FILE')); print(len(d.get('research',[])))")
content=$(python3 -c "import json; d=json.load(open('$QUEUE_FILE')); print(len([i for i in d.get('content',[]) if i.get('status')=='pending']))")
draft_ready=$(python3 -c "import json; d=json.load(open('$QUEUE_FILE')); print(len([i for i in d.get('content',[]) if i.get('status')=='draft_ready']))")
publish=$(python3 -c "import json; d=json.load(open('$QUEUE_FILE')); print(len(d.get('publish',[])))")
social=$(python3 -c "import json; d=json.load(open('$QUEUE_FILE')); print(len(d.get('social',[])))")

echo "  Research queue:  $research items pending"
echo "  Content queue:   $content items pending, $draft_ready draft ready"
echo "  Publish queue:   $publish items ready"
echo "  Social queue:    $social items to promote"
echo ""

# Count published articles
published=$(ls content/published/*.md 2>/dev/null | wc -l)
echo "  Total published articles: $published"
echo ""

# Latest revenue if available
if [ -f "state/revenue.json" ]; then
  latest=$(python3 -c "
import json
data = json.load(open('state/revenue.json'))
if data:
    last = data[-1]
    print(f'  Last week revenue: \${last.get(\"commissions_aud\", 0):.2f} AUD')
    total = sum(w.get('commissions_aud', 0) for w in data)
    print(f'  Total earned to date: \${total:.2f} AUD')
" 2>/dev/null)
  echo "$latest"
fi

echo "======================================="
echo ""
echo "Run /run-pipeline to process the queue."
echo "Run /status for full details."
