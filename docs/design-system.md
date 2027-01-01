# Vigil: product and website design system [DESIGN-SYSTEM]

**Status:** semantic tokens, components, the Mac workspace and the design library are Osprey compositions rendered by the native backend of the [Osprey Native framework](ui-framework.md). The workspace and the library share one grammar ([DESIGN-EVIDENCE]). Source logo artwork is a bundled resource. Final store icon production and device accessibility validation remain open. Vigil is a provisional name, not a cleared trademark.

## Identity [DESIGN-IDENTITY]

The visual idea is an aperture: making concealed behaviour visible while keeping attention on the evidence. Two ivory architectural brackets frame a mint centre on graphite. The mark is deliberately distinct from the Osprey language identity. The wordmark uses lowercase system rounded type with restrained tracking; product typography uses system text and a serif display accent.

Keep one mark-width of clear space around standalone branding. The raster artwork is square and unmasked; native icon tools apply platform shapes. Never put severity badges inside the logo, animate the mark continuously, or use the mint centre to imply that the device is safe. The app icon is identity, not a monitoring indicator. Produce small-size optical variants before store submission; the current raster is suitable for the design library and identity review.

## Foundations [DESIGN-FOUNDATIONS]

The single source of truth is [`src/osprey/src/theme.ospml`](../src/osprey/src/theme.ospml), typed by the framework's `Theme` record. Public roles are `canvas`, `surface`, `inset`, `primary`, `secondary`, `accent`, `good`, `caution`, `danger` and `line`, each with light and dark values. Osprey sends the theme with the first envelope; the Swift backend resolves a role against the current appearance and never holds its own colour constants. Application code names roles and tones, never raw RGB values. [`.vscode/settings.json`](../.vscode/settings.json) applies the same roles to this workspace under VS Code's dark and light themes: canvas editors, inset side bars, line borders and accent focus. The workspace uses higher-contrast variants of those roles: every fill is near-black under white text in dark appearance and near-white under black text in light appearance, neutral borders separate regions, and green appears only in thin accents and text, never as a fill. Accent marks only focus and the current place, orange marks only warnings, and every text pair keeps 4.5:1 or better. Change the palette in `theme.ospml` first, then update the file to match.

The palette pairs warm ivory with deep green graphite. Muted botanical accents identify selection and available collection; orange calls for review; brick red identifies high severity. Low elevation, thin borders and generous whitespace create hierarchy. Text carries the meaning, with symbols as reinforcement. Disabled control opacity is never used for ordinary explanatory text.

| Foundation | Rule |
| --- | --- |
| Typography | System body, callout, headline and caption roles; serif large title only for overview/identity; monospaced evidence identifiers. Never shrink evidence to make it fit. |
| Spacing | 4, 8, 12, 20, 28, 36 points for reusable primitives; native layouts may resolve their own platform margins. |
| Shapes | 16-point surfaces, 14-point findings, 10-point buttons; capsules only for short status labels. |
| Elevation | Solid opaque surfaces. Borders establish grouping without requiring transparency or shadow. |
| Hit areas | Custom action buttons have a minimum 44-point height. Native controls keep platform behaviour and focus treatment. |
| Selection | Surface tint plus visible outline and accessibility selected trait. Never colour alone. |
| Layout | Mac sidebar beside a page; a page's list and its inspector side by side, stacked on a phone. Pages use 32-point margins up to 1240 points wide. Text wraps; the whole screen never requires horizontal scrolling. |

Osprey contrast tests compute WCAG relative luminance for all six text tones against all three surfaces in both appearances and require 4.5:1 or better, plus primary button text on the accent. These numeric checks complement visual/device tests; they do not certify every native system control or all accessibility settings.

## Evidence as the interaction model [DESIGN-EVIDENCE]

The core interaction connects an observation to its source, time, uncertainty and next step. Selecting a finding changes the adjacent evidence inspector. The user should not have to open a modal merely to understand why a finding exists. Narrow layouts stack the detail; production iPhone routing will use the framework's native navigation contract.

The Mac workspace is one window. The sidebar, on the `inset` colour, holds the brand, the overview, every evidence area under "Evidence" and the review queue, snapshot history, file integrity and optional assistant under "Workflow". Areas with warnings carry an orange count. Every page sits on the `canvas` and opens with an eyebrow, its title and a lead line:

