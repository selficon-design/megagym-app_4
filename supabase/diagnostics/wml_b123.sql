select case when t.sub_category like 'ΜΕ ΑΚΟΜΗ%' then 'MORE' else 'LOW' end sc, t.name, d.ord, i.ord io,
  i.i->>'groupLabel' grp, btrim(i.i->>'exercise') ex,
  case when jsonb_typeof(i.i->'equipment')='array' then (select string_agg(coalesce(btrim(q->>'name'),q#>>'{}'),' | ') from jsonb_array_elements(i.i->'equipment') q) else i.i->>'equipment' end eq,
  i.i->>'set' s, i.i->>'rep' r, i.i->>'rest' rest,
  (select string_agg(k, ',' order by k) from jsonb_object_keys(i.i) k) keys
from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(d,ord), jsonb_array_elements(d.d->'items') with ordinality i(i,ord)
where t.gender='ΓΥΝΑΙΚΕΣ' and t.top_category='ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ'
  and ((t.sub_category like 'ΜΕ ΑΚΟΜΗ%' and t.name in ('BEGINNER 1','BEGINNER 2','BEGINNER 3'))
    or (t.sub_category like 'ΜΕ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ%' and t.name='BEGINNER 1'))
order by 1, t.name, d.ord, i.ord
