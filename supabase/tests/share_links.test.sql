-- 수의사 공유 링크 RLS와 공유 대시보드 RPC 테스트: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(14);

insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-0000000000d1', 'owner@test.local', '{"full_name":"보호자"}'),
  ('00000000-0000-0000-0000-0000000000d2', 'stranger@test.local', '{"full_name":"남"}');
insert into public.families (id, created_by) values
  ('f0000000-0000-0000-0000-0000000000d1', '00000000-0000-0000-0000-0000000000d1');
insert into public.user_families (user_id, family_id, role) values
  ('00000000-0000-0000-0000-0000000000d1', 'f0000000-0000-0000-0000-0000000000d1', 'owner');
insert into public.pets (id, family_id, name, species, vet_memo, conditions, target_glucose_min, target_glucose_max) values
  ('e0000000-0000-0000-0000-0000000000d1', 'f0000000-0000-0000-0000-0000000000d1', 'Nabi', 'cat', '비공개 메모', '{diabetes}', 100, 300);
insert into public.records (pet_id, writer_id, recorded_at, glucose_value, insulin_dose, injection_status) values
  ('e0000000-0000-0000-0000-0000000000d1', '00000000-0000-0000-0000-0000000000d1', now() - interval '1 hour', 180, null, null),
  ('e0000000-0000-0000-0000-0000000000d1', '00000000-0000-0000-0000-0000000000d1', now() - interval '2 hours', null, 2, 'given'),
  ('e0000000-0000-0000-0000-0000000000d1', '00000000-0000-0000-0000-0000000000d1', now() - interval '60 days', 420, null, null);

set local role authenticated;
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000d1","role":"authenticated"}';

select lives_ok(
  $$insert into public.pet_share_links (id, pet_id, days)
    values ('b0000000-0000-0000-0000-0000000000d1', 'e0000000-0000-0000-0000-0000000000d1', 14)$$,
  '가족 펫에는 공유 링크를 만들 수 있다'
);

select matches(
  (select token from public.pet_share_links where id = 'b0000000-0000-0000-0000-0000000000d1'),
  '^[0-9a-f]{32}$',
  '토큰은 32자 무작위 hex다'
);

select ok(
  (select expires_at between now() + interval '29 days' and now() + interval '31 days'
     from public.pet_share_links where id = 'b0000000-0000-0000-0000-0000000000d1'),
  '기본 만료는 30일 뒤다'
);

select throws_ok(
  $$update public.pet_share_links set expires_at = now() + interval '1 year'
    where id = 'b0000000-0000-0000-0000-0000000000d1'$$,
  '42501', null,
  '만료일은 앱에서 늘릴 수 없다'
);

-- 가족이 아닌 사용자
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000d2","role":"authenticated"}';
select is((select count(*)::int from public.pet_share_links), 0, '가족이 아니면 링크를 볼 수 없다');
select throws_ok(
  $$insert into public.pet_share_links (pet_id) values ('e0000000-0000-0000-0000-0000000000d1')$$,
  '42501', null,
  '가족이 아니면 링크를 만들 수 없다'
);

-- 로그인하지 않은 웹 대시보드
reset role;
create temp table t_token on commit drop as
  select token from public.pet_share_links where id = 'b0000000-0000-0000-0000-0000000000d1';
grant select on t_token to anon;
set local role anon;
set local request.jwt.claims = '{"role":"anon"}';

select throws_ok(
  $$select * from public.pet_share_links$$,
  '42501', null,
  'anon은 링크 테이블을 직접 읽을 수 없다'
);

select is(
  (public.get_shared_pet_report((select token from t_token)) -> 'pet' ->> 'name'),
  'Nabi',
  '유효한 토큰이면 펫 정보를 돌려준다'
);

select is(
  jsonb_array_length(public.get_shared_pet_report((select token from t_token)) -> 'records'),
  2,
  '최근 기간의 기록만 돌려준다'
);

select ok(
  not (public.get_shared_pet_report((select token from t_token)) -> 'pet' ? 'vet_memo')
  and not (public.get_shared_pet_report((select token from t_token)) -> 'pet' ? 'family_id'),
  '수의사 메모와 가족 정보는 내보내지 않는다'
);

select ok(
  public.get_shared_pet_report('00000000000000000000000000000000') is null
  and public.get_shared_pet_report('not-a-token') is null,
  '없는 토큰이나 형식이 틀린 토큰은 null'
);

reset role;
select is(
  (select view_count from public.pet_share_links where id = 'b0000000-0000-0000-0000-0000000000d1'),
  4,
  '열어본 횟수가 기록된다'
);

-- 보호자가 링크를 끊으면 더 이상 열리지 않는다
set local role authenticated;
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000d1","role":"authenticated"}';
update public.pet_share_links set revoked_at = now() where id = 'b0000000-0000-0000-0000-0000000000d1';
set local role anon;
set local request.jwt.claims = '{"role":"anon"}';
select ok(public.get_shared_pet_report((select token from t_token)) is null, '끊은 링크는 열리지 않는다');

-- 만료된 링크
reset role;
update public.pet_share_links set revoked_at = null, created_at = now() - interval '40 days', expires_at = now() - interval '10 days'
  where id = 'b0000000-0000-0000-0000-0000000000d1';
set local role anon;
select ok(public.get_shared_pet_report((select token from t_token)) is null, '만료된 링크는 열리지 않는다');

select * from finish();
rollback;
