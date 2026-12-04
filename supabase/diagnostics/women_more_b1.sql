select b.name, b.is_published visible,
  (a.data - 'next' - 'topCategoryPhoto') = (b.data - 'next' - 'topCategoryPhoto') same_as_lower,
  (select u.name || ' / ' || u.sub_category from public.template_programs u where u.id::text = b.data->>'next') next_prog,
  (select count(*) from public.template_programs_backup k where k.template_id=b.id and k.reason='women_more_lower_beginner1_restore_20261204') backups
from public.template_programs b
join public.template_programs a on a.gender=b.gender and a.top_category=b.top_category and a.sub_category='ΜΕ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ' and a.name=b.name
where b.gender='ΓΥΝΑΙΚΕΣ' and b.sub_category='ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ' and b.name in ('BEGINNER 1','BEGINNER 2')
