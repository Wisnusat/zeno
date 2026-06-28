/// Sync state of a local Drift record relative to Supabase.
///
/// - `synced` — confirmed in Supabase.
/// - `pending` — written locally, not yet pushed.
/// - `conflict` — server version differs (resolve with local-wins < 24h strategy).
enum SyncStatus {
  synced,
  pending,
  conflict;
}
