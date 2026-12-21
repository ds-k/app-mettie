// deno test supabase/functions/_shared
import { assert, assertEquals, assertRejects } from "jsr:@std/assert@1";

import {
  baseUrl,
  connections,
  decryptToken,
  encryptToken,
  type FetchFn,
  graph,
  login,
  LluError,
  type LluReading,
  maskEmail,
  parseFactoryTimestamp,
  sha256Hex,
} from "./librelinkup.ts";
import { type ConnectionPatch, type StoredSecret, syncConnection, type SyncStore } from "./libre_sync.ts";

const KEY = btoa(String.fromCharCode(...new Uint8Array(32).map((_, i) => i)));

function jsonRes(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });
}

/** 요청을 기록하고 순서대로 응답하는 가짜 fetch */
function fakeFetch(responses: Response[]) {
  const calls: { url: string; init?: RequestInit }[] = [];
  const fn: FetchFn = (url, init) => {
    calls.push({ url, init });
    const r = responses.shift();
    if (!r) throw new Error(`unexpected call ${url}`);
    return Promise.resolve(r);
  };
  return { fn, calls };
}

const LOGIN_OK = {
  status: 0,
  data: { user: { id: "user-123" }, authTicket: { token: "tok", expires: 1797000000, duration: 15552000000 } },
};

Deno.test("FactoryTimestamp는 UTC 12시간제로 읽고 분 단위로 자른다", () => {
  assertEquals(parseFactoryTimestamp("12/21/2026 6:30:41 AM")?.toISOString(), "2026-12-21T06:30:00.000Z");
  assertEquals(parseFactoryTimestamp("12/21/2026 12:05:00 AM")?.toISOString(), "2026-12-21T00:05:00.000Z");
  assertEquals(parseFactoryTimestamp("12/21/2026 12:05:00 PM")?.toISOString(), "2026-12-21T12:05:00.000Z");
  assertEquals(parseFactoryTimestamp("1/2/2027 11:59:59 PM")?.toISOString(), "2027-01-02T23:59:00.000Z");
  assertEquals(parseFactoryTimestamp("2026-12-21T06:30:00Z"), null);
});

Deno.test("지역 이름으로만 주소를 만든다", () => {
  assertEquals(baseUrl("us"), "https://api.libreview.io");
  assertEquals(baseUrl("AP"), "https://api-ap.libreview.io");
  assertEquals(baseUrl("eu2"), "https://api-eu2.libreview.io");
  for (const bad of ["evil.com/", "a", "../x", "abcde"]) {
    try {
      baseUrl(bad);
      throw new Error("should throw");
    } catch (e) {
      assert(e instanceof LluError && e.code === "bad_region");
    }
  }
});

Deno.test("로그인: 토큰, 만료, account-id 해시, 버전 헤더", async () => {
  const { fn, calls } = fakeFetch([jsonRes(LOGIN_OK)]);
  const s = await login(fn, "a@b.c", "pw");
  assertEquals(s.token, "tok");
  assertEquals(s.region, "us");
  assertEquals(s.accountIdHash, await sha256Hex("user-123"));
  assertEquals(s.expiresAt?.toISOString(), new Date(1797000000 * 1000).toISOString());
  assertEquals(calls[0].url, "https://api.libreview.io/llu/auth/login");
  const h = calls[0].init?.headers as Record<string, string>;
  assertEquals(h.product, "llu.android");
  assert(h.version);
  assertEquals(JSON.parse(calls[0].init?.body as string), { email: "a@b.c", password: "pw" });
});

Deno.test("로그인: 다른 지역이면 한 번 따라간다", async () => {
  const { fn, calls } = fakeFetch([jsonRes({ status: 0, data: { redirect: true, region: "ap" } }), jsonRes(LOGIN_OK)]);
  const s = await login(fn, "a@b.c", "pw");
  assertEquals(s.region, "ap");
  assertEquals(calls[1].url, "https://api-ap.libreview.io/llu/auth/login");
});

Deno.test("로그인: 이상한 지역으로는 가지 않는다", async () => {
  const { fn } = fakeFetch([jsonRes({ status: 0, data: { redirect: true, region: "evil.com/x" } })]);
  await assertRejects(() => login(fn, "a@b.c", "pw"), LluError, "bad region");
});

