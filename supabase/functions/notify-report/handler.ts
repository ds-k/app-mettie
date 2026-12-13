// 커뮤니티 신고 알림: content_reports에 신고가 들어오면 운영자에게 메일을 보낸다.
//
// DB 트리거(notify_content_report)가 pg_net으로 이 함수를 부른다. 본문은 Supabase Database Webhook과 같은 모양
// ({type: "INSERT", table: "content_reports", record}), 헤더 x-webhook-secret은 REPORT_WEBHOOK_SECRET과 같아야 한다.
// 사용자 JWT가 없으므로 config.toml에서 verify_jwt = false로 두고 공유 비밀로만 확인한다.

export interface ReportRow {
  id: string;
  reporter_id: string;
  post_id: string | null;
  comment_id: string | null;
  reason: string;
  created_at: string;
}

/** 신고된 글·댓글의 현재 상태 (서비스 키로 조회) */
export interface ReportedContent {
  kind: "post" | "comment";
  id: string;
  /** 댓글이면 댓글이 달린 글 ID */
  postId: string;
  title: string | null;
  body: string;
  petName: string;
  authorId: string;
  hidden: boolean;
  /** 이 글·댓글을 신고한 서로 다른 사람 수 */
  reportCount: number;
  createdAt: string;
}

export interface Mail {
  subject: string;
  text: string;
}

export interface Deps {
  /** REPORT_WEBHOOK_SECRET. 없으면 503 */
  secret: string | undefined;
  loadContent(report: ReportRow): Promise<ReportedContent | null>;
  /** 메일 설정이 없으면 null. 그때는 로그만 남긴다 */
  sendMail: ((mail: Mail) => Promise<void>) | null;
  log(message: string): void;
}

/** 트리거 hide_reported_content와 같은 기준 */
export const HIDE_THRESHOLD = 3;

const REASON_LABELS: Record<string, string> = {
  spam: "스팸·광고",
  abuse: "욕설·괴롭힘",
  misinfo: "잘못된 건강 정보",
  other: "기타",
};

export async function handleRequest(req: Request, deps: Deps): Promise<Response> {
  if (req.method !== "POST") return json(405, { error: "method_not_allowed" });
  if (!deps.secret) return json(503, { error: "not_configured" });
  if (!safeEqual(req.headers.get("x-webhook-secret") ?? "", deps.secret)) {
    return json(401, { error: "unauthorized" });
  }

  let payload: unknown;
  try {
    payload = await req.json();
  } catch {
    return json(400, { error: "invalid_json" });
  }
  const report = parseReport(payload);
  if (!report) return json(400, { error: "invalid_payload" });

  let content: ReportedContent | null;
  try {
    content = await deps.loadContent(report);
  } catch (e) {
    deps.log(`notify-report: 신고 대상 조회 실패 ${report.id}: ${e}`);
    return json(500, { error: "load_failed" });
  }
  // 신고 직후 작성자가 지웠으면 알릴 내용이 없다
  if (!content) return json(200, { sent: false, reason: "content_gone" });

  const mail = buildMail(report, content);
  if (!deps.sendMail) {
    deps.log(`notify-report: 메일 설정이 없어 보내지 않음 — ${mail.subject}`);
    return json(200, { sent: false, reason: "mailer_not_configured" });
  }
  try {
    await deps.sendMail(mail);
  } catch (e) {
    deps.log(`notify-report: 메일 전송 실패 ${report.id}: ${e}`);
    return json(502, { error: "send_failed" });
  }
  return json(200, { sent: true });
}

export function parseReport(payload: unknown): ReportRow | null {
  if (!isObject(payload) || payload.type !== "INSERT" || payload.table !== "content_reports") return null;
  const r = payload.record;
  if (!isObject(r)) return null;
  const str = (v: unknown) => (typeof v === "string" && v.length > 0 ? v : null);
  const id = str(r.id), reporter = str(r.reporter_id), reason = str(r.reason), created = str(r.created_at);
  const postId = str(r.post_id), commentId = str(r.comment_id);
  if (!id || !reporter || !reason || !created) return null;
  // 테이블 CHECK와 같다: 글과 댓글 중 하나만
  if ((postId === null) === (commentId === null)) return null;
  return { id, reporter_id: reporter, post_id: postId, comment_id: commentId, reason, created_at: created };
}

export function buildMail(report: ReportRow, c: ReportedContent): Mail {
  const kindLabel = c.kind === "post" ? "글" : "댓글";
  const table = c.kind === "post" ? "posts" : "comments";
  const reason = REASON_LABELS[report.reason] ?? report.reason;
  const status = c.hidden ? "숨김됨" : "보이는 중";
  const subject = `[메티] ${kindLabel} 신고 ${c.reportCount}건 · ${status}: ${snippet(c.title ?? c.body, 30)}`;

  const lines = [
    `커뮤니티 ${kindLabel}에 신고가 들어왔어요.`,
    "",
    `신고 사유: ${reason}`,
    `누적 신고: ${c.reportCount}명 (${HIDE_THRESHOLD}명이 되면 자동으로 숨겨요)`,
    `상태: ${status}`,
    `작성자: ${c.petName} 보호자 (${c.authorId})`,
    `작성 시각: ${c.createdAt}`,
    `신고한 사람: ${report.reporter_id}`,
    `글 ID: ${c.postId}`,
  ];
  if (c.kind === "comment") lines.push(`댓글 ID: ${c.id}`);
  lines.push("", "내용");
  if (c.title) lines.push(`제목: ${c.title}`);
  lines.push(snippet(c.body, 1000));
  lines.push(
    "",
    "Supabase SQL 편집기에서 처리할 수 있어요.",
    c.hidden
      ? `숨김 해제: update public.${table} set hidden = false where id = '${c.id}';`
      : `직접 숨기기: update public.${table} set hidden = true where id = '${c.id}';`,
    `삭제: delete from public.${table} where id = '${c.id}';`,
  );
  return { subject, text: lines.join("\n") };
}

function snippet(text: string, max: number): string {
  const flat = max <= 100 ? text.replace(/\s+/g, " ").trim() : text.trim();
  return flat.length > max ? `${flat.slice(0, max)}…` : flat;
}

function safeEqual(a: string, b: string): boolean {
  const enc = new TextEncoder();
  const x = enc.encode(a), y = enc.encode(b);
  let diff = x.length ^ y.length;
  for (let i = 0; i < Math.max(x.length, y.length); i++) diff |= (x[i] ?? 0) ^ (y[i] ?? 0);
  return diff === 0;
}

function isObject(v: unknown): v is Record<string, unknown> {
  return typeof v === "object" && v !== null && !Array.isArray(v);
}

function json(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });
}
