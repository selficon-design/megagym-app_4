-- Όλα τα προγράμματα καύσης λίπους ορατά στους πελάτες (για έλεγχο στο κινητό ως πελάτης).
insert into public.template_programs_backup (template_id, reason, data)
select id, 'publish_fatloss_20261206', jsonb_build_object('is_published', is_published) from public.template_programs where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and not is_published;
update public.template_programs set is_published=true, updated_at=now() where top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and not is_published;
