---
layout: prose.njk
title: Use the workspace.
description: A practical guide to every investigation screen, its controls and its limits.
---
<!-- [SECURITY-INVESTIGATION-BUILD] [SECURITY-PRIVACY] [AGENT-CHOICE] -->
## Overview and evidence areas

The Mac loads saved findings, baselines and history, then starts collection. **Scan again**
refreshes the snapshot; **Stop** cancels in-flight collection. Late completions from a
stopped scan must not replace current evidence. Check [coverage](/docs/coverage/) even
when nothing is flagged. An empty list does not establish safety.

Choose a finding to inspect it beside the list. **Open in** opens its evidence area.
The sidebar offers Startup, with a hidden-path review rule, and macOS settings,
with disabled-protection rules. Its filter and **Only items to review** affect the
visible list, not stored evidence. Lists show at most 1,000 entries; refine the filter
when more exist. **Scope and collection limits** explains omissions.

Select an entry to see source, time, path and facts. **Reveal in Finder** locates a path;
it does not run the file. Collection actions are described in
[Complete the checks](/docs/coverage/).

<h2 id="review-queue">Review queue</h2>

Select a finding. **Acknowledge** records that you saw it; **Investigate** tracks active
review. Add a reason to **Suppress for 7 days**. Suppression hides a finding from the
overview until expiry or evidence changes; it does not remove the software or prove
safety. **Reopen** restores review. Resolution requires relevant known-clear evidence;
missing or partial data cannot resolve it. Decisions persist locally.

## Snapshot history

Choose a snapshot to read historical observations. At most 30 snapshots are retained
for 30 days. History does not describe the current device. Startup/package differences
are comparison leads, including legitimate updates. Refresh before taking action.

<h2 id="file-integrity">File integrity</h2>

Choose a local regular file up to 32 MB. Vigil compares its SHA-256 with a previously
recorded baseline. Recording the first observation is a separate action and does not
prove trusted origin. A difference needs investigation; a match proves equality to that
baseline, not safety. Symlink targets and cloud-managed files are excluded. Hash failures
remain visible. Vigil never repairs operating-system files.

After hashing, open **Checks performed** for the observed hash, byte count, time
and the exact baseline used by that comparison. Recording a baseline preserves
the earlier comparison result; hash the file again to compare against the new
baseline. A new check clears the previous result while it is pending.

## Export and iPhone import

**Export evidence** opens the native save workflow. Review the destination and intended
recipient: reports contain private paths, identifiers and observations. Export is an
explicit local action, not automatic upload. Do not publish reports to issue trackers.

The iPhone edition imports Mac reports through the document picker. It reviews the
report's original scope and timestamp as historical evidence. Import a fresh report
to update it.
Malformed reports show an error instead of trustworthy-looking empty results.

## Optional assistant

AI is off by default. Responses are unverified explanations. Enable it only if desired,
import administrator-supplied model configurations, select one, and supply an end-user
session token. Never enter an operator API key. Read the destination and disclosure
preview, type a question, and explicitly approve sending it. Only that question is sent;
device evidence is not automatically attached. Avoid copying private evidence into it.

**Send question** contacts NIMBLESITE and the selected model provider; it may incur a
charge. **Cancel** stops the local request. Model changes withdraw approval. Tokens are
discarded on leaving the view. Responses are unverified explanations and cannot change
findings or execute local actions. Server history is not deleted by clearing local text.

## Errors and privacy

Read collection alerts before dismissing them. Storage failures mean a result may not
have been saved. A failed network request is not retried automatically. Keep failures
visible until their cause is understood. See [Privacy](/privacy/) for the website's
separate data practices and [coverage guidance](/docs/coverage/) for blocked checks.

[Field guide](/docs/) · [Warning meanings](/docs/warnings/)
