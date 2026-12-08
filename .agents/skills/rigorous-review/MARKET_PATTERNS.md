# Market patterns (current)

Read when mapping attack surface or justifying a security major/blocker. Prefer durable rules in [SECURITY_REVIEW.md](SECURITY_REVIEW.md); this file names the industry framing.

## OWASP Top 10:2025

Use as the minimum awareness scan for web and API surfaces. ASVS-style controls remain the bar.

| ID | Category | Review focus |
| --- | --- | --- |
| A01 | Broken Access Control | Server-side authz, IDOR, tenant isolation, privilege escalation |
| A02 | Security Misconfiguration | Unsafe defaults, open CORS, debug left on, missing hardened headers/TLS |
| A03 | Software Supply Chain Failures | Unpinned deps, risky install scripts, CI pull-without-integrity, tainted templates |
| A04 | Cryptographic Failures | Weak crypto, missing TLS verify, secrets as keys, non-AEAD confidentiality |
| A05 | Injection | SQL/command/LDAP/XSS/SSTI/path; SSRF; unsafe regex |
| A06 | Insecure Design | Missing threat model, skippable workflows, trust in client state |
| A07 | Authentication Failures | Session fixation, weak password storage, credential leakage |
| A08 | Software or Data Integrity Failures | Unsigned updates, unverified webhooks, mutable deploy tags |
| A09 | Security Logging and Alerting Failures | Missing audit of security events; silent authz failures |
| A10 | Mishandling of Exceptional Conditions | Fail-open on errors; leaked internals; control bypass via timeouts/partial failure |

## Modern engineering expectations

- **Paved roads**: prefer framework / platform security controls already in the repo over bespoke ones.
- **Least privilege**: new identities, roles, and IAM policies grant the minimum action set.
- **Secure defaults**: shipping config must be safe without an expert toggle.
- **Defense in depth**: primary control required; secondary layers optional, not a finding when primary exists.
- **Supply chain hygiene**: pin versions; prefer lockfiles; treat postinstall and remote scripts as high risk.
- **Observability of security**: authn/authz failures and admin actions are auditable without secrets.
- **Resilience as security**: unbounded retries, queues, and fan-out are availability and abuse risks.

## What this review is not

- Not a pentest, red team, or compliance attestation (SOC2/ISO/PCI).
- Not a license or legal review.
- Not a full ASVS Level 2/3 audit of the entire product — only the changed surface.
