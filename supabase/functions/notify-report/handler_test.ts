// deno test supabase/functions/notify-report
import { assert, assertEquals, assertStringIncludes } from "jsr:@std/assert@1";

import { buildMail, type Deps, handleRequest, type Mail, parseReport, type ReportedContent } from "./handler.ts";

const SECRET = "test-secret";

const RECORD = {
  id: "c0000000-0000-0000-0000-000000000001",
  reporter_id: "00000000-0000-0000-0000-0000000000d2",
  post_id: "b0000000-0000-0000-0000-0000000000d1",
  comment_id: null,
  reason: "spam",
  created_at: "2026-12-14T01:00:00+09:00",
};

const POST: ReportedContent = {
  kind: "post",
  id: RECORD.post_id,
  postId: RECORD.post_id,
  title: "인슐린 싸게 팝니다",
  body: "링크로 연락 주세요",
  petName: "까까",
  authorId: "00000000-0000-0000-0000-0000000000d1",
  hidden: false,
  reportCount: 1,
  createdAt: "2026-12-13T23:00:00+09:00",
};

function deps(over: Partial<Deps> = {}): Deps & { sent: Mail[]; logs: string[] } {
  const sent: Mail[] = [];
  const logs: string[] = [];
  return {
    secret: SECRET,
    loadContent: () => Promise.resolve(POST),
    sendMail: (m) => {
      sent.push(m);
      return Promise.resolve();
    },
    log: (m) => logs.push(m),
    ...over,
    sent,
    logs,
  };
}

function request(body: unknown, secret: string | null = SECRET, method = "POST"): Request {
  const headers: Record<string, string> = { "Content-Type": "application/json" };
  if (secret !== null) headers["x-webhook-secret"] = secret;
  return new Request("http://localhost/notify-report", {
    method,
    headers,
    body: method === "POST" ? JSON.stringify(body) : undefined,
  });
}

const PAYLOAD = { type: "INSERT", table: "content_reports", schema: "public", record: RECORD };

Deno.test("비밀이 맞으면 신고 메일을 보낸다", async () => {
  const d = deps();
  const res = await handleRequest(request(PAYLOAD), d);
  assertEquals(res.status, 200);
  assertEquals(await res.json(), { sent: true });
  assertEquals(d.sent.length, 1);
  assertStringIncludes(d.sent[0].subject, "글 신고 1건");
  assertStringIncludes(d.sent[0].text, "스팸·광고");
});

Deno.test("비밀이 없거나 틀리면 401, 서버에 비밀이 없으면 503", async () => {
  assertEquals((await handleRequest(request(PAYLOAD, null), deps())).status, 401);
  assertEquals((await handleRequest(request(PAYLOAD, "wrong"), deps())).status, 401);
  assertEquals((await handleRequest(request(PAYLOAD), deps({ secret: undefined }))).status, 503);
});

Deno.test("POST가 아니면 405", async () => {
  assertEquals((await handleRequest(request(null, SECRET, "GET"), deps())).status, 405);
});

Deno.test("신고가 아닌 본문은 400", async () => {
  const d = deps();
  assertEquals((await handleRequest(request({ ...PAYLOAD, table: "posts" }), d)).status, 400);
  assertEquals((await handleRequest(request({ ...PAYLOAD, type: "DELETE" }), d)).status, 400);
  assertEquals(d.sent.length, 0);
});

Deno.test("글과 댓글이 둘 다 있거나 둘 다 없으면 받지 않는다", () => {
  assertEquals(parseReport({ ...PAYLOAD, record: { ...RECORD, comment_id: "x" } }), null);
  assertEquals(parseReport({ ...PAYLOAD, record: { ...RECORD, post_id: null } }), null);
  assert(parseReport(PAYLOAD) !== null);
});

Deno.test("신고 대상이 이미 지워졌으면 보내지 않고 200", async () => {
  const d = deps({ loadContent: () => Promise.resolve(null) });
  const res = await handleRequest(request(PAYLOAD), d);
  assertEquals(res.status, 200);
  assertEquals((await res.json()).reason, "content_gone");
  assertEquals(d.sent.length, 0);
});

Deno.test("메일 설정이 없으면 로그만 남기고 200", async () => {
  const d = deps({ sendMail: null });
  const res = await handleRequest(request(PAYLOAD), d);
  assertEquals(res.status, 200);
  assertEquals((await res.json()).reason, "mailer_not_configured");
  assertEquals(d.logs.length, 1);
});

Deno.test("메일 전송이 실패하면 502", async () => {
  const d = deps({ sendMail: () => Promise.reject(new Error("down")) });
  assertEquals((await handleRequest(request(PAYLOAD), d)).status, 502);
});

Deno.test("숨김된 댓글은 숨김 해제 SQL을 넣는다", () => {
  const comment: ReportedContent = {
    ...POST,
    kind: "comment",
    id: "d0000000-0000-0000-0000-000000000001",
    title: null,
    body: "댓글 내용",
    hidden: true,
    reportCount: 3,
  };
  const mail = buildMail({ ...RECORD, post_id: null, comment_id: comment.id }, comment);
  assertStringIncludes(mail.subject, "댓글 신고 3건 · 숨김됨");
  assertStringIncludes(mail.text, `update public.comments set hidden = false where id = '${comment.id}';`);
  assertStringIncludes(mail.text, `글 ID: ${POST.postId}`);
});
