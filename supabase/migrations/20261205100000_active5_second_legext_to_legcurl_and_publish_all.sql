-- 1) ACTIVE 5 (όλες οι κατηγορίες): είχε Leg Extension στη μέρα 2 και ξανά στη μέρα 4, χωρίς καθόλου Leg Curl.
--    Η δεύτερη (μέρα 4) γίνεται Leg Curl — άσκηση + εξοπλισμός από το Leg Curl του ACTIVE 4 της ίδιας κατηγορίας.
--    Σετ, επαναλήψεις, διαλείμματα, ρυθμός μένουν.
-- 2) Όλα τα έτοιμα προγράμματα ορατά (ήταν κρυφά: ΑΝΔΡΕΣ πάνω μέρος 1–23, ΓΥΝΑΙΚΕΣ όλο το σώμα PRO MAX 1–3).
do $$
declare t record; src jsonb; idx int; cnt int;
begin
  for t in select id, gender, top_category, sub_category, data from public.template_programs where name='ACTIVE 5' loop
    if not exists (select 1 from jsonb_array_elements(t.data#>'{days,1,items}') i where i->>'exercise' ilike '%Leg Extension%') then continue; end if;
    select count(*), min(o-1) into cnt, idx from jsonb_array_elements(t.data#>'{days,3,items}') with ordinality x(i,o) where i->>'exercise' ilike '%Leg Extension%';
    if cnt<>1 then continue; end if;
    select i into src from public.template_programs a, jsonb_array_elements(a.data->'days') d, jsonb_array_elements(d->'items') i
     where a.gender=t.gender and a.top_category=t.top_category and a.sub_category=t.sub_category and a.name='ACTIVE 4' and i->>'exercise' ilike '%Leg Curl%' limit 1;
    if src is null then
      select i into src from public.template_programs a, jsonb_array_elements(a.data->'days') d, jsonb_array_elements(d->'items') i
       where a.gender=t.gender and a.sub_category=t.sub_category and i->>'exercise' ilike '%Leg Curl%' order by a.sort_order limit 1;
    end if;
    if src is null then raise exception 'Δεν βρέθηκε Leg Curl για % / %', t.gender, t.sub_category; end if;
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'active5_second_legext_to_legcurl_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
    update public.template_programs
       set data = jsonb_set(data, array['days','3','items',idx::text], (data#>array['days','3','items',idx::text]) || jsonb_build_object('exercise', src->'exercise', 'groupLabel', src->'groupLabel', 'equipment', src->'equipment')),
           updated_at=now()
     where id=t.id;
  end loop;

  insert into public.template_programs_backup (template_id, reason, data)
  select id, 'publish_all_20261205', jsonb_build_object('is_published', is_published) from public.template_programs where not is_published;
  update public.template_programs set is_published=true, updated_at=now() where not is_published;
end $$;
