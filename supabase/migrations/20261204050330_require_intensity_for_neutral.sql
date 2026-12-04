alter table public.emotion_annotations
  drop constraint if exists emotion_annotations_intensity_valid;

alter table public.emotion_annotations
  add constraint emotion_annotations_intensity_valid
  check (
    (special is not distinct from 'CannotJudge' and intensity is null)
    or
    (special is distinct from 'CannotJudge' and intensity is not null and intensity between 1 and 5)
  );
