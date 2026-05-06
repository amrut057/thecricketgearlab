#!/bin/bash
# post_reddit.sh — submits a text post to a subreddit via Reddit API

SUBREDDIT=""
TITLE=""
TEXT=""

while [[ "$#" -gt 0 ]]; do
  case $1 in
    --subreddit) SUBREDDIT="$2"; shift ;;
    --title) TITLE="$2"; shift ;;
    --text) TEXT="$2"; shift ;;
    *) echo "Unknown param: $1"; exit 1 ;;
  esac
  shift
done

if [ -z "$REDDIT_CLIENT_ID" ] || [ -z "$REDDIT_CLIENT_SECRET" ]; then
  echo "ERROR: Reddit credentials not set in environment"
  exit 1
fi

# Use Python praw (pip install praw)
python3 - <<EOF
import praw, os, sys

reddit = praw.Reddit(
    client_id=os.environ["REDDIT_CLIENT_ID"],
    client_secret=os.environ["REDDIT_CLIENT_SECRET"],
    username=os.environ["REDDIT_USERNAME"],
    password=os.environ["REDDIT_PASSWORD"],
    user_agent="CricketGearAffiliate/1.0"
)

try:
    subreddit = reddit.subreddit("$SUBREDDIT")
    submission = subreddit.submit(
        title="""$TITLE""",
        selftext="""$TEXT"""
    )
    print(f"REDDIT_POSTED: id={submission.id} url={submission.url}")
except Exception as e:
    print(f"REDDIT_FAILED: {e}")
    sys.exit(1)
EOF
