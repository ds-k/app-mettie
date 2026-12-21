// 연결 하나를 동기화한다: 토큰을 풀어 그래프를 받고, 새 값을 cgm_readings에 넣고, 연결 상태를 고친다.
// libre-link(앱의 "지금 받기"·처음 연결)와 libre-sync(5분마다)가 같이 쓴다.

import { decryptToken, type FetchFn, graph, LluError, type LluReading, type LluSession } from "./librelinkup.ts";

export interface StoredSecret {
  region: string;
  tokenCiphertext: string;
  accountIdHash: string;
  patientId: string;
  tokenExpiresAt: Date | null;
}

export type ConnectionStatus = "active" | "reauth_required" | "error";

export interface ConnectionPatch {
  status: ConnectionStatus;
  last_error: string | null;
  last_synced_at: string;
  last_reading_at?: string;
}

export interface SyncStore {
  loadSecret(connectionId: string): Promise<StoredSecret | null>;
  /** 같은 펫·같은 분이 이미 있으면 건너뛴다. 새로 넣은 개수를 돌려준다. */
  saveReadings(petId: string, readings: LluReading[]): Promise<number>;
  updateConnection(connectionId: string, patch: ConnectionPatch): Promise<void>;
}

export interface SyncResult {
  status: ConnectionStatus;
  inserted: number;
  error?: string;
}

export async function syncConnection(
  store: SyncStore,
  fetchFn: FetchFn,
  tokenKey: string,
  connection: { id: string; pet_id: string },
  now: Date = new Date(),
): Promise<SyncResult> {
  const nowIso = now.toISOString();
  const secret = await store.loadSecret(connection.id);
  if (!secret) {
    await store.updateConnection(connection.id, {
      status: "reauth_required",
      last_error: "missing_token",
      last_synced_at: nowIso,
    });
    return { status: "reauth_required", inserted: 0, error: "missing_token" };
  }
  if (secret.tokenExpiresAt && secret.tokenExpiresAt.getTime() <= now.getTime()) {
    await store.updateConnection(connection.id, {
      status: "reauth_required",
      last_error: "token_expired",
      last_synced_at: nowIso,
    });
    return { status: "reauth_required", inserted: 0, error: "token_expired" };
  }

  try {
    const session: LluSession = {
      region: secret.region,
      token: await decryptToken(tokenKey, secret.tokenCiphertext),
      accountIdHash: secret.accountIdHash,
      expiresAt: secret.tokenExpiresAt,
    };
    // 미래 시각(기기 시계 오류)은 버린다
    const readings = (await graph(fetchFn, session, secret.patientId))
      .filter((r) => r.at.getTime() <= now.getTime() + 5 * 60_000);
    const inserted = readings.length ? await store.saveReadings(connection.pet_id, readings) : 0;
    const patch: ConnectionPatch = { status: "active", last_error: null, last_synced_at: nowIso };
    if (readings.length) patch.last_reading_at = readings[readings.length - 1].at.toISOString();
    await store.updateConnection(connection.id, patch);
    return { status: "active", inserted };
  } catch (e) {
    const code = e instanceof LluError ? e.code : "unavailable";
    const status: ConnectionStatus = code === "unauthorized" ? "reauth_required" : "error";
    await store.updateConnection(connection.id, { status, last_error: code, last_synced_at: nowIso });
    return { status, inserted: 0, error: code };
  }
}
