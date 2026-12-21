// deno test supabase/functions/libre-link
import { assertEquals } from "jsr:@std/assert@1";

import { LluError, type LluPatient, type LluSession } from "../_shared/librelinkup.ts";
import { type Deps, handleRequest, type SaveConnectionInput } from "./handler.ts";

const PET = "a0000000-0000-0000-0000-000000000001";
const SESSION: LluSession = { region: "ap", token: "tok", accountIdHash: "h", expiresAt: null };

function makeDeps(over: Partial<Deps> = {}) {
  const saved: SaveConnectionInput[] = [];
  const synced: string[] = [];
  const deleted: string[] = [];
  const deps: Deps = {
    getUserId: (h) => Promise.resolve(h === "Bearer good" ? "user-1" : null),
    canAccessPet: (_h, id) => Promise.resolve(id === PET),
    login: () => Promise.resolve(SESSION),
    patients: () => Promise.resolve([{ patientId: "p-1", name: "대성 김", latest: null }]),
    saveConnection: (input) => {
      saved.push(input);
      return Promise.resolve("conn-1");
    },
    getConnection: () => Promise.resolve({ id: "conn-1", last_synced_at: "2026-12-21T06:00:00Z" }),
    sync: (c) => {
      synced.push(c.id);
      return Promise.resolve({ status: "active", inserted: 48 });
    },
    deleteConnection: (id) => {
      deleted.push(id);
      return Promise.resolve();
    },
    now: () => new Date("2026-12-21T07:00:00Z"),
    ...over,
  };
  return { deps, saved, synced, deleted };
}

function req(body: unknown, auth = "Bearer good"): Request {
  return new Request("http://x/libre-link", {
    method: "POST",
    headers: { Authorization: auth, "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
}

const CONNECT = { action: "connect", pet_id: PET, email: "daeseong@gmail.com", password: "pw" };

Deno.test("로그인 안 했거나 남의 펫이면 막는다", async () => {
  const { deps } = makeDeps();
  assertEquals((await handleRequest(req(CONNECT, "Bearer bad"), deps)).status, 401);
  const r = await handleRequest(req({ ...CONNECT, pet_id: "a0000000-0000-0000-0000-000000000009" }), deps);
  assertEquals(r.status, 404);
  assertEquals((await handleRequest(req({ ...CONNECT, pet_id: "x" }), deps)).status, 400);
});

Deno.test("한 명이 공유했으면 바로 연결하고 첫 동기화, 비밀번호는 넘기지 않는다", async () => {
  const { deps, saved, synced } = makeDeps();
  const r = await handleRequest(req(CONNECT), deps);
  assertEquals(r.status, 200);
  assertEquals(await r.json(), { connected: true, imported: 48, status: "active", patient_name: "대성 김" });
  assertEquals(saved.length, 1);
  assertEquals(saved[0].accountHint, "da***@gmail.com");
  assertEquals(saved[0].patientId, "p-1");
  assertEquals(JSON.stringify(saved[0]).includes("pw"), false);
  assertEquals(synced, ["conn-1"]);
});

Deno.test("여러 명이면 고르게 하고, 고른 사람으로 연결한다", async () => {
  const two: LluPatient[] = [
    { patientId: "p-1", name: "까까 보호자", latest: null },
    { patientId: "p-2", name: "다른 사람", latest: null },
  ];
  const { deps, saved } = makeDeps({ patients: () => Promise.resolve(two) });
  const first = await handleRequest(req(CONNECT), deps);
  assertEquals(await first.json(), {
    choose: [{ patient_id: "p-1", name: "까까 보호자" }, { patient_id: "p-2", name: "다른 사람" }],
  });
  assertEquals(saved.length, 0);
  const second = await handleRequest(req({ ...CONNECT, patient_id: "p-2" }), deps);
  assertEquals(second.status, 200);
  assertEquals(saved[0].patientId, "p-2");
  assertEquals((await handleRequest(req({ ...CONNECT, patient_id: "nope" }), deps)).status, 400);
});

Deno.test("LibreLinkUp 오류를 앱이 알 수 있는 코드로", async () => {
  for (const [code, status] of [["invalid_credentials", 400], ["accept_terms", 409], ["rate_limited", 429]] as const) {
    const { deps } = makeDeps({ login: () => Promise.reject(new LluError(code)) });
    const r = await handleRequest(req(CONNECT), deps);
    assertEquals(r.status, status);
    assertEquals((await r.json()).error, code);
  }
  const { deps } = makeDeps({ patients: () => Promise.resolve([]) });
  assertEquals((await (await handleRequest(req(CONNECT), deps)).json()).error, "no_shared_patients");
});

Deno.test("지금 받기는 1분에 한 번", async () => {
  const { deps, synced } = makeDeps();
  const r = await handleRequest(req({ action: "sync", pet_id: PET }), deps);
  assertEquals(await r.json(), { imported: 48, status: "active", error: null });
  const recent = makeDeps({ getConnection: () => Promise.resolve({ id: "c", last_synced_at: "2026-12-21T06:59:30Z" }) });
  assertEquals(await (await handleRequest(req({ action: "sync", pet_id: PET }), recent.deps)).json(), {
    imported: 0,
    throttled: true,
  });
  assertEquals(recent.synced.length, 0);
  assertEquals(synced.length, 1);
  const none = makeDeps({ getConnection: () => Promise.resolve(null) });
  assertEquals((await handleRequest(req({ action: "sync", pet_id: PET }), none.deps)).status, 404);
});

Deno.test("연결 끊기", async () => {
  const { deps, deleted } = makeDeps();
  const r = await handleRequest(req({ action: "disconnect", pet_id: PET }), deps);
  assertEquals(await r.json(), { disconnected: true });
  assertEquals(deleted, [PET]);
});
