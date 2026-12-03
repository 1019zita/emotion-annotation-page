CREATE TABLE public.emotion_annotations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  clip_id text NOT NULL CHECK (btrim(clip_id) <> ''),
  annotator_id text NOT NULL CHECK (btrim(annotator_id) <> ''),
  emotions text[] NOT NULL DEFAULT '{}'::text[],
  primary_emotion text CHECK (
    primary_emotion IS NULL OR primary_emotion IN (
      'Happy', 'Sad', 'Anger', 'Fear', 'Disgust', 'Surprise', 'Contempt'
    )
  ),
  secondary_emotion text CHECK (
    secondary_emotion IS NULL OR secondary_emotion IN (
      'Happy', 'Sad', 'Anger', 'Fear', 'Disgust', 'Surprise', 'Contempt', 'Other'
    )
  ),
  special text CHECK (special IS NULL OR special IN ('Neutral', 'Other', 'CannotJudge')),
  other_text text,
  secondary_other_text text,
  cannot_judge_reason text,
  intensity smallint,
  valence smallint,
  arousal smallint,
  confidence text NOT NULL CHECK (confidence IN ('high', 'medium', 'low')),
  submitted_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT emotion_annotations_user_clip_unique UNIQUE (user_id, annotator_id, clip_id),
  CONSTRAINT emotion_annotations_primary_special_consistent
    CHECK ((special IS NULL) = (primary_emotion IS NOT NULL)),
  CONSTRAINT emotion_annotations_special_has_no_secondary
    CHECK (special IS NULL OR secondary_emotion IS NULL),
  CONSTRAINT emotion_annotations_distinct_emotions
    CHECK (primary_emotion IS NULL OR secondary_emotion IS DISTINCT FROM primary_emotion),
  CONSTRAINT emotion_annotations_special_text_required
    CHECK (special IS DISTINCT FROM 'Other' OR nullif(btrim(other_text), '') IS NOT NULL),
  CONSTRAINT emotion_annotations_secondary_other_text_required
    CHECK (secondary_emotion IS DISTINCT FROM 'Other' OR nullif(btrim(secondary_other_text), '') IS NOT NULL),
  CONSTRAINT emotion_annotations_cannot_judge_reason_required
    CHECK (special IS DISTINCT FROM 'CannotJudge' OR nullif(btrim(cannot_judge_reason), '') IS NOT NULL),
  CONSTRAINT emotion_annotations_intensity_valid
    CHECK (
      (
        (special IS NOT DISTINCT FROM 'Neutral' OR special IS NOT DISTINCT FROM 'CannotJudge')
        AND intensity IS NULL
      )
      OR (
        special IS DISTINCT FROM 'Neutral'
        AND special IS DISTINCT FROM 'CannotJudge'
        AND intensity IS NOT NULL
        AND intensity BETWEEN 1 AND 5
      )
    ),
  CONSTRAINT emotion_annotations_valence_arousal_valid
    CHECK (
      (
        special IS NOT DISTINCT FROM 'CannotJudge'
        AND valence IS NULL
        AND arousal IS NULL
      )
      OR (
        special IS DISTINCT FROM 'CannotJudge'
        AND valence IS NOT NULL
        AND valence BETWEEN 1 AND 9
        AND arousal IS NOT NULL
        AND arousal BETWEEN 1 AND 9
      )
    )
);

ALTER TABLE public.emotion_annotations ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.emotion_annotations FROM PUBLIC, anon, authenticated;
GRANT SELECT, INSERT, UPDATE ON TABLE public.emotion_annotations TO authenticated;

CREATE POLICY "anonymous users can read their emotion annotations"
  ON public.emotion_annotations
  FOR SELECT
  TO authenticated
  USING (
    user_id = (select auth.uid())
    AND (select auth.jwt() ->> 'is_anonymous') = 'true'
  );

CREATE POLICY "anonymous users can insert their emotion annotations"
  ON public.emotion_annotations
  FOR INSERT
  TO authenticated
  WITH CHECK (
    user_id = (select auth.uid())
    AND (select auth.jwt() ->> 'is_anonymous') = 'true'
  );

CREATE POLICY "anonymous users can update their emotion annotations"
  ON public.emotion_annotations
  FOR UPDATE
  TO authenticated
  USING (
    user_id = (select auth.uid())
    AND (select auth.jwt() ->> 'is_anonymous') = 'true'
  )
  WITH CHECK (
    user_id = (select auth.uid())
    AND (select auth.jwt() ->> 'is_anonymous') = 'true'
  );
