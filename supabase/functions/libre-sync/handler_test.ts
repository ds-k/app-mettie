// deno test supabase/functions/libre-sync
import { assertEquals } from "jsr:@std/assert@1";

import { type Deps, handleRequest } from "./handler.ts";

function req(secret?: string): Request {
  return new Request("http://x/libre-sync", {
    method: "POST",
    headers: secret ? { "x-sync-secret": secret } : {},
    body: "{}",
  });
}

Deno.test("공유 비밀이 맞아야 돈다", async () => {
  const deps: Deps = {
    secret: "s3cret",
    dueConnections: () => Promise.resolve([]),
    sync: () => Promise.reject(new Error("no")),
  };
  assertEquals((await handleRequest(req(), deps)).status, 401);
  assertEquals((await handleRequest(req("wrong!"), deps)).status, 401);
  assertEquals((await handleRequest(req("s3cret"), { ...deps, secret: undefined })).status, 401);
  assertEquals((await handleRequest(req("s3cret"), deps)).status, 200);
});

Deno.test("받을 연결을 모두 돌고 결과를 센다, 하나가 터져도 나머지는 계속", async () => {
  const seen: string[] = [];
  const deps: Deps = {
    secret: "s3cret",
    dueConnections: (limit) => {
      assertEquals(limit, 300);
      return Promise.resolve(["a", "b", "c", "d", "e", "f", "g"].map((id) => ({ id, pet_id: `pet-${id}` })));
    },
    sync: (c) => {
      seen.push(c.id);
      if (c.id === "b") return Promise.resolve({ status: "reauth_required", inserted: 0 });
      if (c.id === "c") return Promise.resolve({ status: "error", inserted: 0, error: "unavailable" });
      if (c.id === "d") return Promise.reject(new Error("boom"));
      return Promise.resolve({ status: "active", inserted: 3 });
    },
  };
  const r = await handleRequest(req("s3cret"), deps);
  assertEquals(await r.json(), { due: 7, synced: 4, inserted: 12, reauth: 1, failed: 2 });
  assertEquals(seen.sort(), ["a", "b", "c", "d", "e", "f", "g"]);
});
