select gender, coalesce(split_part(sub_category,' · ',1),'-') typ, is_published, count(*)
from public.template_programs where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' group by 1,2,3 order by 1,2,3;
