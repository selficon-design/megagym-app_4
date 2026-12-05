-- ΓΥΝΑΙΚΕΣ · ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ: ADVANCED 1 και 3 ακολουθούν το ACTIVE 1.
-- ADVANCED 3: στη μέρα 2 Hip Thrust αντί για Καθίσματα (έχει ήδη καθίσματα στη μέρα 6).
-- ΜΟΝΟ άσκηση, ομάδα, εξοπλισμός. Σετ, επαναλήψεις, διαλείμματα, ρυθμός ΔΕΝ αλλάζουν.
do $$
declare
  top constant text := 'ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ'; g constant text := 'ΓΥΝΑΙΚΕΣ';
  dst constant text := 'ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ';
  -- {μέρα στόχου, ομάδα στόχου, μέρα πηγής στο ACTIVE 1, πηγή: 'G:' ομάδα ή 'E:' άσκηση}
  base text[][] := array[['2','ABDOMINALS','2','G:ABDOMINALS'],['1','BICEPS','1','E:Απαγωγ%'],['2','TRICEPS','2','E:Καθίσματα%'],['3','BICEPS','3','G:ABDOMINALS'],['5','BICEPS','5','G:ABDOMINALS']];
  plan text[][];
  a1 jsonb; t record; d jsonb; src jsonb; it jsonb; p int; dayn int; sday int; key text; idx int; cnt int;
begin
  select data into a1 from public.template_programs where gender=g and top_category=top and sub_category=dst and name='ACTIVE 1';
  for t in select id, name, data from public.template_programs where gender=g and top_category=top and sub_category=dst and name in ('ADVANCED 1','ADVANCED 3') order by name loop
    plan := base;
    if t.name='ADVANCED 3' then plan[3][3] := '3'; plan[3][4] := 'E:Άρσεις γοφών%'; end if;
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'women_more_lower_active1_to_advanced1_3_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    for p in 1..array_length(plan,1) loop
      dayn := plan[p][1]::int; sday := plan[p][3]::int; key := plan[p][4];
      if key like 'G:%' then
        select count(*) into cnt from jsonb_array_elements(a1#>array['days',(sday-1)::text,'items']) i where i->>'groupLabel' ilike substr(key,3)||'%';
        select i into src from jsonb_array_elements(a1#>array['days',(sday-1)::text,'items']) i where i->>'groupLabel' ilike substr(key,3)||'%' limit 1;
      else
        select count(*) into cnt from jsonb_array_elements(a1#>array['days',(sday-1)::text,'items']) i where btrim(i->>'exercise') ilike substr(key,3);
        select i into src from jsonb_array_elements(a1#>array['days',(sday-1)::text,'items']) i where btrim(i->>'exercise') ilike substr(key,3) limit 1;
      end if;
      if cnt<>1 then raise exception 'ACTIVE 1 μέρα % (%): βρέθηκαν %', sday, key, cnt; end if;
      select count(*), min(o-1) into cnt, idx from jsonb_array_elements(d#>array['days',(dayn-1)::text,'items']) with ordinality x(i,o) where i->>'groupLabel' ilike plan[p][2]||'%';
      if cnt<>1 then raise exception '% μέρα %: βρέθηκαν % %', t.name, dayn, cnt, plan[p][2]; end if;
      it := (d#>array['days',(dayn-1)::text,'items',idx::text]) || jsonb_build_object('exercise', src->'exercise', 'groupLabel', src->'groupLabel', 'equipment', src->'equipment');
      d := jsonb_set(d, array['days',(dayn-1)::text,'items',idx::text], it);
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
