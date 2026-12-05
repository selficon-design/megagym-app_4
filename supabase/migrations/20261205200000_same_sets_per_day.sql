-- Κανόνας: μέσα στην ίδια μέρα όλες οι ασκήσεις έχουν τα ίδια σετ.
-- Όπου μία άσκηση διέφερε από τις υπόλοιπες της μέρας, παίρνει τα σετ της πλειοψηφίας.
-- Όλα τα προγράμματα (αύξηση μυϊκού ιστού + καύση λίπους). Μόνο σετ· τίποτα άλλο.
do $$
declare t record; d jsonb; di int; ii int; it jsonb; m text; ch boolean; total int := 0;
begin
  for t in select id, data from public.template_programs loop
    d := t.data; ch := false;
    for di in 0..coalesce(jsonb_array_length(d->'days'),0)-1 loop
      -- σετ της πλειοψηφίας (μόνο αν υπάρχει καθαρή πλειοψηφία)
      select rep into m from (
        select i->>'set' rep, count(*) c, rank() over (order by count(*) desc) rk
        from jsonb_array_elements(d#>array['days',di::text,'items']) i
        where coalesce(i->>'type','')<>'cardio' and coalesce(i->>'set','')<>''
        group by 1) q
       where rk=1 and (select count(*) from (select 1 from jsonb_array_elements(d#>array['days',di::text,'items']) i2
                        where coalesce(i2->>'type','')<>'cardio'
                        group by i2->>'set' having count(*)=q.c) z)=1;
      if m is null then continue; end if;
      for ii in 0..jsonb_array_length(d#>array['days',di::text,'items'])-1 loop
        it := d#>array['days',di::text,'items',ii::text];
        if coalesce(it->>'type','')<>'cardio' and coalesce(it->>'set','')<>'' and it->>'set'<>m then
          d := jsonb_set(d, array['days',di::text,'items',ii::text,'set'], to_jsonb(m::numeric)); ch := true; total := total+1;
        end if;
      end loop;
      m := null;
    end loop;
    if ch then
      insert into public.template_programs_backup (template_id, reason, data)
      select id, 'same_sets_per_day_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
      update public.template_programs set data=d, updated_at=now() where id=t.id;
    end if;
  end loop;
  raise notice 'Διορθώθηκαν % ασκήσεις', total;
end $$;

-- Καύση λίπους με βάρη (όλες οι κατηγορίες): until failure στα POWER: POWER 1 = -2, POWER 2 = -1, POWER 3 = 0.
do $$
declare t record; d jsonb; di int; ii int; f int;
begin
  for t in select id, name, data from public.template_programs
            where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · %' and name in ('POWER 1','POWER 2','POWER 3') loop
    f := case t.name when 'POWER 1' then -2 when 'POWER 2' then -1 else 0 end;
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'fatloss_power_failure_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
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
