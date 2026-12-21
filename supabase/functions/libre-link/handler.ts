// 앱에서 부르는 리브레 연결 함수 (사용자 JWT 필요).
//
// POST { action: "connect", pet_id, email, password, patient_id? }
//   LibreLinkUp에 로그인해 나에게 공유된 사람을 찾는다. 여러 명이면 { choose: [...] }로 고르게 하고,
//   한 명이거나 patient_id가 오면 토큰만 암호화해 저장하고 바로 첫 동기화를 한다. 비밀번호는 저장하지 않는다.
// POST { action: "sync", pet_id }        지금 받기 (1분에 한 번)
// POST { action: "disconnect", pet_id }  연결 끊기 (토큰도 지운다)
//
// 오류는 { error: code }: unauthorized | bad_request | pet_not_found | invalid_credentials | accept_terms |
//   verify_email | no_shared_patients | not_connected | rate_limited | unavailable

import { LluError, type LluPatient, type LluSession, maskEmail } from "../_shared/librelinkup.ts";
import type { SyncResult } from "../_shared/libre_sync.ts";

export interface SaveConnectionInput {
  petId: string;
  userId: string;
  accountHint: string;
  patientName: string;
  patientId: string;
  session: LluSession;
}

export interface Deps {
  getUserId(authHeader: string): Promise<string | null>;
  /** 사용자 토큰(RLS)으로 펫이 보이는지 확인한다 */
  canAccessPet(authHeader: string, petId: string): Promise<boolean>;
  login(email: string, password: string): Promise<LluSession>;
  patients(session: LluSession): Promise<LluPatient[]>;
  /** 펫의 연결을 새로 쓰거나 바꾸고 연결 ID를 돌려준다 */
  saveConnection(input: SaveConnectionInput): Promise<string>;
  getConnection(petId: string): Promise<{ id: string; last_synced_at: string | null } | null>;
  sync(connection: { id: string; pet_id: string }): Promise<SyncResult>;
  deleteConnection(petId: string): Promise<void>;
  now(): Date;
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const MANUAL_SYNC_GAP_MS = 60_000;

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

const errorStatus: Record<string, number> = {
  invalid_credentials: 400,
  accept_terms: 409,
  verify_email: 409,
  no_shared_patients: 409,
  rate_limited: 429,
  unauthorized: 401,
  bad_region: 502,
  unavailable: 502,
};

export async function handleRequest(req: Request, deps: Deps): Promise<Response> {
  if (req.method !== "POST") return json({ error: "bad_request" }, 405);
  const auth = req.headers.get("Authorization") ?? "";
  const userId = auth ? await deps.getUserId(auth) : null;
  if (!userId) return json({ error: "unauthorized" }, 401);

  // deno-lint-ignore no-explicit-any
  let body: any;
  try {
    body = await req.json();
  } catch {
    return json({ error: "bad_request" }, 400);
  }
  const petId = body?.pet_id;
  if (typeof petId !== "string" || !UUID.test(petId)) return json({ error: "bad_request" }, 400);
  if (!(await deps.canAccessPet(auth, petId))) return json({ error: "pet_not_found" }, 404);

  switch (body.action) {
    case "connect":
      return await connect(body, petId, userId, deps);
    case "sync": {
      const conn = await deps.getConnection(petId);
      if (!conn) return json({ error: "not_connected" }, 404);
      const last = conn.last_synced_at ? new Date(conn.last_synced_at).getTime() : 0;
      if (deps.now().getTime() - last < MANUAL_SYNC_GAP_MS) return json({ imported: 0, throttled: true });
      const r = await deps.sync({ id: conn.id, pet_id: petId });
      return json({ imported: r.inserted, status: r.status, error: r.error ?? null });
    }
    case "disconnect":
      await deps.deleteConnection(petId);
      return json({ disconnected: true });
    default:
      return json({ error: "bad_request" }, 400);
  }
}

// deno-lint-ignore no-explicit-any
async function connect(body: any, petId: string, userId: string, deps: Deps): Promise<Response> {
  const email = typeof body.email === "string" ? body.email.trim() : "";
  const password = typeof body.password === "string" ? body.password : "";
  if (!email.includes("@") || email.length > 254 || !password || password.length > 256) {
    return json({ error: "bad_request" }, 400);
  }

  let session: LluSession;
  let patients: LluPatient[];
  try {
    session = await deps.login(email, password);
    patients = await deps.patients(session);
  } catch (e) {
    const code = e instanceof LluError ? (e.code === "unauthorized" ? "invalid_credentials" : e.code) : "unavailable";
    if (!(e instanceof LluError)) console.error("libre-link connect", e);
    return json({ error: code }, errorStatus[code] ?? 502);
  }

  if (patients.length === 0) return json({ error: "no_shared_patients" }, 409);

  let patient: LluPatient | undefined;
  if (typeof body.patient_id === "string") {
    patient = patients.find((p) => p.patientId === body.patient_id);
    if (!patient) return json({ error: "bad_request" }, 400);
  } else if (patients.length === 1) {
    patient = patients[0];
  } else {
    return json({ choose: patients.map((p) => ({ patient_id: p.patientId, name: p.name })) });
  }

  const connectionId = await deps.saveConnection({
    petId,
    userId,
    accountHint: maskEmail(email),
    patientName: patient.name,
    patientId: patient.patientId,
    session,
  });
  const r = await deps.sync({ id: connectionId, pet_id: petId });
  return json({ connected: true, imported: r.inserted, status: r.status, patient_name: patient.name });
}
