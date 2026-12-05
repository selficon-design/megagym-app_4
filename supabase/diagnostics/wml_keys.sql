select t.name, k, count(*)
from public.template_programs t, jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i, jsonb_object_keys(i) k
where t.gender='ΓΥΝΑΙΚΕΣ' and t.sub_category like 'ΜΕ ΑΚΟΜΗ%' and (t.name like 'ADVANCED%' or t.name like 'PRO MAX%')
group by t.name, k order by t.name, k
