select t.name, (i->>'groupLabel' ilike 'ABDOM%') abs, i->>'type' ty, i->>'rep' rep, i->>'set' st, i->>'failure' f, i->>'rest' rest, i->>'minutes' mins, count(*)
from public.template_programs t, jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i
where t.gender='ΓΥΝΑΙΚΕΣ' and t.sub_category='ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ · ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ' and t.name like 'ACTIVE %'
group by 1,2,3,4,5,6,7,8 order by 1,3,2
