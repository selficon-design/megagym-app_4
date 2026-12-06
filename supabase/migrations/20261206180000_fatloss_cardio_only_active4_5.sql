-- Καύση λίπους μόνο με αερόβιο: ACTIVE 4 και 5 (άνδρες + γυναίκες), 2 ημέρες, σταθερή ταχύτητα.
-- ACTIVE 4: μ.1 Διάδρομος 15 → Ελλειπτικό 15 → Διάδρομος 15 · μ.2 Ελλειπτικό 10 → Διάδρομος 20 → Ελλειπτικό 10 → Διάδρομος 20
-- ACTIVE 5: μ.1 Διάδρομος 20 → Ελλειπτικό 15 → Διάδρομος 20 · μ.2 Ελλειπτικό 15 → Διάδρομος 20 → Ελλειπτικό 15
do $$
declare r record; g text; days jsonb; src record; topph text;
begin
  for r in select * from (values
    ('ACTIVE 4', array['T15','E15','T15'], array['E10','T20','E10','T20']),
    ('ACTIVE 5', array['T20','E15','T20'], array['E15','T20','E15'])
  ) v(name, d1, d2) loop
    select jsonb_agg(jsonb_build_object('label', lbl, 'items', its) order by n) into days from (
      select n, lbl, (select jsonb_agg(
          case when left(x,1)='T' then
            jsonb_build_object('type','cardio','equipment','ΔΙΑΔΡΟΜΟΣ','mode','steady','minutes',substr(x,2),'speedLow','3','speedLowMax','6',
              'speedHigh','','speedHighMax','','incline','0','intensity','','drillEveryMinutes','','drillCount','')
          else
            jsonb_build_object('type','cardio','equipment','ΕΛΛΕΙΠΤΙΚΟ','mode','steady','minutes',substr(x,2),'speedLow','','speedLowMax','',
              'speedHigh','','speedHighMax','','incline','','intensity','','drillEveryMinutes','','drillCount','')
          end order by o) from unnest(arr) with ordinality u(x,o)) its
      from (values (1,'DAY ONE',r.d1),(2,'DAY TWO',r.d2)) dd(n,lbl,arr)
    ) q;

    foreach g in array array['ΑΝΔΡΕΣ','ΓΥΝΑΙΚΕΣ'] loop
      if exists (select 1 from public.template_programs where gender=g and top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ'
                 and sub_category='ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΑΕΡΟΒΙΟ' and name=r.name) then continue; end if;
      select photo_url, sort_order into src from public.template_programs
        where gender=g and top_category='ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ' and name=r.name and photo_url is not null
        order by sub_category limit 1;
      select top_category_photo_url into topph from public.template_programs
        where gender=g and top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and top_category_photo_url is not null limit 1;
      insert into public.template_programs
        (id, gender, top_category, top_category_photo_url, sub_category, name, photo_url, num_days, data, is_published, sort_order, created_at, updated_at)
      values (gen_random_uuid(), g, 'ΚΑΥΣΗΣ ΛΙΠΟΥΣ', topph, 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΑΕΡΟΒΙΟ', r.name, src.photo_url,
              2, jsonb_build_object('days', days, 'next', 'auto', 'dayDefaults', '{}'::jsonb),
              true, coalesce(src.sort_order, 0), now(), now());
    end loop;
  end loop;
end $$;
