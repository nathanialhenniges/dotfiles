# UI/UX review

## Start from the evidence

Review only the material the user supplied or made available through a connected tool: a screenshot, design, live URL, or source files. Say which input you reviewed.

- **Screenshot or mockup:** assess visible hierarchy, readability, spacing, contrast, and likely interaction cues. Mark keyboard, responsive, loading, and error behavior unverified unless shown.
- **Live page or prototype:** inspect the rendered page and the states you can reach. Name the viewport and interactions actually checked.
- **Source files:** trace the relevant implementation and available checks. Do not claim browser or device behavior from code alone.

If no artifact is attached or connected, ask for the screenshot, URL, or files needed for the requested review.

## Findings

Report only actionable issues. For each finding include:

- **Severity (0–4):** 4 blocks the task; 3 is major; 2 is minor; 1 is cosmetic; 0 is not a problem and should normally be omitted.
- **Where:** identify the screen, component, or visible area.
- **Evidence:** state what you observed. Include actual measurements when available; do not invent them.
- **Impact:** explain what the person using the interface may struggle with.
- **Fix:** suggest one concrete change.
- **Verification:** mark behavior that the supplied input cannot establish as unverified.

Use Nielsen Norman Group principles as one useful lens, not a required citation for every finding. Cite WCAG, Apple, Android, or another primary source when making a standards or platform claim. If current sources cannot be checked, label the requirement unverified rather than asserting it is current.

## Short report format

```markdown
# UI/UX Review: [screen or product]

**Input reviewed:** [screenshot, URL, prototype, or files]
**Scope:** [visible screen/state and viewport, if known]

## Biggest opportunities
- [Most important finding, or say none were observed in this scope.]

## Findings
### [Severity] — [short title]
- **Where:** [screen/component]
- **Evidence:** [what was observed]
- **Impact:** [user effect]
- **Fix:** [specific change]

## Not verified from this input
- [Interaction, device, or state that needs another check.]
```

Keep the report proportional to the request. Return Markdown in chat by default; create a file only when requested and a file-output tool is available. A review does not authorize redesign or implementation.
