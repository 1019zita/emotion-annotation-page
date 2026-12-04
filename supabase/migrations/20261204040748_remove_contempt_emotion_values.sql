-- Keep existing Contempt annotations readable while blocking future writes with that label.
alter table public.emotion_annotations
  drop constraint if exists emotion_annotations_primary_emotion_check,
  drop constraint if exists emotion_annotations_secondary_emotion_check;

alter table public.emotion_annotations
  add constraint emotion_annotations_primary_emotion_supported
    check (primary_emotion is null or primary_emotion in ('Happy', 'Sad', 'Anger', 'Fear', 'Disgust', 'Surprise')) not valid,
  add constraint emotion_annotations_secondary_emotion_supported
    check (secondary_emotion is null or secondary_emotion in ('Happy', 'Sad', 'Anger', 'Fear', 'Disgust', 'Surprise', 'Other')) not valid,
  add constraint emotion_annotations_emotions_array_supported
    check (array_position(emotions, 'Contempt') is null) not valid;