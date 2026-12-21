// LibreLinkUp(Abbott) 팔로워 API 클라이언트.
//
// 공개 API가 아니다. LibreLinkUp 앱이 쓰는 주소와 헤더를 따른다. 바뀌면 여기만 고친다.
//   POST /llu/auth/login                     토큰 발급 (지역이 다르면 redirect + region)
//   GET  /llu/connections                    나에게 공유한 사람 목록 + 최신값
//   GET  /llu/connections/{patientId}/graph  최근 약 12시간, 15분 간격 + 최신값
// 2025년부터 로그인 뒤 요청에는 account-id(사용자 ID의 SHA-256) 헤더가 필요하다.

export const LLU_VERSION = "4.16.0";
export const LLU_PRODUCT = "llu.android";

export type LluErrorCode =
  | "invalid_credentials" // 이메일·비밀번호가 틀림
  | "accept_terms" // LibreLinkUp 앱에서 약관·개인정보 동의가 남음
  | "verify_email" // LibreLinkUp 이메일 인증이 남음
  | "unauthorized" // 토큰 만료·취소 → 다시 연결
  | "rate_limited"
  | "bad_region"
  | "unavailable"; // 그 밖의 서버 오류·형식 변경

export class LluError extends Error {
  constructor(readonly code: LluErrorCode, message?: string) {
    super(message ?? code);
  }
}

export type FetchFn = (input: string, init?: RequestInit) => Promise<Response>;

export interface LluSession {
  region: string;
  token: string;
  accountIdHash: string;
  /** 토큰 만료 시각 (모르면 null) */
  expiresAt: Date | null;
}

export interface LluReading {
  /** 분 단위로 자른 UTC 시각 */
  at: Date;
  valueMgdl: number;
  /** 1 급하강 … 5 급상승. 그래프 값에는 없다 */
  trend: number | null;
}

export interface LluPatient {
  patientId: string;
  name: string;
  latest: LluReading | null;
}

const REGION = /^[a-z0-9]{2,4}$/;

/** 지역 이름으로만 주소를 만든다 (응답에 든 임의 주소로 가지 않게). */
export function baseUrl(region: string): string {
  const r = region.toLowerCase();
  if (!REGION.test(r)) throw new LluError("bad_region", `bad region ${region}`);
  return r === "us" || r === "global" ? "https://api.libreview.io" : `https://api-${r}.libreview.io`;
}

function headers(session?: LluSession): Record<string, string> {
  return {
    "accept": "application/json",
    "cache-control": "no-cache",
    "content-type": "application/json",
    "product": LLU_PRODUCT,
    "version": LLU_VERSION,
    ...(session ? { "authorization": `Bearer ${session.token}`, "account-id": session.accountIdHash } : {}),
  };
}

