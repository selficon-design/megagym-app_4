-- BEGINNER 1 (όλα τα προγράμματα: αύξηση μυϊκού ιστού + καύση λίπους): 3 σετ σε όλες τις ασκήσεις βαρών.
do $$
declare t record; d jsonb; di int; ii int;
begin
  for t in select id, data from public.template_programs where name='BEGINNER 1' loop
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'beginner1_three_sets_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    for di in 0..coalesce(jsonb_array_length(d->'days'),0)-1 loop
      for ii in 0..coalesce(jsonb_array_length(d#>array['days',di::text,'items']),0)-1 loop
        if coalesce(d#>>array['days',di::text,'items',ii::text,'type'],'muscle') <> 'cardio' then
          d := jsonb_set(d, array['days',di::text,'items',ii::text,'set'], to_jsonb(3));
        end if;
      end loop;
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
