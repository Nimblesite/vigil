---
layout: prose.njk
title: Complete the checks.
description: What each collection state means, what to do next, and which limits cannot be removed.
---
<!-- [SECURITY-COVERAGE-NEXT] -->
## Start with the state

| State | Meaning and next action |
| --- | --- |
| Not collected | No observation has completed. **Next:** Select **Scan again**, or the area's collection button below. |
| Collected (stored as Available) | Vigil read its stated scope. **Next:** Review its scope and timestamp. This does not mean threat-free. |
| Partial | Some evidence was collected; some could not be read. **Next:** Open the area's **Scope and collection limits**. Address the named failure, then refresh. Unreadable entries remain unknown. |
| Denied | Access was refused. **Next:** Review the named path and the app's access in System Settings → Privacy & Security. Grant only access you intend, then retry. |
| Failed | A command, read, or parse did not complete. **Next:** Read the visible error, correct its cause and retry. Repeated failures remain unresolved; do not dismiss them as clean results. |
| Unsupported | This source could not supply the observation. **Next:** Follow its documented recovery guidance and preserve the result for review. Repeated scans cannot remove an OS restriction. |
| Stale | The evidence is historical. **Next:** Refresh on the Mac that produced it. On iPhone, import a new Mac report. |

A completed scan can still have partial or unsupported areas. The collected count
includes partial and stale evidence; it is not a count of fully completed checks.
Do not disable macOS protections to make a check pass.

## Implemented checks

- **Apps:** refresh the local inventory, open **Apps**, approve the described NIST NVD requests, then select **Check apps for known vulnerabilities**. Vigil checks code signatures locally and authenticates reviewed publishers and signed versions before comparing NVD's CVE configurations. For an incomplete check, select its row and open **Checks performed** for the cause and next step. To retry, approve NIST NVD requests again and select **Check apps for known vulnerabilities**; **Refresh** alone only recollects the inventory. The details include the database, query, version, publisher verification and matching CVEs. See [installed app versions](/docs/warnings/#installed-app-versions).
- **Startup:** scans launch definitions for hidden executable paths. Review the original definition and publisher before acting; a configured path does not prove execution or malware. Failed reads remain unknown. See [hidden startup paths](/docs/warnings/#hidden-startup-path).
- **macOS settings:** scan to read SIP, signed system volume and Gatekeeper configuration. A failed tool call or unrecognized status remains unknown and cannot resolve an earlier warning. Read [warning guidance](/docs/warnings/) before changing settings.
- **File integrity:** choose a file for a SHA-256 comparison against your recorded baseline. A change needs review; the first observation does not establish a trusted baseline. See [file integrity](/docs/workflows/#file-integrity).

These are scoped observations at the recorded time. Collection completion or zero
warnings does not establish device safety.

## When retrying does not help

Keep the error, source, scope and time together. A missing folder may be normal;
an inaccessible folder cannot establish absence. Report reproducible failures
with private paths and identifiers removed. Do not post exported evidence publicly.

[Read warnings](/docs/warnings/) · [All workflows](/docs/workflows/) · [Field guide](/docs/)
