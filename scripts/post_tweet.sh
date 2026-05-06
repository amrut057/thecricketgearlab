#!/bin/bash
# post_tweet.sh — posts a tweet via Twitter API v2

TEXT=""

while [[ "$#" -gt 0 ]]; do
  case $1 in
    --text) TEXT="$2"; shift ;;
    *) echo "Unknown param: $1"; exit 1 ;;
  esac
  shift
done

if [ -z "$TWITTER_API_KEY" ] || [ -z "$TWITTER_API_SECRET" ] || \
   [ -z "$TWITTER_ACCESS_TOKEN" ] || [ -z "$TWITTER_ACCESS_TOKEN_SECRET" ]; then
  echo "ERROR: Twitter API credentials not set in environment"
  exit 1
fi

# Use Python tweepy (pip install tweepy)
python3 - <<EOF
import tweepy, os, sys

client = tweepy.Client(
    consumer_key=os.environ["TWITTER_API_KEY"],
    consumer_secret=os.environ["TWITTER_API_SECRET"],
    access_token=os.environ["TWITTER_ACCESS_TOKEN"],
    access_token_secret=os.environ["TWITTER_ACCESS_TOKEN_SECRET"]
)

try:
    response = client.create_tweet(text="""$TEXT""")
    print(f"TWEET_POSTED: id={response.data['id']}")
except Exception as e:
    print(f"TWEET_FAILED: {e}")
    sys.exit(1)
EOF
