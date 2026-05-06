#!/bin/bash
# post_to_wordpress.sh — publishes an article to WordPress via REST API

TITLE=""
SLUG=""
CONTENT_FILE=""
STATUS="publish"
CATEGORY="reviews"
TAGS=""

while [[ "$#" -gt 0 ]]; do
  case $1 in
    --title) TITLE="$2"; shift ;;
    --slug) SLUG="$2"; shift ;;
    --content) CONTENT_FILE="$2"; shift ;;
    --status) STATUS="$2"; shift ;;
    --category) CATEGORY="$2"; shift ;;
    --tags) TAGS="$2"; shift ;;
    *) echo "Unknown param: $1"; exit 1 ;;
  esac
  shift
done

if [ -z "$WP_SITE_URL" ] || [ -z "$WP_USERNAME" ] || [ -z "$WP_APP_PASSWORD" ]; then
  echo "ERROR: WP_SITE_URL, WP_USERNAME, WP_APP_PASSWORD must be set"
  exit 1
fi

CONTENT=$(cat "$CONTENT_FILE")

# Create the post
RESPONSE=$(curl -s -X POST \
  "$WP_SITE_URL/wp-json/wp/v2/posts" \
  -u "$WP_USERNAME:$WP_APP_PASSWORD" \
  -H "Content-Type: application/json" \
  -d "{
    \"title\": \"$TITLE\",
    \"slug\": \"$SLUG\",
    \"content\": $(echo "$CONTENT" | python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))'),
    \"status\": \"$STATUS\"
  }")

POST_ID=$(echo "$RESPONSE" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('id','ERROR'))")
POST_LINK=$(echo "$RESPONSE" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('link',''))")

if [ "$POST_ID" = "ERROR" ]; then
  echo "PUBLISH_FAILED: $RESPONSE"
  exit 1
fi

echo "PUBLISHED: id=$POST_ID url=$POST_LINK"
