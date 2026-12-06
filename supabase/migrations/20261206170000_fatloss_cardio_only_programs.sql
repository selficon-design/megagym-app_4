-- Καύση λίπους μόνο με αερόβιο: νέα προγράμματα, ίδια για άνδρες και γυναίκες.
-- Μόνο διάδρομος → 1 ημέρα. Ελλειπτικό + διάδρομος → 2 ημέρες (1η: ελλειπτικό πριν, 2η: ελλειπτικό μετά).
-- DRILL με πλήθος (drillCount), μοιρασμένα ίσα στη διάρκεια. Φωτογραφίες και σειρά από τα αντίστοιχα της αύξησης μυϊκού ιστού.
do $$
declare
  r record; g text; tr jsonb; el jsonb; days jsonb; src record; topph text;
begin
  for r in select * from (values
    ('BEGINNER 1', 0, 30, 0), ('BEGINNER 2', 0, 40, 0), ('BEGINNER 3', 0, 50, 0),
    ('ACTIVE 1', 10, 30, 0), ('ACTIVE 2', 10, 40, 0), ('ACTIVE 3', 10, 50, 0),
    ('POWER 1', 0, 50, 3), ('POWER 2', 0, 50, 4), ('POWER 3', 0, 60, 4),
    ('ADVANCED 1', 0, 60, 5), ('ADVANCED 2', 0, 60, 6), ('ADVANCED 3', 0, 60, 7),
    ('PRO 1', 10, 50, 5), ('PRO 2', 10, 50, 6), ('PRO 3', 0, 60, 6),
    ('PRO 4', 0, 60, 8), ('PRO 5', 0, 60, 10), ('PRO 6', 0, 60, 11),
    ('PRO MAX 1', 10, 60, 8), ('PRO MAX 2', 15, 60, 10), ('PRO MAX 3', 15, 60, 11)
  ) v(name, ell, tmin, drills) loop
    tr := jsonb_build_object('type','cardio','equipment','ΔΙΑΔΡΟΜΟΣ',
            'mode', case when r.drills>0 then 'drill' else 'steady' end,
            'minutes', r.tmin::text, 'speedLow','3','speedLowMax','6',
            'speedHigh', case when r.drills>0 then '6' else '' end,
            'speedHighMax', case when r.drills>0 then '8' else '' end,
            'incline','0','intensity','',
            'drillEveryMinutes','', 'drillCount', case when r.drills>0 then r.drills::text else '' end);
    if r.ell > 0 then
      el := jsonb_build_object('type','cardio','equipment','ΕΛΛΕΙΠΤΙΚΟ','mode','steady','minutes', r.ell::text,
              'speedLow','','speedLowMax','','speedHigh','','speedHighMax','','incline','','intensity','','drillEveryMinutes','','drillCount','');
      days := jsonb_build_array(
        jsonb_build_object('label','DAY ONE','items', jsonb_build_array(el, tr)),
        jsonb_build_object('label','DAY TWO','items', jsonb_build_array(tr, el)));
    else
      days := jsonb_build_array(jsonb_build_object('label','DAY ONE','items', jsonb_build_array(tr)));
    end if;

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
              jsonb_array_length(days), jsonb_build_object('days', days, 'next', 'auto', 'dayDefaults', '{}'::jsonb),
              true, coalesce(src.sort_order, 0), now(), now());
    end loop;
  end loop;
end $$;