- **Overview.** The serif display heading "Clarity is protection.", the warning headline, a coverage surface with one segment per area that names every gap, and "Worth your attention" finding cards beside the evidence inspector. Choosing a card inspects it in place; "Open in" shows it in its area, narrowed to review items.
- **Evidence area.** A coverage surface (entries, coverage badge, scope and collection limits, the review-only switch), then the evidence cards beside the observed-evidence inspector with its source, time, path, facts and offered actions. Reveal in Finder shows the file the record describes: a startup item's launch definition, never the program it names.
- **Workflow pages.** The review queue and its decisions, snapshot history beside the opened report, file integrity and the assistant, each built from the same surfaces, cards and inspectors.

Launching with `--page <key>` opens a page or an evidence area, as choosing it in the sidebar would.

Each finding carries severity independently of confidence and independently of collection coverage. The design library opens in place of the workspace when Vigil is launched with `--studio`. It labels its content as demonstration data, reads no saved evidence, starts no collection and performs no protection changes.

## Status grammar [DESIGN-STATUS]

| Domain | States | Interpretation |
| --- | --- | --- |
| Collection coverage | Available, partial, denied, unsupported, failed, stale | Whether observations can support a conclusion; available does not mean threat-free. |
| Finding severity | Information, review, high, critical | Consequence and priority; not certainty. |
| Confidence | Label with explanation and source | Must be provided by the evidence workflow; never inferred from the severity colour. |
| Task lifecycle | Planned: idle, collecting, cancelling, completed, failed | Real progress only; no invented scan completion percentages. |

Orange (`caution`) is reserved for what needs a look: review items, warning counts and the overview's headline ([SECURITY-ATTENTION]). Coverage gaps use the secondary tone, so orange keeps its meaning, and every orange badge also carries text and a warning symbol.

Coverage segments represent individual collection areas, not a security score. Visible text explains missing areas, and the strip's accessible label is computed in Osprey. A generic percentage of “protection” is forbidden.

## Component contracts [DESIGN-COMPONENTS]

Components are typed `Node` constructors in the framework ([UI-COMPONENTS]); the Swift backend owns only their native drawing.

| Component | Behaviour |
| --- | --- |
| `Section` | Bordered 16-point surface headed by an eyebrow, with explanatory footer text; long text wraps and is never clipped. |
| `Aside` | A list or report beside an inspector column, divided by a splitter ([UI-COMPONENTS-SPLITTER]). The column starts 340 points wide and the reader drags it between 260 and 640 points, always leaving the list at least 340. Each column scrolls on its own when the page fits the window. |
| `Badge` | Separate typed constructors for coverage and severity; combined accessible text and symbol. |
| `Evidence` | Wrapping, selectable label/value line; identifiers never silently truncated. |
| `Segments` | Bounded collection-area segments with an Osprey-computed aggregate accessibility label. |
| `Button` | Native action and focus semantics, typed role (`prominent`, `plain`, `destructive`), symbol with its label, disabled treatment, 44-point minimum height; a toolbar shows the symbol. |
| `Brand` | Resource-backed mark plus readable wordmark; one accessibility name. |
| Finding card (`Rows` on a page) | Full-row button on a 14-point card with an optional leading symbol and a chevron; selected cards take the inset tint and an accent outline. Stable key; selection opens evidence without performing a security action. In the sidebar `Rows` are the native source list. |
| `Icon`, `Divider` | A large decorative symbol, hidden from accessibility, and a rule between an inspector's summary and its evidence. |
| `Field`, `SecureField`, `Editor` | Native text editing with commit policy; the backend preserves focus and composition while regions update. |

Loading, empty, denied, stale and failure states are ordinary compositions of `Empty`, `Progress` and `Badge`. Confirmation for approved actions uses `Alert`. App state, evidence, authorization and service effects remain Osprey responsibilities.

## Motion [DESIGN-MOTION]

Motion explains a transition and then stops. Press feedback uses 120 ms ease-out; selection/detail changes use 220 ms ease-in-out. Detail demonstrations crossfade. There is no radar animation, perpetual logo pulse, confetti after a scan, or artificial activity noise. Critical observations remain readable rather than flashing.

