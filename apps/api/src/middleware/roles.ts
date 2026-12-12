export const permissions: Record<string, string[]> = { ADMIN: ['*'], EDITOR: ['tasks:read', 'tasks:write'], VIEWER: ['tasks:read'] };
export const requireRole = (...roles: string[]) => (req: any, res: any, next: any) => {
  if (!req.user || !roles.includes(req.user.role)) return res.status(403).json({ error: 'Forbidden' });
  next();
};
export const requirePermission = (perm: string) => (req: any, res: any, next: any) => {
  if (!req.user || (req.user.role !== 'ADMIN' && !permissions[req.user.role]?.includes(perm))) return res.status(403).json({ error: 'Forbidden' });
  next();
};