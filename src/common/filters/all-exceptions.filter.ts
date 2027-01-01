import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpException,
  HttpStatus,
  Logger,
} from '@nestjs/common';
import type { Request, Response } from 'express';
import { REQUEST_ID_HEADER } from '../request-id.js';

interface ErrorDetails {
  statusCode: number;
  code: string;
  message: string;
  errors?: unknown;
}

const UNEXPECTED: ErrorDetails = {
  statusCode: HttpStatus.INTERNAL_SERVER_ERROR,
  code: 'INTERNAL_ERROR',
  message: 'Something went wrong. Try again.',
};

/** For example 404 becomes NOT_FOUND. */
function defaultCode(statusCode: number): string {
  return HttpStatus[statusCode] ?? 'ERROR';
}

function describe(exception: unknown): ErrorDetails {
  if (exception instanceof HttpException) {
    const statusCode = exception.getStatus();
    const body = exception.getResponse();
    const details: { code?: unknown; errors?: unknown } =
      typeof body === 'object' ? body : {};
    return {
      statusCode,
      code:
        typeof details.code === 'string'
          ? details.code
          : defaultCode(statusCode),
      message: exception.message,
      ...(details.errors === undefined ? {} : { errors: details.errors }),
    };
  }
  // Express refuses oversized or unreadable bodies with its own error type.
  if (
    exception instanceof Error &&
    'status' in exception &&
    typeof exception.status === 'number' &&
    exception.status >= 400 &&
    exception.status < 500
  ) {
    return {
      statusCode: exception.status,
      code: defaultCode(exception.status),
      message: 'The request could not be read',
    };
  }
  return UNEXPECTED;
}

/** Every error leaves the API in the same shape. Internal details go to the log only. */
@Catch()
export class AllExceptionsFilter implements ExceptionFilter {
  private readonly logger = new Logger(AllExceptionsFilter.name);

  catch(exception: unknown, host: ArgumentsHost): void {
    const http = host.switchToHttp();
    const request = http.getRequest<Request>();
    const response = http.getResponse<Response>();
    const details = describe(exception);
    const requestId = response.getHeader(REQUEST_ID_HEADER);

    if (details.statusCode >= 500) {
      this.logger.error(
        `${request.method} ${request.path} failed (request ${String(requestId)})`,
        exception instanceof Error ? exception.stack : String(exception),
      );
    }
    // Part of the answer was already sent, so it cannot be replaced.
    if (response.headersSent) {
      response.destroy();
      return;
    }
    response.status(details.statusCode).json({ ...details, requestId });
  }
}
