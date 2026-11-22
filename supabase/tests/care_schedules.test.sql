-- 건강 일정 RLS와 완료 처리 테스트: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(8);

insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-0000000000c1', 'me@test.local', '{"full_name":"나"}'),
  ('00000000-0000-0000-0000-0000000000c2', 'stranger@test.local', '{"full_name":"남"}');
insert into public.families (id, created_by) values
  ('f0000000-0000-0000-0000-0000000000c1', '00000000-0000-0000-0000-0000000000c1');
insert into public.user_families (user_id, family_id, role) values
  ('00000000-0000-0000-0000-0000000000c1', 'f0000000-0000-0000-0000-0000000000c1', 'owner');
insert into public.pets (id, family_id, name, species) values
  ('e0000000-0000-0000-0000-0000000000c1', 'f0000000-0000-0000-0000-0000000000c1', 'Bori', 'dog');

set local role authenticated;
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000c1","role":"authenticated"}';

select lives_ok(
  $$insert into public.care_schedules (id, pet_id, kind, title, interval_days, next_due_on)
    values ('a0000000-0000-0000-0000-0000000000c1', 'e0000000-0000-0000-0000-0000000000c1', 'deworm', '외부 구충', 30, '2026-11-20'),
           ('a0000000-0000-0000-0000-0000000000c2', 'e0000000-0000-0000-0000-0000000000c1', 'checkup', '건강검진', null, '2026-12-01')$$,
  '가족 펫에는 일정을 만들 수 있다'
);

select is(
  (select next_due_on from public.complete_care('a0000000-0000-0000-0000-0000000000c1', '2026-11-22')),
  '2026-12-22'::date,
  '반복 일정을 완료하면 완료일 + 주기로 다음 예정일이 옮겨진다'
);

select is(
  (select count(*)::int from public.care_logs where schedule_id = 'a0000000-0000-0000-0000-0000000000c1'),
  1,
  '완료하면 이력이 한 건 남는다'
);

select is(
  (select active from public.complete_care('a0000000-0000-0000-0000-0000000000c2', '2026-11-30')),
  false,
  '한 번만 하는 일정은 완료하면 끝난다'
);

select throws_ok(
  $$insert into public.care_schedules (pet_id, kind, title, next_due_on)
    values ('e0000000-0000-0000-0000-0000000000c1', 'grooming', '미용', '2026-12-01')$$,
  '23514', null,
  '정해진 kind 코드만 저장된다'
);

-- 가족이 아닌 사용자
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000c2","role":"authenticated"}';

select is(
  (select count(*)::int from public.care_schedules),
  0,
  '가족이 아니면 일정을 볼 수 없다'
);

select throws_ok(
  $$insert into public.care_schedules (pet_id, kind, title, next_due_on)
    values ('e0000000-0000-0000-0000-0000000000c1', 'vaccine', '광견병', '2026-12-01')$$,
  '42501', null,
  '가족이 아니면 일정을 만들 수 없다'
);

select throws_ok(
  $$select public.complete_care('a0000000-0000-0000-0000-0000000000c1', '2026-11-23')$$,
  'P0001', 'CARE_NOT_FOUND',
  '가족이 아니면 남의 일정을 완료할 수 없다'
);

select * from finish();
rollback;
