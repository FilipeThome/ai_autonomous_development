# Security review

Same method as [CODE_REVIEW.md](CODE_REVIEW.md): read applicable lines first, fail the stage on any blocker or major, do not report nits.

This stage is engineering security. It is not a legal or compliance sign-off.

A control the type system or the API can make mandatory is mandatory. A comment, convention, or hidden UI path is not a control.

Map findings to [MARKET_PATTERNS.md](MARKET_PATTERNS.md) OWASP Top 10:2025 categories when listing attack surface. Use ASVS-style testable controls as the bar; Top 10 is the minimum scan, not the ceiling.

## Changed trust boundary

List every boundary the diff adds or changes: user input, another service, a queue, a file, a database row another tenant can influence, a parser, a subprocess, a deserialize step, a secret, a cryptographic operation, an authorization decision, IaC/config, CI/CD, or a new dependency.

For each boundary, name applicable STRIDE threats and the control:

- Spoofing: actor authenticated at the enforcement point.
- Tampering: integrity checked, or write authorized and validated.
- Repudiation: security-sensitive action has an audit event that does not contain the secret.
- Information disclosure: response, log, and error expose only what that actor may see.
- Denial of service: size, count, depth, time, and fan-out from untrusted input are bounded.
- Elevation of privilege: server decides authority. Client cannot choose role, owner, or tenant.

A changed boundary with no named threat and no control fails the stage.

If nothing above changed, write `none — no changed trust boundary` only after checking for a weakened control: removed check, broader allow-list, disabled verification, logged secret, loosened permission, dependency bump that drops a pin or pulls a new install script, or safer default flipped off.

## Data flow

For each untrusted value, name the sink: query, command, HTML, path, redirect, deserializer, outbound request, log, or authorization decision.

An untrusted value that reaches a sink without a control at the boundary is a blocker. A constant that never leaves the module is not untrusted. Say which one you traced.

## Fail closed

Missing authentication, missing authorization, a parse failure, an unknown type, a failed dependency, or an exceptional condition denies the action (or fails safely). Default allow, fallback to a privileged identity, empty catch on a security check, or swallowing errors that skip a control is a blocker (OWASP A10:2025).

## Controls

Apply only controls the diff touches. Missing primary control is a blocker. Extra defense in depth when the primary is present is not a finding.

### Access control (A01)

- Every new read and write checks the actor on the server. An identifier in the request is not authority.
- Deny is the default. A new route that omits the check used by its neighbours is a blocker.
- Client cannot set privilege, owner, tenant, or price fields the server should own.
- Check-then-act authorization is atomic with the action, or a race is a blocker.
- Object-level and function-level authorization both covered for new endpoints.

### Configuration and defaults (A02)

- Defaults that ship in the diff are safe: auth on, debug off, CORS not reflective of any origin, no public admin listener.
- Security headers / TLS / cookie flags set intentionally when the surface is HTTP.
- Feature flags that disable security controls do not ship on by default.

### Supply chain (A03)

- New dependency has a caller and a pinned version. Install or postinstall script is a blocker unless the change states why and what it runs.
- Security-sensitive library bump names the advisory or behavior that changed. Silent bump is a major.
- Generated or vendored code from untrusted templates is treated as untrusted until reviewed.
- CI/CD or build steps that pull remote scripts without integrity checks are blockers.

### Cryptography (A04)

- No new primitive, mode, or protocol invented in the diff. No ECB. No MD5 or SHA-1 as a security mechanism. No static IV. No hardcoded key.
- Confidentiality that also needs integrity uses authenticated encryption.
- Secret comparison does not return on the first differing byte.
- New network channel verifies TLS. Disabling verification is a blocker.

### Injection (A05)

- Queries use parameters. Identifiers (column, sort) come from an allow-list.
- Process started from an argument array. Shell string built from input is a blocker.
- Path canonicalized and kept inside a jail. Redirect or outbound URL uses an allow-list.
- HTML and related sinks encode for the context. Raw HTML sink of untrusted data is a blocker.
- Untrusted deserialization of a general object graph is a blocker. Prefer typed format with allow-list.
- User-controlled URL cannot reach link-local, loopback, or private addresses unless allow-listed (SSRF).
- Untrusted input does not select a regular expression with nested quantifiers.

### Secure design (A06)

- Invalid and unauthorized states are hard to represent.
- Limits, quotas, prices, and permissions enforced on the server and survive repeated or reordered calls.
- Client-supplied step, status, or amount that skips an intermediate state is a blocker.
- New multi-tenant surfaces isolate tenants by enforcement, not by convention.

### Authentication and session (A07)

- Credentials are not in source, logs, URLs, or tickets.
- Password stored with argon2id, scrypt, or bcrypt — not a fast hash.
- Login creates a new session. Logout invalidates server-side session state.
- Session cookie set by the diff is `Secure` and `HttpOnly`, with explicit `SameSite`.
- MFA / step-up considered when the change adds high-risk actions (major if omitted on sensitive money/admin paths and the product already uses MFA elsewhere).

### Integrity (A08)

- Signed or integrity-checked artifacts when the change introduces update, plugin, or webhook payload trust.
- Webhooks verify signatures and reject replay (timestamp/nonce) when applicable.
- CI artifacts and deploy paths do not trust mutable tags without digest pins when the repo already pins digests.

### Logging and alerting (A09)

- Security-sensitive actions produce audit events without secrets or raw credentials.
- Authn/authz failures are visible without enabling account enumeration of secrets.
- New high-risk paths are observable; silent security failure is a major.

### Exceptional conditions (A10)

- Timeouts, cancellations, partial writes, and dependency failures do not bypass authz or open a privileged path.
- Error responses do not leak stack traces, internals, or PII to untrusted clients.
- Fail-open on security-relevant exceptions is a blocker.

### Secrets and personal data

- Diff contains no secret, token, or private key.
- Logs, errors, and traces do not contain secrets or raw credentials.
- New field that returns or stores personal data is required by the feature. Returning a broader record than needed is a major.

### Files and parsers

- Upload has a size limit, is not executed, and is not stored where the server will interpret it as code.
- Parser of untrusted input bounds recursion, size, and element count.

### Business logic

- Limit, quota, price, or permission enforced on the server and survives repeated or reordered calls.
- Client-supplied step, status, or amount that skips an intermediate state is a blocker.

## Tests

A new or changed security control has a test that the forbidden action is rejected. Missing that test is a blocker when the repository has a test suite. A repository with no suite still fails the control itself; record the missing test as a major only when there is no suite to add it to, and say that under `Not claimed`.

## Sources

Microsoft SDL; STRIDE; Shostack *Threat Modeling*; OWASP ASVS (control bar); OWASP Top 10:2025 and API Security Top 10 (minimum scan); CWE/SANS Top 25; *Building Secure and Reliable Systems*; *Secure by Design*; Latacora *Cryptographic Right Answers*; SLSA / supply-chain hygiene practices.
