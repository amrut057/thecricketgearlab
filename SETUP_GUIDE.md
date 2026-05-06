# Setup Guide — Cricket Gear Affiliate Site

Complete step-by-step guide to get your site and agent framework running
from scratch. Budget: ~$200 for infrastructure, rest held in reserve.

---

## Step 1 — Register a Domain (~$15/year)

1. Go to **Namecheap** (namecheap.com) or **Cloudflare Registrar** (cloudflare.com/registrar)
2. Search for a domain. Good options:
   - `cricketgearreviews.com.au`
   - `bestcricketgear.com.au`
   - `cricketequipmentguide.com`
3. Buy the `.com.au` if targeting Australia, `.com` for global
4. Keep the login details safe — you'll need DNS access

---

## Step 2 — Set Up Web Hosting (~$5–10/month)

Recommended: **SiteGround** or **Kinsta** (WordPress-optimised)

For SiteGround:
1. Go to siteground.com → WordPress Hosting → StartUp plan
2. Connect your domain during checkout
3. They'll install WordPress automatically — tick that option

For a cheaper option: **Hostinger** (~$3/month) also works fine for a new site.

---

## Step 3 — Configure WordPress

Once WordPress is installed, log in at `yourdomain.com/wp-admin`

### Install Required Plugins
Go to Plugins → Add New and install:

| Plugin | Purpose | Free? |
|--------|---------|-------|
| Yoast SEO | SEO meta, sitemaps, schema | Free tier fine |
| Super Page Cache | Page caching (speed) | Free |
| Astra Theme | Fast, lightweight theme | Free tier fine |
| TablePress | Product comparison tables | Free |
| Pretty Links | Clean affiliate link management | Free |
| Akismet | Spam protection | Free |

### Create Application Password (for API access)
This is how the Publisher Agent authenticates with WordPress:

1. Go to **Users → Your Profile**
2. Scroll to **Application Passwords**
3. Type a name: `ClaudeAgent`
4. Click **Add New Application Password**
5. **Copy the password immediately** — it only shows once
6. Format: `xxxx xxxx xxxx xxxx xxxx xxxx` (spaces included)
7. Paste into your `.env` file as `WP_APP_PASSWORD`

### Set Up Required Categories
Go to **Posts → Categories** and create:
- `reviews`
- `buying-guides`
- `comparisons`
- `beginners`

### Add Affiliate Disclosure Page
Go to **Pages → Add New**:
- Title: "Affiliate Disclosure"
- Content: "This site participates in the Amazon Associates Program. We earn commissions on qualifying purchases at no extra cost to you."
- Publish it and link it in your footer

---

## Step 4 — Amazon Associates

1. Go to **affiliate-program.amazon.com.au** (for Australia)
2. Sign up for an Associates account
3. Enter your website URL and describe your content (cricket gear reviews)
4. They'll review and approve within 1–3 days
5. Once approved, go to your profile to get your **Associate Tag** (e.g. `yourcricket-22`)
6. Paste the tag into `.env` as `AMAZON_ASSOCIATE_TAG`

**Important:** You need to make 3 qualifying sales within 180 days of approval or your account is closed. The agents will start driving content immediately, but you may want to manually share a couple of early articles to friends.

---

## Step 5 — Google Search Console

1. Go to **search.google.com/search-console**
2. Click **Add Property** → enter your domain
3. Verify ownership (use the HTML tag method — WordPress makes this easy with Yoast)
4. In Yoast SEO settings → paste the verification code
5. Submit your sitemap: `yourdomain.com/sitemap_index.xml`

### Create Service Account for API Access
1. Go to **console.cloud.google.com**
2. Create a new project: `cricket-affiliate`
3. Enable APIs: **Search Console API** and **Google Analytics Data API**
4. Go to IAM → Service Accounts → Create Service Account
5. Download the JSON key file → save as `config/google-service-account.json`
6. In Search Console → Settings → Users → add the service account email as a **Full** user

---

## Step 6 — Social Media Accounts