Deno.test("로그인: 비밀번호 틀림·약관 동의·이메일 인증", async () => {
  const cases: [unknown, string][] = [
    [{ status: 2, error: { message: "notAuthenticated" } }, "invalid_credentials"],
    [{ status: 4, data: { step: { type: "tou" } } }, "accept_terms"],
    [{ status: 4, data: { step: { type: "pp" } } }, "accept_terms"],
    [{ status: 4, data: { step: { type: "verifyEmail" } } }, "verify_email"],
  ];
  for (const [body, code] of cases) {
    const { fn } = fakeFetch([jsonRes(body)]);
    const e = await assertRejects(() => login(fn, "a@b.c", "pw"), LluError);
    assertEquals(e.code, code);
  }
  const { fn } = fakeFetch([jsonRes({}, 401)]);
  assertEquals((await assertRejects(() => login(fn, "a@b.c", "pw"), LluError)).code, "invalid_credentials");
});

const SESSION = { region: "ap", token: "tok", accountIdHash: "hash", expiresAt: null };

Deno.test("공유한 사람 목록: 이름과 최신값", async () => {
  const { fn, calls } = fakeFetch([jsonRes({
    status: 0,
    data: [{
      patientId: "p-1",
      firstName: "대성",
      lastName: "김",
      glucoseMeasurement: { FactoryTimestamp: "12/21/2026 7:00:12 AM", ValueInMgPerDl: 142, TrendArrow: 4 },
    }, { notAPatient: true }],
  })]);
  const ps = await connections(fn, SESSION);
  assertEquals(ps.length, 1);
  assertEquals(ps[0].name, "대성 김");
  assertEquals(ps[0].latest?.valueMgdl, 142);
  assertEquals(ps[0].latest?.trend, 4);
  const h = calls[0].init?.headers as Record<string, string>;
  assertEquals(h.authorization, "Bearer tok");
  assertEquals(h["account-id"], "hash");
  assertEquals(calls[0].url, "https://api-ap.libreview.io/llu/connections");
});

Deno.test("그래프: 최신값 포함, 같은 분 하나, 시각 순, 범위 밖 값은 맞춤", async () => {
  const { fn } = fakeFetch([jsonRes({
    status: 0,
    data: {
      connection: { glucoseMeasurement: { FactoryTimestamp: "12/21/2026 7:00:30 AM", ValueInMgPerDl: 150, TrendArrow: 3 } },
      graphData: [
        { FactoryTimestamp: "12/21/2026 6:45:00 AM", ValueInMgPerDl: 160 },
        { FactoryTimestamp: "12/21/2026 6:30:00 AM", ValueInMgPerDl: 700 },
        { FactoryTimestamp: "12/21/2026 7:00:00 AM", ValueInMgPerDl: 149 },
        { FactoryTimestamp: "bad", ValueInMgPerDl: 100 },
        { FactoryTimestamp: "12/21/2026 6:15:00 AM", ValueInMgPerDl: 10 },
      ],
    },
  })]);
  const rs = await graph(fn, SESSION, "p-1");
  assertEquals(rs.map((r) => [r.at.toISOString().slice(11, 16), r.valueMgdl, r.trend]), [
    ["06:15", 20, null],
    ["06:30", 600, null],
    ["06:45", 160, null],
    ["07:00", 150, 3],
  ]);
});

Deno.test("그래프: 토큰이 끝나면 unauthorized", async () => {
  const { fn } = fakeFetch([jsonRes({ status: 0 }, 401)]);
  assertEquals((await assertRejects(() => graph(fn, SESSION, "p-1"), LluError)).code, "unauthorized");
  await assertRejects(() => graph(fn, SESSION, "../x"), LluError);
});

Deno.test("토큰 암호화는 되돌릴 수 있고 매번 다르다", async () => {
  const a = await encryptToken(KEY, "secret-token");
  const b = await encryptToken(KEY, "secret-token");
  assert(a !== b);
  assert(!a.includes("secret"));
  assertEquals(await decryptToken(KEY, a), "secret-token");
  const otherKey = btoa(String.fromCharCode(...new Uint8Array(32).fill(7)));
  await assertRejects(() => decryptToken(otherKey, a));
});

