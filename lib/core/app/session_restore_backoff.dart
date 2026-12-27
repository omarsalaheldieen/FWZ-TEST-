/// Delay before the next session-check retry: 2s, 4s, 8s, 16s, then 30s.
Duration restoreRetryDelay(int attempt) {
  if (attempt >= 4) return const Duration(seconds: 30);
  return Duration(seconds: 2 << attempt);
}
