-- 연속 혈당(리브레) 테이블 RLS와 동기화 예약 테스트: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(18);

insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-0000000000a1', 'owner@test.local', '{"full_name":"보호자"}'),
  ('00000000-0000-0000-0000-0000000000a2', 'stranger@test.local', '{"full_name":"남"}');
insert into public.families (id, created_by) values
  ('f0000000-0000-0000-0000-0000000000a1', '00000000-0000-0000-0000-0000000000a1');
insert into public.user_families (user_id, family_id, role) values
  ('00000000-0000-0000-0000-0000000000a1', 'f0000000-0000-0000-0000-0000000000a1', 'owner');
insert into public.pets (id, family_id, name, species, conditions) values
  ('e0000000-0000-0000-0000-0000000000a1', 'f0000000-0000-0000-0000-0000000000a1', '까까', 'cat', '{diabetes}');

-- 서버(service_role)가 연결과 토큰, 연결로 받은 값을 넣는다
insert into public.cgm_connections (id, pet_id, connected_by, account_hint, patient_name) values
  ('c0000000-0000-0000-0000-0000000000a1', 'e0000000-0000-0000-0000-0000000000a1',
   '00000000-0000-0000-0000-0000000000a1', 'ow***@test.local', '대성 김');
insert into public.cgm_connection_secrets (connection_id, region, token_ciphertext, account_id_hash, patient_id) values
  ('c0000000-0000-0000-0000-0000000000a1', 'ap', 'ciphertext', 'hash', 'p-1');
insert into public.cgm_readings (pet_id, recorded_at, value_mgdl, trend, source) values
  ('e0000000-0000-0000-0000-0000000000a1', '2026-12-21 06:45+00', 160, null, 'librelinkup'),
  ('e0000000-0000-0000-0000-0000000000a1', '2026-12-21 07:00+00', 150, 3, 'librelinkup');

select throws_ok(
  $$insert into public.cgm_readings (pet_id, recorded_at, value_mgdl, source)
    values ('e0000000-0000-0000-0000-0000000000a1', '2026-12-21 07:00+00', 155, 'librelinkup')$$,
  '23505', null,
  '같은 펫·같은 분에는 값이 하나만 있다'
);
select throws_ok(
  $$insert into public.cgm_readings (pet_id, recorded_at, value_mgdl, source)
    values ('e0000000-0000-0000-0000-0000000000a1', '2026-12-21 07:01:30+00', 150, 'librelinkup')$$,
  '23514', null,
  '시각은 분 단위여야 한다'
);
select throws_ok(
  $$insert into public.cgm_readings (pet_id, recorded_at, value_mgdl, source)
    values ('e0000000-0000-0000-0000-0000000000a1', '2026-12-21 07:15+00', 900, 'librelinkup')$$,
  '23514', null,
  '측정 범위(20–600) 밖 값은 넣지 않는다'
);

-- 가족
set local role authenticated;
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000a1","role":"authenticated"}';

select is((select count(*) from public.cgm_readings)::int, 2, '가족은 연속 혈당을 본다');
select is((select status from public.cgm_connections), 'active', '가족은 연결 상태를 본다');
select throws_ok('select * from public.cgm_connection_secrets', '42501', null, '가족도 토큰은 읽을 수 없다');
select throws_ok(
  $$update public.cgm_connections set status = 'active'$$,
  '42501', null,
  '연결 상태는 앱에서 바꿀 수 없다'
);
select lives_ok(
  $$insert into public.cgm_readings (pet_id, recorded_at, value_mgdl, source)
    values ('e0000000-0000-0000-0000-0000000000a1', '2026-12-20 23:00+00', 120, 'libreview_csv')$$,
  '가족은 LibreView 파일 값을 넣을 수 있다'
);
select throws_ok(
  $$insert into public.cgm_readings (pet_id, recorded_at, value_mgdl, source)
    values ('e0000000-0000-0000-0000-0000000000a1', '2026-12-20 23:15+00', 120, 'librelinkup')$$,
  '42501', null,
  '연결로 받은 값인 척 넣을 수는 없다'
);
delete from public.cgm_readings;
select results_eq(
  'select source from public.cgm_readings order by recorded_at',
  $$values ('librelinkup'::text), ('librelinkup'::text)$$,
  '가족은 파일로 넣은 값만 지울 수 있다'
);
select lives_ok(
  $$delete from public.cgm_connections where pet_id = 'e0000000-0000-0000-0000-0000000000a1'$$,
  '가족은 연결을 끊을 수 있다'
);

-- 남
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000a2","role":"authenticated"}';
select is((select count(*) from public.cgm_readings)::int, 0, '남의 펫 연속 혈당은 보이지 않는다');
select throws_ok(
  $$insert into public.cgm_readings (pet_id, recorded_at, value_mgdl, source)
    values ('e0000000-0000-0000-0000-0000000000a1', '2026-12-20 22:00+00', 120, 'libreview_csv')$$,
  '42501', null,
  '남의 펫에는 파일 값도 넣을 수 없다'
);
reset role;

select is(
  (select count(*) from public.cgm_connection_secrets)::int, 0,
  '연결을 끊으면 토큰도 함께 지워진다'
);

-- 동기화 예약: Vault 설정이 없거나 연결이 없으면 부르지 않는다
insert into public.cgm_connections (pet_id, status) values ('e0000000-0000-0000-0000-0000000000a1', 'active');
select public.request_libre_sync();
select is(
  (select count(*) from net.http_request_queue where url like 'http://functions.test/libre%')::int, 0,
  'Vault에 주소·비밀이 없으면 부르지 않는다'
);
select vault.create_secret('http://functions.test/libre-sync', 'libre_sync_url');
select public.request_libre_sync();
select is(
  (select headers->>'x-sync-secret' from net.http_request_queue where url = 'http://functions.test/libre-sync'),
  (select decrypted_secret from vault.decrypted_secrets where name = 'libre_sync_secret'),
  '주소가 있으면 Vault의 공유 비밀을 담아 동기화 함수를 부른다'
);
select ok(
  public.libre_sync_secret_ok((select decrypted_secret from vault.decrypted_secrets where name = 'libre_sync_secret'))
  and not public.libre_sync_secret_ok('wrong') and not public.libre_sync_secret_ok(''),
  '공유 비밀이 맞는지만 알려 준다'
);
select matches(
  (select decrypted_secret from vault.decrypted_secrets where name = 'libre_sync_secret'),
  '^[0-9a-f]{64}$',
  '공유 비밀은 마이그레이션이 무작위로 만든다'
);

select * from finish();
rollback;
