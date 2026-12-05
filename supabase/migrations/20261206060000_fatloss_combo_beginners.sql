-- Καύση λίπους με βάρη και αερόβιο: νέες ενδιάμεσες κατηγορίες (όπως στην αύξηση μυϊκού ιστού).
-- Αντίγραφα των BEGINNER 1–3 από την αύξηση μυϊκού ιστού (άνδρες + γυναίκες, όλες οι υποκατηγορίες),
-- κρυφά, χωρίς φωτογραφίες, και στο τέλος κάθε μέρας διάδρομος: BEGINNER 1 και 2 → 25', BEGINNER 3 → 30'.
do $$
declare t record; d jsonb; di int; mins text; cardio jsonb;
begin
  insert into public.template_programs
    (id, gender, top_category, sub_category, name, num_days, description, results, nutrition, notes, data, is_published, sort_order, created_at, updated_at)
  select gen_random_uuid(), f.gender, 'ΚΑΥΣΗΣ ΛΙΠΟΥΣ', 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ · ' || f.sub_category, f.name, f.num_days,
         f.description, f.results, f.nutrition, f.notes, (f.data - 'topCategoryPhoto') || jsonb_build_object('next','auto'), false, f.sort_order, now(), now()
  from public.template_programs f
  where f.top_category='ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ' and coalesce(f.sub_category,'')<>'' and f.name in ('BEGINNER 1','BEGINNER 2','BEGINNER 3')
    and not exists (select 1 from public.template_programs u where u.gender=f.gender and u.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ'
                    and u.sub_category='ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ · ' || f.sub_category and u.name=f.name);

  for t in select id, name, data from public.template_programs
            where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ · %' and name in ('BEGINNER 1','BEGINNER 2','BEGINNER 3') loop
    mins := case when t.name='BEGINNER 3' then '30' else '25' end;
    cardio := jsonb_build_object('type','cardio','equipment','ΔΙΑΔΡΟΜΟΣ','mode','steady','minutes',mins,'speedLow','3','speedLowMax','6',
                                 'speedHigh','','incline','0','intensity','','drillEveryMinutes','');
    d := t.data;
    for di in 0..jsonb_array_length(d->'days')-1 loop
      if not exists (select 1 from jsonb_array_elements(d#>array['days',di::text,'items']) i where i->>'type'='cardio') then
        d := jsonb_set(d, array['days',di::text,'items'], coalesce(d#>array['days',di::text,'items'],'[]'::jsonb) || jsonb_build_array(cardio));
      end if;
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;

end $$;
