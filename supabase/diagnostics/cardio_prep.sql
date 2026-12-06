select t.gender, t.name, min(t.sort_order) so, max(t.sort_order) so2, count(*) n,
 count(*) filter (where t.photo_url is not null) photos,
 bool_or(t.top_category_photo_url is not null) topph,
 (select count(*) from public.template_programs c where c.sub_category='ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΑΕΡΟΒΙΟ') existing_cardio
from public.template_programs t where t.top_category='ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ'
group by 1,2 order by 1,3;
