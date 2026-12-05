-- Καύση λίπους με βάρη και αερόβιο · BEGINNER: ο διάδρομος (υπήρχε ήδη από το πρωτότυπο) → BEGINNER 1 και 2: 25', BEGINNER 3: 30'.
do $$
declare t record; d jsonb; di int; ii int; mins text;
begin
  for t in select id, name, data from public.template_programs
            where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ · %' and name in ('BEGINNER 1','BEGINNER 2','BEGINNER 3') loop
    mins := case when t.name='BEGINNER 3' then '30' else '25' end;
    d := t.data;
    for di in 0..jsonb_array_length(d->'days')-1 loop
      for ii in 0..coalesce(jsonb_array_length(d#>array['days',di::text,'items']),0)-1 loop
        if d#>>array['days',di::text,'items',ii::text,'type']='cardio' and d#>>array['days',di::text,'items',ii::text,'equipment']='ΔΙΑΔΡΟΜΟΣ' then
          d := jsonb_set(d, array['days',di::text,'items',ii::text,'minutes'], to_jsonb(mins));
        end if;
      end loop;
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
