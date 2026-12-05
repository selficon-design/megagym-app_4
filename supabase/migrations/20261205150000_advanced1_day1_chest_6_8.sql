-- ADVANCED 1 (αύξηση μυϊκού ιστού, όλες οι κατηγορίες): μέρα 1, πιέσεις στήθους 10–12 → 6–8, όπως οι υπόλοιπες ασκήσεις της μέρας.
do $$
declare t record; idx int; cnt int;
begin
  for t in select id, data from public.template_programs where top_category='ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ' and name='ADVANCED 1' loop
    select count(*), min(o-1) into cnt, idx from jsonb_array_elements(t.data#>'{days,0,items}') with ordinality x(i,o)
     where i->>'groupLabel' ilike 'CHEST%' and i->>'rep'='10 έως 12';
    if cnt<>1 then continue; end if;
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'advanced1_day1_chest_6_8_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
    update public.template_programs set data = jsonb_set(data, array['days','0','items',idx::text,'rep'], to_jsonb('6 έως 8'::text)), updated_at=now() where id=t.id;
  end loop;
end $$;
