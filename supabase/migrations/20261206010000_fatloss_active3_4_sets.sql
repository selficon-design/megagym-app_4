-- Καύση λίπους με βάρη (όλες οι κατηγορίες): ACTIVE 3 → 6 σετ, ACTIVE 4 → 5 σετ. Τίποτα άλλο.
do $$
declare t record; d jsonb; di int; ii int; s int;
begin
  for t in select id, name, data from public.template_programs
            where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · %' and name in ('ACTIVE 3','ACTIVE 4') loop
    s := case t.name when 'ACTIVE 3' then 6 else 5 end;
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'fatloss_active3_4_sets_20261206', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    for di in 0..jsonb_array_length(d->'days')-1 loop
      for ii in 0..coalesce(jsonb_array_length(d#>array['days',di::text,'items']),0)-1 loop
        if coalesce(d#>>array['days',di::text,'items',ii::text,'type'],'muscle') <> 'cardio' then
          d := jsonb_set(d, array['days',di::text,'items',ii::text,'set'], to_jsonb(s));
        end if;
      end loop;
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
