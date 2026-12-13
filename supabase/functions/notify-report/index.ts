// 커뮤니티 신고 알림 Edge Function 진입점.
//
// 시크릿 (supabase secrets set)
//   REPORT_WEBHOOK_SECRET  DB 트리거가 보내는 x-webhook-secret과 같은 값. Vault의 report_notify_secret과 맞춘다
//   RESEND_API_KEY         Resend API 키. 없으면 메일 없이 로그만 남긴다
//   REPORT_NOTIFY_TO       받을 주소 (쉼표로 여러 개)
//   REPORT_NOTIFY_FROM     보내는 주소. Resend에서 인증한 도메인 주소 (기본: Mettie <onboarding@resend.dev>)
// Supabase가 자동으로 넣는 값: SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY

import { createClient } from "npm:@supabase/supabase-js@2.118.0";

import { type Deps, handleRequest, type Mail, type ReportedContent } from "./handler.ts";

const service = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
  auth: { persistSession: false },
});

function resendMailer(): ((mail: Mail) => Promise<void>) | null {
  const key = Deno.env.get("RESEND_API_KEY");
  const to = (Deno.env.get("REPORT_NOTIFY_TO") ?? "").split(",").map((s) => s.trim()).filter(Boolean);
  if (!key || to.length === 0) return null;
  const from = Deno.env.get("REPORT_NOTIFY_FROM") || "Mettie <onboarding@resend.dev>";
  return async (mail) => {
    const res = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: { Authorization: `Bearer ${key}`, "Content-Type": "application/json" },
      body: JSON.stringify({ from, to, subject: mail.subject, text: mail.text }),
    });
    if (!res.ok) throw new Error(`resend ${res.status}: ${await res.text()}`);
  };
}

async function countReports(column: "post_id" | "comment_id", id: string): Promise<number> {
  const { count, error } = await service.from("content_reports")
    .select("id", { count: "exact", head: true }).eq(column, id);
  if (error) throw error;
  return count ?? 0;
}

const deps: Deps = {
  secret: Deno.env.get("REPORT_WEBHOOK_SECRET"),

  async loadContent(report): Promise<ReportedContent | null> {
    if (report.post_id) {
      const { data, error } = await service.from("posts")
        .select("id,title,body,pet_name,author_id,hidden,created_at").eq("id", report.post_id).maybeSingle();
      if (error) throw error;
      if (!data) return null;
      return {
        kind: "post",
        id: data.id,
        postId: data.id,
        title: data.title,
        body: data.body,
        petName: data.pet_name,
        authorId: data.author_id,
        hidden: data.hidden,
        createdAt: data.created_at,
        reportCount: await countReports("post_id", data.id),
      };
    }
    const { data, error } = await service.from("comments")
      .select("id,post_id,body,pet_name,author_id,hidden,created_at").eq("id", report.comment_id!).maybeSingle();
    if (error) throw error;
    if (!data) return null;
    return {
      kind: "comment",
      id: data.id,
      postId: data.post_id,
      title: null,
      body: data.body,
      petName: data.pet_name,
      authorId: data.author_id,
      hidden: data.hidden,
      createdAt: data.created_at,
      reportCount: await countReports("comment_id", data.id),
    };
  },

  sendMail: resendMailer(),
  log: (m) => console.error(m),
};

Deno.serve((req) => handleRequest(req, deps));
