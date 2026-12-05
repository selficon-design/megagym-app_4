select case when t.sub_category like 'ΜΕ ΑΚΟΜΗ%' then 'MORE' else 'LOW' end sc, t.name, to_char(t.updated_at,'MM-DD HH24:MI') upd, d.ord, i.ord io,
  left(i.i->>'groupLabel',8) grp, btrim(i.i->>'exercise') ex,
  case when jsonb_typeof(i.i->'equipment')='array' then (select string_agg(coalesce(btrim(q->>'name'),q#>>'{}'),' | ') from jsonb_array_elements(i.i->'equipment') q) else i.i->>'equipment' end eq,
  i.i->>'set' s, i.i->>'rep' r, i.i->>'rest' rest, i.i->>'type' ty
from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(d,ord), jsonb_array_elements(d.d->'items') with ordinality i(i,ord)
where t.gender='ΓΥΝΑΙΚΕΣ' and t.top_category='ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ' and (t.name like 'ACTIVE%' or t.name like 'POWER%' or t.name like 'ADVANCED%' or t.name like 'PRO %' or t.name like 'PRO MAX%')
  and (t.sub_category like 'ΜΕ ΑΚΟΜΗ%' or t.sub_category like 'ΜΕ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ%')
order by 1, t.name, d.ord, i.ord
