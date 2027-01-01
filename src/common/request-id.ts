import { randomUUID } from 'node:crypto';
import type { NextFunction, Request, Response } from 'express';

export const REQUEST_ID_HEADER = 'X-Request-Id';

/** Lets us find the log line that belongs to an error a user reports. */
export function assignRequestId(
  _request: Request,
  response: Response,
  next: NextFunction,
): void {
  response.setHeader(REQUEST_ID_HEADER, randomUUID());
  next();
}
