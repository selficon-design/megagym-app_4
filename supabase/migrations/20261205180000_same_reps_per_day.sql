-- Κανόνας: μέσα στην ίδια μέρα όλες οι ασκήσεις έχουν τις ίδιες επαναλήψεις, εκτός από τους κοιλιακούς.
-- Όπου μία άσκηση διέφερε από τις υπόλοιπες της μέρας, παίρνει τις επαναλήψεις της πλειοψηφίας.
-- Όλα τα προγράμματα (αύξηση μυϊκού ιστού + καύση λίπους). Μόνο επαναλήψεις· τίποτα άλλο.
do $$
declare t record; d jsonb; di int; ii int; it jsonb; m text; ch boolean; total int := 0;
begin
  for t in select id, data from public.template_programs loop
    d := t.data; ch := false;
    for di in 0..coalesce(jsonb_array_length(d->'days'),0)-1 loop
      -- επαναλήψεις της πλειοψηφίας (μόνο αν υπάρχει καθαρή πλειοψηφία)
      select rep into m from (
        select i->>'rep' rep, count(*) c, rank() over (order by count(*) desc) rk
        from jsonb_array_elements(d#>array['days',di::text,'items']) i
        where coalesce(i->>'type','')<>'cardio' and coalesce(i->>'groupLabel','') not ilike 'ABDOMINALS%' and coalesce(i->>'rep','')<>''
        group by 1) q
       where rk=1 and (select count(*) from (select 1 from jsonb_array_elements(d#>array['days',di::text,'items']) i2
                        where coalesce(i2->>'type','')<>'cardio' and coalesce(i2->>'groupLabel','') not ilike 'ABDOMINALS%'
                        group by i2->>'rep' having count(*)=q.c) z)=1;
      if m is null then continue; end if;
      for ii in 0..jsonb_array_length(d#>array['days',di::text,'items'])-1 loop
        it := d#>array['days',di::text,'items',ii::text];
        if coalesce(it->>'type','')<>'cardio' and coalesce(it->>'groupLabel','') not ilike 'ABDOMINALS%' and coalesce(it->>'rep','')<>'' and it->>'rep'<>m then
          d := jsonb_set(d, array['days',di::text,'items',ii::text,'rep'], to_jsonb(m)); ch := true; total := total+1;
        end if;
      end loop;
      m := null;
    end loop;
    if ch then
      insert into public.template_programs_backup (template_id, reason, data)
      select id, 'same_reps_per_day_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
      update public.template_programs set data=d, updated_at=now() where id=t.id;
    end if;
  end loop;
  raise notice 'Διορθώθηκαν % ασκήσεις', total;
end $$;
