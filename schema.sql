-- Run this once in your Supabase project's SQL editor (Database > SQL Editor).
-- Creates the two tables this app needs, opens them up to the anon key
-- (the app has no real auth — the passcode lock is purely a client-side
-- gate), and adds both tables to the realtime publication so changes sync
-- live between devices.

create extension if not exists pgcrypto;

-- The Ledger: day-to-day spending
create table public.entries (
  id uuid primary key default gen_random_uuid(),
  date text not null,
  description text not null,
  amount numeric not null,
  category text,
  added_by text,
  created_at timestamptz not null default now()
);

alter table public.entries enable row level security;

create policy entries_select_anon on public.entries for select to anon using (true);
create policy entries_insert_anon on public.entries for insert to anon with check (true);
create policy entries_delete_anon on public.entries for delete to anon using (true);

-- The Budget: income, bills, savings & living money
create table public.budget_items (
  id uuid primary key default gen_random_uuid(),
  month text not null,              -- 'YYYY-MM'
  kind text not null,                -- 'income' | 'expense' | 'living' | 'saving'
  category text not null,
  person text not null,              -- 'a' | 'b' | 'joint'
  label text not null,
  amount numeric not null default 0,
  due_day smallint,
  done boolean not null default false,
  spent numeric not null default 0,
  end_month text,                    -- 'YYYY-MM', optional — last month this row applies to
  one_off boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.budget_items enable row level security;

create policy budget_select_anon on public.budget_items for select to anon using (true);
create policy budget_insert_anon on public.budget_items for insert to anon with check (true);
create policy budget_update_anon on public.budget_items for update to anon using (true) with check (true);
create policy budget_delete_anon on public.budget_items for delete to anon using (true);

-- Lets budget.html upsert "month, label, person" safely (e.g. when it
-- auto-fills a new month) without creating duplicate rows.
create unique index budget_items_month_label_person_key
  on public.budget_items (month, label, person);

-- Realtime sync, so both of you see changes live.
alter publication supabase_realtime add table public.entries;
alter publication supabase_realtime add table public.budget_items;
