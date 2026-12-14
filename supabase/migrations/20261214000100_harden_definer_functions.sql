-- 보안 점검(Supabase security advisor) 대응: SECURITY DEFINER 함수 잠그기
--
-- 1) search_path 고정: 함수 안의 테이블 이름이 호출자의 search_path에 따라
--    다른 객체로 바뀌지 않게 한다. 본문이 public 테이블을 스키마 없이 쓰므로
--    public을 앞에 두고 pg_temp를 맨 뒤에 둔다.
-- 2) 실행 권한 정리: Postgres 기본값은 새 함수의 EXECUTE를 PUBLIC에 주므로
--    anon(로그인 안 한 사용자)까지 /rest/v1/rpc/... 로 부를 수 있다.
--    - 트리거·이벤트 트리거 함수는 아무도 RPC로 부를 필요가 없다.
--      (트리거 실행에는 EXECUTE 권한 검사가 없어 트리거 동작은 그대로다.)
--    - delete_user, join_family_with_code는 앱과 revoke-apple-token 함수가
--      로그인한 사용자 토큰으로 부르므로 authenticated만 남긴다.
--      그래서 advisor의 "authenticated 실행 가능" 경고 2건은 의도대로 남는다.

ALTER FUNCTION "public"."delete_user"() SET search_path = public, pg_temp;
ALTER FUNCTION "public"."handle_new_user"() SET search_path = public, pg_temp;
ALTER FUNCTION "public"."handle_update_user"() SET search_path = public, pg_temp;
ALTER FUNCTION "public"."handle_user_family_deletion"() SET search_path = public, pg_temp;
ALTER FUNCTION "public"."join_family_with_code"(text) SET search_path = public, pg_temp;
-- rls_auto_enable은 이미 search_path = pg_catalog로 고정돼 있다.

-- 트리거 전용 함수: RPC로 부를 수 없게
REVOKE EXECUTE ON FUNCTION "public"."handle_new_user"() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION "public"."handle_update_user"() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION "public"."handle_user_family_deletion"() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION "public"."rls_auto_enable"() FROM PUBLIC, anon, authenticated;

-- 로그인한 사용자만 부르는 RPC
REVOKE EXECUTE ON FUNCTION "public"."delete_user"() FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION "public"."join_family_with_code"(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION "public"."delete_user"() TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION "public"."join_family_with_code"(text) TO authenticated, service_role;
