-- 건강 일정 (예방접종·구충·투약·진료): 반복 주기와 다음 예정일, 완료 이력.
-- 당뇨 여부와 상관없이 모든 펫이 쓴다. kind는 언어와 무관한 코드로 저장하고 표시 이름은 앱에서 바꾼다.

CREATE TABLE IF NOT EXISTS "public"."care_schedules" (
    "id" uuid DEFAULT gen_random_uuid() NOT NULL PRIMARY KEY,
    "pet_id" uuid NOT NULL REFERENCES "public"."pets"("id") ON DELETE CASCADE,
    "kind" text NOT NULL CHECK ("kind" IN ('vaccine', 'deworm', 'medication', 'checkup', 'custom')),
    "title" text NOT NULL CHECK (length(trim("title")) > 0),
    -- null이면 한 번만 하는 일정. 완료하면 active = false가 된다
    "interval_days" integer CHECK ("interval_days" > 0),
    "next_due_on" date NOT NULL,
    "notes" text,
    "active" boolean DEFAULT true NOT NULL,
    "created_by" uuid DEFAULT auth.uid() REFERENCES "public"."users"("id") ON DELETE SET NULL,
    "created_at" timestamptz DEFAULT now() NOT NULL,
    "updated_at" timestamptz DEFAULT now() NOT NULL
);

CREATE INDEX IF NOT EXISTS "care_schedules_pet_due_idx"
    ON "public"."care_schedules" ("pet_id", "next_due_on") WHERE "active";

CREATE TABLE IF NOT EXISTS "public"."care_logs" (
    "id" uuid DEFAULT gen_random_uuid() NOT NULL PRIMARY KEY,
    "pet_id" uuid NOT NULL REFERENCES "public"."pets"("id") ON DELETE CASCADE,
    -- 일정을 지워도 접종·구충 이력은 남긴다
    "schedule_id" uuid REFERENCES "public"."care_schedules"("id") ON DELETE SET NULL,
    "kind" text NOT NULL CHECK ("kind" IN ('vaccine', 'deworm', 'medication', 'checkup', 'custom')),
    "title" text NOT NULL,
    "done_on" date NOT NULL,
    "writer_id" uuid DEFAULT auth.uid() REFERENCES "public"."users"("id") ON DELETE SET NULL,
    "notes" text,
    "created_at" timestamptz DEFAULT now() NOT NULL
);

CREATE INDEX IF NOT EXISTS "care_logs_pet_done_idx"
    ON "public"."care_logs" ("pet_id", "done_on" DESC);

ALTER TABLE "public"."care_schedules" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."care_logs" ENABLE ROW LEVEL SECURITY;

-- records와 같은 조건: 내가 속한 가족의 펫만
DROP POLICY IF EXISTS "Manage care schedules within family" ON "public"."care_schedules";
CREATE POLICY "Manage care schedules within family" ON "public"."care_schedules"
    TO "authenticated"
    USING ("pet_id" IN (
        SELECT p.id FROM public.pets p
        WHERE p.family_id IN (SELECT uf.family_id FROM public.user_families uf WHERE uf.user_id = auth.uid())))
    WITH CHECK ("pet_id" IN (
        SELECT p.id FROM public.pets p
        WHERE p.family_id IN (SELECT uf.family_id FROM public.user_families uf WHERE uf.user_id = auth.uid())));

DROP POLICY IF EXISTS "Manage care logs within family" ON "public"."care_logs";
CREATE POLICY "Manage care logs within family" ON "public"."care_logs"
    TO "authenticated"
    USING ("pet_id" IN (
        SELECT p.id FROM public.pets p
        WHERE p.family_id IN (SELECT uf.family_id FROM public.user_families uf WHERE uf.user_id = auth.uid())))
    WITH CHECK ("pet_id" IN (
        SELECT p.id FROM public.pets p
        WHERE p.family_id IN (SELECT uf.family_id FROM public.user_families uf WHERE uf.user_id = auth.uid())));

GRANT ALL ON TABLE "public"."care_schedules" TO "authenticated", "service_role";
GRANT ALL ON TABLE "public"."care_logs" TO "authenticated", "service_role";

-- 완료 처리: 이력을 남기고 다음 예정일을 완료일 + 주기로 옮긴다. 호출자 권한(RLS)으로 실행한다.
CREATE OR REPLACE FUNCTION "public"."complete_care"("p_schedule_id" uuid, "p_done_on" date, "p_notes" text DEFAULT NULL)
RETURNS "public"."care_schedules"
    LANGUAGE plpgsql SECURITY INVOKER SET search_path = ''
    AS $$
DECLARE
  s public.care_schedules;
BEGIN
  SELECT * INTO s FROM public.care_schedules WHERE id = p_schedule_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'CARE_NOT_FOUND';
  END IF;

  INSERT INTO public.care_logs (pet_id, schedule_id, kind, title, done_on, notes)
  VALUES (s.pet_id, s.id, s.kind, s.title, p_done_on, p_notes);

  UPDATE public.care_schedules
  SET next_due_on = CASE WHEN s.interval_days IS NULL THEN next_due_on
                         ELSE p_done_on + s.interval_days END,
      active = s.interval_days IS NOT NULL,
      updated_at = now()
  WHERE id = s.id
  RETURNING * INTO s;

  RETURN s;
END;
$$;

REVOKE ALL ON FUNCTION "public"."complete_care"(uuid, date, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION "public"."complete_care"(uuid, date, text) TO authenticated;

-- 가족이 완료하면 다른 기기 홈에도 바로 반영되도록
ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."care_schedules";
ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."care_logs";
