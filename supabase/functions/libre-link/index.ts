// 리브레 연결 Edge Function 진입점 (앱에서 사용자 JWT로 부른다).
//
// 시크릿 (supabase secrets set)
//   LIBRE_TOKEN_KEY  LibreLinkUp 토큰 암호화 키. base64 32바이트 (openssl rand -base64 32). libre-sync와 같은 값
// Supabase가 자동으로 넣는 값: SUPABASE_URL, SUPABASE_ANON_KEY, SUPABASE_SERVICE_ROLE_KEY

import { createClient } from "npm:@supabase/supabase-js@2.118.0";

import { connections, encryptToken, login } from "../_shared/librelinkup.ts";
import { syncConnection } from "../_shared/libre_sync.ts";
import { supabaseSyncStore, tokenKey } from "../_shared/libre_store.ts";
import { type Deps, handleRequest } from "./handler.ts";

const url = Deno.env.get("SUPABASE_URL")!;
const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
const service = createClient(url, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
  auth: { persistSession: false },
});
const store = supabaseSyncStore(service);

const deps: Deps = {
  async getUserId(authHeader) {
    const { data, error } = await service.auth.getUser(authHeader.replace(/^Bearer\s+/i, ""));
    return error || !data.user ? null : data.user.id;
  },

  async canAccessPet(authHeader, petId) {
    const asUser = createClient(url, anonKey, {
      global: { headers: { Authorization: authHeader } },
      auth: { persistSession: false },
    });
    const { data } = await asUser.from("pets").select("id").eq("id", petId).maybeSingle();
    return !!data;
  },

  login: (email, password) => login(fetch, email, password),
  patients: (session) => connections(fetch, session),

  async saveConnection({ petId, userId, accountHint, patientName, patientId, session }) {
    const now = new Date().toISOString();
    const { data, error } = await service.from("cgm_connections").upsert({
      pet_id: petId,
      connected_by: userId,
      account_hint: accountHint,
      patient_name: patientName || null,
      status: "active",
      last_error: null,
      last_synced_at: null,
      updated_at: now,
    }, { onConflict: "pet_id" }).select("id").single();
    if (error) throw error;
    const { error: secretError } = await service.from("cgm_connection_secrets").upsert({
      connection_id: data.id,
      region: session.region,
      token_ciphertext: await encryptToken(tokenKey(), session.token),
      token_expires_at: session.expiresAt?.toISOString() ?? null,
      account_id_hash: session.accountIdHash,
      patient_id: patientId,
      updated_at: now,
    }, { onConflict: "connection_id" });
    if (secretError) throw secretError;
    return data.id as string;
  },

  async getConnection(petId) {
    const { data, error } = await service.from("cgm_connections")
      .select("id,last_synced_at").eq("pet_id", petId).maybeSingle();
    if (error) throw error;
    return data;
  },

  sync: (connection) => syncConnection(store, fetch, tokenKey(), connection),

  async deleteConnection(petId) {
    const { error } = await service.from("cgm_connections").delete().eq("pet_id", petId);
    if (error) throw error;
  },

  now: () => new Date(),
};

Deno.serve((req) => handleRequest(req, deps));
