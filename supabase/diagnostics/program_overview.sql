select gender, top_category, sub_category,
  count(*) total,
  count(*) filter (where is_published) visible,
  string_agg(name || case when is_published then '' else ' (κρυφό)' end, ' // ' order by sort_order) programs
from public.template_programs
group by gender, top_category, sub_category
order by gender, top_category, sub_category
