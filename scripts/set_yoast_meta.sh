#!/bin/bash
# set_yoast_meta.sh — sets Yoast SEO fields on a WordPress post via REST API
# Requires: Yoast SEO plugin installed on WordPress

POST_ID=""
FOCUS_KEYWORD=""
META_DESCRIPTION=""
OG_TITLE=""

while [[ "$#" -gt 0 ]]; do
  case $1 in
    --post-id) POST_ID="$2"; shift ;;
    --focus-keyword) FOCUS_KEYWORD="$2"; shift ;;
    --meta-description) META_DESCRIPTION="$2"; shift ;;
    --og-title) OG_TITLE="$2"; shift ;;
    *) echo "Unknown param: $1"; exit 1 ;;
  esac
  shift
done

if [ -z "$WP_SITE_URL" ] || [ -z "$WP_USERNAME" ] || [ -z "$WP_APP_PASSWORD" ]; then
  echo "ERROR: WordPress credentials not set"
  exit 1
fi

# Update post meta via WordPress REST API
RESPONSE=$(curl -s -X POST \
  "$WP_SITE_URL/wp-json/wp/v2/posts/$POST_ID" \
  -u "$WP_USERNAME:$WP_APP_PASSWORD" \
  -H "Content-Type: application/json" \
  -d "{
    \"meta\": {
      \"_yoast_wpseo_focuskw\": \"$FOCUS_KEYWORD\",
      \"_yoast_wpseo_metadesc\": \"$META_DESCRIPTION\",
      \"_yoast_wpseo_opengraph-title\": \"$OG_TITLE\",
      \"_yoast_wpseo_opengraph-description\": \"$META_DESCRIPTION\"
    }
  }")

POST_LINK=$(echo "$RESPONSE" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('link','ERROR'))" 2>/dev/null)

if [ "$POST_LINK" = "ERROR" ] || [ -z "$POST_LINK" ]; then
  echo "YOAST_META_FAILED: $RESPONSE"
  exit 1
fi

echo "YOAST_META_SET: post=$POST_ID keyword='$FOCUS_KEYWORD'"
