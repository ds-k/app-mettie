-- 커뮤니티 게시판: 카테고리·태그가 있는 글, 댓글, 좋아요, 신고, 차단.
-- 앱스토어 UGC 심사 기준에 맞춰 이용 규칙 동의, 신고, 차단, 신고 누적 자동 숨김을 함께 둔다.
-- 작성자 표시는 실명·이메일 대신 글을 쓸 때 고른 펫 이름("까까 보호자")만 쓴다.

-- ─── 이용 규칙 동의 ───────────────────────────────────────────────────────────
ALTER TABLE "public"."users"
  ADD COLUMN IF NOT EXISTS "community_agreed_at" timestamptz;

CREATE OR REPLACE FUNCTION "public"."agree_community_rules"()
RETURNS timestamptz
    LANGUAGE sql SECURITY DEFINER SET search_path = ''
    AS $$
  UPDATE public.users SET community_agreed_at = now()
  WHERE id = auth.uid()
  RETURNING community_agreed_at;
$$;
REVOKE ALL ON FUNCTION "public"."agree_community_rules"() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION "public"."agree_community_rules"() TO authenticated;

-- 동의하지 않은 사용자는 글·댓글을 쓸 수 없다
CREATE OR REPLACE FUNCTION "public"."community_agreed"()
RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER SET search_path = ''
    AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.users WHERE id = auth.uid() AND community_agreed_at IS NOT NULL
  );
$$;
REVOKE ALL ON FUNCTION "public"."community_agreed"() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION "public"."community_agreed"() TO authenticated;

-- ─── 테이블 ──────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS "public"."posts" (
    "id" uuid DEFAULT gen_random_uuid() NOT NULL PRIMARY KEY,
    "author_id" uuid DEFAULT auth.uid() NOT NULL REFERENCES "public"."users"("id") ON DELETE CASCADE,
    "pet_name" text NOT NULL CHECK (length(trim("pet_name")) BETWEEN 1 AND 30),
    "pet_species" text CHECK ("pet_species" IN ('cat', 'dog')),
    "category" text NOT NULL CHECK ("category" IN ('question', 'health', 'daily', 'info')),
    "title" text NOT NULL CHECK (length(trim("title")) BETWEEN 1 AND 100),
    "body" text NOT NULL CHECK (length(trim("body")) BETWEEN 1 AND 5000),
    "tags" text[] DEFAULT '{}' NOT NULL CHECK (cardinality("tags") <= 5),
    "like_count" integer DEFAULT 0 NOT NULL,
    "comment_count" integer DEFAULT 0 NOT NULL,
    "hidden" boolean DEFAULT false NOT NULL,
    "created_at" timestamptz DEFAULT now() NOT NULL,
    "updated_at" timestamptz DEFAULT now() NOT NULL
);
CREATE INDEX IF NOT EXISTS "posts_created_idx" ON "public"."posts" ("created_at" DESC) WHERE NOT "hidden";
CREATE INDEX IF NOT EXISTS "posts_category_idx" ON "public"."posts" ("category", "created_at" DESC) WHERE NOT "hidden";
CREATE INDEX IF NOT EXISTS "posts_tags_idx" ON "public"."posts" USING gin ("tags");

CREATE TABLE IF NOT EXISTS "public"."comments" (
    "id" uuid DEFAULT gen_random_uuid() NOT NULL PRIMARY KEY,
    "post_id" uuid NOT NULL REFERENCES "public"."posts"("id") ON DELETE CASCADE,
    "author_id" uuid DEFAULT auth.uid() NOT NULL REFERENCES "public"."users"("id") ON DELETE CASCADE,
    "pet_name" text NOT NULL CHECK (length(trim("pet_name")) BETWEEN 1 AND 30),
    "body" text NOT NULL CHECK (length(trim("body")) BETWEEN 1 AND 1000),
    "hidden" boolean DEFAULT false NOT NULL,
    "created_at" timestamptz DEFAULT now() NOT NULL
);
CREATE INDEX IF NOT EXISTS "comments_post_idx" ON "public"."comments" ("post_id", "created_at");

CREATE TABLE IF NOT EXISTS "public"."post_likes" (
    "post_id" uuid NOT NULL REFERENCES "public"."posts"("id") ON DELETE CASCADE,
    "user_id" uuid DEFAULT auth.uid() NOT NULL REFERENCES "public"."users"("id") ON DELETE CASCADE,
    "created_at" timestamptz DEFAULT now() NOT NULL,
    PRIMARY KEY ("post_id", "user_id")
);

