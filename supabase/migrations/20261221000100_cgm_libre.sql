-- 연속 혈당(CGM): FreeStyle Libre 혈당을 LibreLinkUp 연결 또는 LibreView 파일로 받아 펫별로 모은다.
--
-- cgm_readings            펫별 연속 혈당 (15분 간격 기록 + 최신값). 기록(records) 목록과 따로 둔다
-- cgm_connections         펫별 LibreLinkUp 연결 상태. 가족이 보고 끊을 수 있다
-- cgm_connection_secrets  LibreLinkUp 접속 토큰(암호문)과 지역·환자 ID. 서버(service_role)만 읽는다
--
-- 비밀번호는 저장하지 않는다. Edge Function libre-link가 로그인해 받은 토큰만 암호화해서 둔다.
-- 5분마다 pg_cron이 request_libre_sync()로 Edge Function libre-sync를 부른다.
-- 공유 비밀(libre_sync_secret)은 이 마이그레이션이 Vault에 만든다. 함수 주소만 넣으면 돈다 (없으면 아무것도 하지 않는다):
--   select vault.create_secret('https://<ref>.supabase.co/functions/v1/libre-sync', 'libre_sync_url');

CREATE TABLE IF NOT EXISTS "public"."cgm_readings" (
    "id" bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    "pet_id" uuid NOT NULL REFERENCES "public"."pets"("id") ON DELETE CASCADE,
    -- 분 단위로 자른 측정 시각. 같은 펫·같은 분에는 한 값만 둔다 (연결과 파일이 겹쳐도 한 번만)
    "recorded_at" timestamptz NOT NULL CHECK ("recorded_at" = date_trunc('minute', "recorded_at")),
    "value_mgdl" smallint NOT NULL CHECK ("value_mgdl" BETWEEN 20 AND 600),
    -- LibreLinkUp 추세 화살표 1 급하강, 2 하강, 3 유지, 4 상승, 5 급상승. 파일에는 없다
    "trend" smallint CHECK ("trend" BETWEEN 1 AND 5),
    "source" text NOT NULL CHECK ("source" IN ('librelinkup', 'libreview_csv')),
    "created_at" timestamptz DEFAULT now() NOT NULL,
    UNIQUE ("pet_id", "recorded_at")
);

CREATE INDEX IF NOT EXISTS "cgm_readings_pet_time_idx"
    ON "public"."cgm_readings" ("pet_id", "recorded_at" DESC);

ALTER TABLE "public"."cgm_readings" ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "View cgm readings within family" ON "public"."cgm_readings";
CREATE POLICY "View cgm readings within family" ON "public"."cgm_readings"
    FOR SELECT TO "authenticated"
    USING ("pet_id" IN (
        SELECT p.id FROM public.pets p
        WHERE p.family_id IN (SELECT uf.family_id FROM public.user_families uf WHERE uf.user_id = auth.uid())));

-- 앱은 LibreView 파일에서 읽은 값만 넣을 수 있다. 연결로 받는 값은 서버만 넣는다
DROP POLICY IF EXISTS "Import cgm file within family" ON "public"."cgm_readings";
CREATE POLICY "Import cgm file within family" ON "public"."cgm_readings"
    FOR INSERT TO "authenticated"
    WITH CHECK ("source" = 'libreview_csv' AND "pet_id" IN (
        SELECT p.id FROM public.pets p
        WHERE p.family_id IN (SELECT uf.family_id FROM public.user_families uf WHERE uf.user_id = auth.uid())));

-- 파일로 잘못 넣은 값은 가족이 지울 수 있다
DROP POLICY IF EXISTS "Delete cgm file within family" ON "public"."cgm_readings";
CREATE POLICY "Delete cgm file within family" ON "public"."cgm_readings"
    FOR DELETE TO "authenticated"
    USING ("source" = 'libreview_csv' AND "pet_id" IN (
        SELECT p.id FROM public.pets p
        WHERE p.family_id IN (SELECT uf.family_id FROM public.user_families uf WHERE uf.user_id = auth.uid())));

REVOKE ALL ON TABLE "public"."cgm_readings" FROM anon, authenticated;
GRANT SELECT, DELETE ON TABLE "public"."cgm_readings" TO "authenticated";
GRANT INSERT ("pet_id", "recorded_at", "value_mgdl", "source") ON TABLE "public"."cgm_readings" TO "authenticated";
GRANT ALL ON TABLE "public"."cgm_readings" TO "service_role";


CREATE TABLE IF NOT EXISTS "public"."cgm_connections" (
    "id" uuid DEFAULT gen_random_uuid() NOT NULL PRIMARY KEY,
    "pet_id" uuid NOT NULL UNIQUE REFERENCES "public"."pets"("id") ON DELETE CASCADE,
    "provider" text DEFAULT 'librelinkup' NOT NULL CHECK ("provider" = 'librelinkup'),
    "connected_by" uuid REFERENCES "public"."users"("id") ON DELETE SET NULL,
    -- 화면에 보여 줄 가린 이메일 (예: da***@gmail.com)
    "account_hint" text,
    -- LibreLinkUp에서 공유한 사람 이름 (보통 LibreLink를 쓰는 보호자)
    "patient_name" text,
    -- active 동기화 중 | reauth_required 다시 로그인 필요 | error 잠시 실패
    "status" text DEFAULT 'active' NOT NULL CHECK ("status" IN ('active', 'reauth_required', 'error')),
    "last_error" text,
    "last_synced_at" timestamptz,
    "last_reading_at" timestamptz,
    "created_at" timestamptz DEFAULT now() NOT NULL,
    "updated_at" timestamptz DEFAULT now() NOT NULL
);

