-- Καύση λίπους με βάρη (όλες οι κατηγορίες): POWER 1–3, διάλειμμα με τον κανόνα της καύσης λίπους:
--   8 έως 10 επαναλήψεις → 90sec · όλα τα άλλα → 60sec. Τίποτα άλλο δεν αλλάζει.
do $$
declare t record; d jsonb; di int; ii int; it jsonb;
begin
  for t in select id, data from public.template_programs
            where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · %'
              and name in ('POWER 1','POWER 2','POWER 3') loop
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'fatloss_power_rest_rule_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    for di in 0..jsonb_array_length(d->'days')-1 loop
      for ii in 0..coalesce(jsonb_array_length(d#>array['days',di::text,'items']),0)-1 loop
        it := d#>array['days',di::text,'items',ii::text];
        if coalesce(it->>'type','muscle') <> 'cardio' then
          d := jsonb_set(d, array['days',di::text,'items',ii::text,'rest'], to_jsonb(case when it->>'rep'='8 έως 10' then '90sec' else '60sec' end));
        end if;
      end loop;
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
