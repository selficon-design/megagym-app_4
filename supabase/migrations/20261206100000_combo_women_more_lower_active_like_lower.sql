-- Βάρη+αερόβιο · Γυναίκες · ακόμη περισσότερη έμφαση · ACTIVE 1–5: επιστροφή στον ίδιο τρόπο με το «με έμφαση στο κάτω μέρος»
-- (ένταση της καύσης λίπους με βάρη). Αναιρείται η αλλαγή 10–12 / 4 σετ, από το αντίγραφο ασφαλείας.
do $$
declare t record; bk jsonb;
begin
  for t in select id from public.template_programs
            where gender='ΓΥΝΑΙΚΕΣ' and sub_category='ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ · ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ' and name like 'ACTIVE %' loop
    select k.data->'data' into bk from public.template_programs_backup k
     where k.template_id=t.id and k.reason='combo_women_more_lower_active_reps_sets_20261206' order by k.backed_up_at desc limit 1;
    if bk is null then raise exception 'Δεν βρέθηκε αντίγραφο για %', t.id; end if;
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'combo_women_more_lower_active_like_lower_20261206', to_jsonb(x) from public.template_programs x where id=t.id;
    update public.template_programs set data=bk, updated_at=now() where id=t.id;
  end loop;
end $$;
