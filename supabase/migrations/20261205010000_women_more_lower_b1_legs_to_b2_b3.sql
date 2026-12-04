-- ΓΥΝΑΙΚΕΣ · ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ:
-- ό,τι άλλαξε στο BEGINNER 1 (μέρα 1: δικέφαλοι → Προσαγωγοί, μέρα 2: τρικέφαλοι → Απαγωγοί)
-- περνά και στα BEGINNER 2 και 3. Μόνο άσκηση, ομάδα και εξοπλισμός· σετ, επαναλήψεις, διάλειμμα, ρυθμός μένουν.
do $$
declare
  top constant text := 'ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ';
  g   constant text := 'ΓΥΝΑΙΚΕΣ';
  dst constant text := 'ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ';
  b1 jsonb; s1 jsonb; s2 jsonb; t record; it jsonb; d jsonb;
begin
  select data into b1 from public.template_programs where gender=g and top_category=top and sub_category=dst and name='BEGINNER 1';
  s1 := b1#>'{days,0,items,3}'; s2 := b1#>'{days,1,items,2}';
  if s1->>'exercise' not ilike 'Προσαγωγ%' or s2->>'exercise' not ilike 'Απαγωγ%' then raise exception 'Το BEGINNER 1 δεν έχει τις αναμενόμενες ασκήσεις'; end if;

  for t in select id, name, data from public.template_programs where gender=g and top_category=top and sub_category=dst and name in ('BEGINNER 2','BEGINNER 3') loop
    if (t.data#>>'{days,0,items,3,groupLabel}') not ilike 'BICEPS%' or (t.data#>>'{days,1,items,2,groupLabel}') not ilike 'TRICEPS%' then
      raise exception '% : δεν βρέθηκαν δικέφαλοι/τρικέφαλοι στις αναμενόμενες θέσεις', t.name;
    end if;
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'women_more_lower_b1_legs_to_b2_b3_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    it := (d#>'{days,0,items,3}') || jsonb_build_object('exercise', s1->'exercise', 'groupLabel', s1->'groupLabel', 'equipment', s1->'equipment');
    d := jsonb_set(d, '{days,0,items,3}', it);
    it := (d#>'{days,1,items,2}') || jsonb_build_object('exercise', s2->'exercise', 'groupLabel', s2->'groupLabel', 'equipment', s2->'equipment');
    d := jsonb_set(d, '{days,1,items,2}', it);
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