ALTER TABLE "public"."cgm_connections" ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "View cgm connection within family" ON "public"."cgm_connections";
CREATE POLICY "View cgm connection within family" ON "public"."cgm_connections"
    FOR SELECT TO "authenticated"
    USING ("pet_id" IN (
        SELECT p.id FROM public.pets p
        WHERE p.family_id IN (SELECT uf.family_id FROM public.user_families uf WHERE uf.user_id = auth.uid())));

-- 가족 누구나 연결을 끊을 수 있다 (토큰은 cascade로 같이 지워진다)
DROP POLICY IF EXISTS "Disconnect cgm within family" ON "public"."cgm_connections";
CREATE POLICY "Disconnect cgm within family" ON "public"."cgm_connections"
    FOR DELETE TO "authenticated"
    USING ("pet_id" IN (
        SELECT p.id FROM public.pets p
        WHERE p.family_id IN (SELECT uf.family_id FROM public.user_families uf WHERE uf.user_id = auth.uid())));

REVOKE ALL ON TABLE "public"."cgm_connections" FROM anon, authenticated;
GRANT SELECT, DELETE ON TABLE "public"."cgm_connections" TO "authenticated";
GRANT ALL ON TABLE "public"."cgm_connections" TO "service_role";


CREATE TABLE IF NOT EXISTS "public"."cgm_connection_secrets" (
    "connection_id" uuid NOT NULL PRIMARY KEY REFERENCES "public"."cgm_connections"("id") ON DELETE CASCADE,
    -- LibreLinkUp API 지역 (us, eu, ap ...). 주소는 함수가 허용 목록으로 만든다
    "region" text NOT NULL CHECK ("region" ~ '^[a-z0-9]{2,4}$'),
    -- AES-GCM 암호문 (base64). 키는 함수 시크릿 LIBRE_TOKEN_KEY
    "token_ciphertext" text NOT NULL,
    "token_expires_at" timestamptz,
    "account_id_hash" text NOT NULL,
    "patient_id" text NOT NULL,
    "updated_at" timestamptz DEFAULT now() NOT NULL
);

ALTER TABLE "public"."cgm_connection_secrets" ENABLE ROW LEVEL SECURITY;
-- 정책 없음: anon·authenticated는 읽지도 쓰지도 못한다
REVOKE ALL ON TABLE "public"."cgm_connection_secrets" FROM anon, authenticated;
GRANT ALL ON TABLE "public"."cgm_connection_secrets" TO "service_role";


-- 새 값이 오면 앱이 바로 그리도록 realtime에 올린다
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime')
     AND NOT EXISTS (SELECT 1 FROM pg_publication_tables
                     WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = 'cgm_readings') THEN
    ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."cgm_readings";
  END IF;
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime')
     AND NOT EXISTS (SELECT 1 FROM pg_publication_tables
                     WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = 'cgm_connections') THEN
    ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."cgm_connections";
  END IF;
END $$;


-- 5분마다 동기화 함수를 부른다. Vault에 주소·비밀이 없으면 아무것도 하지 않는다
CREATE EXTENSION IF NOT EXISTS "pg_net" WITH SCHEMA "extensions";

-- 공유 비밀은 DB 안에서 만들어 Vault에만 둔다. 함수는 libre_sync_secret_ok()로 맞는지만 묻는다
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM vault.secrets WHERE name = 'libre_sync_secret') THEN
    PERFORM vault.create_secret(encode(extensions.gen_random_bytes(32), 'hex'), 'libre_sync_secret');
  END IF;
END $$;

CREATE OR REPLACE FUNCTION "public"."libre_sync_secret_ok"("p_secret" text) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER SET search_path = ''
    AS $$
  SELECT p_secret IS NOT NULL AND length(p_secret) > 0 AND EXISTS (
    SELECT 1 FROM vault.decrypted_secrets WHERE name = 'libre_sync_secret' AND decrypted_secret = p_secret);
$$;
REVOKE ALL ON FUNCTION "public"."libre_sync_secret_ok"(text) FROM PUBLIC, "anon", "authenticated";
GRANT EXECUTE ON FUNCTION "public"."libre_sync_secret_ok"(text) TO "service_role";

CREATE OR REPLACE FUNCTION "public"."request_libre_sync"() RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
    AS $$
DECLARE
  v_url text;
  v_secret text;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.cgm_connections WHERE status <> 'reauth_required') THEN
    RETURN;
  END IF;
  SELECT decrypted_secret INTO v_url FROM vault.decrypted_secrets WHERE name = 'libre_sync_url';
  SELECT decrypted_secret INTO v_secret FROM vault.decrypted_secrets WHERE name = 'libre_sync_secret';
  IF v_url IS NULL OR v_secret IS NULL THEN
    RETURN;
  END IF;
  PERFORM net.http_post(
    url := v_url,
    body := '{}'::jsonb,
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-sync-secret', v_secret),
    timeout_milliseconds := 55000
  );
EXCEPTION WHEN OTHERS THEN
  RAISE WARNING 'request_libre_sync: %', SQLERRM;
END;
$$;
REVOKE ALL ON FUNCTION "public"."request_libre_sync"() FROM PUBLIC, "anon", "authenticated";

-- pg_cron이 있으면(운영) 5분마다 예약한다. 없으면(로컬 테스트) 건너뛴다
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_available_extensions WHERE name = 'pg_cron') THEN
    CREATE EXTENSION IF NOT EXISTS "pg_cron";
    PERFORM cron.unschedule(jobid) FROM cron.job WHERE jobname = 'libre-sync';
    PERFORM cron.schedule('libre-sync', '*/5 * * * *', 'select public.request_libre_sync()');
  END IF;
END $$;
