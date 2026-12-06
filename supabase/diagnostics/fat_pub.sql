select gender, split_part(sub_category,' · ',1) kind, count(*) total, count(*) filter (where is_published) visible
from public.template_programs where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' group by 1,2 order by 1,2