CREATE TABLE IF NOT EXISTS "public"."content_reports" (
    "id" uuid DEFAULT gen_random_uuid() NOT NULL PRIMARY KEY,
    "reporter_id" uuid DEFAULT auth.uid() NOT NULL REFERENCES "public"."users"("id") ON DELETE CASCADE,
    "post_id" uuid REFERENCES "public"."posts"("id") ON DELETE CASCADE,
    "comment_id" uuid REFERENCES "public"."comments"("id") ON DELETE CASCADE,
    "reason" text NOT NULL CHECK ("reason" IN ('spam', 'abuse', 'misinfo', 'other')),
    "created_at" timestamptz DEFAULT now() NOT NULL,
    CHECK (("post_id" IS NULL) <> ("comment_id" IS NULL))
);
-- 같은 사람이 같은 글·댓글을 여러 번 신고해도 한 번으로 센다
CREATE UNIQUE INDEX IF NOT EXISTS "content_reports_post_once"
    ON "public"."content_reports" ("reporter_id", "post_id") WHERE "post_id" IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS "content_reports_comment_once"
    ON "public"."content_reports" ("reporter_id", "comment_id") WHERE "comment_id" IS NOT NULL;

CREATE TABLE IF NOT EXISTS "public"."user_blocks" (
    "blocker_id" uuid DEFAULT auth.uid() NOT NULL REFERENCES "public"."users"("id") ON DELETE CASCADE,
    "blocked_id" uuid NOT NULL REFERENCES "public"."users"("id") ON DELETE CASCADE,
    "created_at" timestamptz DEFAULT now() NOT NULL,
    PRIMARY KEY ("blocker_id", "blocked_id"),
    CHECK ("blocker_id" <> "blocked_id")
);

ALTER TABLE "public"."posts" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."comments" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."post_likes" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."content_reports" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."user_blocks" ENABLE ROW LEVEL SECURITY;

-- ─── RLS ─────────────────────────────────────────────────────────────────────
-- 읽기: 숨김이 아니고 내가 차단하지 않은 사람의 글. 내 글은 숨김이어도 보인다.
DROP POLICY IF EXISTS "Read visible posts" ON "public"."posts";
CREATE POLICY "Read visible posts" ON "public"."posts" FOR SELECT TO "authenticated"
    USING (
      "author_id" = auth.uid()
      OR (NOT "hidden" AND NOT EXISTS (
        SELECT 1 FROM public.user_blocks b WHERE b.blocker_id = auth.uid() AND b.blocked_id = posts.author_id))
    );
DROP POLICY IF EXISTS "Write own posts" ON "public"."posts";
CREATE POLICY "Write own posts" ON "public"."posts" FOR INSERT TO "authenticated"
    WITH CHECK ("author_id" = auth.uid() AND public.community_agreed());
DROP POLICY IF EXISTS "Edit own posts" ON "public"."posts";
CREATE POLICY "Edit own posts" ON "public"."posts" FOR UPDATE TO "authenticated"
    USING ("author_id" = auth.uid()) WITH CHECK ("author_id" = auth.uid());
DROP POLICY IF EXISTS "Delete own posts" ON "public"."posts";
CREATE POLICY "Delete own posts" ON "public"."posts" FOR DELETE TO "authenticated"
    USING ("author_id" = auth.uid());

DROP POLICY IF EXISTS "Read visible comments" ON "public"."comments";
CREATE POLICY "Read visible comments" ON "public"."comments" FOR SELECT TO "authenticated"
    USING (
      "author_id" = auth.uid()
      OR (NOT "hidden" AND NOT EXISTS (
        SELECT 1 FROM public.user_blocks b WHERE b.blocker_id = auth.uid() AND b.blocked_id = comments.author_id))
    );
DROP POLICY IF EXISTS "Write own comments" ON "public"."comments";
CREATE POLICY "Write own comments" ON "public"."comments" FOR INSERT TO "authenticated"
    WITH CHECK (
      "author_id" = auth.uid() AND public.community_agreed()
      AND EXISTS (SELECT 1 FROM public.posts p WHERE p.id = post_id AND NOT p.hidden)
    );
DROP POLICY IF EXISTS "Delete own comments" ON "public"."comments";
CREATE POLICY "Delete own comments" ON "public"."comments" FOR DELETE TO "authenticated"
    USING ("author_id" = auth.uid());

