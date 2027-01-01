# Vigil website [WEBSITE]

Local Eleventy 3 publication. Requires Node.js 18 or newer.

```sh
cd website
npm ci
npm run dev
npm run build
npm run check
```

The development command prints its local URL. Static output is `_site/`.
The implementation follows [the website design system](../docs/design-system.md#website-foundations-website-foundations).
No hosting, Git changes, or deployment are performed by these commands.

## Content and media

- Add Markdown articles to `src/journal/` with `title`, `description`, `category`,
  `reading`, `date`, and `art` (an asset basename without `.svg`). The shared
  collection feeds both grids; the archive excludes itself from collections.
  The same `art` illustration appears as the article header, with its original
  aspect ratio, explicit dimensions, and eager loading. Reading time appears
  beside the category; article text retains the shared 720-pixel prose measure.
- Articles and documentation share `_includes/prose.njk` and `.prose` styles.
- `src/_data/film.json` selects the movie, poster and caption track. `currentUI`
  stays false until a replacement is reviewed against delivered checks. While
  false, the film, navigation link and all three media assets are excluded from
  output. Builds clean `_site/` to remove previously copied media. Restart the
  development server after changing media review state. Keep assets local; no
  preload, autoplay or third-party tracking. Verify playback and captions before publication.
- The quarantined reference film is the unchanged 58.734-second H.264/AAC 1920×1080 tutorial from
  `TikTok/projects/vigil/videos/how-to-use-vigil/dist/`, including its original
  poster and WebVTT captions. The source README describes real application
  footage with staged demonstration files. It includes hidden Apps controls and
  must be replaced before `currentUI` can be enabled; a structural check does not
  prove its security claims or its agreement with current navigation.
- `mark.png` is copied unchanged from the existing Vigil app icon resource.
  The SVG editorial illustrations were created for this website, under the
  repository license; they depict concepts, not security evidence.

## Scope and checks

Assumption: this request is for a local repository website, not a public launch.
Content reflects the current development build. There is no fake download,
waitlist, or contact form. The CSS budget is 2,000 bytes uncompressed, including
whitespace. Keep the one shared stylesheet within that limit. No browser scripts
are shipped. The twelve generated pages must have resolving local links, assets,
fragments, and one H1 each. Native application gates remain `make ci`.

Native Safari was used to inspect the desktop homepage and grid, navigate to an
article, and play/pause the tutorial with captions. Mobile, VoiceOver and full
keyboard acceptance remain open. Static checks do not establish 100% E2E coverage.

## User documentation [WEBSITE-GUIDANCE]

`src/docs/index.md` is the entry to three task guides: `coverage.md` explains all
collection states and the implemented checks; `warnings.md` explains review rules and
benign controls; `workflows.md` covers all native screens and their actions.
They share the article prose layout. The header and footer expose documentation.
`npm run check` builds and verifies local links, fragments, one H1 per page,
required guides, and the existing CSS budget. This is static verification, not
a browser interaction or detection-efficacy claim.

No published website origin is configured. Native contextual links therefore
target these website Markdown sources in the repository until hosting is chosen.
New local documents are not online until an explicitly authorized publication.
