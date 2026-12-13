-- 커뮤니티 신고 알림: 신고가 들어오면 Edge Function notify-report를 불러 운영자에게 메일을 보낸다.
-- 함수 주소와 공유 비밀은 Vault에 둔다. 둘 중 하나라도 없으면(로컬 등) 아무것도 하지 않는다.
--   select vault.create_secret('https://<ref>.supabase.co/functions/v1/notify-report', 'report_notify_url');
--   select vault.create_secret('<REPORT_WEBHOOK_SECRET과 같은 값>', 'report_notify_secret');
-- 알림이 실패해도 신고 저장은 막지 않는다. pg_net 요청은 커밋 뒤에 나가므로 자동 숨김 결과도 반영된다.

CREATE EXTENSION IF NOT EXISTS "pg_net" WITH SCHEMA "extensions";

CREATE OR REPLACE FUNCTION "public"."notify_content_report"() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
    AS $$
DECLARE
  v_url text;
  v_secret text;
BEGIN
  SELECT decrypted_secret INTO v_url FROM vault.decrypted_secrets WHERE name = 'report_notify_url';
  SELECT decrypted_secret INTO v_secret FROM vault.decrypted_secrets WHERE name = 'report_notify_secret';
  IF v_url IS NULL OR v_secret IS NULL THEN
    RETURN NULL;
  END IF;

  PERFORM net.http_post(
    url := v_url,
    body := jsonb_build_object(
      'type', 'INSERT', 'table', 'content_reports', 'schema', 'public', 'record', to_jsonb(NEW)),
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-webhook-secret', v_secret),
    timeout_milliseconds := 5000
  );
  RETURN NULL;
EXCEPTION WHEN OTHERS THEN
  RAISE WARNING 'notify_content_report: %', SQLERRM;
  RETURN NULL;
END;
$$;
REVOKE ALL ON FUNCTION "public"."notify_content_report"() FROM PUBLIC, "anon", "authenticated";

DROP TRIGGER IF EXISTS "content_reports_notify" ON "public"."content_reports";
CREATE TRIGGER "content_reports_notify" AFTER INSERT ON "public"."content_reports"
    FOR EACH ROW EXECUTE FUNCTION "public"."notify_content_report"();
