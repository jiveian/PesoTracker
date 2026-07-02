# Development roadmap — n8n expense tracker

Phases are ordered by dependency, not importance — each phase unlocks the next. Time estimates assume no prior Docker/n8n experience.

---

## Phase 0 — Accounts (no dependencies, do anytime, ~15 min)

These don't require n8n to exist yet, so you can knock them out in parallel or ahead of time.

- [ ] Sign up for ngrok (email only, no card)
- [ ] Create Telegram bot via @BotFather, save the bot token
- [ ] Create Google AI Studio account, generate a free Gemini API key
- [ ] Sign up for Supabase, create a project, save the DB password
- [ ] Create the Google Sheet with the `Expenses` tab + header row

**Output:** 4 credentials in hand (Telegram token, Gemini key, Supabase DB password, Sheet ID) before touching Docker.

---

## Phase 1 — Local n8n running (~15 min)

- [ ] Install Docker Desktop
- [ ] Write `docker-compose.yml`
- [ ] `docker compose up -d`
- [ ] Confirm `localhost:5678` loads the n8n login screen

**Blocker check:** if this doesn't work, nothing else can proceed — troubleshoot Docker before moving on.

---

## Phase 2 — Public connectivity (~10 min)

- [ ] Install ngrok CLI, run `ngrok config add-authtoken`
- [ ] Note your assigned dev domain
- [ ] Start tunnel: `ngrok http --url=yourdomain.ngrok-free.dev 5678`
- [ ] Set `WEBHOOK_URL` in `docker-compose.yml` to that domain, restart n8n

**Output:** n8n is now reachable from the internet — Telegram will be able to deliver messages.

---

## Phase 3 — Database + spreadsheet ready (~10 min)

- [ ] Run `schema.sql` in Supabase's SQL Editor
- [ ] Edit the seeded `budgets` table rows to match your real monthly limits
- [ ] Confirm `expenses` and `budgets` tables exist in Table Editor

**Output:** storage layer ready before workflows try to write to it.

---

## Phase 4 — Credentials inside n8n (~10 min)

Inside the n8n editor (`localhost:5678` → Credentials):

- [ ] Telegram API credential (bot token from Phase 0)
- [ ] Postgres credential (Supabase connection details from Phase 0)
- [ ] Google Sheets OAuth2 credential (connect your Google account)
- [ ] Gemini key — no dedicated node type needed; you'll paste it directly into two HTTP Request nodes in Phase 5

---

## Phase 5 — Import and wire the 3 workflows (~15 min)

- [ ] Import `1-expense-logger.json` → assign Telegram / Postgres / Sheets credentials → paste Gemini key into both Gemini HTTP nodes → replace spreadsheet ID → activate
- [ ] Grab your Telegram chat ID (send bot a message, inspect trigger data)
- [ ] Import `2-weekly-summary.json` → set chat ID + credentials → activate
- [ ] Import `3-budget-alerts.json` → set chat ID + credentials → activate

**Output:** all 3 workflows live and listening.

---

## Phase 6 — End-to-end test (~10 min)

- [ ] Text the bot a plain expense (e.g. `12.50 coffee`)
- [ ] Send a photo of a real receipt
- [ ] Confirm both produce a confirmation reply
- [ ] Check the row appears in Supabase **and** Google Sheets
- [ ] Manually trigger the weekly summary and budget alert workflows once (via "Execute workflow" button) to confirm they run without waiting for the schedule

**This is the real milestone** — once this phase passes, the system works end to end.

---

## Phase 7 — Make it durable (~10 min, optional but recommended)

- [ ] Set Docker Desktop to launch at login
- [ ] Set ngrok to launch at login and auto-run the tunnel command (OS-specific — ask if you want this scripted)
- [ ] Do a real restart of your laptop and confirm the bot still responds afterward without manual steps

---

## Phase 8 — Nice-to-haves (later, optional)

Not required for v1, worth considering once the core loop feels solid:

- [ ] Edit/delete command (e.g. reply "undo" to remove the last logged expense)
- [ ] Monthly (not just weekly) summary variant
- [ ] Per-category spending charts sent as an image
- [ ] Multi-currency conversion if you spend in more than one currency
- [ ] Shared/household mode using the existing `telegram_user` column to split reports per person

---

## At a glance

| Phase | What | ~Time |
|---|---|---|
| 0 | Create accounts | 15 min |
| 1 | Docker + n8n running | 15 min |
| 2 | ngrok public URL | 10 min |
| 3 | Supabase schema | 10 min |
| 4 | Credentials in n8n | 10 min |
| 5 | Import + wire workflows | 15 min |
| 6 | End-to-end test | 10 min |
| 7 | Durability (autostart) | 10 min |
| **Total to working v1** | | **~85 min** |
| 8 | Enhancements | ongoing |
