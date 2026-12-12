# Validation harness implementation plan

Goal: implement the exact validation and runtime simulation contract in the user request.

Only author under .tests/. Use Node ESM, Fengari and Ajv draft-07 validation. Read SDK schema and keys directly; run real Lua through a restricted environment with mock game hooks.

1. Install local dependencies with npm cache confined to .tests/.
2. Validate UTF-8 manifest, complete SDK schema and semantic settings constraints; recursively reject Workshop path violations.
3. Evaluate timeline and compare its keys against the 249 SDK entries.
4. Simulate all 16 era/pace combinations, lifecycle reload/migration, retirement safety, live settings, news and UI actions.
5. Run syntax checks and harness self-tests with temporary fixtures inside .tests/; report missing Wave 2 inputs without modifying them.

Review focus: fail on missing inputs; assert test preconditions to prevent vacuous passes; count attempted news calls; reload a fresh Lua VM with saved state; enforce sandbox access even through pcall.

Validation: Node syntax check and validator self-tests pass. SDK parsing returns 249 keys; current manifest and Workshop hygiene pass. Ajv installed from copied cache records. Fengari installation is blocked by EACCES for registry.npmjs.org, so Lua execution remains unverified until npm install succeeds. Run from the repository root: npm --prefix .tests install --cache .tests/.npm-cache; node .tests/validate_and_test.mjs.
