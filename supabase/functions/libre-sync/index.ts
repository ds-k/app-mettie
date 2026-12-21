// 리브레 자동 동기화 Edge Function 진입점 (pg_cron → request_libre_sync() → 여기).
//
// 시크릿 (supabase secrets set)
//   LIBRE_TOKEN_KEY    libre-link와 같은 토큰 암호화 키
// 공유 비밀은 Vault(libre_sync_secret)에만 두고 libre_sync_secret_ok()로 확인한다
// 사용자 JWT 없이 불리므로 config.toml에서 verify_jwt = false이고,
// 배포도 supabase functions deploy libre-sync --no-verify-jwt로 한다.

import { createClient } from "npm:@supabase/supabase-js@2.118.0";

import { syncConnection } from "../_shared/libre_sync.ts";
import { supabaseSyncStore, tokenKey } from "../_shared/libre_store.ts";
import { type Deps, handleRequest } from "./handler.ts";

const service = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
  auth: { persistSession: false },
});
const store = supabaseSyncStore(service);

const deps: Deps = {
  async verifySecret(given) {
    const { data, error } = await service.rpc("libre_sync_secret_ok", { p_secret: given });
    if (error) throw error;
    return data === true;
  },

  async dueConnections(limit) {
    // 4분 안에 받은 연결은 건너뛴다 (앱의 지금 받기와 겹치지 않게)
    const cutoff = new Date(Date.now() - 4 * 60_000).toISOString();
    const { data, error } = await service.from("cgm_connections")
      .select("id,pet_id")
      .neq("status", "reauth_required")
      .or(`last_synced_at.is.null,last_synced_at.lt.${cutoff}`)
      .order("last_synced_at", { ascending: true, nullsFirst: true })
      .limit(limit);
    if (error) throw error;
    return data ?? [];
  },

  sync: (connection) => syncConnection(store, fetch, tokenKey(), connection),
};

Deno.serve((req) => handleRequest(req, deps));
