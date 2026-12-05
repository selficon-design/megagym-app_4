-- ΓΥΝΑΙΚΕΣ · ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ: τα POWER 1–3 ακολουθούν το ACTIVE 1.
-- ΜΟΝΟ άσκηση, ομάδα, εξοπλισμός. Σετ, επαναλήψεις, διαλείμματα, ρυθμός ΔΕΝ αλλάζουν.
do $$
declare
  top constant text := 'ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ'; g constant text := 'ΓΥΝΑΙΚΕΣ';
  dst constant text := 'ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ';
  -- {μέρα, ομάδα-στόχος στο POWER, πώς βρίσκεται η πηγή στο ACTIVE 1: 'G:' ομάδα ή 'E:' άσκηση}
  plan text[][] := array[['2','ABDOMINALS','G:ABDOMINALS'],['1','BICEPS','E:Απαγωγ%'],['2','TRICEPS','E:Καθίσματα%'],['3','BICEPS','G:ABDOMINALS'],['5','BICEPS','G:ABDOMINALS']];
  a1 jsonb; t record; d jsonb; src jsonb; it jsonb; p int; dayn int; key text; idx int; cnt int;
begin
  select data into a1 from public.template_programs where gender=g and top_category=top and sub_category=dst and name='ACTIVE 1';
  for t in select id, name, data from public.template_programs where gender=g and top_category=top and sub_category=dst and name in ('POWER 1','POWER 2','POWER 3') order by name loop
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'women_more_lower_active1_to_power1_3_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    for p in 1..array_length(plan,1) loop
      dayn := plan[p][1]::int; key := plan[p][3];
      if key like 'G:%' then
        select count(*) into cnt from jsonb_array_elements(a1#>array['days',(dayn-1)::text,'items']) i where i->>'groupLabel' ilike substr(key,3)||'%';
        select i into src from jsonb_array_elements(a1#>array['days',(dayn-1)::text,'items']) i where i->>'groupLabel' ilike substr(key,3)||'%' limit 1;
      else
        select count(*) into cnt from jsonb_array_elements(a1#>array['days',(dayn-1)::text,'items']) i where btrim(i->>'exercise') ilike substr(key,3);
        select i into src from jsonb_array_elements(a1#>array['days',(dayn-1)::text,'items']) i where btrim(i->>'exercise') ilike substr(key,3) limit 1;
      end if;
      if cnt<>1 then raise exception 'ACTIVE 1 μέρα % (%): βρέθηκαν %', dayn, key, cnt; end if;
      select count(*), min(o-1) into cnt, idx from jsonb_array_elements(d#>array['days',(dayn-1)::text,'items']) with ordinality x(i,o) where i->>'groupLabel' ilike plan[p][2]||'%';
      if cnt<>1 then raise exception '% μέρα %: βρέθηκαν % %', t.name, dayn, cnt, plan[p][2]; end if;
      it := (d#>array['days',(dayn-1)::text,'items',idx::text]) || jsonb_build_object('exercise', src->'exercise', 'groupLabel', src->'groupLabel', 'equipment', src->'equipment');
      d := jsonb_set(d, array['days',(dayn-1)::text,'items',idx::text], it);
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
