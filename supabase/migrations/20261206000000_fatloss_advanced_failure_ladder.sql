-- Καύση λίπους με βάρη (όλες οι κατηγορίες): until failure ADVANCED 1 = -2, ADVANCED 2 = -1, ADVANCED 3 = 0.
-- Τίποτα άλλο δεν αλλάζει (6 σετ, κυκλικές επαναλήψεις, διάλειμμα 60''/90'').
do $$
declare t record; d jsonb; di int; ii int; f int;
begin
  for t in select id, name, data from public.template_programs
            where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · %' and name in ('ADVANCED 1','ADVANCED 2','ADVANCED 3') loop
    f := case t.name when 'ADVANCED 1' then -2 when 'ADVANCED 2' then -1 else 0 end;
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'fatloss_advanced_failure_ladder_20261206', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    for di in 0..jsonb_array_length(d->'days')-1 loop
      for ii in 0..coalesce(jsonb_array_length(d#>array['days',di::text,'items']),0)-1 loop
        if coalesce(d#>>array['days',di::text,'items',ii::text,'type'],'muscle') <> 'cardio' then
          d := jsonb_set(d, array['days',di::text,'items',ii::text,'failure'], to_jsonb(f));
        end if;
      end loop;
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
