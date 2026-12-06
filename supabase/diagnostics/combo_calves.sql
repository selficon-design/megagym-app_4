select right(t.sub_category,48) sub, t.name, d.ord dn,
  string_agg(case when i->>'type'='cardio' then 'ΔΙΑΔΡΟΜΟΣ '||(i->>'minutes')||'′' else left(i->>'groupLabel',7) end, ' | ') items
from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(dd,ord), jsonb_array_elements(d.dd->'items') i
where t.gender='ΓΥΝΑΙΚΕΣ' and t.sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ · ΜΕ %ΚΑΤΩ%' and t.name like 'ACTIVE %' and d.ord=5
group by 1,2,3 order by 2,1
