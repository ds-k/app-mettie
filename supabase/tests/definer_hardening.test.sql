-- SECURITY DEFINER 함수 권한·search_path 테스트: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(12);

-- anon은 어떤 함수도 RPC로 부를 수 없다
select ok(not has_function_privilege('anon', 'public.delete_user()', 'execute'), 'anon은 delete_user를 실행할 수 없다');
select ok(not has_function_privilege('anon', 'public.join_family_with_code(text)', 'execute'), 'anon은 join_family_with_code를 실행할 수 없다');
select ok(not has_function_privilege('anon', 'public.handle_new_user()', 'execute'), 'anon은 handle_new_user를 실행할 수 없다');
select ok(not has_function_privilege('anon', 'public.rls_auto_enable()', 'execute'), 'anon은 rls_auto_enable을 실행할 수 없다');

-- 로그인한 사용자는 앱이 쓰는 RPC만 부를 수 있다
select ok(has_function_privilege('authenticated', 'public.delete_user()', 'execute'), 'authenticated는 delete_user를 실행할 수 있다');
select ok(has_function_privilege('authenticated', 'public.join_family_with_code(text)', 'execute'), 'authenticated는 join_family_with_code를 실행할 수 있다');
select ok(not has_function_privilege('authenticated', 'public.handle_update_user()', 'execute'), 'authenticated는 handle_update_user를 실행할 수 없다');
select ok(not has_function_privilege('authenticated', 'public.handle_user_family_deletion()', 'execute'), 'authenticated는 handle_user_family_deletion을 실행할 수 없다');

-- search_path가 고정돼 있다
select is(
  (select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public' and p.prosecdef
      and p.proname in ('delete_user','handle_new_user','handle_update_user','handle_user_family_deletion','join_family_with_code','rls_auto_enable')
      and not exists (select 1 from unnest(coalesce(p.proconfig, '{}')) c where c like 'search_path=%')),
  0::bigint, '대상 SECURITY DEFINER 함수 모두 search_path가 고정돼 있다');

-- 권한을 거둬도 트리거는 그대로 동작한다
insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-0000000000e1', 'trigger@test.local', '{"full_name":"테스트"}');
select is((select full_name from public.users where id = '00000000-0000-0000-0000-0000000000e1'), '테스트', '가입 트리거(handle_new_user)가 동작한다');

update auth.users set raw_user_meta_data = '{"full_name":"바뀐 이름"}' where id = '00000000-0000-0000-0000-0000000000e1';
select is((select full_name from public.users where id = '00000000-0000-0000-0000-0000000000e1'), '바뀐 이름', '정보 수정 트리거(handle_update_user)가 동작한다');

-- 로그인한 사용자로 초대 코드 가입이 그대로 된다
insert into auth.users (id, email) values ('00000000-0000-0000-0000-0000000000e2', 'owner2@test.local');
insert into public.families (id, created_by) values ('f0000000-0000-0000-0000-0000000000e2', '00000000-0000-0000-0000-0000000000e2');
insert into public.user_families (user_id, family_id, role) values ('00000000-0000-0000-0000-0000000000e2', 'f0000000-0000-0000-0000-0000000000e2', 'owner');
insert into public.invitations (code, family_id, created_by, expires_at) values
  ('HARD01', 'f0000000-0000-0000-0000-0000000000e2', '00000000-0000-0000-0000-0000000000e2', now() + interval '1 day');
set local role authenticated;
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000e1","role":"authenticated"}';
select lives_ok($$select public.join_family_with_code('HARD01')$$, '로그인한 사용자는 초대 코드로 가족에 들어갈 수 있다');

select * from finish();
rollback;
