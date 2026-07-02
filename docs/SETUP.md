# n8n expense tracker — setup guide

**Stack (all $0, no credit card):**
- n8n self-hosted via Docker, running on your own laptop
- ngrok free dev domain for a stable public URL (so Telegram can reach your laptop)
- Telegram Bot API — text or receipt photo entry
- Google Gemini Flash (free tier) — parses text messages and reads receipt photos
- Supabase — free Postgres database
- Google Sheets — quick-view copy of every expense

**Workflows included:**
1. `1-expense-logger.json` — Telegram in → Gemini parses (text or photo) → saved to Postgres + Sheets → confirmation reply
2. `2-weekly-summary.json` — every Monday 8am, spend-by-category summary for the last 7 days
3. `3-budget-alerts.json` — every day 9am, alerts if any category hits 80%+ of its monthly budget

**Important limitation:** this only works while your laptop is on, awake (not sleeping/lid closed), and connected to the internet. If it's off, incoming messages and scheduled reports won't fire until it's back on.

---

## Part A — Install Docker and run n8n locally

1. Install Docker Desktop from docker.com for your OS. On Windows this requires WSL2 — Docker's installer will prompt you to set it up if it's missing.
2. Create a folder for this project, e.g. `~/expense-tracker`, and inside it create `docker-compose.yml`:

```yaml
version: '3.8'
services:
  n8n:
    image: n8nio/n8n
    restart: unless-stopped
    ports:
      - "5678:5678"
    environment:
      - N8N_BASIC_AUTH_ACTIVE=true
      - N8N_BASIC_AUTH_USER=admin
      - N8N_BASIC_AUTH_PASSWORD=changeme123
      - GENERIC_TIMEZONE=UTC
      - WEBHOOK_URL=https://REPLACE-WITH-YOUR-NGROK-DOMAIN.ngrok-free.dev/
    volumes:
      - n8n_data:/home/node/.n8n
volumes:
  n8n_data:
```

   Change `N8N_BASIC_AUTH_PASSWORD` to something real. Leave `WEBHOOK_URL` as-is for now — you'll fill it in after Part B.

3. Start it:
   ```
   docker compose up -d
   ```
4. Open `http://localhost:5678` in your browser — you should see the n8n login screen (use the admin user/password from the compose file).

## Part B — Set up ngrok (public URL for your laptop)

1. Sign up free at ngrok.com — email only, no card.
2. Install the ngrok CLI (instructions shown right after signup, OS-specific).
3. Run the auth command it gives you, e.g.:
   ```
   ngrok config add-authtoken YOUR_TOKEN
   ```
4. In the ngrok dashboard, note your assigned **dev domain** — something like `abc123xyz.ngrok-free.dev`. This is yours permanently, no card needed, no timeout.
5. Start the tunnel, pointing at n8n's port:
   ```
   ngrok http --url=abc123xyz.ngrok-free.dev 5678
   ```
6. Go back to `docker-compose.yml` from Part A, set `WEBHOOK_URL` to `https://abc123xyz.ngrok-free.dev/` (your actual domain), then restart:
   ```
   docker compose down && docker compose up -d
   ```

Keep the `ngrok http ...` command running in a terminal alongside Docker whenever you want the bot to receive messages. Both need to be running: Docker (n8n) and ngrok (the tunnel).

## Part C — Create your Telegram bot

