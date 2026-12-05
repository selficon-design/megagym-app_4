-- Σημειωματάριο: κατηγορία σημείωσης. pending = Εκκρεμότητα (πορτοκαλί), remember = Για να θυμάμαι (κίτρινο), thought = Σκέψη (πράσινο).
alter table public.owner_notes add column if not exists category text not null default 'remember';
alter table public.owner_notes drop constraint if exists owner_notes_category_chk;
alter table public.owner_notes add constraint owner_notes_category_chk check (category in ('pending','remember','thought'));
update public.owner_notes set category='pending' where num=1;
update public.owner_notes set category='remember' where num=2;
