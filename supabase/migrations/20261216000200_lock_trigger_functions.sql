-- 보안 점검 대응: 이번 버전에서 새로 만든 트리거 전용 함수도 RPC로 부를 수 없게 한다.
-- (Postgres 기본값은 새 함수의 EXECUTE를 PUBLIC에 준다. 트리거 실행에는 EXECUTE 권한 검사가 없어 동작은 그대로다.)
-- get_shared_pet_report는 웹 대시보드가 로그인 없이 불러야 하므로 anon 실행을 의도대로 남긴다.

REVOKE EXECUTE ON FUNCTION "public"."guard_duplicate_dose"() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION "public"."hide_reported_content"() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION "public"."sync_post_comment_count"() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION "public"."sync_post_like_count"() FROM PUBLIC, anon, authenticated;
