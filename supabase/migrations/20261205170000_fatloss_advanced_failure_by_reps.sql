-- Καύση λίπους με βάρη (όλες οι κατηγορίες): ADVANCED 1–3, until failure ανάλογα με τις επαναλήψεις:
--   8 έως 10 → -2 · 10 έως 12 και 13 έως 15 → -1. Τίποτα άλλο δεν αλλάζει.
do $$
declare t record; d jsonb; di int; ii int; it jsonb; f int;
begin
  for t in select id, data from public.template_programs
            where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · %'
              and name in ('ADVANCED 1','ADVANCED 2','ADVANCED 3') loop
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'fatloss_advanced_failure_by_reps_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    for di in 0..jsonb_array_length(d->'days')-1 loop
      for ii in 0..coalesce(jsonb_array_length(d#>array['days',di::text,'items']),0)-1 loop
        it := d#>array['days',di::text,'items',ii::text];
        if coalesce(it->>'type','muscle') <> 'cardio' then
          f := case it->>'rep' when '8 έως 10' then -2 when '10 έως 12' then -1 when '13 έως 15' then -1 else null end;
          if f is not null then d := jsonb_set(d, array['days',di::text,'items',ii::text,'failure'], to_jsonb(f)); end if;
        end if;
      end loop;
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
