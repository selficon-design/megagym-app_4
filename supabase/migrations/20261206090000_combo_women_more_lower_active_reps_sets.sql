-- Καύση λίπους με βάρη και αερόβιο · Γυναίκες · με ακόμη περισσότερη έμφαση στο κάτω μέρος · ACTIVE 1–5
-- (ασκήσεις/εξοπλισμός/ρυθμός ίδια με την αύξηση μυϊκού ιστού): επαναλήψεις 10–12 (κοιλιακοί 13–15), 4 σετ σε όλες τις ασκήσεις.
-- Διάλειμμα με τον κανόνα της καύσης λίπους (10–12 → 60sec). Until failure και διάδρομος δεν αλλάζουν.
do $$
declare t record; d jsonb; di int; ii int; it jsonb;
begin
  for t in select id, data from public.template_programs
            where gender='ΓΥΝΑΙΚΕΣ' and sub_category='ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ · ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ' and name like 'ACTIVE %' loop
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'combo_women_more_lower_active_reps_sets_20261206', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    for di in 0..jsonb_array_length(d->'days')-1 loop
      for ii in 0..coalesce(jsonb_array_length(d#>array['days',di::text,'items']),0)-1 loop
        it := d#>array['days',di::text,'items',ii::text];
        if coalesce(it->>'type','muscle') <> 'cardio' then
          it := it || jsonb_build_object('set', 4, 'rest', '60sec')
                   || case when coalesce(it->>'groupLabel','') ilike 'ABDOMINALS%' then jsonb_build_object('rep','13 έως 15') else jsonb_build_object('rep','10 έως 12') end;
          d := jsonb_set(d, array['days',di::text,'items',ii::text], it);
        end if;
      end loop;
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
