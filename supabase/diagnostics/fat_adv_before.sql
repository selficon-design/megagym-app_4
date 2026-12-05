select k.data->>'name' name, d.ord dn, string_agg(distinct (i->>'rep')||' / '||(i->>'failure')||' / '||(i->>'rest'), ' | ') filter (where i->>'groupLabel' not ilike 'ABDOM%') vals
from public.template_programs_backup k, jsonb_array_elements(k.data->'data'->'days') with ordinality d(dd,ord), jsonb_array_elements(d.dd->'items') i
where k.reason='fatloss_weights_advanced_intensity_20261205' and k.data->>'sub_category' like '%ΓΥΜΝΑΖΕΙ ΟΛΟ ΤΟ ΣΩΜΑ' and k.data->>'gender'='ΑΝΔΡΕΣ'
  and coalesce(i->>'type','')<>'cardio'
group by 1,2 order by 1,2
