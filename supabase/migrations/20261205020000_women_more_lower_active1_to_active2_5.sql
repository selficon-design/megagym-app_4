-- ΓΥΝΑΙΚΕΣ · ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ:
-- οι αλλαγές του ACTIVE 1 (μέρες 1–6) περνούν στα ACTIVE 2, 3, 4, 5:
--   μέρα 1 δικέφαλοι → Απαγωγοί, μέρα 2 τρικέφαλοι → Καθίσματα, μέρα 3 δικέφαλοι → Κοιλιακοί σε πάγκο,
--   μέρα 5 δικέφαλοι → Κοιλιακοί σε μηχάνημα.
-- Αλλάζει άσκηση, ομάδα, εξοπλισμός. Σετ/διάλειμμα/ρυθμός μένουν. Στους κοιλιακούς οι επαναλήψεις
-- παίρνουν τις επαναλήψεις κοιλιακών του ίδιου προγράμματος. Αντίγραφο ασφαλείας πρώτα.
do $$
declare
  top constant text := 'ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ';
  g   constant text := 'ΓΥΝΑΙΚΕΣ';
  dst constant text := 'ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ';
  a1 jsonb; t record; d jsonb; src jsonb; it jsonb; abs_rep jsonb;
  dayn int; oldg text; srcex text; idx int; cnt int;
  plan text[][] := array[['1','BICEPS','Απαγωγ%'],['2','TRICEPS','Καθίσματα%'],['3','BICEPS','Κοιλιακοί σε πάγκο%'],['5','BICEPS','Κοιλιακοί σε μηχάνημα%']];
  p int;
begin
  select data into a1 from public.template_programs where gender=g and top_category=top and sub_category=dst and name='ACTIVE 1';
  if a1 is null then raise exception 'Δεν βρέθηκε ACTIVE 1'; end if;

  for t in select id, name, data from public.template_programs where gender=g and top_category=top and sub_category=dst and name in ('ACTIVE 2','ACTIVE 3','ACTIVE 4','ACTIVE 5') order by name loop
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'women_more_lower_active1_to_active2_5_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    select i->'rep' into abs_rep from jsonb_array_elements(d->'days') dd, jsonb_array_elements(dd->'items') i
     where i->>'groupLabel' ilike 'ABDOMINALS%' limit 1;
    for p in 1..array_length(plan,1) loop
      dayn := plan[p][1]::int; oldg := plan[p][2]; srcex := plan[p][3];
      -- πηγή: η νέα άσκηση στη μέρα του ACTIVE 1
      select i into src from jsonb_array_elements(a1#>array['days',(dayn-1)::text,'items']) i where btrim(i->>'exercise') ilike srcex limit 1;
      if src is null then raise exception 'ACTIVE 1 μέρα %: δεν βρέθηκε %', dayn, srcex; end if;
      -- στόχος: η μοναδική άσκηση της ομάδας oldg στη μέρα
      select count(*), min(o-1) into cnt, idx from jsonb_array_elements(d#>array['days',(dayn-1)::text,'items']) with ordinality x(i,o) where i->>'groupLabel' ilike oldg||'%';
      if cnt <> 1 then raise exception '% μέρα %: βρέθηκαν % ασκήσεις %', t.name, dayn, cnt, oldg; end if;
      it := (d#>array['days',(dayn-1)::text,'items',idx::text])
            || jsonb_build_object('exercise', src->'exercise', 'groupLabel', src->'groupLabel', 'equipment', src->'equipment');
      if src->>'groupLabel' ilike 'ABDOMINALS%' and abs_rep is not null then it := it || jsonb_build_object('rep', abs_rep); end if;
      d := jsonb_set(d, array['days',(dayn-1)::text,'items',idx::text], it);
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
