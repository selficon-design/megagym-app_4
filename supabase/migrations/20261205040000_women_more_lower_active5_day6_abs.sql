-- ΓΥΝΑΙΚΕΣ · ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ · ACTIVE 5 μέρα 6: κοιλιακοί σε μηχάνημα, όπως στο ACTIVE 4.
do $$
declare
  top constant text := 'ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ'; g constant text := 'ΓΥΝΑΙΚΕΣ';
  dst constant text := 'ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ';
  a4 jsonb; t record; src jsonb; idx int; cnt int;
begin
  select data into a4 from public.template_programs where gender=g and top_category=top and sub_category=dst and name='ACTIVE 4';
  select i into src from jsonb_array_elements(a4#>'{days,5,items}') i where i->>'groupLabel' ilike 'ABDOMINALS%' limit 1;
  if src is null or src->>'exercise' not ilike '%μηχάνημα%' then raise exception 'ACTIVE 4 μέρα 6 δεν έχει κοιλιακούς σε μηχάνημα'; end if;
  select id, data into t from public.template_programs where gender=g and top_category=top and sub_category=dst and name='ACTIVE 5';
  select count(*), min(o-1) into cnt, idx from jsonb_array_elements(t.data#>'{days,5,items}') with ordinality x(i,o) where i->>'groupLabel' ilike 'ABDOMINALS%';
  if cnt <> 1 then raise exception 'ACTIVE 5 μέρα 6: % κοιλιακοί', cnt; end if;
  insert into public.template_programs_backup (template_id, reason, data)
  select id, 'women_more_lower_active5_day6_abs_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
  update public.template_programs
     set data = jsonb_set(data, array['days','5','items',idx::text], (data#>array['days','5','items',idx::text]) || jsonb_build_object('exercise', src->'exercise', 'equipment', src->'equipment')),
         updated_at=now()
   where id=t.id;
end $$;
