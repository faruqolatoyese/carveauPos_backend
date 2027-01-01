import {
  BadRequestException,
  ValidationPipe,
  type ValidationError,
} from '@nestjs/common';

interface FieldError {
  field: string;
  messages: string[];
}

function toFieldErrors(errors: ValidationError[], parent = ''): FieldError[] {
  return errors.flatMap((error) => {
    const field = parent ? `${parent}.${error.property}` : error.property;
    const messages = Object.values(error.constraints ?? {});
    return [
      ...(messages.length > 0 ? [{ field, messages }] : []),
      ...toFieldErrors(error.children ?? [], field),
    ];
  });
}

/** Refuses fields we did not ask for, and lists what is wrong field by field. */
export function createValidationPipe(): ValidationPipe {
  return new ValidationPipe({
    whitelist: true,
    forbidNonWhitelisted: true,
    transform: true,
    exceptionFactory: (errors) =>
      new BadRequestException({
        code: 'VALIDATION_FAILED',
        message: 'Some details are missing or not valid',
        errors: toFieldErrors(errors),
      }),
  });
}