### Twitter/X
1. Create a new account: `@CricketGearHub` or similar
2. Go to **developer.twitter.com** → Create a new app
3. Under **Keys and Tokens**, generate all 4 credentials
4. Paste into `.env`

### Reddit
1. Create a Reddit account for the site
2. Go to **reddit.com/prefs/apps** → Create App → Script type
3. Copy Client ID and Secret into `.env`
4. **Important:** Don't post more than 1–2 times per day. Read each subreddit's rules before posting.

### Pinterest
1. Create a **business** Pinterest account
2. Go to **developers.pinterest.com** → Create App
3. Generate an access token with `boards:write` and `pins:write` scopes
4. Create a board called "Cricket Gear Reviews"
5. Paste token into `.env` as `PINTEREST_ACCESS_TOKEN`

---

## Step 7 — Install Claude Code

On your local machine or a Linux VPS:

```bash
# Requires Node.js 18+
node --version  # Should be 18+

# Install Claude Code globally
npm install -g @anthropic-ai/claude-code

# Verify install
claude --version
```

If you don't have Node.js:
```bash
# macOS
brew install node

# Ubuntu/Debian
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs
```

---

## Step 8 — Install Python Dependencies

The scripts use a few Python packages:

```bash
pip install tweepy praw google-auth google-auth-httplib2 google-api-python-client
```

---

## Step 9 — Install Node Dependencies

```bash
cd cricket-affiliate
npm init -y
npm install marked
```

---

## Step 10 — Configure Environment

```bash
# Copy example env file
cp .env.example .env

# Edit with your actual values
nano .env   # or open in any text editor
```

Fill in all the API keys gathered in steps above.

Then load them into your shell:
```bash
export $(cat .env | xargs)
```

Or add to your shell profile (`~/.bashrc` or `~/.zshrc`) so they persist.

---

## Step 11 — Create Directory Structure

```bash
mkdir -p content/drafts content/published state config scripts .claude/agents .claude/commands
chmod +x scripts/*.sh
```

---

## Step 12 — First Run

```bash
# Open the project in Claude Code
cd cricket-affiliate
claude

# You should see the queue status printed automatically
# Then kick off the pipeline:
/run-pipeline
```

On the first run, Claude will:
1. Run the Research Agent to find 5–10 keyword targets
2. Pick the best one and write a full article
3. Publish it to WordPress
4. Post to Twitter and Reddit
5. Report back with a summary

---

## Step 13 — Automate with Cron (Optional)

To run the pipeline automatically each day:

```bash
# Edit your crontab
crontab -e

# Run pipeline every weekday at 7AM
0 7 * * 1-5 cd /path/to/cricket-affiliate && claude --print "/run-pipeline" >> logs/cron.log 2>&1

# Run analytics every Sunday at 8PM
0 20 * * 0 cd /path/to/cricket-affiliate && claude --print "Run the analytics agent" >> logs/cron.log 2>&1
```

---

## Ongoing Monthly Costs

| Item | Cost (AUD) |
|------|-----------|
| Hosting | ~$10/mo |
| Domain renewal | ~$1.25/mo |
| Claude API (Haiku + Sonnet) | ~$15–30/mo |
| Ahrefs Lite (after trial) | ~$130/mo → pause after 3mo |
| Buffer social scheduling | ~$15/mo |
| **Total** | **~$45–75/mo** |

Your $1,000 budget covers 12+ months of running costs with reserve remaining.

---

## Troubleshooting

**WordPress API returns 401:**
→ Check your Application Password has no extra spaces
→ Make sure `WP_USERNAME` matches exactly (case sensitive)

**Reddit posts getting removed:**
→ Read the subreddit rules — many ban affiliate links
→ Post the article text without the link, offer URL in comments

**Google Search Console not showing data:**
→ New sites take 3–4 weeks to appear in Search Console
→ Make sure you submitted the sitemap

**Articles not ranking after 2 months:**
→ Check if the keyword is too competitive (run it through a free tool like Ubersuggest)
→ Add more internal links between your articles
→ Build a couple of backlinks by posting genuinely in cricket forums
