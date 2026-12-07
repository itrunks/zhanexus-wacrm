# Decisions

- Preserve upstream Git history and MIT notice; keep a separate public fork and evaluation branch. A public upstream fork network cannot provide the private-repository boundary of the separate FastAPI project; no business secrets or real data belong here.
- Evaluate Next.js/Supabase natively; do not splice in the independent FastAPI auth/persistence stack. Final foundation adoption is conditional on database and browser acceptance.
- Patch dependency advisories before customization; retain the baseline React Hooks checker while separately tracking the newer checker findings.
- Treat MCP as its own package with its own lockfile and typecheck/build. Never depend on accidental web-package dependency hoisting.
- Use one app/tenant-aware direct Meta contract eventually; do not enable parallel real message senders during evaluation. Growth remains deterministic and LLM-free. Pro sensitive tools require explicit approval and tenant-bound limits.
