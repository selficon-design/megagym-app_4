-- Καύση λίπους με βάρη: αντίγραφα όλων των προγραμμάτων «Αύξηση μυϊκού ιστού» (άνδρες + γυναίκες, όλες οι υποκατηγορίες).
-- top_category = 'ΚΑΥΣΗΣ ΛΙΠΟΥΣ', sub_category = 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · <υποκατηγορία>'.
-- Ίδια ονόματα, μέρες, ασκήσεις, σετ, επαναλήψεις, διαλείμματα. Χωρίς φωτογραφίες. ΚΡΥΦΑ μέχρι να ετοιμαστούν.
-- Τα πρωτότυπα δεν αλλάζουν. Ό,τι υπάρχει ήδη στον προορισμό (ίδιο όνομα) δεν πειράζεται.
do $$
declare n int;
begin
  insert into public.template_programs
    (id, gender, top_category, sub_category, name, num_days, description, results, nutrition, notes, data, is_published, sort_order, created_at, updated_at)
  select gen_random_uuid(), f.gender, 'ΚΑΥΣΗΣ ΛΙΠΟΥΣ', 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · ' || f.sub_category, f.name, f.num_days,
         f.description, f.results, f.nutrition, f.notes, f.data - 'topCategoryPhoto', false, f.sort_order, now(), now()
  from public.template_programs f
  where f.top_category='ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ' and coalesce(f.sub_category,'')<>''
    and not exists (select 1 from public.template_programs u where u.gender=f.gender and u.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ'
                    and u.sub_category='ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · ' || f.sub_category and u.name=f.name);
  get diagnostics n = row_count;
  raise notice 'Νέα προγράμματα: %', n;

  -- «επόμενο» → στο αντίστοιχο πρόγραμμα της νέας κατηγορίας
  update public.template_programs u
     set data = jsonb_set(u.data, '{next}', to_jsonb(u2.id::text))
    from public.template_programs fnext, public.template_programs u2
   where u.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and u.sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · %'
     and fnext.id::text = u.data->>'next' and fnext.top_category='ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ'
     and u2.gender=u.gender and u2.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ'
     and u2.sub_category='ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · ' || fnext.sub_category and u2.name=fnext.name;
end $$;
