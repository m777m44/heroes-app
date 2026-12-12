export const sleep = (ms: number) => new Promise<void>(r => setTimeout(r, ms));
export async function retry<T>(fn: () => Promise<T>, opts: { retries?: number; baseDelayMs?: number; maxDelayMs?: number; factor?: number } = {}): Promise<T> {
  const { retries = 3, baseDelayMs = 200, maxDelayMs = 2000, factor = 2 } = opts;
  let attempt = 0;
  while (true) {
    try { return await fn(); }
    catch (err) { attempt++; if (attempt > retries) throw err; const d = Math.min(baseDelayMs * Math.pow(factor, attempt - 1), maxDelayMs) * (0.5 + Math.random()); await sleep(d); }
  }
}