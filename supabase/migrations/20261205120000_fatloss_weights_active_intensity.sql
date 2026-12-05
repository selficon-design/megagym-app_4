-- Καύση λίπους με βάρη (όλες οι κατηγορίες, άνδρες + γυναίκες): ένταση των ACTIVE 1–5 σε όλες τις ασκήσεις βαρών.
--   ACTIVE 1, 2: 10 έως 12 · until failure -2 · 60sec
--   ACTIVE 3:    13 έως 15 · until failure -2 · 60sec
--   ACTIVE 4:    8 έως 10  · until failure -2 · 90sec
--   ACTIVE 5:    10 έως 12 · until failure -1 · 60sec
-- Αερόβιο, ασκήσεις, εξοπλισμός, σετ, ρυθμός δεν αλλάζουν.
do $$
declare t record; d jsonb; di int; ii int; it jsonb; r text; f int; rs text;
begin
  for t in select id, name, data from public.template_programs
            where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · %'
              and name in ('ACTIVE 1','ACTIVE 2','ACTIVE 3','ACTIVE 4','ACTIVE 5') loop
    case t.name
      when 'ACTIVE 1' then r:='10 έως 12'; f:=-2; rs:='60sec';
      when 'ACTIVE 2' then r:='10 έως 12'; f:=-2; rs:='60sec';
      when 'ACTIVE 3' then r:='13 έως 15'; f:=-2; rs:='60sec';
      when 'ACTIVE 4' then r:='8 έως 10';  f:=-2; rs:='90sec';
      when 'ACTIVE 5' then r:='10 έως 12'; f:=-1; rs:='60sec';
    end case;
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'fatloss_weights_active_intensity_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    for di in 0..jsonb_array_length(d->'days')-1 loop
      for ii in 0..coalesce(jsonb_array_length(d#>array['days',di::text,'items']),0)-1 loop
        it := d#>array['days',di::text,'items',ii::text];
        if coalesce(it->>'type','muscle') <> 'cardio' then
          d := jsonb_set(d, array['days',di::text,'items',ii::text], it || jsonb_build_object('rep', r, 'failure', f, 'rest', rs));
        end if;
      end loop;
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
