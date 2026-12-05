-- Επαναφορά επαναλήψεων: στα ACTIVE 2–5 (ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ) οι κοιλιακοί των μερών 3 και 5
-- πήραν λάθος 13–15. Ξαναπαίρνουν τις επαναλήψεις που είχε η θέση (από το αντίγραφο ασφαλείας).
do $$
declare t record; bk jsonb; d jsonb; dayn int; idx int; cnt int;
begin
  for t in select p.id, p.name, p.data from public.template_programs p
            where p.gender='ΓΥΝΑΙΚΕΣ' and p.top_category='ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ' and p.sub_category='ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ'
              and p.name in ('ACTIVE 2','ACTIVE 3','ACTIVE 4','ACTIVE 5') loop
    select k.data->'data' into bk from public.template_programs_backup k where k.template_id=t.id and k.reason='women_more_lower_active1_to_active2_5_20261205' limit 1;
    if bk is null then raise exception '% : δεν βρέθηκε αντίγραφο', t.name; end if;
    d := t.data;
    foreach dayn in array array[3,5] loop
      select count(*), min(o-1) into cnt, idx from jsonb_array_elements(bk#>array['days',(dayn-1)::text,'items']) with ordinality x(i,o) where i->>'groupLabel' ilike 'BICEPS%';
      if cnt<>1 then raise exception '% μέρα %: αντίγραφο χωρίς δικέφαλους', t.name, dayn; end if;
      if (d#>>array['days',(dayn-1)::text,'items',idx::text,'groupLabel']) not ilike 'ABDOMINALS%' then raise exception '% μέρα %: η θέση δεν είναι κοιλιακοί', t.name, dayn; end if;
      d := jsonb_set(d, array['days',(dayn-1)::text,'items',idx::text,'rep'], bk#>array['days',(dayn-1)::text,'items',idx::text,'rep']);
    end loop;
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'women_more_lower_active_reps_restore_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
