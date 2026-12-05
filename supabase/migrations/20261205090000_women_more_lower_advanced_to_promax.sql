-- ΓΥΝΑΙΚΕΣ · ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ:
-- PRO MAX N (12 μέρες) παίρνει τις ασκήσεις του ADVANCED N (6 μέρες) δύο φορές: μέρες 1–6 και 7–12.
-- Θέση προς θέση. ΜΟΝΟ άσκηση, ομάδα, εξοπλισμός· σετ, επαναλήψεις, διαλείμματα, ρυθμός, αποτυχία μένουν του PRO MAX.
do $$
declare
  top constant text := 'ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ'; g constant text := 'ΓΥΝΑΙΚΕΣ';
  dst constant text := 'ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ ΜΕΡΟΣ ΤΟΥ ΣΩΜΑΤΟΣ';
  n int; adv jsonb; t record; d jsonb; di int; si int; ii int; nt int; ns int; src jsonb; it jsonb;
begin
  for n in 1..3 loop
    select data into adv from public.template_programs where gender=g and top_category=top and sub_category=dst and name='ADVANCED '||n;
    select id, data into t from public.template_programs where gender=g and top_category=top and sub_category=dst and name='PRO MAX '||n;
    if adv is null or t.id is null then raise exception 'Λείπει ADVANCED/PRO MAX %', n; end if;
    if jsonb_array_length(adv->'days')<>6 or jsonb_array_length(t.data->'days')<>12 then raise exception 'Μέρες: ADVANCED % = %, PRO MAX % = %', n, jsonb_array_length(adv->'days'), n, jsonb_array_length(t.data->'days'); end if;
    insert into public.template_programs_backup (template_id, reason, data)
    select id, 'women_more_lower_advanced_to_promax_20261205', to_jsonb(x) from public.template_programs x where id=t.id;
    d := t.data;
    for di in 0..11 loop
      si := di % 6;
      nt := jsonb_array_length(d#>array['days',di::text,'items']);
      ns := jsonb_array_length(adv#>array['days',si::text,'items']);
      if nt<>ns then raise exception 'PRO MAX % μέρα % έχει % ασκήσεις, ADVANCED μέρα % έχει %', n, di+1, nt, si+1, ns; end if;
      for ii in 0..nt-1 loop
        src := adv#>array['days',si::text,'items',ii::text];
        if src->>'type'='cardio' or (d#>>array['days',di::text,'items',ii::text,'type'])='cardio' then raise exception 'Αερόβιο σε θέση % μέρας %', ii+1, di+1; end if;
        it := (d#>array['days',di::text,'items',ii::text]) || jsonb_build_object('exercise', src->'exercise', 'groupLabel', src->'groupLabel', 'equipment', src->'equipment');
        d := jsonb_set(d, array['days',di::text,'items',ii::text], it);
      end loop;
    end loop;
    update public.template_programs set data=d, updated_at=now() where id=t.id;
  end loop;
end $$;
