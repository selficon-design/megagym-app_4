-- Σημειωματάριο: νέα σημείωση «Για να θυμάμαι» για τα BEGINNER της καύσης λίπους.
insert into public.owner_notes (num, note_date, category, body)
select coalesce(max(num),0)+1, (now() at time zone 'Europe/Athens')::date, 'remember',
 'Καύση λίπους: τα προγράμματα BEGINNER δεν τα έχουμε πειράξει, γιατί κάνουν και για καύση λίπους και για αύξηση μυϊκού ιστού. Αυτό που πρέπει να κοιτάξουμε είναι σε τι θερμίδες θα δουλεύουν: συν ή πλην.'
from public.owner_notes
where not exists (select 1 from public.owner_notes where body like 'Καύση λίπους: τα προγράμματα BEGINNER δεν τα έχουμε πειράξει%');
