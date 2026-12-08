# Code review

Apply every section the diff can trigger. When a section cannot apply, say so under `Not claimed`.

Severity:

- **Blocker**: wrong behavior, broken invariant, data loss, swallowed failure, missing test for new behavior, or a public name that lies.
- **Major**: design will spread complexity, unrelated refactor hides behavior, new failure invisible in production, or public contract can break callers.
- **Nit**: do not report.

## Intent

- One sentence describes the behavior change.
- Behavior change mixed with unrelated refactor is a major; blocker when the mix hides what a test must pin.
- Dead code, commented-out code, and debug output added by the diff are blockers.

## Design

Prefer a deep module: small interface, complexity hidden behind it. A new wrapper that adds a name and no policy is a major.

- Change sits on a boundary the repository already has. A new boundary is explicit, or it is a major.
- Knowledge that must stay in sync lives in one place.
- The general case got simpler or stayed as simple. A new special case piled onto an open-coded chain is a major.
- An invariant the type system can express is encoded in the type. A comment is not enforcement.
- Pull complexity toward the implementation. Do not push a new mode flag through every caller when one module can decide.
- Prefer composition and clear ownership over shared mutable globals.

## Correctness

Trace the happy path and each new branch.

- Empty, zero, maximum, duplicate, and absent inputs the type still allows have a defined result.
- Values are initialized before use. Bounds and integer conversions cannot truncate a size, count, or index from outside the module.
- Every state the change introduces has a next step, including failure. A partial update leaves a named state, not a half-applied invariant.
- Ordering, retries, and time are explicit. A retried write is idempotent, or the caller cannot retry it.
- Concurrency: shared mutable state has an owner. A check-then-act sequence states what makes it atomic.
- A comparison or sort key matches the equality the type claims.
- Exceptional paths (timeouts, cancellations, partial failures) do not leave the system in an undefined state.

## Errors and resilience

- A failure is returned or raised to a caller that handles it. Empty catch, logged-and-ignored error, or default success on failure is a blocker.
- The error carries operator context and does not carry a secret.
- A new call to another process, service, or disk has a timeout. A retry is bounded and backed off. Unbounded retry or unbounded queue is a blocker.
- Destroy the error only at a boundary that turns it into a user-visible result or an operational signal.
- Circuit breakers / bulkheads when fan-out or dependency load can cascade; missing them on a high-fan-out path is a major.

## Tests

- New behavior has a test that fails when that behavior is removed. Asserting only that no exception was thrown is a blocker unless that is the contract.
- A bug fix includes a test that fails for the reported reason.
- Changing untested code: pin current behavior first, or the change is a blocker.
- The test names the outcome. A weakened, deleted, or skipped assertion is a blocker.
- Sleep, wall-clock races, and order-dependent tests are blockers.
- A security-sensitive denial added in the diff is tested in the security stage.

## API and stored data

Apply when a signature, persisted schema, event, or wire contract changes.

- A break of an existing caller or consumer is versioned or migrated in the same change. Silent break is a blocker.
- Stored or replicated schema expands before it removes. Interim state is valid.
- A migration that can lose or rewrite data states what is irreversible (major if omitted; blocker if data can be lost without a stated plan).
- A write another system may replay has an idempotency key or natural unique constraint.
- Contract tests or schema checks exist when the change crosses a service boundary (major if absent on a new public contract).

## Operability

- A new failure path is visible from logs or metrics without dumping a payload or secret.
- A change that can stick in production has a rollback or a flag. Missing that on a risky path is a major.
- No new path retains unbounded memory, tasks, or connections.
- An operator can tell success from failure without a debugger.
- New critical path emits structured signals (logs/metrics/traces) consistent with the repo.

## Names and comments

- A name that states the wrong unit, polarity, or scope is a blocker.
- A new public name that forces a reader to open the body is a major.
- A comment that restates the next line is not required. A comment that explains a non-obvious invariant the code cannot express is required; absence is a major when a wrong edit would look locally fine.
- A comment that disagrees with the code is a blocker.

## Sources

Working form of Google's code-review standard; *Software Engineering at Google*; Ousterhout *A Philosophy of Software Design*; McConnell *Code Complete*; Fowler *Refactoring*; Feathers *Working Effectively with Legacy Code*; Kernighan & Pike; Hunt & Thomas; Nygard *Release It!*; Google SRE; Kleppmann *Designing Data-Intensive Applications*.
