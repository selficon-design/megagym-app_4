select t.gender, t.sub_category, t.name, t.is_published vis, t.sort_order so,
  string_agg(d.ord::text || '.' || i.ord::text || ':' || left(btrim(i.i->>'exercise'),30), ' // ' order by d.ord, i.ord) hits,
  (select string_agg(dd.ord::text || '.' || ii.ord::text || ':' || left(btrim(ii.i->>'exercise'),22), ' // ' order by dd.ord, ii.ord)
     from jsonb_array_elements(t.data->'days') with ordinality dd(d,ord), jsonb_array_elements(dd.d->'items') with ordinality ii(i,ord)
    where ii.i->>'exercise' ilike '%Leg Curl%') curls
from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(d,ord), jsonb_array_elements(d.d->'items') with ordinality i(i,ord)
where i.i->>'exercise' ilike '%Leg Extension%'
group by t.id, t.gender, t.sub_category, t.name, t.is_published, t.sort_order
order by t.gender, t.sub_category, t.sort_order