Deno.test("32자 이상 문자열 키도 쓸 수 있고, 짧은 키는 막는다", async () => {
  const passphrase = "x7Qp-long-random-passphrase-for-tests-0001";
  const ct = await encryptToken(passphrase, "tok");
  assertEquals(await decryptToken(passphrase, ct), "tok");
  await assertRejects(() => encryptToken("short", "tok"));
});

Deno.test("이메일 가리기", () => {
  assertEquals(maskEmail("daeseong@gmail.com"), "da***@gmail.com");
  assertEquals(maskEmail("a@x.io"), "a***@x.io");
  assertEquals(maskEmail("nope"), "***");
});

// ── syncConnection ──

function memoryStore(secret: StoredSecret | null) {
  const saved: LluReading[] = [];
  const patches: ConnectionPatch[] = [];
  const store: SyncStore = {
    loadSecret: () => Promise.resolve(secret),
    saveReadings: (_pet, rs) => {
      saved.push(...rs);
      return Promise.resolve(rs.length);
    },
    updateConnection: (_id, p) => {
      patches.push(p);
      return Promise.resolve();
    },
  };
  return { store, saved, patches };
}

const NOW = new Date("2026-12-21T07:02:00Z");

Deno.test("동기화: 새 값을 넣고 active, 마지막 측정 시각을 적는다", async () => {
  const { store, saved, patches } = memoryStore({
    region: "ap",
    tokenCiphertext: await encryptToken(KEY, "tok"),
    accountIdHash: "hash",
    patientId: "p-1",
    tokenExpiresAt: new Date("2027-06-01T00:00:00Z"),
  });
  const { fn, calls } = fakeFetch([jsonRes({
    data: {
      connection: { glucoseMeasurement: { FactoryTimestamp: "12/21/2026 7:00:00 AM", ValueInMgPerDl: 150, TrendArrow: 2 } },
      graphData: [
        { FactoryTimestamp: "12/21/2026 6:45:00 AM", ValueInMgPerDl: 160 },
        // 기기 시계가 앞서간 값은 버린다
        { FactoryTimestamp: "12/21/2026 9:00:00 AM", ValueInMgPerDl: 99 },
      ],
    },
  })]);
  const r = await syncConnection(store, fn, KEY, { id: "c1", pet_id: "pet" }, NOW);
  assertEquals(r, { status: "active", inserted: 2 });
  assertEquals(saved.map((s) => s.valueMgdl), [160, 150]);
  assertEquals(patches[0].status, "active");
  assertEquals(patches[0].last_reading_at, "2026-12-21T07:00:00.000Z");
  assertEquals((calls[0].init?.headers as Record<string, string>).authorization, "Bearer tok");
});

Deno.test("동기화: 만료된 토큰은 부르지 않고 다시 연결 필요", async () => {
  const { store, patches } = memoryStore({
    region: "us",
    tokenCiphertext: await encryptToken(KEY, "tok"),
    accountIdHash: "h",
    patientId: "p",
    tokenExpiresAt: new Date("2026-12-01T00:00:00Z"),
  });
  const { fn, calls } = fakeFetch([]);
  const r = await syncConnection(store, fn, KEY, { id: "c1", pet_id: "pet" }, NOW);
  assertEquals(r.status, "reauth_required");
  assertEquals(calls.length, 0);
  assertEquals(patches[0].last_error, "token_expired");
});

Deno.test("동기화: 401이면 다시 연결 필요, 서버 오류면 error", async () => {
  const secret = {
    region: "us",
    tokenCiphertext: await encryptToken(KEY, "tok"),
    accountIdHash: "h",
    patientId: "p",
    tokenExpiresAt: null,
  };
  const a = memoryStore(secret);
  assertEquals(
    (await syncConnection(a.store, fakeFetch([jsonRes({}, 401)]).fn, KEY, { id: "c", pet_id: "x" }, NOW)).status,
    "reauth_required",
  );
  const b = memoryStore(secret);
  const r = await syncConnection(b.store, fakeFetch([jsonRes({}, 500)]).fn, KEY, { id: "c", pet_id: "x" }, NOW);
  assertEquals(r, { status: "error", inserted: 0, error: "unavailable" });
});
