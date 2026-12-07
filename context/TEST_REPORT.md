# Verification evidence

- Baseline: evidence/baseline-2026-12-07/summary.json and build/typecheck/lint logs.
- Security patch: evidence/security-patch-2026-12-07/tests.json, audits and repeated build/typecheck/lint logs. Zero advisory findings applies to the recorded public advisory snapshot, not a full security certification.
- Database acceptance: new synthetic transactional probe at supabase/ci/zhanexus-isolation.sql and dedicated evaluation workflow. Passed locally and independently in CI run 47865126119; see evidence/database-2026-12-07/acceptance.json for exact scope and source hash. API grants were provisioned inside the probe transaction; HTTP Auth/Storage/realtime/browser checks remain pending.

Interpretation/limits and dependency changes are in EVALUATION.md; current gate state is in PROGRESS.md.
