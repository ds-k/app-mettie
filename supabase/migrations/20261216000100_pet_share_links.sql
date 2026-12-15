-- 수의사 공유 링크: 보호자가 앱에서 만든 링크로 웹 대시보드(mettie.app/dashboard/{token})를 연다.
-- 토큰은 추측할 수 없는 무작위 값(122비트)이고, 기본 30일 뒤 만료되며 보호자가 언제든 끊을 수 있다.
-- 웹은 로그인 없이 anon 키로 get_shared_pet_report(token)만 부른다. 테이블 자체는 anon에게 열지 않는다.

CREATE TABLE IF NOT EXISTS "public"."pet_share_links" (
    "id" uuid DEFAULT gen_random_uuid() NOT NULL PRIMARY KEY,
    "pet_id" uuid NOT NULL REFERENCES "public"."pets"("id") ON DELETE CASCADE,
    -- 하이픈 없는 UUID v4 (32자, 122비트 무작위)
    "token" text DEFAULT replace(gen_random_uuid()::text, '-', '') NOT NULL UNIQUE
        CHECK ("token" ~ '^[0-9a-f]{32}$'),
    -- 대시보드에 보여 줄 최근 기간
    "days" integer DEFAULT 14 NOT NULL CHECK ("days" IN (7, 14, 30)),
    "created_by" uuid DEFAULT auth.uid() REFERENCES "public"."users"("id") ON DELETE SET NULL,
    "created_at" timestamptz DEFAULT now() NOT NULL,
    "expires_at" timestamptz DEFAULT (now() + interval '30 days') NOT NULL,
    "revoked_at" timestamptz,
    "last_viewed_at" timestamptz,
    "view_count" integer DEFAULT 0 NOT NULL,
    CHECK ("expires_at" > "created_at" AND "expires_at" <= "created_at" + interval '90 days')
);

CREATE INDEX IF NOT EXISTS "pet_share_links_pet_idx"
    ON "public"."pet_share_links" ("pet_id", "created_at" DESC);

ALTER TABLE "public"."pet_share_links" ENABLE ROW LEVEL SECURITY;

-- 내가 속한 가족의 펫 링크만 보고 만들고 끊을 수 있다 (records와 같은 조건)
DROP POLICY IF EXISTS "Manage share links within family" ON "public"."pet_share_links";
CREATE POLICY "Manage share links within family" ON "public"."pet_share_links"
    TO "authenticated"
    USING ("pet_id" IN (
        SELECT p.id FROM public.pets p
        WHERE p.family_id IN (SELECT uf.family_id FROM public.user_families uf WHERE uf.user_id = auth.uid())))
    WITH CHECK ("pet_id" IN (
        SELECT p.id FROM public.pets p
        WHERE p.family_id IN (SELECT uf.family_id FROM public.user_families uf WHERE uf.user_id = auth.uid())));

REVOKE ALL ON TABLE "public"."pet_share_links" FROM anon;
GRANT SELECT, INSERT, DELETE ON TABLE "public"."pet_share_links" TO "authenticated";
-- 수정은 끊기(revoked_at)만 허용한다. 토큰·기간·조회수는 바꿀 수 없다
GRANT UPDATE ("revoked_at") ON TABLE "public"."pet_share_links" TO "authenticated";
GRANT ALL ON TABLE "public"."pet_share_links" TO "service_role";

-- 공유 대시보드 데이터. 유효한 링크면 펫의 관리 계획과 최근 기록을 돌려주고, 아니면 null.
-- 보호자 이름·가족·작성자·수의사 메모·사진은 내보내지 않는다.
CREATE OR REPLACE FUNCTION "public"."get_shared_pet_report"("p_token" text)
RETURNS jsonb
    LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
    AS $$
DECLARE
  l public.pet_share_links;
  p public.pets;
  since timestamptz;
BEGIN
  IF p_token IS NULL OR p_token !~ '^[0-9a-f]{32}$' THEN
    RETURN NULL;
  END IF;

  SELECT * INTO l FROM public.pet_share_links
  WHERE token = p_token AND revoked_at IS NULL AND expires_at > now();
  IF NOT FOUND THEN
    RETURN NULL;
  END IF;

  SELECT * INTO p FROM public.pets WHERE id = l.pet_id;
  IF NOT FOUND THEN
    RETURN NULL;
  END IF;

  UPDATE public.pet_share_links
  SET last_viewed_at = now(), view_count = view_count + 1
  WHERE id = l.id;

  -- 오늘 포함 최근 days일, 그리고 비교용 직전 같은 기간
  since := date_trunc('day', now()) - make_interval(days => l.days * 2 - 1);

  RETURN jsonb_build_object(
    'link', jsonb_build_object(
      'days', l.days,
      'created_at', l.created_at,
      'expires_at', l.expires_at
    ),
    'pet', jsonb_build_object(
      'name', p.name,
      'species', p.species,
      'breed', p.breed,
      'sex', p.sex,
      'is_neutered', p.is_neutered,
      'date_of_birth', p.date_of_birth,
      'diagnosis', p.diagnosis,
      'diagnosed_at', p.diagnosed_at,
      'conditions', p.conditions,
      'insulin_type', p.insulin_type,
      'insulin_unit_iu', p.insulin_unit_iu,
      'insulin_concentration', p.insulin_concentration,
      'syringe_type', p.syringe_type,
      'dosing_times', p.dosing_times,
      'target_glucose_min', p.target_glucose_min,
      'target_glucose_max', p.target_glucose_max,
      'hypo_threshold', p.hypo_threshold,
      'glucose_meter', p.glucose_meter,
      'weight_kg', p.weight_kg
    ),
    'records', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'recorded_at', r.recorded_at,
        'glucose_value', r.glucose_value,
        'glucose_type', r.glucose_type,
        'is_stress_flag', r.is_stress_flag,
        'insulin_dose', r.insulin_dose,
        'insulin_type', r.insulin_type,
        'injection_status', r.injection_status,
        'food_type', r.food_type,
        'food_amount_g', r.food_amount_g,
        'appetite', r.appetite,
        'weight_kg', r.weight_kg,
        'water_intake', r.water_intake,
        'urination', r.urination,
        'vomit_count', r.vomit_count,
        'stool_status', r.stool_status,
        'symptom_tags', r.symptom_tags,
        'notes', r.notes
      ) ORDER BY r.recorded_at)
      FROM public.records r
      WHERE r.pet_id = p.id AND r.recorded_at >= since AND r.recorded_at <= now()
    ), '[]'::jsonb)
  );
END;
$$;

REVOKE ALL ON FUNCTION "public"."get_shared_pet_report"(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION "public"."get_shared_pet_report"(text) TO anon, authenticated, service_role;
