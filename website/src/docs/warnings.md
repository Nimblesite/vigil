---
layout: prose.njk
title: Understand a warning.
description: Why Vigil flags an observation, benign explanations, and the next safe step.
---
<!-- [SECURITY-ATTENTION-ADVICE] -->
## A lead to review

A warning asks for investigation. It is not a malware verdict. Read the source,
observation time, path and collection coverage before deciding. Severity describes
possible consequence; confidence describes evidence strength. Neither replaces coverage.

## Checks performed

Select an observation or finding, then open **Checks performed**. Read the check
result, subject, recorded source, time, rule version and execution evidence.
**Not checked**, **failed**, **incomplete** and **Not recorded** are gaps, not passes.
Opening these details only reads recorded evidence; it does not start a scan or
send package information to a database.

- **Recorded app signatures:** a saved receipt identifies the local `codesign`
  command, exit status and completion time. It records that signature check's
  result at that time; signature validity alone does not authenticate a claimed
  vendor or establish safety. Missing execution evidence is not a pass.
- **Startup and macOS settings:** these use local rules and command observations,
  not vulnerability databases. Read the reported input and rule limits. An enabled
  setting or an unmatched startup rule does not establish device safety.
- **File integrity:** **Checks performed** shows the completed SHA-256 comparison
  and its recorded inputs. A match establishes equality to that baseline
  observation; verify its origin before trusting it. Starting another check
  removes the previous matching result while the new check is pending.
- **Saved/imported evidence:** results are historical and unverified. Their
  recorded checks do not establish the current state of this device.

Developer tests verify implementation behavior using controlled fixtures. Their
pass counts do not mean that your device passed those checks.

## Saved review history could not be loaded

Vigil could not validate its saved findings. A new device scan cannot reconstruct
older warnings or review decisions. Reopen Vigil to retry the read. If the file
is corrupt, close Vigil, keep a copy, restore a known-good `findings.json` backup
and reopen Vigil. Do not replace the file with an empty list to make the error disappear.

The current macOS build keeps this file at
`~/Library/Application Support/local.vigil.security/findings.json`.
If no backup exists, earlier review history may be unrecoverable; current checks
and their evidence remain separate from that missing history.

## Other saved-data read failures

The alert names `baselines.json` (recorded file hashes), the `history` folder
(saved snapshots) or `latest.json` (the previous snapshot). Close Vigil and keep
a copy before changing these files. In Finder, select the named file or folder,
choose **Get Info → Sharing & Permissions**, and check that your account can
read it. For a managed device, ask your administrator to restore the intended
access. Reopen Vigil to retry. A new scan cannot reconstruct lost baselines,
archived snapshots or review decisions.

## Signature review

macOS could not validate the app's signature. Unsigned developer builds and damaged
downloads can cause this too. Do not trust the app's claimed identity or entitlements
without further verification. If needed, reinstall from the App Store or the
developer's verified website and follow Apple's guidance below. Otherwise quit
and remove it through the normal uninstall process. Preserve the recorded
warning until relevant follow-up evidence establishes remediation.

