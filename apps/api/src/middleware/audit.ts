import { prisma } from '../lib/db';
export const auditMiddleware = (req: any, res: any, next: any) => {
  res.on('finish', () => {
    prisma.auditLog.create({ data: { userId: req.user?.id ?? null, action: `${req.method} ${req.path}`, entity: 'request', ip: req.ip ?? '' } }).catch(() => {});
  });
  next();
};