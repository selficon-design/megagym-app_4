select t.gender, right(t.sub_category,20) sub, t.name, d.ord dn, i.ord io, jsonb_array_length(d.dd->'items') n, i.i::text
from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(dd,ord), jsonb_array_elements(d.dd->'items') with ordinality i(i,ord)
where t.top_category='ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ' and i.i->>'type'='cardio' and t.name in ('ACTIVE 1','ACTIVE 2') and t.gender='ΑΝΔΡΕΣ' and t.sub_category='ΓΥΜΝΑΖΕΙ ΟΛΟ ΤΟ ΣΩΜΑ'
order by 3,4,5 limit 12
