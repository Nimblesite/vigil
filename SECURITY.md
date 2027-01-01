# Security Policy

## Reporting a Vulnerability

Do **not** open a public GitHub issue for security vulnerabilities.

Report vulnerabilities privately through GitHub Security Advisories for `Nimblesite/vigil` (or email `security@nimblesite.co` with reproduction steps, affected version/commit, and impact). We will acknowledge receipt and coordinate a fix before public disclosure.

## Security Boundaries & Guarantees

- **Offline and private by default**: Vigil performs local inspection only unless you explicitly approve a named outbound request (such as per-run NIST NVD product queries, CISA KEV catalog download, or optional `NIMBLESITE.ai` assistant requests).
- **Evidence, not verdicts**: Hidden files, background processes, or unsigned/non-sandboxed apps are surfaced as observations with source, timestamp, and coverage limits (`Available`, `Partial`, `Denied`, `Unsupported`, `Failed`, `Stale`) — never as spyware verdicts.
- **Hostile boundaries**: FFI payloads, imported Mac reports on iOS, command/file reads, HTTP streams, and optional AI responses are treated as untrusted, bounded in size/time, and validated before display.
- **No silent telemetry**: No device identifiers, file contents, account names, or local reports are transmitted without explicit per-action approval.
- **Pre-release status**: See [`docs/release-readiness.md`](docs/release-readiness.md) for current verification scope and open production-distribution blockers (production signing/notarization, independent security audit, and hidden areas).
