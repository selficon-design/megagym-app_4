-- Καύση λίπους με βάρη (όλες οι κατηγορίες): PRO 1–3 → until failure -1 και διάλειμμα 60sec (90sec στα 8 έως 10).
-- Επαναλήψεις, σετ, ασκήσεις, ρυθμός δεν αλλάζουν. PRO 4–6 και PRO MAX δεν αγγίζονται.
do $$
declare t record; d jsonb; di int; ii int; it jsonb;
begin
  for t in select id, data from public.template_programs
            where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · %' and name in ('PRO 1','PRO 2','PRO 3') loop
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'fatloss_pro1_3_failure_rest_20261206', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    for di in 0..jsonb_array_length(d->'days')-1 loop
      for ii in 0..coalesce(jsonb_array_length(d#>array['days',di::text,'items']),0)-1 loop
        it := d#>array['days',di::text,'items',ii::text];
        if coalesce(it->>'type','muscle') <> 'cardio' then
          d := jsonb_set(d, array['days',di::text,'items',ii::text], it || jsonb_build_object('failure', -1, 'rest', case when it->>'rep'='8 έως 10' then '90sec' else '60sec' end));
        end if;
      end loop;
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