1. Message [@BotFather](https://t.me/BotFather) on Telegram.
2. Send `/newbot`, follow the prompts (name + username), copy the **bot token** it gives you.
3. In n8n (`localhost:5678`), go to **Credentials → New → Telegram API**, paste the token, save.
4. Send your new bot any message (e.g. "hi") so it has a chat with you — you'll need this chat later to grab your chat ID.

## Part D — Get a free Gemini API key

1. Go to Google AI Studio (aistudio.google.com), sign in with your Google account.
2. Click **Get API key → Create API key**. No card required for the free tier.
3. In n8n, go to **Credentials → New → Header Auth** (used for the Gemini HTTP Request nodes):
   - Name: `Gemini API key`
   - Header name: leave as default, the workflow passes the key via URL query param instead, so this credential just needs to exist — see note below.

   Actually simpler: since the workflow calls Gemini via URL query param (`?key=...`), open each Gemini HTTP Request node after importing and either (a) hardcode your key directly in the URL in place of `{{ $credentials.googleGeminiApi.apiKey }}`, or (b) create a **Header Auth** credential and store the key there, then reference it — hardcoding directly in the node is simplest for a personal project. I'll note this in Part F.

## Part E — Set up Supabase (free Postgres)

1. Sign up free at supabase.com — no card required for the free tier.
2. Create a new project (pick any name/region, set a database password — save it).
3. Once it's provisioned, go to **SQL Editor**, paste the contents of `schema.sql` from this folder, and run it. This creates the `expenses` and `budgets` tables and seeds example budget limits — edit those limits to match your real budget.
4. Go to **Project Settings → Database**, copy the connection info (host, port, database, user, password).
5. In n8n, go to **Credentials → New → Postgres**, fill in those details, save.

## Part F — Set up Google Sheets

1. Create a new Google Sheet. Rename the first tab to `Expenses`.
2. Add a header row: `Date | Amount | Currency | Category | Merchant | Description | User`
3. Copy the sheet ID from its URL (the long string between `/d/` and `/edit`).
4. In n8n, **Credentials → New → Google Sheets OAuth2**, connect your Google account.

## Part G — Import and wire up the workflows

For each of the 3 `.json` files: n8n → **Workflows → Import from File**.

For **1-expense-logger.json**:
- Open "Telegram Trigger", "Ask for text or photo", "Get photo file info", "Download photo", "Confirm reply" → set their credential to your Telegram API credential (Part C).
- Open "Parse text (Gemini)" and "Parse photo (Gemini vision)" → replace `{{ $credentials.googleGeminiApi.apiKey }}` in the URL with your actual Gemini key from Part D (simplest: paste it directly, e.g. `?key=AIzaSy...`).
- Open "Insert into Postgres (Supabase)" → set credential to your Supabase Postgres credential (Part E).
- Open "Append to sheet" → set credential to Google Sheets (Part F), and replace `REPLACE_WITH_SPREADSHEET_ID` with your sheet ID.
- Activate the workflow (toggle top-right).

For **2-weekly-summary.json** and **3-budget-alerts.json**:
- Open "Config" node in each → replace `REPLACE_WITH_YOUR_TELEGRAM_CHAT_ID` with your chat ID (see below).
- Set Postgres credential to Supabase, Telegram credential as before.
- Activate both.

**Getting your Telegram chat ID:** after sending your bot a message in Part C, open the Expense Logger workflow, click "Telegram Trigger" → "Listen for test event", send another message to your bot, and look at the incoming JSON for `message.chat.id`. That number is your chat ID.

## Part H — Test it

With Docker running and `ngrok http ...` running in a terminal, text your bot:

- `12.50 coffee at Starbucks`
- `paid 45 for groceries yesterday`
- or just send a photo of a receipt

You should get a confirmation reply within a few seconds, and see the row appear in both Supabase (Table Editor → expenses) and your Google Sheet.

## Notes

- **Categories**: edit the prompt text inside "Parse text (Gemini)" / "Parse photo (Gemini vision)" if you want different categories than `food, groceries, transport, entertainment, utilities, shopping, health, other` — keep the `budgets` table categories in sync.
- **Currency**: defaults to USD if not mentioned.
- **Daily routine**: each time you want the bot live, make sure both `docker compose up -d` (usually already running in the background) and `ngrok http --url=... 5678` are active. Consider setting ngrok to launch automatically at login (OS-specific — happy to help with this if you want it later).
- **Multi-user**: `telegram_user` and `telegram_chat_id` are stored per expense, so this scales to a shared household bot if needed later.
