#!/bin/bash
# post_pinterest.sh — creates a Pinterest pin via Pinterest API v5

BOARD=""
TITLE=""
DESCRIPTION=""
URL=""
IMAGE=""

while [[ "$#" -gt 0 ]]; do
  case $1 in
    --board) BOARD="$2"; shift ;;
    --title) TITLE="$2"; shift ;;
    --description) DESCRIPTION="$2"; shift ;;
    --url) URL="$2"; shift ;;
    --image) IMAGE="$2"; shift ;;
    *) echo "Unknown param: $1"; exit 1 ;;
  esac
  shift
done

if [ -z "$PINTEREST_ACCESS_TOKEN" ]; then
  echo "ERROR: PINTEREST_ACCESS_TOKEN not set in environment"
  exit 1
fi

# First get board ID from board name
BOARD_ID=$(curl -s \
  "https://api.pinterest.com/v5/boards?page_size=25" \
  -H "Authorization: Bearer $PINTEREST_ACCESS_TOKEN" \
  | python3 -c "
import json, sys
data = json.load(sys.stdin)
boards = data.get('items', [])
for b in boards:
    if b.get('name','').lower() == '$BOARD'.lower():
        print(b['id'])
        break
")

if [ -z "$BOARD_ID" ]; then
  echo "ERROR: Board '$BOARD' not found. Create it in Pinterest first."
  exit 1
fi

# Create the pin
RESPONSE=$(curl -s -X POST \
  "https://api.pinterest.com/v5/pins" \
  -H "Authorization: Bearer $PINTEREST_ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"board_id\": \"$BOARD_ID\",
    \"title\": \"$TITLE\",
    \"description\": \"$DESCRIPTION\",
    \"link\": \"$URL\",
    \"media_source\": {
      \"source_type\": \"image_url\",
      \"url\": \"$IMAGE\"
    }
  }")

PIN_ID=$(echo "$RESPONSE" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('id','ERROR'))")

if [ "$PIN_ID" = "ERROR" ]; then
  echo "PINTEREST_FAILED: $RESPONSE"
  exit 1
fi

echo "PINTEREST_POSTED: id=$PIN_ID"
