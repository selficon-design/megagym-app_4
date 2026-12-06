select a.name, count(*) total,
  count(*) filter (where a.i->>'exercise' is distinct from b.i->>'exercise') diff_ex,
  count(*) filter (where a.i->'equipment' is distinct from b.i->'equipment') diff_eq,
  count(*) filter (where a.i->>'tempo' is distinct from b.i->>'tempo') diff_tempo
from (select t.name, d.ord dn, i.ord io, i.i from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(dd,ord), jsonb_array_elements(d.dd->'items') with ordinality i(i,ord)
      where t.gender='ΓΥΝΑΙΚΕΣ' and t.top_category='ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ' and t.sub_category='ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ' and t.name like 'ACTIVE %' and coalesce(i.i->>'type','')<>'cardio') a
join (select t.name, d.ord dn, i.ord io, i.i from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(dd,ord), jsonb_array_elements(d.dd->'items') with ordinality i(i,ord)
      where t.gender='ΓΥΝΑΙΚΕΣ' and t.sub_category='ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ · ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ' and t.name like 'ACTIVE %' and coalesce(i.i->>'type','')<>'cardio') b
 on a.name=b.name and a.dn=b.dn and a.io=b.io
group by a.name order by a.name
