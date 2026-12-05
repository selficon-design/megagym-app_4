select t.top_category top, t.gender, right(t.sub_category,34) sub, d.ord dn, i.ord io, left(i.i->>'groupLabel',8) grp, left(btrim(i.i->>'exercise'),28) ex, i.i->>'rep' rep
from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(dd,ord), jsonb_array_elements(d.dd->'items') with ordinality i(i,ord)
where t.name in ('PRO 4','PRO 5','PRO 6') and d.ord=1 and coalesce(i.i->>'type','')<>'cardio'
order by 1,2,3,4,5
