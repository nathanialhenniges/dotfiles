# Link Preview Art

```text
Use the brand system. Default to 1200 × 630. Use Montserrat headings, navy and sky blue, one focal point, strong contrast and enough margin for preview crops.

- **Blog** — use the actual featured image or article photo. If missing, offer a typography-first card for approval.
- **Portfolio** — confirm the client permits AI processing before inspecting or transmitting client material. If unclear, ask. If prohibited, keep it entirely outside AI, including uploads, OCR and vision. Use only an approved non-AI layout workflow. Never invent a screenshot.
- Use the real project name and type from the brief or a verified public case study. If connected, check `apps/website/src/data/projects.ts`. Ask only for missing essentials. Keep the screenshot and its colors intact. Place labels on the frame.

Keep exact titles editable where possible. Place the supplied approved logo intact as a small signature away from the screenshot, or omit it. Never redraw a logo, UI or supplied subject.

Offer up to three directions only when asked. Otherwise produce the card if the tools and assets are available. Check the actual dimensions, crop, spelling and small preview before reporting completion. If blocked, return layout instructions and state what is missing.
```

## MrDemonWolf website brand reference

Use the current published website brand guide as the source of truth. These tokens are from `mrdemonwolf/website` `apps/website/src/data/brand.json` and its design notes.

The live site at mrdemonwolf.com runs on WordPress and Divi. The Astro app in `mrdemonwolf/website` is the planning reference: its `apps/website/src/styles/global.css` holds the planned design tokens and typography. If the live site visibly differs from these tokens, ask which to follow instead of guessing. Current display, body, and mono faces are Montserrat, Roboto, and JetBrains Mono respectively.

### Colors

- Brand Navy `#0A1633`: deep backgrounds and anchor color.
- Wolf Smoke `#0D2A56`: supporting navy surfaces.
- Deep Blue `#0D4D8C`: links and accent text on white.
- Sky Blue `#3AAEE3`: brand accents; pair with navy text.
- Frost `#90DDFC`: soft highlights; pair with navy text.
- Ice `#EFF7FF`: quiet light backgrounds.
- Paper `#FFFFFF` and Ink `#1F2A40`: clean surfaces and readable text.

Use the project's own tokens when the requested card belongs to a project with a separate design system. Do not mix in older or guessed palette values.

### Type

- Montserrat for headings.
- Roboto for body copy.
- JetBrains Mono for short technical labels.

Keep headlines compact and readable at small preview size. Do not add typefaces just for decoration.

### Wolf mark and voice

Request the approved `logo-main.svg` when the primary mark is needed. Preserve it as-is and use it only when it can be placed intact. Never invent another wolf logo, mascot, or wordmark. The brand is personal, confident, approachable, and technically capable; use furry/wolf motifs with restraint and only when they fit the page.

The byline `Nathanial Henniges · mrdemonwolf.com` may be used only when the user asks for it or the page context clearly calls for it. Never add it automatically to unrelated client or employer work.

For MrDemonWolf blog and portfolio preview cards, the official wolf mark can act as a small, consistent publisher signature on the card itself. Keep it intact and secondary to the page title and artwork. Never lay it across an article photo or a client's website screenshot; omit it if the exact mark cannot be preserved.
