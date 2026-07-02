# SOP: Adding or changing an expense category

Two places must always stay in sync. Skipping either one causes silent bugs (AI never assigns it, or budget alerts never track it).

| Place | What it controls | Where |
|---|---|---|
| Gemini prompts | Which categories the AI is *allowed* to choose from | n8n → Expense Logger workflow → "Parse text (Gemini)" and "Parse photo (Gemini vision)" nodes |
| `budgets` table | What monthly limit applies to a category, for alerts | Supabase → Table Editor → `budgets` |

---

## To add a new category (e.g. "subscriptions")

**Step 1 — Add it to both Gemini nodes**

1. In n8n, open the **Expense Tracker - Logger** workflow
2. Open **"Parse text (Gemini)"**
3. Find this line in the JSON body:
   ```
   category (one of: food, groceries, transport, entertainment, utilities, shopping, health, other)
   ```
4. Add your new category to that list:
   ```
   category (one of: food, groceries, transport, entertainment, utilities, shopping, health, subscriptions, other)
   ```
5. Repeat the exact same edit in **"Parse photo (Gemini vision)"**
6. Save both nodes, save the workflow, click **Publish**

**Step 2 — Add it to the budgets table**

1. Go to Supabase → **Table Editor** → `budgets`
2. Click to add a new row
3. Fill in: `category` = `subscriptions` (must match spelling/lowercase exactly from Step 1), `monthly_limit` = your real limit
4. Saves automatically

**Step 3 — Test**

Text your bot something that should land in the new category (e.g. "199 Netflix subscription") and confirm it categorizes correctly.

---

## To remove a category

1. Remove it from both Gemini node prompt lists (same two nodes as above), save, publish
2. Delete the row from `budgets` in Supabase
3. Existing past expenses already logged under that category stay as-is — nothing retroactively changes

## To rename a category

Treat it as delete-old + add-new (Steps above) — plus optionally run one update in Supabase's SQL Editor to relabel old rows:
```sql
UPDATE expenses SET category = 'new_name' WHERE category = 'old_name';
```

---

## Quick rule of thumb

**Any time you touch categories, ask: "Did I update the Gemini prompt AND the budgets table?"** If you only did one, something will quietly stop working — either the AI never uses the category, or budget alerts don't track it.
