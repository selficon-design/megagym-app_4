-- Καύση λίπους με βάρη και αερόβιο: αντίγραφα των ACTIVE 1–5 από την «Καύση λίπους με βάρη» (ίδια κατηγορία σώματος), κρυφά.
--   Διάδρομος 25' κάθε μέρα (όπου υπάρχει ήδη αλλάζουν τα λεπτά, όπου λείπει μπαίνει στο τέλος της μέρας).
--   Γυναίκες · με έμφαση στο κάτω μέρος: η μέρα με γάμπες χάνει τις γάμπες και ο διάδρομος εκείνης της μέρας πάει 30'.
do $$
declare t record; d jsonb; di int; ii int; items jsonb; has_c boolean; has_calves boolean; mins text; cardio jsonb; newitems jsonb;
begin
  insert into public.template_programs
    (id, gender, top_category, sub_category, name, num_days, description, results, nutrition, notes, data, is_published, sort_order, created_at, updated_at)
  select gen_random_uuid(), f.gender, 'ΚΑΥΣΗΣ ΛΙΠΟΥΣ', replace(f.sub_category, 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · ', 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ · '), f.name, f.num_days,
         f.description, f.results, f.nutrition, f.notes, f.data || jsonb_build_object('next','auto'), false, f.sort_order, now(), now()
  from public.template_programs f
  where f.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and f.sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · %' and f.name in ('ACTIVE 1','ACTIVE 2','ACTIVE 3','ACTIVE 4','ACTIVE 5')
    and not exists (select 1 from public.template_programs u where u.gender=f.gender and u.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ'
                    and u.sub_category=replace(f.sub_category, 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · ', 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ · ') and u.name=f.name);

  for t in select id, gender, sub_category, data from public.template_programs
            where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ · %' and name like 'ACTIVE %' loop
    d := t.data;
    for di in 0..jsonb_array_length(d->'days')-1 loop
      items := coalesce(d#>array['days',di::text,'items'],'[]'::jsonb);
      has_calves := t.gender='ΓΥΝΑΙΚΕΣ' and t.sub_category='ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ · ΜΕ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ'
                    and exists (select 1 from jsonb_array_elements(items) i where i->>'groupLabel' ilike 'CALVES%');
      if has_calves then
        select coalesce(jsonb_agg(i order by o),'[]'::jsonb) into items from jsonb_array_elements(items) with ordinality x(i,o) where coalesce(i->>'groupLabel','') not ilike 'CALVES%';
      end if;
      mins := case when has_calves then '30' else '25' end;
      has_c := exists (select 1 from jsonb_array_elements(items) i where i->>'type'='cardio');
      if has_c then
        select jsonb_agg(case when i->>'type'='cardio' then i || jsonb_build_object('minutes', mins, 'equipment', 'ΔΙΑΔΡΟΜΟΣ') else i end order by o) into newitems
          from jsonb_array_elements(items) with ordinality x(i,o);
        items := newitems;
      else
        cardio := jsonb_build_object('type','cardio','equipment','ΔΙΑΔΡΟΜΟΣ','mode','steady','minutes',mins,'speedLow','3','speedLowMax','6',
                                     'speedHigh','','incline','0','intensity','','drillEveryMinutes','');
        items := items || jsonb_build_array(cardio);
      end if;
      d := jsonb_set(d, array['days',di::text,'items'], items);
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
