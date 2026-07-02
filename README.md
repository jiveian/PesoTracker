# PesoTracker

A zero-cost, self-hosted expense tracker that turns Telegram into a personal finance assistant. Message a bot with a plain sentence or a photo of a receipt, and Google Gemini reads it, categorizes it, and logs it straight into a Postgres database. No app to open, no manual entry.

Built entirely on free tiers, self-hosted on a personal machine, with no credit card required anywhere in the stack.

## How it works

```text
User Input (Text / Receipt Photo)
        │
        ▼
Telegram Bot
        │
        ▼
ngrok Tunnel
        │
        ▼
Self-Hosted n8n (Docker)
        │
        ▼
Google Gemini (text parsing or vision OCR)
        │
        ▼
Expense Extraction + Categorization
        │
        ▼
Supabase (Postgres)
        │
        ▼
Confirmation Reply + Weekly Summaries + Budget Alerts (Telegram)
```

## What's in this repo

| Path | What it is |
|---|---|
| `workflows/1-expense-logger.json` | Core n8n workflow: Telegram in, text or photo, Gemini parsing, saved to Postgres, confirmation reply out |
| `workflows/2-weekly-summary.json` | Scheduled workflow, sends a spend-by-category summary every week |
| `workflows/3-budget-alerts.json` | Scheduled workflow, alerts when any category passes 80% of its monthly budget |
| `schema.sql` | Postgres schema for the `expenses` and `budgets` tables |
| `docs/SETUP.md` | Full step-by-step setup guide, from zero to a working bot |
| `docs/ROADMAP.md` | Phased build roadmap with time estimates |
| `docs/CATEGORY-SOP.md` | How to add or change expense categories without breaking anything |

## Stack

- [n8n](https://n8n.io) — self-hosted automation engine, running in Docker
- [Telegram Bot API](https://core.telegram.org/bots/api) — text and photo input
- [Google Gemini](https://ai.google.dev) — free-tier AI for parsing and receipt vision
- [Supabase](https://supabase.com) — free-tier Postgres database
- [ngrok](https://ngrok.com) — free static domain for public webhook access

## Security note

Every workflow JSON in this repo uses placeholder values (`REPLACE_ME`, `REPLACE_WITH_YOUR_...`) in place of real credentials, hostnames, and IDs. No API keys, database passwords, or personal identifiers are committed anywhere in this repo. Credentials are configured locally inside your own n8n instance after importing these workflows, following `docs/SETUP.md`.

## License

MIT — use it, fork it, adapt it.
