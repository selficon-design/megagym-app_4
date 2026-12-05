-- Καύση λίπους με βάρη (όλες οι κατηγορίες, άνδρες + γυναίκες): ένταση ADVANCED 1–3.
--   ADVANCED 1: 10 έως 12 · until failure 0  · 60sec
--   ADVANCED 2: 13 έως 15 · until failure 0  · 60sec
--   ADVANCED 3: 8 έως 10  · until failure -1 · 90sec
-- Κοιλιακοί: οι επαναλήψεις ΔΕΝ αλλάζουν (μένουν 13–15)· παίρνουν μόνο until failure και διάλειμμα.
-- Αερόβιο, ασκήσεις, εξοπλισμός, σετ, ρυθμός δεν αλλάζουν.
do $$
declare t record; d jsonb; di int; ii int; it jsonb; r text; f int; rs text;
begin
  for t in select id, name, data from public.template_programs
            where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · %'
              and name in ('ADVANCED 1','ADVANCED 2','ADVANCED 3') loop
    case t.name
      when 'ADVANCED 1' then r:='10 έως 12'; f:=0;  rs:='60sec';
      when 'ADVANCED 2' then r:='13 έως 15'; f:=0;  rs:='60sec';
      when 'ADVANCED 3' then r:='8 έως 10';  f:=-1; rs:='90sec';
    end case;
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'fatloss_weights_advanced_intensity_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    for di in 0..jsonb_array_length(d->'days')-1 loop
      for ii in 0..coalesce(jsonb_array_length(d#>array['days',di::text,'items']),0)-1 loop
        it := d#>array['days',di::text,'items',ii::text];
        if coalesce(it->>'type','muscle') <> 'cardio' then
          if it->>'groupLabel' ilike 'ABDOMINALS%' then
            it := it || jsonb_build_object('failure', f, 'rest', rs);
          else
            it := it || jsonb_build_object('rep', r, 'failure', f, 'rest', rs);
          end if;
          d := jsonb_set(d, array['days',di::text,'items',ii::text], it);
        end if;
      end loop;
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
