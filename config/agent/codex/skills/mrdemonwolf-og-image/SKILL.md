---
name: mrdemonwolf-og-image
description: Create branded MrDemonWolf OG images for blog posts and portfolio projects using the real featured image or website screenshot. Apply current website colors and fonts, preserve the official logo, and ask for missing essentials.
---

# MrDemonWolf OG Image

Create a finished social preview image with the image-generation and image-editing tools available in ChatGPT. Use the user's supplied title and source image as the content brief. Keep the result specific to the real page or project; avoid generic AI art, invented interfaces, filler copy, and decorative clutter.

Read [the brand system](references/brand-system.md) when creating a MrDemonWolf card. The current website brand guide is the source of truth for its palette, type, and logo usage. Use the bundled official wolf mark only as supplied artwork: never redraw, regenerate, recolor, or alter its anatomy. If the original asset cannot be placed intact with the available tools, omit the mark.

Use the website brand visibly in each MrDemonWolf-branded card: Brand Navy `#0A1633` and Sky Blue `#3AAEE3` should shape the layout, with Montserrat headings, Roboto supporting text, and JetBrains Mono only for short technical labels. Do not default to a generic black/white card or the older YouTube-pack colors. Use the current website brand mark as a small signature when it fits; never invent a logo. Client screenshot colors remain untouched.

## Choose the right card

### Client permission gate

- Treat client screenshots, copy, and project assets as client-owned material. Before uploading them to ChatGPT or another AI service, confirm that the client permits AI processing. A user's request to make a portfolio card does not override a known client restriction.
- If the client prohibits AI scanning or processing, do not upload, analyze, summarize, OCR, or generate from that material. Use a non-AI design tool to place the exact screenshot into a browser or device frame, keeping the screenshot pixels unchanged; if that cannot be done safely with the available tools, stop and ask for an approved alternative.
- If the client's AI policy is unknown, ask one short permission question before transmitting the asset to an AI service. Do not infer permission from the fact that the screenshot is public or was supplied by the user.

- **MrDemonWolf blog:** Ask for the real featured image or an image from the article before making a photo-led card. If no article image is ready, offer a branded typography-first option and wait for approval. Add the official wolf mark as a small, consistent brand signature near a card edge, not as a tiled or translucent overlay across the image. Keep it visible but secondary. If it cannot be reproduced intact, omit it rather than approximate it.
- **Portfolio project:** Ask for a screenshot of the actual project website/app before making the card. Treat that screenshot as the main artwork and preserve its real UI and colors. Keep the screenshot nearly untouched: place it inside a browser-window or MacBook-style frame when useful, and crop only as much as the frame requires. Do not repaint, restyle, extend, or regenerate the screenshot. Put the client/project name and type in a separate, clean label or panel. The MrDemonWolf mark may appear small on the card frame as portfolio publisher signature, never over the client's screenshot. Use a client logo only when it is already present in the screenshot or supplied as an approved asset. If no screenshot is attached, request one and pause image generation; never draw a substitute interface.
- Before designing a portfolio card, use the client/project name and project type if the user already provided them. If either is missing, ask for the missing detail in one short question. When the named project is available in the connected `mrdemonwolf/website` repository or supplied files, use `apps/website/src/data/projects.ts` and its case-study content to confirm the project type and wording. ChatGPT Web cannot read a local repository path unless the user has provided or connected it. If the source is unavailable or unclear, ask instead of guessing.
- Never invent client names, project categories, outcomes, features, or text visible in the supplied screenshot. Keep client-specific branding separate from MrDemonWolf brand styling.

## Make the card

- Default to a wide 1200 × 630 Open Graph composition. Keep important text and faces inside comfortable safe margins.
- Keep the client/project label distinct from the card headline. Use the exact client name and project type the user supplied or approved.
- Use the exact title and labels provided. Do not invent claims, dates, bylines, project details, URLs, or text visible inside a supplied screenshot.
- If a source image is attached, build around that real image and preserve its subject. Crop only as needed; do not replace the subject with a generated lookalike.
- Favor editorial hierarchy, clear typography, strong contrast, and one memorable visual idea. Avoid common AI tells such as glossy stock-photo people, random glowing circuitry, fake dashboards, gibberish text, and excessive gradients.
- Use supplied exact wording as editable text when the available tools support it. If the image tool cannot reliably render the wording, make the image without that text and explain what text needs a precise overlay; never claim misspelled text is correct.
- If the user asks for options, show up to three genuinely different layout directions before generating. If they ask for a finished card and provide enough information, choose the strongest direction and create it without a long questionnaire.
- Ask one short question for a missing title/project name/type, and request the real image when the design depends on it. Blog titles may use an approved typography-first fallback when no image is supplied. Portfolio screenshots are required; never invent a site's appearance.

Return the generated image in chat. State the actual pixel dimensions only if the output was verified; otherwise say it was composed for the requested ratio and dimensions may need a final crop/export check.