The system Reduce Motion preference always wins. Durations are theme values from Osprey; the backend applies them only to region transitions and press feedback. Under reduction, custom animations resolve to `nil`, with immediate state changes. Native OS components retain their own accessibility-aware behaviour. Animation is never required to discover a finding, confirm an action or understand a coverage gap.

## Native accessibility and release checks [DESIGN-VERIFICATION]

The system follows Apple's [motion guidance](https://developer.apple.com/design/human-interface-guidelines/motion) and [accessibility guidance](https://developer.apple.com/design/human-interface-guidelines/accessibility). Keep system text styles, native editing/selection, keyboard semantics and labelled controls. Decorative icons are hidden from accessibility; evidence labels and values are combined. Rendering is opaque by default, so Reduce Transparency needs no custom glass substitute.

Before production integration, verify keyboard-only navigation and focus visibility, VoiceOver order and announcements, Dynamic Type including accessibility sizes on physical iPhone/iPad, increased contrast, RTL and long localized strings, multiwindow state, IME editing during observation updates, and repeated open/close/cancel interactions. Audit press/selection motion on a live device. Screenshots and contrast calculations alone cannot prove these behaviours.

[Implementation status](implementation-status.md) records what has actually been verified. The generated logo requires final production exports and identity clearance. No security efficacy, store approval, or expert endorsement follows from completing this design system.

## Website foundations [WEBSITE-FOUNDATIONS]

The Eleventy publication in `website/` extends the same identity to an editorial
website. It is separate from the Osprey application and holds no application
state. Its palette mirrors the light canvas, primary, secondary and line tokens
in `src/osprey/src/theme.ospml`; graphite media frames use the dark canvas. Update the
Osprey palette first when changing shared colours. Use the existing bundled app
mark, not a new website logo.

System sans-serif body text pairs with Georgia display headings. Headlines scale
from 48 to 100 CSS pixels; body text remains 16 pixels with 1.6 line height.
Content has a 1320-pixel maximum width and 24-pixel gutters. Editorial sections
use generous whitespace and hairline rules, without status-like decoration.
The entire stylesheet must stay at or below **2,000 uncompressed bytes**. No
external fonts, analytics, client JavaScript, or third-party embeds are needed.

## Journal and reading [WEBSITE-JOURNAL]

Home and archive share `cards.njk`: an illustrated 20:13 image, category, reading
estimate, title, excerpt and story link. The grid is one column by default and
three columns from 760 pixels. Every card opens a complete article. Illustrations
are decorative and never fabricated application screenshots. Blog and field-guide
pages use the same `prose.njk` layout and `.prose` CSS, with a 720-pixel measure.
Each article reuses its grid illustration as a header below the title and
description, at its original aspect ratio and up to 1,000 pixels wide. Category
and reading time share one metadata line. Prose headings use a 32-pixel size
with space above each section; titles scale down on narrow screens.
Keyboard focus has a visible outline; a skip link reaches the main landmark.
Card hover moves four pixels over 200 ms; reduced motion removes the transition.
Device/VoiceOver verification remains a release check.

## Film presentation [WEBSITE-FILM]

Video is the primary visual feature below the headline. A native HTML video
player keeps its aspect ratio, exposes controls and plays inline. No autoplay,
looping, third-party embed, or movie preload. Every published film includes English
WebVTT captions and a poster. `src/_data/film.json` selects these assets. If either
video or captions is absent, show the poster and explicit unavailable state;
never present a pretend play button. State staged demonstration context next to
the tutorial. Films do not establish detection efficacy or release readiness.

The initial film, captions and poster come unchanged from the TikTok repository's
`projects/vigil/videos/how-to-use-vigil/dist/`. Keep source/provenance in the website
README and review footage before any public release. New films can reuse this
presentation contract. Hosting and publication are outside this local change.

### Contextual guides [WEBSITE-GUIDANCE]

Coverage headings and warning advice use compact information links with descriptive
labels and an `info.circle` symbol. Keep the immediate next action visible; website
prose owns extended explanations and authoritative references. Partial/stale coverage
keeps its next step beside the state, and long collection reasons keep their full
text in the area's scope disclosure. Guide links contain no evidence or identifiers.
