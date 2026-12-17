---
name: launch-check
description: Pre-launch check for an app or site — 10 security checks and 20 legal checks before production. Use when someone is about to deploy, launch, or ship, or asks if their app is ready.
---

# Launch Check

Check an app before it goes to production: **10 security checks** ("don't get hacked") and **20 legal checks** ("don't get sued"). AI writes code fast; it does not care if the app gets hacked or sued. This skill makes the check happen before the deploy.

## How to run it

1. **Scope.** Work out what you can see: a codebase, a live URL, screenshots, or only a description. Ask at most two questions, and only ones that change the result (for example "Do you take payments?" or "Any EU or California users?"). Otherwise assume and label the assumption.
2. **Check, don't guess.** When you have the code or files, look for evidence for each item. When you don't, ask the user to confirm instead of marking it done.
3. **Mark each item** with one status:
   - ✅ **Pass** — you saw evidence (name the file, setting, or page).
   - ❌ **Fail** — you saw the problem (name where).
   - ❓ **Unknown** — you could not see it; say what would confirm it.
   - ➖ **N/A** — does not apply (say why in a few words, e.g. "no payments").
4. **Report** in the format under **Output**.

Never mark an item ✅ on the user's say-so alone when the code is available to check. Never claim a scan, restore test, or legal review happened unless you ran it or the user showed proof.

## Part 1 — Security: don't get hacked

| # | Check | What to look for |
|---|---|---|
| S1 | No API keys or secrets in code or repo | Hard-coded keys, `.env` committed, secrets in frontend bundles or git history. Keys belong in server-side env vars or a secret manager. Leaked keys must be **rotated**, not just deleted. |
| S2 | Every route checks auth and access | Each API route and server action verifies **who** the user is (authentication) and **what** they may touch (authorization). Watch for IDs in URLs that let one user read another's data (IDOR). |
| S3 | Database rules lock down each row | Row-level security on (Supabase/Postgres RLS, Firebase rules, etc.). No tables readable or writable by anyone with the public key. |
| S4 | Input validated on the server | Server-side schema validation (Zod, Pydantic, etc.), parameterized queries, file-upload limits. Frontend validation alone does not count. |
| S5 | Rate limits on login, signup, paid APIs | Limits on auth endpoints, password reset, and any route that calls a paid API (AI, SMS, email). |
| S6 | Errors don't leak internals | Production returns generic messages; no stack traces, SQL, file paths, or debug mode. |
| S7 | Dependencies updated and scanned | Lockfile committed; `npm audit` / `pnpm audit` / Dependabot / equivalent with no unaddressed critical or high findings. |
| S8 | Backups on and a restore tested | Automated backups enabled **and** a restore actually tested. An untested backup is ❓, not ✅. |
| S9 | Logging and alerts | Error tracking (Sentry or similar), uptime checks, and someone actually notified when it breaks. Logs must not contain passwords, tokens, or full card numbers. |
| S10 | Spending cap on every cloud and AI account | Budget alerts **and** hard limits where the provider offers them (AI APIs, cloud, SMS, email). |

## Part 2 — Legal: don't get sued

| # | Check | What to look for |
|---|---|---|
| L1 | Real privacy policy | Matches what the app actually collects, who it shares with, and how to contact you. Not a template with blanks. |
| L2 | Terms of service | Linked from signup and the footer. |
| L3 | Consent before collecting data | Clear opt-in where required (marketing email, sensitive data, tracking). |
| L4 | GDPR if any EU/UK users | Lawful basis, data-subject rights (access, export, delete), processor agreements with vendors. |
| L5 | CCPA/CPRA if California users | Applies only above certain size or data thresholds — check them. If it applies: notice at collection, "Do Not Sell or Share" where relevant. |
| L6 | Collect only what you need | Every collected field has a reason. Fewer fields means less risk. |
| L7 | User data encrypted | HTTPS everywhere; encryption at rest; passwords hashed with a proper algorithm (bcrypt, argon2), never stored plain. |
| L8 | Users can delete their account | In-app path, not just "email us". Required by Apple for apps with account creation. |
| L9 | Cookie banner if you track | Needed for non-essential cookies/analytics for EU/UK visitors. Not needed if you use no tracking. |
| L10 | App name not trademarked | Search USPTO (and EUIPO if relevant) and the app stores before you spend on branding. |
| L11 | No copied competitor designs or copy | Original UI, text, and screenshots. |
| L12 | Every font, image, and icon licensed | Commercial use allowed; attribution given where the license requires it. |
| L13 | Open-source licenses checked | Watch for GPL/AGPL in closed-source products; keep required notices. |
| L14 | Clear refund and cancellation rules | Written down and easy to find before purchase. |
| L15 | Subscriptions easy to cancel | Cancel as easily as you signed up; clear renewal terms and price shown before purchase. Several US states require this. |
| L16 | No fake reviews or testimonials | Only real ones, from real customers, with permission. |
| L17 | No claims you can't prove | "#1", "secure", "HIPAA compliant", "saves 10 hours" — each needs evidence. |
| L18 | AI-generated content disclosed | Where users could be misled, and where platform or local rules require it. |
| L19 | Business entity (e.g. LLC) | A separate entity before taking real revenue or risk; keep business and personal money apart. |
| L20 | Talk to a lawyer before scaling | Especially before payments at scale, health/finance/kids' data, or raising money. |

**Not legal advice.** Laws change and depend on where you and your users are. Treat Part 2 as a checklist of questions to settle, not as answers. Re-verify thresholds and rules against current official sources when they affect a decision.

## Output

Keep it short and scannable. Lead with the verdict.

1. **Verdict** — one line: 🟢 Ready, 🟡 Ready with fixes, or 🔴 Not ready, plus the count (e.g. "3 fails, 5 unknown").
2. **Fix first** — the ❌ items, most dangerous first. Security fails (especially S1–S3, S10) outrank legal ones. One line each: what's wrong, where, and the fix.
3. **Confirm** — the ❓ items as a short checklist the user can tick off.
4. **Full table** — all 30 items with status and a few words of evidence. Skip it if the user only asked for the short version.
5. **Next step** — one concrete action.

If the user asks for only one part ("just security" or "just legal"), run only that part.
