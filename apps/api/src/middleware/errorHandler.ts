export const notFound = (req: any, res: any) => res.status(404).json({ error: 'Not found' });
export const errorHandler = (err: any, req: any, res: any, next: any) => {
  let status = err.status ?? (err instanceof SyntaxError ? 400 : 500);
  if (status >= 500) console.error(err);
  res.status(status).json({ error: status >= 500 ? 'Internal Server Error' : err.message ?? 'Bad Request' });
};
export const asyncHandler = (fn: any) => (req: any, res: any, next: any) => Promise.resolve(fn(req, res, next)).catch(next);