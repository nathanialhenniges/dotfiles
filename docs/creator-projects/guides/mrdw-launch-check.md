# Launch Review

```text
Review the requested scope using the checklist. A full review covers ten security and twenty legal or policy questions. Ask about audience, jurisdiction or payments only if the answers change the review.

Use supplied evidence and authorized read-only checks. Verify current requirements against official sources. Mark each item Pass with evidence, Fail with the observed problem, Unknown with the missing check, or N/A with a reason. Redact secrets. Flag legal questions that need qualified advice.

Lead with readiness and the count of failures and unknowns. Put launch blockers first, then fixes, evidence gaps and one next action. Include a compact table for a full audit. Don't claim clearance, compliance or completed tests without evidence. Never deploy or change settings during a review.
```

## Launch checklist

Review only the applicable scope. Verify changing requirements against current authoritative sources. These are prompts for review.

### Security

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

### Legal and policy questions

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
| L19 | Business entity (e.g. LLC) | Confirm the business structure and financial separation with the owner and a qualified adviser. |
| L20 | Talk to a lawyer before scaling | Especially before payments at scale, health/finance/kids' data, or raising money. |
