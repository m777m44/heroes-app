const store = new Map<string, { body: any; status: number; response: any; expires: number }>();
export const idempotencyMiddleware = (req: any, res: any, next: any) => {
  if (!['POST', 'PUT', 'PATCH', 'DELETE'].includes(req.method)) return next();
  const key = req.headers['idempotency-key'];
  if (!key) return next();
  const cached = store.get(key);
  if (cached && cached.expires > Date.now()) {
    if (JSON.stringify(cached.body) !== JSON.stringify(req.body ?? {})) return res.status(422).json({ error: 'Idempotency-Key reused with different payload' });
    return res.status(cached.status).json(cached.response);
  }
  const originalJson = res.json.bind(res);
  res.json = (body: any) => { (res as any).locals.body = body; return originalJson(body); };
  res.on('finish', () => {
    if (!res.headersSent) store.set(key, { body: req.body ?? {}, status: res.statusCode, response: (res as any).locals.body ?? null, expires: Date.now() + 24 * 3600 * 1000 });
  });
  next();
};