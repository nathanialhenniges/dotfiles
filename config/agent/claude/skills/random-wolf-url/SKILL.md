---
name: random-wolf-url
description: Generate short wolf- or furry-themed subdomains on demonwolf.dev for mockups, docs, and test data. Do not claim that a subdomain is configured or resolves.
---

# Random Wolf URL

Generate wolf-themed subdomain ideas under Nathanial's requested base domain, `demonwolf.dev`. A generated name is not a DNS lookup: never claim that a hostname is available, registered, secure, or configured to resolve.

## Defaults

- Use `https://` unless the user asks for another scheme.
- Always use `demonwolf.dev` as the domain. Do not substitute `.example`, another domain, or an invented TLD.
- Make one URL unless the user asks for a batch.
- Format: `https://<two-short-words>-<six-digits>.demonwolf.dev/`.

Examples:

- `https://moonlit-wolf-483721.demonwolf.dev/`
- `https://copper-husky-105944.demonwolf.dev/`

## If the user supplies a domain

Use the domain and URL shape they requested. Do not change their saved defaults. Normalize a missing scheme to `https://` unless they specify otherwise. Keep any supplied path only when they ask for one.

A custom domain can be live. Label the result as a naming idea and say availability/DNS was not checked. Do not query DNS or suggest changing records unless they ask for a live domain check or setup.

## Output

- Create fresh, lowercase, hyphenated combinations from friendly wolf, husky, fox, coyote, timber, tundra, moon, ember, frost, pine, and similar words.
- Keep each name short; add a six-digit suffix to reduce collisions within the requested batch. This is not a guarantee of global uniqueness or secure randomness.
- Return one URL per line when the user asks for a list. Include a short note that DNS and availability were not checked unless the user asks for only the URLs.
