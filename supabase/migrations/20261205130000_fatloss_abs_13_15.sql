-- Καύση λίπους (όλα τα προγράμματα, άνδρες + γυναίκες): οι κοιλιακοί πάντα 13 έως 15 επαναλήψεις.
-- Μόνο οι επαναλήψεις των κοιλιακών· τίποτα άλλο δεν αλλάζει.
do $$
declare t record; d jsonb; di int; ii int; it jsonb; ch boolean;
begin
  for t in select id, data from public.template_programs where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' loop
    d := t.data; ch := false;
    for di in 0..coalesce(jsonb_array_length(d->'days'),0)-1 loop
      for ii in 0..coalesce(jsonb_array_length(d#>array['days',di::text,'items']),0)-1 loop
        it := d#>array['days',di::text,'items',ii::text];
        if it->>'groupLabel' ilike 'ABDOMINALS%' and coalesce(it->>'rep','') <> '13 έως 15' then
          d := jsonb_set(d, array['days',di::text,'items',ii::text,'rep'], to_jsonb('13 έως 15'::text)); ch := true;
        end if;
      end loop;
    end loop;
    if ch then
      insert into public.template_programs_backup (template_id, reason, data)
      select id, 'fatloss_abs_13_15_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
      update public.template_programs set data=d, updated_at=now() where id=t.id;
    end if;
  end loop;
end $$;
