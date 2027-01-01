import { Body, Controller, Get, Post } from '@nestjs/common';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import { Type } from 'class-transformer';
import { IsInt, IsString, ValidateNested } from 'class-validator';
import request from 'supertest';
import { AppModule } from '../src/app.module.js';
import { configureApp } from '../src/configure-app.js';
import { PrismaService } from '../src/prisma/prisma.service.js';

class ItemDto {
  @IsInt()
  quantity: number;
}

class SampleDto {
  @IsString()
  name: string;

  @ValidateNested()
  @Type(() => ItemDto)
  item: ItemDto;
}

@Controller('sample')
class SampleController {
  @Post()
  create(@Body() body: SampleDto): SampleDto {
    return body;
  }

  @Get('crash')
  crash(): never {
    throw new Error('secret database detail');
  }
}

describe('Foundation (e2e)', () => {
  let app: NestExpressApplication;
  const server = () => request(app.getHttpServer());

  beforeEach(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [AppModule],
      controllers: [SampleController],
    }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({
      logger: false,
    });
    configureApp(app);
    await app.init();
  });

  afterEach(async () => {
    vi.restoreAllMocks();
    await app.close();
  });

  it('reports healthy when the database answers', async () => {
    const response = await server().get('/api/v1/health').expect(200);
    expect(response.body).toEqual({ status: 'ok' });
  });

  it('reports 503 without details when the database does not answer', async () => {
    vi.spyOn(app.get(PrismaService), '$queryRaw').mockRejectedValue(
      new Error('password authentication failed'),
    );
    const response = await server().get('/api/v1/health').expect(503);
    expect(response.body).toMatchObject({
      statusCode: 503,
      code: 'DATABASE_UNAVAILABLE',
    });
    expect(response.text).not.toContain('password');
  });

  it('accepts a valid body', async () => {
    const body = { name: 'Milo', item: { quantity: 2 } };
    const response = await server().post('/api/v1/sample').send(body);
    expect(response.status).toBe(201);
    expect(response.body).toEqual(body);
  });

  it('lists every bad field, including nested and unknown ones', async () => {
    const response = await server()
      .post('/api/v1/sample')
      .send({ name: 1, item: { quantity: 'x' }, role: 'OWNER' })
      .expect(400);
    expect(response.body.code).toBe('VALIDATION_FAILED');
    expect(
      response.body.errors.map((error: { field: string }) => error.field),
    ).toEqual(expect.arrayContaining(['name', 'item.quantity', 'role']));
  });

  it('answers broken JSON and oversized bodies in the same shape', async () => {
    const broken = await server()
      .post('/api/v1/sample')
      .type('json')
      .send('{"name":');
    expect(broken.body).toMatchObject({ statusCode: 400, code: 'BAD_REQUEST' });

    const large = await server()
      .post('/api/v1/sample')
      .send({ name: 'x'.repeat(200_000) });
    expect(large.body).toMatchObject({
      statusCode: 413,
      code: 'PAYLOAD_TOO_LARGE',
    });
  });

  it('answers unknown addresses with NOT_FOUND and a request id', async () => {
    const response = await server().get('/api/v1/nothing').expect(404);
    expect(response.body.code).toBe('NOT_FOUND');
    expect(response.body.requestId).toBe(response.headers['x-request-id']);
  });

  it('hides the cause of an unexpected error', async () => {
    const response = await server().get('/api/v1/sample/crash').expect(500);
    expect(response.body.code).toBe('INTERNAL_ERROR');
    expect(response.text).not.toContain('secret');
  });

  it('sends security headers and allows only the known website', async () => {
    const response = await server()
      .get('/api/v1/health')
      .set('Origin', 'https://evil.example');
    expect(response.headers['x-content-type-options']).toBe('nosniff');
    expect(response.headers['x-powered-by']).toBeUndefined();
    expect(response.headers['access-control-allow-origin']).toBe(
      'http://localhost:3000',
    );
  });

  it('stops a flood of requests, but not health checks', async () => {
    for (let i = 0; i < 300; i++) await server().get('/api/v1/sample/crash');
    const blocked = await server().get('/api/v1/sample/crash').expect(429);
    expect(blocked.body.code).toBe('TOO_MANY_REQUESTS');
    await server().get('/api/v1/health').expect(200);
  });
});
