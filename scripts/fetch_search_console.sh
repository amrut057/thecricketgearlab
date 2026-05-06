#!/bin/bash
# fetch_search_console.sh — pulls ranking data from Google Search Console API

DAYS=7
OUTPUT="state/rankings_latest.json"

while [[ "$#" -gt 0 ]]; do
  case $1 in
    --days) DAYS="$2"; shift ;;
    --output) OUTPUT="$2"; shift ;;
    *) echo "Unknown param: $1"; exit 1 ;;
  esac
  shift
done

if [ -z "$GOOGLE_SC_CREDENTIALS" ] || [ -z "$WP_SITE_URL" ]; then
  echo "ERROR: GOOGLE_SC_CREDENTIALS and WP_SITE_URL must be set"
  exit 1
fi

# Requires: pip install google-auth google-auth-httplib2 google-api-python-client
python3 - <<EOF
import json, os, sys
from datetime import datetime, timedelta
from google.oauth2 import service_account
from googleapiclient.discovery import build

SCOPES = ["https://www.googleapis.com/auth/webmasters.readonly"]
SITE_URL = os.environ["WP_SITE_URL"]
CREDENTIALS_FILE = os.environ["GOOGLE_SC_CREDENTIALS"]
DAYS = $DAYS

end_date = datetime.today().strftime("%Y-%m-%d")
start_date = (datetime.today() - timedelta(days=DAYS)).strftime("%Y-%m-%d")

try:
    creds = service_account.Credentials.from_service_account_file(
        CREDENTIALS_FILE, scopes=SCOPES
    )
    service = build("searchconsole", "v1", credentials=creds)

    # Get per-page performance data
    response = service.searchanalytics().query(
        siteUrl=SITE_URL,
        body={
            "startDate": start_date,
            "endDate": end_date,
            "dimensions": ["page", "query"],
            "rowLimit": 500
        }
    ).execute()

    rows = response.get("rows", [])

    # Group by page
    pages = {}
    for row in rows:
        page = row["keys"][0]
        query = row["keys"][1]
        if page not in pages:
            pages[page] = {
                "url": page,
                "slug": page.replace(os.environ["WP_SITE_URL"], "").strip("/"),
                "clicks": 0,
                "impressions": 0,
                "position": row["position"],
                "top_queries": []
            }
        pages[page]["clicks"] += row["clicks"]
        pages[page]["impressions"] += row["impressions"]
        pages[page]["top_queries"].append({
            "query": query,
            "clicks": row["clicks"],
            "position": round(row["position"], 1)
        })

    # Sort queries by clicks
    for page in pages.values():
        page["top_queries"] = sorted(
            page["top_queries"], key=lambda x: x["clicks"], reverse=True
        )[:5]

    result = {
        "fetched": datetime.today().strftime("%Y-%m-%d"),
        "period_days": DAYS,
        "pages": list(pages.values())
    }

    with open("$OUTPUT", "w") as f:
        json.dump(result, f, indent=2)

    print(f"SEARCH_CONSOLE_FETCHED: {len(pages)} pages, saved to $OUTPUT")

except Exception as e:
    print(f"SEARCH_CONSOLE_FAILED: {e}")
    sys.exit(1)
EOF
