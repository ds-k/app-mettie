-- 신고 알림 트리거 테스트: supabase test db
-- pg_net은 요청을 net.http_request_queue에 쌓고 커밋 뒤에 보낸다. 테스트는 rollback하므로 실제로 나가지 않는다.
begin;
create extension if not exists pgtap with schema extensions;
select plan(4);

insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-0000000000e1', 'e1@test.local', '{"full_name":"작성자"}'),
  ('00000000-0000-0000-0000-0000000000e2', 'e2@test.local', '{"full_name":"신고자"}');

set local role authenticated;
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000e1","role":"authenticated"}';
select public.agree_community_rules();
insert into public.posts (id, pet_name, category, title, body) values
  ('b0000000-0000-0000-0000-0000000000e1', '까까', 'daily', '오늘 산책', '본문');

-- Vault 설정이 없으면 부르지 않는다
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000e2","role":"authenticated"}';
insert into public.content_reports (post_id, reason) values ('b0000000-0000-0000-0000-0000000000e1', 'spam');
reset role;
select is(
  (select count(*) from net.http_request_queue where url like 'http://functions.test/%')::int, 0,
  'Vault에 주소·비밀이 없으면 알림을 보내지 않는다'
);

delete from public.content_reports;
select vault.create_secret('http://functions.test/notify-report', 'report_notify_url');
select vault.create_secret('s3cret', 'report_notify_secret');

set local role authenticated;
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000e2","role":"authenticated"}';
insert into public.content_reports (post_id, reason) values ('b0000000-0000-0000-0000-0000000000e1', 'abuse');
reset role;
select is(
  (select count(*) from net.http_request_queue where url = 'http://functions.test/notify-report')::int, 1,
  'Vault의 함수 주소로 신고 한 건에 알림 한 번'
);
select is(
  (select headers->>'x-webhook-secret' from net.http_request_queue where url = 'http://functions.test/notify-report'),
  's3cret', '공유 비밀을 헤더에 넣는다'
);
select is(
  (select convert_from(body, 'utf8')::jsonb->'record'->>'post_id' from net.http_request_queue
    where url = 'http://functions.test/notify-report'), 'b0000000-0000-0000-0000-0000000000e1',
  '본문에 신고 행을 담는다'
);

select * from finish();
rollback;
