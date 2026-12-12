import { z } from 'zod';
import type { Request, Response, NextFunction } from 'express';
export const validate = (schema: z.ZodTypeAny) => (req: Request, res: Response, next: NextFunction) => {
  const result = schema.safeParse({ body: req.body ?? {}, query: req.query ?? {}, params: req.params ?? {} });
  if (!result.success) return res.status(400).json({ error: 'Validation failed', details: result.error.flatten().fieldErrors });
  Object.assign(req, result.data);
  next();
};