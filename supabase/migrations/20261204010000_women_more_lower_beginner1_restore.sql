-- ΓΥΝΑΙΚΕΣ · ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ · BEGINNER 1:
-- ξανά αντίγραφο του BEGINNER 1 της «ΜΕ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ». Κρατά id, φωτογραφία, ορατότητα.
-- Τίποτα άλλο δεν αλλάζει. Αντίγραφο ασφαλείας πρώτα.
do $$
declare
  top constant text := 'ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ';
  g   constant text := 'ΓΥΝΑΙΚΕΣ';
  src constant text := 'ΜΕ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ';
  dst constant text := 'ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ';
  f public.template_programs; u public.template_programs; nxt text;
begin
  select * into f from public.template_programs where gender=g and top_category=top and sub_category=src and name='BEGINNER 1';
  select * into u from public.template_programs where gender=g and top_category=top and sub_category=dst and name='BEGINNER 1';
  if f.id is null or u.id is null then raise exception 'Δεν βρέθηκε το BEGINNER 1'; end if;

  insert into public.template_programs_backup (template_id, reason, data)
  values (u.id, 'women_more_lower_beginner1_restore_20261204', to_jsonb(u));

  -- «επόμενο» → στο αντίστοιχο πρόγραμμα της ίδιας κατηγορίας
  select u2.id::text into nxt from public.template_programs fn, public.template_programs u2
   where fn.id::text = f.data->>'next' and u2.gender=g and u2.top_category=top and u2.sub_category=dst and u2.name=fn.name;

  update public.template_programs
     set num_days=f.num_days, description=f.description, results=f.results, nutrition=f.nutrition, notes=f.notes,
         data = (case when (u.data ? 'topCategoryPhoto') then f.data || jsonb_build_object('topCategoryPhoto', u.data->'topCategoryPhoto') else f.data end)
                || case when nxt is not null then jsonb_build_object('next', nxt) else '{}'::jsonb end,
         updated_at=now()
   where id=u.id;
end $$;
