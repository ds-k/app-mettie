// SyncStore를 service_role Supabase 클라이언트로 구현한다.

import type { SupabaseClient } from "npm:@supabase/supabase-js@2.118.0";

import type { LluReading } from "./librelinkup.ts";
import type { ConnectionPatch, StoredSecret, SyncStore } from "./libre_sync.ts";

export function supabaseSyncStore(service: SupabaseClient): SyncStore {
  return {
    async loadSecret(connectionId): Promise<StoredSecret | null> {
      const { data, error } = await service.from("cgm_connection_secrets")
        .select("region,token_ciphertext,account_id_hash,patient_id,token_expires_at")
        .eq("connection_id", connectionId).maybeSingle();
      if (error) throw error;
      if (!data) return null;
      return {
        region: data.region,
        tokenCiphertext: data.token_ciphertext,
        accountIdHash: data.account_id_hash,
        patientId: data.patient_id,
        tokenExpiresAt: data.token_expires_at ? new Date(data.token_expires_at) : null,
      };
    },

    async saveReadings(petId, readings: LluReading[]) {
      const rows = readings.map((r) => ({
        pet_id: petId,
        recorded_at: r.at.toISOString(),
        value_mgdl: r.valueMgdl,
        trend: r.trend,
        source: "librelinkup",
      }));
      const { data, error } = await service.from("cgm_readings")
        .upsert(rows, { onConflict: "pet_id,recorded_at", ignoreDuplicates: true })
        .select("id");
      if (error) throw error;
      return data?.length ?? 0;
    },

    async updateConnection(connectionId, patch: ConnectionPatch) {
      const { error } = await service.from("cgm_connections")
        .update({ ...patch, updated_at: new Date().toISOString() }).eq("id", connectionId);
      if (error) throw error;
    },
  };
}

export function tokenKey(): string {
  const key = Deno.env.get("LIBRE_TOKEN_KEY");
  if (!key) throw new Error("LIBRE_TOKEN_KEY is not set");
  return key;
}
