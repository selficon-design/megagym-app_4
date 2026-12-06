-- Βάρη+αερόβιο · Γυναίκες · ακόμη περισσότερη έμφαση · ACTIVE 1–5: όπως στο «με έμφαση» — η μέρα με γάμπες χάνει τις γάμπες
-- και ο διάδρομος εκείνης της μέρας πάει 30'. Τίποτα άλλο δεν αλλάζει.
do $$
declare t record; d jsonb; di int; items jsonb;
begin
  for t in select id, data from public.template_programs
            where gender='ΓΥΝΑΙΚΕΣ' and sub_category='ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ · ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ' and name like 'ACTIVE %' loop
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'combo_women_more_lower_active_no_calves_20261206', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    for di in 0..jsonb_array_length(d->'days')-1 loop
      items := coalesce(d#>array['days',di::text,'items'],'[]'::jsonb);
      if exists (select 1 from jsonb_array_elements(items) i where i->>'groupLabel' ilike 'CALVES%') then
        select coalesce(jsonb_agg(case when i->>'type'='cardio' then i || jsonb_build_object('minutes','30') else i end order by o),'[]'::jsonb) into items
          from jsonb_array_elements(items) with ordinality x(i,o) where coalesce(i->>'groupLabel','') not ilike 'CALVES%';
        d := jsonb_set(d, array['days',di::text,'items'], items);
      end if;
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
