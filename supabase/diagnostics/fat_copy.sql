select f.gender, f.sub_category, count(*) total, count(*) filter (where f.is_published) vis,
  count(*) filter (where (f.data - 'next') = (m.data - 'next' - 'topCategoryPhoto')) same_data,
  count(*) filter (where f.data ? 'next') with_next,
  count(*) filter (where f.data ? 'next' and exists (select 1 from public.template_programs x where x.id::text=f.data->>'next' and x.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ')) next_ok
from public.template_programs f
left join public.template_programs m on m.gender=f.gender and m.top_category='ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ' and 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · '||m.sub_category=f.sub_category and m.name=f.name
where f.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ'
group by 1,2 order by 1,2
