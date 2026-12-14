# Project Tiers

## How Tiers Work

Your project's tier determines how much architectural guidance the AI applies. Think of it like building codes — a garden shed has different requirements than a hospital. Neither is wrong; they just need different levels of care.

Each tier includes everything from the tiers below it.

This file is the single source for what decides a tier. The tier logic in `questionnaire.md`, `BOOTSTRAP.md`, and the skill's `SKILL.md` are condensations of it; if they ever disagree, this file is right.

---

## Personal

**Who it's for:** Just you. Learning, experiments, personal tools, prototypes.

**What the AI enforces:**
- Basic code hygiene (version control, don't commit secrets)
- Simple error handling
- Data backup awareness

**What you don't need to worry about:**
- User authentication
- Scaling
- High availability
- Compliance

**Typical hosting cost:** Free to $5/month

---

## Shared

**Who it's for:** A known group — friends, family, coworkers, classmates. People who can tell you when something breaks.

**What the AI adds on top of Personal:**
- User authentication (accounts and login) if needed
- Basic security practices (input validation, secure password storage, login rate limiting, multi-factor authentication for admin accounts)
- HTTPS everywhere
- Data integrity (protecting against accidental data loss or corruption)
- Backup strategy
- Basic tests for the code that handles money, permissions, and core workflows

**What you don't need to worry about:**
- Abuse-scale rate limiting and bot defenses (basic login throttling is still on)
- Complex deployment strategies
- Performance at scale

**Typical hosting cost:** $5–25/month

---

## Public

**Who it's for:** Strangers on the internet. Anyone can sign up and use it.

**What the AI adds on top of Shared:**
- API security (rate limiting, abuse prevention)
- Hardened input validation (assume some users are malicious)
- Error handling that doesn't leak internal details
- Accessibility (semantic HTML, keyboard navigation, labels) — a legal requirement for public apps in many places
- Consistent API design

**Why it's different from Shared:** When strangers use your app, you must assume some will try to break it — out of curiosity, malice, or accident. You can't call them up when something goes wrong.

**Typical hosting cost:** $20–100/month

---

## Business

**Who it's for:** Paying customers, or a business depends on this working. Downtime or data loss has real financial consequences.

**What the AI adds on top of Public:**
- Reliability patterns (handling failures gracefully)
- Infrastructure as code (reproducible, automated deployments)
- Structured logging and monitoring (find problems fast)
- Performance awareness (response times, database optimization)
- Tested backup and recovery procedures
- Deployment safety (rollback plans, staged rollouts)

**Why it's different from Public:** When people pay for your product, they expect it to work. When it doesn't, you lose money, trust, and potentially face legal liability.

**Typical hosting cost:** $100–500+/month

---

## Regulated

**Who it's for:** Projects handling healthcare data (HIPAA), payment card data (PCI-DSS), biometric data, government IDs, children's data (COPPA / GDPR-K), or other legally regulated information — or any project where downtime is critical *and* sensitive data is involved. Ordinary personal data about EU, UK, or California users does **not** make a project Regulated; that's the privacy overlay below.

**What raises a project to Regulated** (the tier only goes up, whatever the audience):

| The app stores or processes | Tier |
|---|---|
| Health or medical data about anyone other than the builder | Regulated |
| Health data that is only the builder's own (a tracker "just for me") | No change — the audience tier applies |
| Biometric data (face scans, fingerprints, voiceprints) | Regulated |
| Payment card or bank details that reach your own servers (card numbers, account numbers) | Regulated |
| Payments taken only through a hosted checkout (the provider collects the card on its own page) | No change — the audience tier applies; load the PCI section of `rules/compliance.md` |
| Government-issued IDs (SSN, driver's license, passport numbers) | Regulated |
| Data about children (under 13, or under 16 in the EU) | Regulated |
| "Critical" downtime impact (money lost, legal issues, people harmed) | At least Business; Regulated when combined with any of the data above |

A hosted checkout page (Stripe Checkout or similar: the payment provider collects the card on its own page, redirect, or iframe) keeps card numbers off your servers, so it does not make the project Regulated; the PCI section of `rules/compliance.md` still applies. If card numbers or bank details ever reach your own servers, the project is Regulated. "Serious" downtime impact is recorded in the profile and does not change the tier.

**What the AI adds on top of Business:**
- Compliance-specific architectural rules
- Audit trails (who did what, when, from where)
- Data encryption requirements beyond standard practices
- Access control and separation of duties
- Data retention and deletion policies
- Enhanced documentation requirements

**Why it's different from Business:** Regulatory violations carry fines, lawsuits, and in some cases criminal liability. The rules exist because the consequences of failure are severe.

**Typical hosting cost:** $200–1,000+/month

**Important:** The AI applies architectural best practices for regulated environments, but cannot provide legal advice. Consult a compliance specialist or attorney for your specific regulatory obligations.

---

## Privacy: an overlay, not a tier

Some obligations are triggered by **who your users are**, not by how big or serious your app is. If your app stores personal data about other people (names, emails, phone numbers, location) — or any of your users are in the EU, UK, or California — privacy laws like GDPR and CCPA apply even to a small Public-tier app.

When this is the case, the AI applies a **privacy overlay** on top of your tier (the `rules/privacy.md` rules): users can export their data, delete it on request (a hidden "soft delete" flag doesn't count), and consent to non-essential tracking. This is separate from becoming "Regulated" — you get the data-subject-rights basics without the full compliance program.

**Health data about other people, biometric data, children's data, payment card or bank details reaching your own servers, and government IDs each escalate the whole tier to Regulated; "critical" downtime impact escalates to at least Business (Regulated when combined with that data)** — see the table under "Regulated" above. The overlay is for ordinary personal data.
