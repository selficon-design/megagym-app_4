-- Καύση λίπους με βάρη (όλες οι κατηγορίες): σκάλα POWER → ADVANCED.
--   POWER 1–3:    5 σετ · until failure -2 / -1 / 0
--   ADVANCED 1–3: 6 σετ · until failure 0
--   Διάλειμμα και στα δύο: 60sec, εκτός από 8 έως 10 επαναλήψεις → 90sec.
-- Επαναλήψεις (και κοιλιακών), ασκήσεις, εξοπλισμός, ρυθμός δεν αλλάζουν.
do $$
declare t record; d jsonb; di int; ii int; it jsonb; s int; f int;
begin
  for t in select id, name, data from public.template_programs
            where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · %'
              and name in ('POWER 1','POWER 2','POWER 3','ADVANCED 1','ADVANCED 2','ADVANCED 3') loop
    s := case when t.name like 'POWER%' then 5 else 6 end;
    f := case t.name when 'POWER 1' then -2 when 'POWER 2' then -1 else 0 end;
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'fatloss_power_advanced_ladder_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    for di in 0..jsonb_array_length(d->'days')-1 loop
      for ii in 0..coalesce(jsonb_array_length(d#>array['days',di::text,'items']),0)-1 loop
        it := d#>array['days',di::text,'items',ii::text];
        if coalesce(it->>'type','muscle') <> 'cardio' then
          it := it || jsonb_build_object('set', s, 'failure', f, 'rest', case when it->>'rep'='8 έως 10' then '90sec' else '60sec' end);
          d := jsonb_set(d, array['days',di::text,'items',ii::text], it);
        end if;
      end loop;
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
