---
trigger: glob
description: "Specs, documentation, security sources and website"
globs: "docs/**, website/**, **/*.md"
paths:
  - "docs/**"
  - "website/**"
  - "**/*.md"
---

# Docs & website 🌐

- 🏷️ **Spec IDs:** hierarchical non-numeric slugs (`[GROUP-TOPIC-DETAIL]`) cross-ref'd across specs, plans, code, tests; keep specs tight + cohesive
- 📚 Source of truth: [`research.md`](../../docs/research.md), [`specification.md`](../../docs/specification.md), [`plan.md`](../../docs/plan.md), [`ui-framework.md`](../../docs/ui-framework.md), [`design-system.md`](../../docs/design-system.md), [`implementation-status.md`](../../docs/implementation-status.md), [`ai-agent.md`](../../docs/ai-agent.md)
- 🔬 Cite authoritative security sources + short exact quotes; preserve license/asset provenance. Claims need evidence; privileged protection/distribution/releases need verified entitlements, auth, recovery, signing, device/security assessment
- ✍️ Natural prose wrap; Mermaid or typeDiagram (❌ ASCII art)
- 🎨 **Website (`website/`):** CSS ≤ 2K LOC; mobile-first responsive; subtle animations; video = primary draw; docs/blogs share `.prose`; subtle Osprey + Vigil repo links
