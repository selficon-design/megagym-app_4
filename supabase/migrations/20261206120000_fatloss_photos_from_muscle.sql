-- Καύση λίπους: ίδια φωτογραφία με το αντίστοιχο πρόγραμμα της αύξησης μυϊκού ιστού (ίδιο φύλο, ίδια κατηγορία σώματος, ίδιο όνομα).
-- Η εφαρμογή βάζει από πάνω την ετικέτα FAT BURNING / MUSCLE GAIN. Μόνο όπου δεν υπάρχει ήδη φωτογραφία.
update public.template_programs f
   set photo_url = m.photo_url, updated_at = now()
  from public.template_programs m
 where f.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and coalesce(f.photo_url,'')=''
   and m.top_category='ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ' and coalesce(m.photo_url,'')<>''
   and m.gender=f.gender and m.name=f.name
   and f.sub_category in ('ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ · '||m.sub_category, 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ · '||m.sub_category);
