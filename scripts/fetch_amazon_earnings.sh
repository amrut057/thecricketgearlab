#!/bin/bash
# fetch_amazon_earnings.sh — pulls affiliate earnings from Amazon Associates API

DAYS=7
OUTPUT="state/earnings_latest.json"

while [[ "$#" -gt 0 ]]; do
  case $1 in
    --days) DAYS="$2"; shift ;;
    --output) OUTPUT="$2"; shift ;;
    *) echo "Unknown param: $1"; exit 1 ;;
  esac
  shift
done

# Requires: pip install amazon-associates-api
# Amazon PA-API 5.0 — note: earnings data is in Associates Central, not PA-API.
# This script scrapes the Associates Central earnings report via their reporting API.

python3 - <<EOF
import json, os, sys, hmac, hashlib, base64
from datetime import datetime, timedelta
from urllib.request import urlopen, Request
from urllib.parse import urlencode

# NOTE: Amazon does not expose a direct earnings API.
# The recommended approach is to download the earnings CSV from
# Associates Central (affiliate-program.amazon.com) manually each week,
# or use a third-party service like Affilimate.
#
# This script creates a placeholder structure from the CSV if you drop it in.

CSV_PATH = "state/amazon_earnings.csv"
DAYS = $DAYS

if not os.path.exists(CSV_PATH):
    # Create empty structure so Analytics Agent can still run
    result = {
        "fetched": datetime.today().strftime("%Y-%m-%d"),
        "period_days": DAYS,
        "note": f"Drop your Amazon Associates earnings CSV at {CSV_PATH}",
        "total_clicks": 0,
        "total_orders": 0,
        "total_commission_aud": 0.0,
        "top_products": []
    }
    with open("$OUTPUT", "w") as f:
        json.dump(result, f, indent=2)
    print(f"AMAZON_EARNINGS: No CSV found at {CSV_PATH}. Placeholder created.")
    sys.exit(0)

import csv
from collections import defaultdict

products = defaultdict(lambda: {"clicks": 0, "orders": 0, "commission": 0.0})
total_clicks = 0
total_orders = 0
total_commission = 0.0

with open(CSV_PATH, newline="", encoding="utf-8-sig") as f:
    reader = csv.DictReader(f)
    for row in reader:
        asin = row.get("ASIN", "unknown")
        clicks = int(row.get("Clicks", 0))
        orders = int(row.get("Items Ordered", 0))
        commission = float(row.get("Revenue (AUD)", "0").replace(",","") or 0)

        products[asin]["name"] = row.get("Product Name", asin)
        products[asin]["clicks"] += clicks
        products[asin]["orders"] += orders
        products[asin]["commission"] += commission

        total_clicks += clicks
        total_orders += orders
        total_commission += commission

top_products = sorted(
    [{"asin": k, **v} for k, v in products.items()],
    key=lambda x: x["commission"],
    reverse=True
)[:10]

result = {
    "fetched": datetime.today().strftime("%Y-%m-%d"),
    "period_days": DAYS,
    "total_clicks": total_clicks,
    "total_orders": total_orders,
    "total_commission_aud": round(total_commission, 2),
    "top_products": top_products
}

with open("$OUTPUT", "w") as f:
    json.dump(result, f, indent=2)

print(f"AMAZON_EARNINGS: \${total_commission:.2f} AUD from {total_orders} orders, saved to $OUTPUT")
EOF
