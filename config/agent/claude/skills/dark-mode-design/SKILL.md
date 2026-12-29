---
name: dark-mode-design
description: Use when designing, implementing or reviewing a dark theme, dark appearance tokens, contrast or dark-mode imagery on any platform. Skip unrelated UI work.
---

# Dark mode design

Start with the product's visual language, native semantic colors and appearance settings. Keep light mode intact. Respect explicit theme choices, including true black.

## Build the hierarchy

- Try a hint of blue or green in near-black backgrounds if it fits the palette. Keep navigation quieter than the content, with clear active and focus states.
- Raise a sheet or popup with a slightly lighter surface. A fine light top edge can help separate cards. Keep important boundaries visible without relying on shadows or that edge alone.
- Soften bright red and green while keeping meaning clear through labels, symbols or shape. Start with off-white body text. Adjust weight by eye at real sizes. Preserve legibility and font scaling over a fixed white percentage or thin weight.
- Tone down glaring decorative images selectively. Preserve logos, screenshots and color-critical content. A header may borrow a muted color from its image. Provide a stable fallback and protect text with a scrim or solid surface.

## Verify the result

Check rendered states including focus, selection, errors and overlays. Test both appearances, increased contrast and enlarged text where available. Measure against the actual composite background, including the worst part of gradients and dynamic images.

For web WCAG AA, meet 4.5:1 for normal text, 3:1 for large text and 3:1 against adjacent colors for required control and state cues. Check native platform accessibility settings too. Report which checks you could perform and any missing visual verification.
