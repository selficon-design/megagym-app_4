select t.gender, right(t.sub_category,34) sub, t.name, d.ord dn,
  string_agg(case when i.i->>'type'='cardio' then 'CARDIO '||(i.i->>'minutes')||'′' else left(i.i->>'groupLabel',6) end, ' | ' order by i.ord) items
from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(dd,ord), jsonb_array_elements(d.dd->'items') with ordinality i(i,ord)
where t.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and t.sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ · %' and t.name like 'ACTIVE %'

group by 1,2,3,4, t.sort_order order by 1,2,t.sort_order,4
