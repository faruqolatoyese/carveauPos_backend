@AGENTS.md

# Carveau POS backend: permanent rules

`AGENTS.md`, imported above, is general NestJS guidance. **Where it disagrees with this file or `plan/`, this file wins.** In particular we use Prisma, class-validator and custom JWT auth with Argon2, not `@nestjs/authentication`, Drizzle or TypeORM.

## Start of every session

1. Read `plan/00-project-overview.md`, `plan/06-current-progress.md`, `plan/07-decisions-and-assumptions.md`, `plan/08-pending-questions.md` and the newest entry in `plan/09-session-history.md`.
2. Run `git status`.
3. **A new session is not approval for a new feature.** If the context is unclear, ask.
4. If code and documents disagree, report it before changing anything.

## Product rules

- One Owner has many stores. **Each store is an independent tenant.** No branches; no combined dashboards, totals or reports.
- Roles: Owner, Manager, Cashier, Stock Officer. Only the Owner creates staff. Each staff record has one role in one store and can never switch store.
- The same person in two stores has two unrelated staff records, IDs, PINs and sessions.
- Owners sign in with email and password; staff with staff ID and PIN.
- The frontend is `../carveauPos`. Read it to learn requirements. **Never modify it** unless asked.

## Working method, one feature at a time

1. Inspect the frontend requirements. 2. Read the existing code. 3. Review the plan. 4. Identify models. 5. Identify endpoints. 6. Document requests and responses. 7. Identify permissions and security needs. 8. Identify dependencies. 9. Present the plan. 10. **Wait for approval.** 11. Implement only the approved section. 12. Test it. 13. Update the documents. 14. Record outstanding issues.

Never start another feature without approval. Do not reverse agreed decisions silently.

## NestJS

- Follow Nest conventions and dependency injection. Organise by feature module; no circular dependencies.
- Thin controllers; business logic in services. Split large services by use case.
- DTOs with class-validator and class-transformer for all input.
- Guards for authentication and authorisation; decorators only where they help reading; proper exception classes; consistent async/await.
- No abstraction without a present need.
- The project is ESM: relative imports end in `.js`. Tests use Vitest.

## Dependencies

Before suggesting a package: check Nest and the installed packages, check `package.json`, decide if it is truly necessary, explain why, and **get approval**. Never import something that is not installed. No unused imports, unused packages or duplicate libraries.

## Prisma and database

- Prisma is the only ORM. Raw SQL only when Prisma cannot do it, with a reason.
- Pin Prisma 7. `prisma@latest` is version 8, with a different CLI.
- Transactions for anything that must succeed or fail together; no network calls or hashing inside them.
- Money: `Prisma.Decimal`, never JavaScript number arithmetic.
- Stock changes only together with a stock movement, in the same transaction.
- Explain every migration before creating it, and give it a meaningful name.
- **Never run destructive database commands without explicit approval** (`migrate reset`, `db push --accept-data-loss`, `DROP`, `TRUNCATE`, `docker compose down -v`).

## Tenant isolation

- Never trust a store ID from the client as proof of access. Owners: verify the store belongs to them. Staff: take it from their own record.
- Every store-scoped query filters by the verified `storeId`. Another store's record is "not found".
- Use composite keys to stop cross-store relationships in the database.

## Security

- Argon2 for passwords and PINs; never store, log or return them in plain text. The one exception is a generated temporary PIN, returned once when created.
- Validate all input; enforce role and store on the server; rate limit sensitive endpoints.
- Never expose hashes, tokens or secrets in responses, logs or errors.

## Secrets and git

- **Do not open, print or copy `.env` or other secret files.** File names and required variable names are fine.
- Keep `.env.example` to placeholders. Do not remove `.gitignore` rules. Never commit secrets.
- Commit or push only when asked.

## Code quality

Clear names; explicit types; no `any` without a written reason; focused functions; proper error handling; no comments that repeat the code; no code the feature does not need; tests for important business logic. Follow existing conventions unless there is a strong reason.

Before calling work done: `npm run lint`, `npm run build`, `npm test`.

## End of every substantial session

Update `plan/09-session-history.md` (date, feature, inspected, implemented, files, problems, solutions, tests, decisions, outstanding issues, exact next step) and `plan/06-current-progress.md` (last agreed task, last instructions, last solution, current state, next action). Move answered questions from `plan/08` to `plan/07`.
