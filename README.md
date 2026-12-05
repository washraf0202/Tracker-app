# Shared Finance Tracker (template)

A two-person spending tracker: **The Ledger** for day-to-day spending, and
**The Budget** for monthly income, bills, savings and a living-money pot.
No build step — it's plain HTML/CSS/JS backed by Supabase.

**This copy is already wired up to a live, working Supabase project** (its
own, separate from anyone else's data) and the default passcode is `0000`,
so it works immediately — no setup required to try it out. `schema.sql` is
included for reference, or in case you ever want to move it to a Supabase
project of your own instead.

## Make it yours (a few minutes, optional)

1. **Set your own passcode**: the default is `0000`. To change it, generate
   a new SHA-256 hash of your passcode and paste it over `PASSCODE_HASH` in
   **both** `index.html` and `budget.html`:
   ```bash
   printf 'yourpasscode' | sha256sum
   ```
2. **Rename the two people**: in `budget.html`, search for `Partner 1` and
   `Partner 2` and replace with your names (a handful of spots — option
   labels, the filter tabs, and the `PERSON_LABEL` object near the top of
   the script).
3. **Move to your own Supabase project** (optional, but recommended if this
   stops being a demo and becomes something you actually rely on — it's
   currently on a project someone else created and could remove): create
   your own project at [supabase.com](https://supabase.com), run
   `schema.sql` in its SQL editor, then swap `SUPABASE_URL` and
   `SUPABASE_ANON_KEY` near the top of both files' `<script>` tags for your
   project's own values (Project Settings → API).

## What's in here

- `index.html` — The Ledger: a day-by-day spending log.
- `budget.html` — The Budget: embedded inside The Ledger via a dropdown menu
  (tap the title top-left). Tracks main income per person, additional income,
  fixed bills (grouped by category, with due days), a monthly living-money
  pot with per-category budgets and spend tracking, and savings — plus a
  12-month "year ahead" projection and a donut chart breakdown.
- `schema.sql` — the two tables (`entries`, `budget_items`), their RLS
  policies, and realtime publication setup.

## Notes

- There's no real user accounts — the passcode is a simple shared gate
  (SHA-256 hash checked client-side, then remembered in `localStorage`).
  Don't put anything in here you wouldn't want someone with the URL and
  passcode to see.
- The budget categories (bills, living-money, savings) are a sensible
  starting set, but every "add" form has a "+ Add new category…" option, so
  you can add more as you need them — they'll show up automatically in
  their section and (for bills) in the donut chart.
- Opening a future month with no data yet copies forward from the most
  recent month that has data (so you don't have to re-enter recurring bills
  every month). Give a bill an "ends" month to stop it being copied forward
  past that point, or mark it "one-off" to never copy it forward at all.
