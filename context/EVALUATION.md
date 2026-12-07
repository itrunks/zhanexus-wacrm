# Foundation evaluation — 2026-12-07

## Acceptance and observed baseline

Preserve upstream history/license and the independent FastAPI platform; validate the locked dependencies, tests, typecheck and production build; inspect tenant controls and identify requirements still missing before selecting a release foundation.

At upstream `97f74e0313d2ba6ec81d12f33058e614c6b11377`, Node 24.22.1:

- 160 test files, 1,728 tests passed, zero failed or pending. Vitest reports 581 nested suites; that is not 581 files.
- TypeScript check passed. ESLint passed with zero errors and 40 existing warnings.
- Production build passed using dummy Supabase settings, dummy encryption/app secrets and disabled Next telemetry. Build warnings include deprecated middleware/Edge conventions.
- Dependencies installed from the existing lockfile using `npm ci --ignore-scripts`; no paid services or real credentials configured.
- Node fetch/http/https were guarded during tests/build with a local preload. This is a best-effort application transport guard, not a system network firewall. Tests use mocks; build may perform compiler/font activity. No live WhatsApp, LLM or CRM acceptance was attempted.
- Evidence is under `evidence/baseline-2026-12-07/`. The full JSON test report is local in `/private/tmp/wacrm-evidence/vitest.json`; its checksum is recorded. Temporary files are not durable evidence storage.

## Source findings and adoption gaps

| Finding | Evidence | Implication |
| --- | --- | --- |
| Account-aware auth, roles and RLS exist | `src/lib/auth/account.ts`, `supabase/migrations/017_account_sharing.sql` and later hardening migrations | Promising SaaS foundation; actual cross-account database behavior must still be tested |
| Some migration/security tests inspect SQL strings | `src/lib/auth/membership-integrity-migration.test.ts` | Passing unit tests do not prove RLS enforcement in Postgres/Auth/Storage |
| Multi-WABA routing documented and implemented | `docs/multi-waba.md`, webhook routes | Own/client accounts possible; real Meta ownership/permissions/onboarding acceptance remains |
| Multiple deployment app secrets accepted before account routing | `src/lib/whatsapp/webhook-signature.ts`, webhook route | Audit signer-to-account binding for different Meta apps before enabling that mode |
| Rate limit is per-process memory | `src/lib/rate-limit.ts` | Shared store needed for multiple replicas/serverless |
| Interactive send contacts Meta before persisting the message; DB failure becomes 500 | `src/lib/whatsapp/send-message.ts` | Client retry can risk duplicate external effects; durable outbox/idempotency/unknown-outcome handling needs assessment and hardening |
| Meta API version hardcoded v21.0 | `src/lib/whatsapp/meta-api.ts` | Verify current supported version and make lifecycle configurable before live acceptance; no unsupported-version conclusion inferred |
| CSP is report-only and permits inline/eval | `next.config.ts` | Enforced policy is a release hardening task |
| Public API and AI features exist | `docs/public-api.md`, `src/app/api/ai/usage/route.ts` | They do not establish our Growth/Pro subscription entitlements or secure sensitive-action approval contract |

Business adaptation: Growth deterministic invoice/GST notifications, reminders, bottle collection, reports, external CRM contract and scheduled event semantics need explicit acceptance. Pro requires tenant-scoped allowlisted tools, sensitive-action approvals, prompt-injection defenses and atomic quotas. Existing AI assistance/usage is not proof of those capabilities. Billing collection is not assumed.

## Recommendation

Use this fork as the candidate foundation and retain its stack for the evaluation; avoid rebuilding its existing inbox/pipeline UI or mixing in a second auth/database stack. Do not retire the existing platform or claim full adoption until real two-account isolation tests and messaging failure/retry acceptance pass. Treat the prior FastAPI implementation as a requirements/test reference, not a second live message sender.

## Database and UI limits

Docker CLI is present but its daemon is unavailable; no Docker Desktop/OrbStack app was found in /Applications. The checked-in Supabase config is minimal for the upstream migration CI, not a complete local Auth/Storage stack. No Supabase project/credentials were configured. Database migrations, real Auth/Storage/RLS behavior and authenticated browser journeys were NOT executed. A dummy-env production build is not a usable connected CRM.

Next gate: disposable local Supabase/Postgres/Auth/Storage environment, apply every migration, create two synthetic accounts and prove isolation across REST/RPC/storage/realtime, then run inbox/automation browser journeys with mocked providers. Use no hosted customer database. If infrastructure provisioning is unavailable, record that dependency instead of replacing it with mocks and claiming integration success.
