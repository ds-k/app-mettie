-- 커뮤니티 RLS·신고·차단 테스트: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(13);

insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-0000000000d1', 'a@test.local', '{"full_name":"에이"}'),
  ('00000000-0000-0000-0000-0000000000d2', 'b@test.local', '{"full_name":"비"}'),
  ('00000000-0000-0000-0000-0000000000d3', 'c@test.local', '{"full_name":"씨"}'),
  ('00000000-0000-0000-0000-0000000000d4', 'd@test.local', '{"full_name":"디"}');

set local role authenticated;

-- A: 동의 전에는 글을 못 쓴다
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000d1","role":"authenticated"}';
select throws_ok(
  $$insert into public.posts (id, pet_name, category, title, body) values
    ('b0000000-0000-0000-0000-0000000000d1', '까까', 'question', '인슐린 질문', '본문')$$,
  '42501', null,
  '이용 규칙에 동의하지 않으면 글을 쓸 수 없다'
);
select public.agree_community_rules();
select lives_ok(
  $$insert into public.posts (id, pet_name, category, title, body, tags) values
    ('b0000000-0000-0000-0000-0000000000d1', '까까', 'question', '인슐린 질문', '본문', '{당뇨,고양이}')$$,
  '동의하면 글을 쓸 수 있다'
);
select throws_ok(
  $$update public.posts set hidden = false, like_count = 99 where id = 'b0000000-0000-0000-0000-0000000000d1'$$,
  '42501', null,
  '작성자도 숨김·집계 칼럼은 직접 바꿀 수 없다'
);

-- B: 읽고, 좋아요·댓글
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000d2","role":"authenticated"}';
select is((select count(*)::int from public.posts where '당뇨' = any(tags)), 1, '다른 사용자도 태그로 글을 찾는다');
insert into public.post_likes (post_id) values ('b0000000-0000-0000-0000-0000000000d1');
select public.agree_community_rules();
insert into public.comments (post_id, pet_name, body) values ('b0000000-0000-0000-0000-0000000000d1', '보리', '저희도 그래요');
select is(
  (select (like_count, comment_count)::text from public.posts where id = 'b0000000-0000-0000-0000-0000000000d1'),
  '(1,1)',
  '좋아요와 댓글 수가 트리거로 집계된다'
);
select is(
  (select count(*)::int from public.posts where id = 'b0000000-0000-0000-0000-0000000000d1' and title = '인슐린 질문'),
  1, '수정 전 제목'
);
update public.posts set title = '바꿈' where id = 'b0000000-0000-0000-0000-0000000000d1';
select is(
  (select title from public.posts where id = 'b0000000-0000-0000-0000-0000000000d1'),
  '인슐린 질문',
  '남의 글은 수정되지 않는다'
);

-- B가 A를 차단하면 A의 글이 안 보인다
insert into public.user_blocks (blocked_id) values ('00000000-0000-0000-0000-0000000000d1');
select is((select count(*)::int from public.posts), 0, '차단한 사람의 글은 보이지 않는다');
delete from public.user_blocks where blocked_id = '00000000-0000-0000-0000-0000000000d1';

-- 신고 3명이면 숨김
insert into public.content_reports (post_id, reason) values ('b0000000-0000-0000-0000-0000000000d1', 'spam');
select throws_ok(
  $$insert into public.content_reports (post_id, reason) values ('b0000000-0000-0000-0000-0000000000d1', 'abuse')$$,
  '23505', null,
  '같은 사람의 중복 신고는 한 번으로 센다'
);
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000d3","role":"authenticated"}';
insert into public.content_reports (post_id, reason) values ('b0000000-0000-0000-0000-0000000000d1', 'spam');
select is((select count(*)::int from public.posts), 1, '신고 2건까지는 보인다');
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000d4","role":"authenticated"}';
insert into public.content_reports (post_id, reason) values ('b0000000-0000-0000-0000-0000000000d1', 'misinfo');
select is((select count(*)::int from public.posts), 0, '서로 다른 3명이 신고하면 숨겨진다');
select throws_ok(
  $$select count(*) from public.content_reports$$,
  '42501', null,
  '신고 내역은 앱 사용자가 읽을 수 없다'
);

-- 작성자 본인은 숨김 글을 계속 본다
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000d1","role":"authenticated"}';
select is((select hidden from public.posts where id = 'b0000000-0000-0000-0000-0000000000d1'), true, '작성자는 숨겨진 자기 글을 볼 수 있다');

select * from finish();
rollback;
