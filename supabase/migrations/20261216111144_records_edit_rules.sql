-- 기록 수정 화면을 열면서 records의 쓰기 규칙을 다듬는다.
--
-- 1) 새 기록의 작성자는 저장하는 본인이어야 한다 (지금은 같은 가족 펫이기만 하면 writer_id를 아무나로 넣을 수 있다).
-- 2) 고칠 때 작성자·펫·생성 시각은 바꿀 수 없다 (트리거로 원래 값을 지킨다).
-- 3) 수정·삭제는 지금처럼 같은 가족이면 누구나 할 수 있다 (함께 돌보며 서로의 실수를 고칠 수 있게).
-- 4) 값 범위: 오타로 들어간 혈당·용량·체중을 막는다. 이미 있는 행은 검사하지 않도록 NOT VALID로 건다.
--
-- 다시 실행해도 같은 결과가 되도록 만들었다 (운영에는 2026-12-16 MCP로 먼저 적용).

-- 1·3) FOR ALL 정책을 명령별로 나눈다. 읽기는 "View records within family"가 그대로 맡는다.
DROP POLICY IF EXISTS "Manage records within family" ON "public"."records";

DROP POLICY IF EXISTS "Add own records within family" ON "public"."records";
CREATE POLICY "Add own records within family" ON "public"."records"
  FOR INSERT TO "authenticated"
  WITH CHECK (
    "writer_id" = (SELECT "auth"."uid"())
    AND "pet_id" IN (
      SELECT "pets"."id" FROM "public"."pets"
      WHERE "pets"."family_id" IN (
        SELECT "user_families"."family_id" FROM "public"."user_families"
        WHERE "user_families"."user_id" = (SELECT "auth"."uid"())
      )
    )
  );

DROP POLICY IF EXISTS "Edit records within family" ON "public"."records";
CREATE POLICY "Edit records within family" ON "public"."records"
  FOR UPDATE TO "authenticated"
  USING (
    "pet_id" IN (
      SELECT "pets"."id" FROM "public"."pets"
      WHERE "pets"."family_id" IN (
        SELECT "user_families"."family_id" FROM "public"."user_families"
        WHERE "user_families"."user_id" = (SELECT "auth"."uid"())
      )
    )
  )
  WITH CHECK (
    "pet_id" IN (
      SELECT "pets"."id" FROM "public"."pets"
      WHERE "pets"."family_id" IN (
        SELECT "user_families"."family_id" FROM "public"."user_families"
        WHERE "user_families"."user_id" = (SELECT "auth"."uid"())
      )
    )
  );

DROP POLICY IF EXISTS "Delete records within family" ON "public"."records";
CREATE POLICY "Delete records within family" ON "public"."records"
  FOR DELETE TO "authenticated"
  USING (
    "pet_id" IN (
      SELECT "pets"."id" FROM "public"."pets"
      WHERE "pets"."family_id" IN (
        SELECT "user_families"."family_id" FROM "public"."user_families"
        WHERE "user_families"."user_id" = (SELECT "auth"."uid"())
      )
    )
  );

-- 2) 수정할 때 바꾸면 안 되는 칼럼은 원래 값으로 되돌린다
CREATE OR REPLACE FUNCTION "public"."keep_record_identity"() RETURNS trigger
    LANGUAGE plpgsql SET search_path = ''
    AS $$
BEGIN
  NEW.writer_id := OLD.writer_id;
  NEW.pet_id := OLD.pet_id;
  NEW.created_at := OLD.created_at;
  RETURN NEW;
END;
$$;

REVOKE EXECUTE ON FUNCTION "public"."keep_record_identity"() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS "keep_record_identity" ON "public"."records";
CREATE TRIGGER "keep_record_identity"
  BEFORE UPDATE ON "public"."records"
  FOR EACH ROW EXECUTE FUNCTION "public"."keep_record_identity"();

-- 4) 값 범위 (앱은 혈당 20~750만 받지만, 서버는 명백한 오류만 막도록 넉넉하게 둔다)
ALTER TABLE "public"."records" DROP CONSTRAINT IF EXISTS "records_glucose_value_range";
ALTER TABLE "public"."records"
  ADD CONSTRAINT "records_glucose_value_range"
  CHECK ("glucose_value" IS NULL OR "glucose_value" BETWEEN 1 AND 999) NOT VALID;

ALTER TABLE "public"."records" DROP CONSTRAINT IF EXISTS "records_insulin_dose_range";
ALTER TABLE "public"."records"
  ADD CONSTRAINT "records_insulin_dose_range"
  CHECK ("insulin_dose" IS NULL OR "insulin_dose" BETWEEN 0 AND 100) NOT VALID;

ALTER TABLE "public"."records" DROP CONSTRAINT IF EXISTS "records_weight_kg_range";
ALTER TABLE "public"."records"
  ADD CONSTRAINT "records_weight_kg_range"
  CHECK ("weight_kg" IS NULL OR "weight_kg" > 0 AND "weight_kg" < 200) NOT VALID;
