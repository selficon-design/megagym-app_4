-- Σημειωματάριο ιδιοκτήτη: αριθμημένες σημειώσεις με ημερομηνία. Τις βλέπει/γράφει μόνο ο owner.
create table if not exists public.owner_notes (
  id          bigserial primary key,
  num         int not null unique,
  note_date   date not null default (now() at time zone 'Europe/Athens')::date,
  body        text not null,
  created_by  uuid default auth.uid() references auth.users(id) on delete set null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
alter table public.owner_notes enable row level security;
drop policy if exists "owner notes select" on public.owner_notes;
create policy "owner notes select" on public.owner_notes for select using (public.ai_is_owner());
drop policy if exists "owner notes insert" on public.owner_notes;
create policy "owner notes insert" on public.owner_notes for insert with check (public.ai_is_owner());
drop policy if exists "owner notes update" on public.owner_notes;
create policy "owner notes update" on public.owner_notes for update using (public.ai_is_owner()) with check (public.ai_is_owner());
drop policy if exists "owner notes delete" on public.owner_notes;
create policy "owner notes delete" on public.owner_notes for delete using (public.ai_is_owner());

insert into public.owner_notes (num, note_date, body) values
 (1, '2026-12-06', 'Καύση λίπους με βάρη: τα PRO 1, PRO 2 και PRO 3 έχουν μετατραπεί για καύση λίπους. Το until failure από 0 έγινε −1. Διάλειμμα 60'''', και 90'''' όπου οι επαναλήψεις είναι 8–10. Οι επαναλήψεις έμειναν όπως ήταν.
Εκκρεμεί: να διαφοροποιηθεί το ασκησιολόγιο τουλάχιστον στο PRO 2 και στο PRO 3.'),
 (2, '2026-12-06', 'Τα PRO 4, PRO 5, PRO 6 και όλα τα PRO MAX δεν τα χρησιμοποιούμε στην καύση λίπους. Δεν έχουν δημιουργηθεί ακόμη.')
on conflict (num) do nothing;