export async function sha256Hex(text: string): Promise<string> {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text));
  return [...new Uint8Array(digest)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

async function readJson(res: Response): Promise<Record<string, unknown>> {
  if (res.status === 401 || res.status === 403) throw new LluError("unauthorized", `http ${res.status}`);
  if (res.status === 429) throw new LluError("rate_limited");
  if (!res.ok) throw new LluError("unavailable", `http ${res.status}`);
  try {
    return await res.json() as Record<string, unknown>;
  } catch {
    throw new LluError("unavailable", "not json");
  }
}

// deno-lint-ignore no-explicit-any
type Json = any;

/** 로그인. 지역이 다르면 한 번 따라간다. */
export async function login(fetchFn: FetchFn, email: string, password: string, region = "us"): Promise<LluSession> {
  for (let hop = 0; hop < 2; hop++) {
    const res = await fetchFn(`${baseUrl(region)}/llu/auth/login`, {
      method: "POST",
      headers: headers(),
      body: JSON.stringify({ email, password }),
    });
    // 로그인 실패는 401 대신 200 + status 코드로 오기도 한다
    if (res.status === 401) throw new LluError("invalid_credentials");
    const body: Json = await readJson(res);
    const data: Json = body.data ?? {};
    if (data.redirect === true && typeof data.region === "string") {
      region = data.region.toLowerCase();
      baseUrl(region); // 허용된 모양인지 확인
      continue;
    }
    switch (data.step?.type) {
      case "tou":
      case "pp":
        throw new LluError("accept_terms");
      case "verifyEmail":
        throw new LluError("verify_email");
    }
    const token = data.authTicket?.token;
    const userId = data.user?.id;
    if (body.status === 2 || typeof token !== "string" || typeof userId !== "string") {
      throw new LluError(body.status === 2 || body.status === 0 ? "invalid_credentials" : "unavailable");
    }
    const expires = Number(data.authTicket?.expires);
    return {
      region,
      token,
      accountIdHash: await sha256Hex(userId),
      expiresAt: Number.isFinite(expires) && expires > 0 ? new Date(expires * 1000) : null,
    };
  }
  throw new LluError("bad_region", "redirect loop");
}

/** "12/21/2026 6:30:00 AM" (FactoryTimestamp, UTC) → Date. 분 단위로 자른다. */
export function parseFactoryTimestamp(text: string): Date | null {
  const m = /^(\d{1,2})\/(\d{1,2})\/(\d{4}) (\d{1,2}):(\d{2})(?::(\d{2}))? ?(AM|PM)?$/i.exec(text.trim());
  if (!m) return null;
  const [, mo, d, y, hRaw, mi, , ampm] = m;
  let h = Number(hRaw);
  if (ampm) {
    const pm = ampm.toUpperCase() === "PM";
    if (h === 12) h = pm ? 12 : 0;
    else if (pm) h += 12;
  }
  const date = new Date(Date.UTC(Number(y), Number(mo) - 1, Number(d), h, Number(mi)));
  return Number.isNaN(date.getTime()) ? null : date;
}

export function toReading(item: Json): LluReading | null {
  if (!item || typeof item !== "object") return null;
  const at = typeof item.FactoryTimestamp === "string" ? parseFactoryTimestamp(item.FactoryTimestamp) : null;
  const raw = Number(item.ValueInMgPerDl ?? item.Value);
  if (!at || !Number.isFinite(raw)) return null;
  // LO/HI는 센서 측정 범위 끝값으로 온다. 저장 범위(20–600) 안으로 맞춘다
  const valueMgdl = Math.min(600, Math.max(20, Math.round(raw)));
  const trend = Number(item.TrendArrow);
  return { at, valueMgdl, trend: Number.isInteger(trend) && trend >= 1 && trend <= 5 ? trend : null };
}

function patientName(c: Json): string {
  return [c.firstName, c.lastName].filter((s) => typeof s === "string" && s.trim()).join(" ").trim();
}

export async function connections(fetchFn: FetchFn, session: LluSession): Promise<LluPatient[]> {
  const res = await fetchFn(`${baseUrl(session.region)}/llu/connections`, { headers: headers(session) });
  const body: Json = await readJson(res);
  if (!Array.isArray(body.data)) throw new LluError("unavailable", "connections shape");
  return body.data
    .filter((c: Json) => typeof c?.patientId === "string")
    .map((c: Json) => ({ patientId: c.patientId, name: patientName(c), latest: toReading(c.glucoseMeasurement) }));
}

/** 최근 약 12시간(15분 간격)과 최신값. 시각 오름차순, 같은 분은 하나만. */
export async function graph(fetchFn: FetchFn, session: LluSession, patientId: string): Promise<LluReading[]> {
  if (!/^[0-9a-zA-Z-]{1,64}$/.test(patientId)) throw new LluError("unavailable", "bad patient id");
  const res = await fetchFn(`${baseUrl(session.region)}/llu/connections/${patientId}/graph`, {
    headers: headers(session),
  });
  const body: Json = await readJson(res);
  const data: Json = body.data;
  if (!data || typeof data !== "object") throw new LluError("unavailable", "graph shape");
  const items: Json[] = [...(Array.isArray(data.graphData) ? data.graphData : []), data.connection?.glucoseMeasurement];
  const byMinute = new Map<number, LluReading>();
  for (const item of items) {
    const r = toReading(item);
    if (!r) continue;
    const prev = byMinute.get(r.at.getTime());
    // 같은 분이면 추세가 있는 최신값을 남긴다
    if (!prev || (r.trend !== null && prev.trend === null)) byMinute.set(r.at.getTime(), r);
  }
  return [...byMinute.values()].sort((a, b) => a.at.getTime() - b.at.getTime());
}

/** da***@gmail.com 처럼 가린다. */
export function maskEmail(email: string): string {
  const [local, domain] = email.trim().split("@");
  if (!domain) return "***";
  return `${local.slice(0, Math.min(2, local.length))}***@${domain}`;
}

// ── 토큰 암호화 (AES-GCM 256) ──
// LIBRE_TOKEN_KEY는 base64 32바이트(openssl rand -base64 32)이거나, 32자 이상 무작위 문자열(SHA-256으로 키를 만든다).

async function importKey(key: string): Promise<CryptoKey> {
  let raw: Uint8Array<ArrayBuffer> | null = null;
  try {
    const decoded = Uint8Array.from(atob(key), (c) => c.charCodeAt(0));
    if (decoded.length === 32) raw = decoded;
  } catch {
    // base64가 아니면 아래에서 문자열로 만든다
  }
  if (!raw) {
    if (key.length < 32) throw new Error("LIBRE_TOKEN_KEY must be base64 32 bytes or at least 32 characters");
    raw = new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(key)));
  }
  return await crypto.subtle.importKey("raw", raw, "AES-GCM", false, ["encrypt", "decrypt"]);
}

function toB64(bytes: Uint8Array): string {
  let s = "";
  for (const b of bytes) s += String.fromCharCode(b);
  return btoa(s);
}

export async function encryptToken(keyB64: string, token: string): Promise<string> {
  const iv = crypto.getRandomValues(new Uint8Array(12));
  const ct = new Uint8Array(
    await crypto.subtle.encrypt({ name: "AES-GCM", iv }, await importKey(keyB64), new TextEncoder().encode(token)),
  );
  const out = new Uint8Array(iv.length + ct.length);
  out.set(iv);
  out.set(ct, iv.length);
  return toB64(out);
}

export async function decryptToken(keyB64: string, ciphertext: string): Promise<string> {
  const bytes = Uint8Array.from(atob(ciphertext), (c) => c.charCodeAt(0));
  const pt = await crypto.subtle.decrypt(
    { name: "AES-GCM", iv: bytes.slice(0, 12) },
    await importKey(keyB64),
    bytes.slice(12),
  );
  return new TextDecoder().decode(pt);
}
