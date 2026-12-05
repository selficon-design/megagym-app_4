select f.gender, left(f.sub_category,40) sub, f.name, f.data->>'next' nxt,
  (select x.top_category||' / '||x.sub_category||' / '||x.name from public.template_programs x where x.id::text=f.data->>'next') target
from public.template_programs f
where f.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and coalesce(f.data->>'next','')<>''
order by 1,2,f.sort_order
