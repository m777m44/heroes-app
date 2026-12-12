import NodeCache from 'node-cache';
export const cache = new NodeCache({ stdTTL: 60 });
export async function cached<T>(key: string, ttl: number, producer: () => Promise<T>): Promise<T> {
  const hit = cache.get(key);
  if (hit !== undefined) return hit as T;
  const value = await producer();
  cache.set(key, value, ttl);
  return value;
}