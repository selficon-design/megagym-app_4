-- ΓΥΝΑΙΚΕΣ · ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ · ACTIVE 2–5:
-- όπως στο ACTIVE 1: μέρα 2 κοιλιακοί → σε μηχάνημα, μέρα 5 κοιλιακοί → σε πάγκο (άσκηση + εξοπλισμός).
do $$
declare
  top constant text := 'ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ';
  g   constant text := 'ΓΥΝΑΙΚΕΣ';
  dst constant text := 'ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ';
  a1 jsonb; t record; d jsonb; src jsonb; it jsonb; dayn int; idx int; cnt int;
begin
  select data into a1 from public.template_programs where gender=g and top_category=top and sub_category=dst and name='ACTIVE 1';
  for t in select id, name, data from public.template_programs where gender=g and top_category=top and sub_category=dst and name in ('ACTIVE 2','ACTIVE 3','ACTIVE 4','ACTIVE 5') order by name loop
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'women_more_lower_active_abs_swap_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    foreach dayn in array array[2,5] loop
      select count(*) into cnt from jsonb_array_elements(a1#>array['days',(dayn-1)::text,'items']) i where i->>'groupLabel' ilike 'ABDOMINALS%';
      select i into src from jsonb_array_elements(a1#>array['days',(dayn-1)::text,'items']) i where i->>'groupLabel' ilike 'ABDOMINALS%' limit 1;
      if cnt <> 1 then raise exception 'ACTIVE 1 μέρα %: % κοιλιακοί', dayn, cnt; end if;
      if dayn=2 and src->>'exercise' not ilike '%μηχάνημα%' then raise exception 'ACTIVE 1 μέρα 2 δεν έχει κοιλιακούς σε μηχάνημα'; end if;
      if dayn=5 and src->>'exercise' not ilike '%πάγκο%' then raise exception 'ACTIVE 1 μέρα 5 δεν έχει κοιλιακούς σε πάγκο'; end if;
      select count(*), min(o-1) into cnt, idx from jsonb_array_elements(d#>array['days',(dayn-1)::text,'items']) with ordinality x(i,o) where i->>'groupLabel' ilike 'ABDOMINALS%';
      if cnt <> 1 then raise exception '% μέρα %: % κοιλιακοί', t.name, dayn, cnt; end if;
      it := (d#>array['days',(dayn-1)::text,'items',idx::text]) || jsonb_build_object('exercise', src->'exercise', 'groupLabel', src->'groupLabel', 'equipment', src->'equipment');
      d := jsonb_set(d, array['days',(dayn-1)::text,'items',idx::text], it);
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
