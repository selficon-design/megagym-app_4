-- Καύση λίπους με βάρη (όλες οι κατηγορίες): ADVANCED 1–3 με κυκλικές επαναλήψεις.
--   μέρες 1–2: 8 έως 10 · μέρες 3–4: 10 έως 12 · μέρες 5–6: 13 έως 15
-- Κοιλιακοί: δεν αλλάζουν (13–15). Until failure, διάλειμμα, ασκήσεις, σετ, ρυθμός μένουν.
do $$
declare t record; d jsonb; di int; ii int; it jsonb; r text;
begin
  for t in select id, data from public.template_programs
            where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · %'
              and name in ('ADVANCED 1','ADVANCED 2','ADVANCED 3') loop
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'fatloss_advanced_cyclic_reps_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    for di in 0..jsonb_array_length(d->'days')-1 loop
      r := (array['8 έως 10','10 έως 12','13 έως 15'])[((di/2) % 3) + 1];
      for ii in 0..coalesce(jsonb_array_length(d#>array['days',di::text,'items']),0)-1 loop
        it := d#>array['days',di::text,'items',ii::text];
        if coalesce(it->>'type','muscle') <> 'cardio' and coalesce(it->>'groupLabel','') not ilike 'ABDOMINALS%' then
          d := jsonb_set(d, array['days',di::text,'items',ii::text,'rep'], to_jsonb(r));
        end if;
      end loop;
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
