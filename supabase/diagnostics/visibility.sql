select gender, sub_category, count(*) total, count(*) filter (where is_published) vis,
  string_agg(name, ', ' order by sort_order) filter (where not is_published) hidden
from public.template_programs group by gender, sub_category order by 1,2