[Apple: Safely open apps on your Mac](https://support.apple.com/102445).

<h2 id="hidden-startup-path">Startup item in a hidden path</h2>

A launch definition points to a hidden path. Legitimate developer tools do this too;
a definition alone does not prove the program ran. Review its path, origin and purpose.
If unwanted, use System Settings → General → Login Items & Extensions or the vendor's
uninstaller, then scan again. Avoid deleting unfamiliar launch definitions blindly.

[Apple: Login items](https://support.apple.com/guide/mac-help/mh15189/mac) ·
[MITRE ATT&CK: Launch Agent](https://attack.mitre.org/techniques/T1543/001/).

## Protection reported off

Confirm the current observation and whether an administrator intentionally changed
configuration. On managed Macs, contact that administrator before changing policy.
Vigil does not repair protections itself.

- **System Integrity Protection:** limits modifications to protected system locations. Apple's Recovery procedure describes enabling it with `csrutil enable`, followed by restart.
- **Signed system volume:** verifies protected system contents at startup. Its authenticated-root configuration is distinct from SIP; follow Apple's recovery guidance for your Mac before changing it.
- **Gatekeeper:** checks downloaded apps under macOS security policy. Review **Allow applications from** in System Settings → Privacy & Security. Labels and available choices depend on macOS and management policy.

<!-- [SECURITY-PROTECTION-UNKNOWN] -->
After an approved change and restart, scan again. A failed, empty, custom or
unrecognized status remains **unknown**, with **Partial** collection coverage.
It does not mean enabled or disabled and cannot clear an earlier warning.
Open **Scope and collection limits**, read the named check and reported output,
then retry with a supported macOS/Vigil version. Extra permissions do not make an
unrecognized status conclusive. Only a recognized enabled result for the same
setting can resolve its disabled-protection finding.

[Apple: System Integrity Protection](https://support.apple.com/102149) ·
[Apple: Enabling SIP](https://developer.apple.com/documentation/security/disabling-and-enabling-system-integrity-protection) ·
[Apple: Signed system volume](https://support.apple.com/guide/security/signed-system-volume-security-secd698747c9/web).

## No App Sandbox — exposure context

A validated app lacks the App Sandbox entitlement. Many legitimate apps outside the
App Store work this way. This is exposure context, not a malware warning. Keep trusted
software updated and review only the access it needs. Other macOS protections and
privacy permissions still apply; absence of a sandbox does not imply unrestricted access.

[Apple: App Sandbox](https://developer.apple.com/documentation/security/app-sandbox).

<h2 id="installed-app-versions">Installed app versions</h2>

**CVEs listed for an installed version** means NIST NVD's vulnerability
configurations match the authenticated app version and the platform conditions
Vigil evaluated. It is a reason to review and update the app, not proof of an
attack. Update through the App Store or the publisher, refresh the inventory,
then approve and run the app check again.

Select the warning and expand its check details to inspect the database,
product identity, query, candidate count, matching CVEs, source timestamp and
publisher verification. Follow the linked advisory for affected versions and
vendor guidance. A **Known exploited** badge adds CISA's exploitation context.

**No reviewed NVD identity** describes a limitation in Vigil's product mapping,
not a security finding or proof that NVD has no entry for the app. It appears
as neutral information, including for built-in macOS apps. Signature checks
still run; a missing mapping neither makes an app suspicious nor establishes safety.

For a temporary NVD 503 response, Vigil makes at most two extra requests per app,
six seconds apart. If the check still fails, read its error, restore connectivity
or wait for the provider to recover, then rerun the check. If signed-version
authentication fails, update from the publisher and refresh first. An identity
or version that cannot be checked is **unknown**; repeated requests or broader
permissions cannot supply a missing identity mapping. Consult the publisher's
security advisories for that app. An empty NVD result does not establish safety
or the absence of vulnerabilities in other sources.

## Exploited vulnerability installed

<!-- [SECURITY-ADVISORIES-KEV] -->
A saved warning associates a CVE with an earlier software observation. Open
**Checks performed** to inspect its source, installed version, identity evidence
and observation time. CISA's catalog establishes that attackers have exploited
the CVE; catalog presence alone does not establish that your installed build is
affected or that this Mac was attacked. Confirm applicability with the original
vendor advisory, then follow its update or mitigation instructions. Keep the
warning unresolved until current evidence establishes remediation. Stale,
unverified or incomplete observations cannot establish a current match or clearance.

[CISA: Known Exploited Vulnerabilities Catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog) ·
[CISA BOD 22-01](https://www.cisa.gov/news-events/directives/bod-22-01-reducing-significant-risk-known-exploited-vulnerabilities).

## Saved package vulnerability warnings

<!-- [SECURITY-PACKAGES-SOURCES] -->
Previously reported warnings remain reviewable as historical evidence. Read the
original advisory, installed version and observation time; follow the advisory's
fixed-build instructions. An empty later report cannot resolve a saved warning.
Keep it open until relevant evidence establishes remediation.

If recorded CVE metadata says **PUBLISHED**, that describes the record's state;
it does not prove your installed build is affected. **REJECTED** means the CVE
identifier should no longer be used. Read the rejection reason and the vendor's
current advisory; do not treat it as proof that the software is safe. A failed
lookup or a previous metadata receipt cannot establish a current match or clear
another source's warning. See the [CVE record schema](https://cveproject.github.io/cve-schema/schema/docs/).

## Information, unassessed and changes

Information means no review rule matched. Unassessed means the observation cannot
support a rule decision. Review its recorded source and execution evidence; for an
unknown protection status, follow the steps above. Neither state establishes safety. A changed hash or startup/package snapshot difference means
an observation changed, not that malware was found. Updates and deliberate configuration
changes are benign controls. Compare against the original scope and source.

If there is immediate concern, avoid running the suspect software and seek qualified
support using a trusted device. Preserve private evidence; do not upload it to public
issue trackers or enable the optional assistant as a substitute for incident response.

[Complete missing checks](/docs/coverage/) · [Manage findings](/docs/workflows/#review-queue)

## Expand or Fix With AI

On Mac warning panels, expand **Expand or Fix With AI**, review the minimized
context, then choose Codex or Claude Code. Vigil asks that app to open a draft for you
to review and send. Its provider and retention settings apply. Names, paths and
raw evidence are excluded; you can add details in that session if needed.

AI advice is unverified. Opening an AI session does not repair anything or clear
the warning. Verify the current state before making changes and run the relevant
check afterward. If opening fails, install Codex or update Claude Code and send
`/help` in an interactive session to register its link handler, then retry.
