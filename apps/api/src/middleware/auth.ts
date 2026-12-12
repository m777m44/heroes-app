import { prisma } from '../lib/db';
declare global { namespace Express { interface Request { user?: any } } }
export const authMiddleware = async (req: any, res: any, next: any) => {
  const header: string | undefined = req.headers.authorization?.split(' ')[1];
  if (!header) return res.status(401).json({ error: 'Unauthorized' });
  try {
    const payload = jwt.verify(header, process.env.JWT_SECRET!) as { sub: string };
    const user = await prisma.user.findUnique({ where: { id: payload.sub } });
    if (!user) return res.status(401).json({ error: 'Unauthorized' });
    req.user = user; next();
  } catch { return res.status(401).json({ error: 'Unauthorized' }); }
};