DROP POLICY IF EXISTS "Manage own likes" ON "public"."post_likes";
CREATE POLICY "Manage own likes" ON "public"."post_likes" TO "authenticated"
    USING ("user_id" = auth.uid()) WITH CHECK ("user_id" = auth.uid());

DROP POLICY IF EXISTS "File own reports" ON "public"."content_reports";
CREATE POLICY "File own reports" ON "public"."content_reports" FOR INSERT TO "authenticated"
    WITH CHECK ("reporter_id" = auth.uid());

DROP POLICY IF EXISTS "Manage own blocks" ON "public"."user_blocks";
CREATE POLICY "Manage own blocks" ON "public"."user_blocks" TO "authenticated"
    USING ("blocker_id" = auth.uid()) WITH CHECK ("blocker_id" = auth.uid());

-- 작성자도 숨김·집계 칼럼은 직접 못 바꾼다 (트리거만 바꾼다)
REVOKE ALL ON TABLE "public"."posts" FROM "anon", "authenticated";
GRANT SELECT, INSERT, DELETE ON TABLE "public"."posts" TO "authenticated";
GRANT UPDATE ("category", "title", "body", "tags", "updated_at") ON TABLE "public"."posts" TO "authenticated";
REVOKE ALL ON TABLE "public"."comments" FROM "anon", "authenticated";
GRANT SELECT, INSERT, DELETE ON TABLE "public"."comments" TO "authenticated";
REVOKE ALL ON TABLE "public"."post_likes", "public"."content_reports", "public"."user_blocks" FROM "anon";
GRANT SELECT, INSERT, DELETE ON TABLE "public"."post_likes" TO "authenticated";
GRANT INSERT ON TABLE "public"."content_reports" TO "authenticated";
GRANT SELECT, INSERT, DELETE ON TABLE "public"."user_blocks" TO "authenticated";
GRANT ALL ON TABLE "public"."posts", "public"."comments", "public"."post_likes",
    "public"."content_reports", "public"."user_blocks" TO "service_role";

-- ─── 집계·자동 숨김 트리거 ───────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION "public"."sync_post_like_count"() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
    AS $$
BEGIN
  UPDATE public.posts
  SET like_count = (SELECT count(*) FROM public.post_likes WHERE post_id = coalesce(NEW.post_id, OLD.post_id))
  WHERE id = coalesce(NEW.post_id, OLD.post_id);
  RETURN NULL;
END;
$$;
DROP TRIGGER IF EXISTS "post_likes_count" ON "public"."post_likes";
CREATE TRIGGER "post_likes_count" AFTER INSERT OR DELETE ON "public"."post_likes"
    FOR EACH ROW EXECUTE FUNCTION "public"."sync_post_like_count"();

CREATE OR REPLACE FUNCTION "public"."sync_post_comment_count"() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
    AS $$
BEGIN
  UPDATE public.posts
  SET comment_count = (
    SELECT count(*) FROM public.comments
    WHERE post_id = coalesce(NEW.post_id, OLD.post_id) AND NOT hidden)
  WHERE id = coalesce(NEW.post_id, OLD.post_id);
  RETURN NULL;
END;
$$;
DROP TRIGGER IF EXISTS "comments_count" ON "public"."comments";
CREATE TRIGGER "comments_count" AFTER INSERT OR DELETE OR UPDATE OF "hidden" ON "public"."comments"
    FOR EACH ROW EXECUTE FUNCTION "public"."sync_post_comment_count"();

-- 서로 다른 3명이 신고하면 숨긴다. 운영자가 확인 후 hidden을 되돌릴 수 있다.
CREATE OR REPLACE FUNCTION "public"."hide_reported_content"() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
    AS $$
BEGIN
  IF NEW.post_id IS NOT NULL AND
     (SELECT count(*) FROM public.content_reports WHERE post_id = NEW.post_id) >= 3 THEN
    UPDATE public.posts SET hidden = true WHERE id = NEW.post_id;
  END IF;
  IF NEW.comment_id IS NOT NULL AND
     (SELECT count(*) FROM public.content_reports WHERE comment_id = NEW.comment_id) >= 3 THEN
    UPDATE public.comments SET hidden = true WHERE id = NEW.comment_id;
  END IF;
  RETURN NULL;
END;
$$;
DROP TRIGGER IF EXISTS "content_reports_hide" ON "public"."content_reports";
CREATE TRIGGER "content_reports_hide" AFTER INSERT ON "public"."content_reports"
    FOR EACH ROW EXECUTE FUNCTION "public"."hide_reported_content"();
