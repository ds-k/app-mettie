// 5분마다 pg_cron(request_libre_sync)이 부르는 동기화 함수. 사용자 JWT 대신 공유 비밀(x-sync-secret)을 쓴다.
// 다시 로그인이 필요한 연결은 건너뛰고, 나머지를 몇 개씩 나눠 동시에 받는다.

import type { SyncResult } from "../_shared/libre_sync.ts";

export interface DueConnection {
  id: string;
  pet_id: string;
}

export interface Deps {
  secret: string | undefined;
  /** 받을 차례인 연결 (reauth_required 제외, 마지막 동기화가 오래된 순) */
  dueConnections(limit: number): Promise<DueConnection[]>;
  sync(connection: DueConnection): Promise<SyncResult>;
}

const BATCH = 300;
const CONCURRENCY = 5;

function timingSafeEqual(a: string, b: string): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}

export async function handleRequest(req: Request, deps: Deps): Promise<Response> {
  const given = req.headers.get("x-sync-secret") ?? "";
  if (!deps.secret || !timingSafeEqual(given, deps.secret)) {
    return new Response(JSON.stringify({ error: "unauthorized" }), { status: 401 });
  }

  const due = await deps.dueConnections(BATCH);
  const totals = { synced: 0, inserted: 0, reauth: 0, failed: 0 };
  let next = 0;
  const worker = async () => {
    while (next < due.length) {
      const c = due[next++];
      try {
        const r = await deps.sync(c);
        if (r.status === "active") totals.synced++;
        else if (r.status === "reauth_required") totals.reauth++;
        else totals.failed++;
        totals.inserted += r.inserted;
      } catch (e) {
        totals.failed++;
        console.error("libre-sync", c.id, e);
      }
    }
  };
  await Promise.all(Array.from({ length: Math.min(CONCURRENCY, due.length) }, worker));
  return new Response(JSON.stringify({ due: due.length, ...totals }), {
    headers: { "Content-Type": "application/json" },
  });
}
