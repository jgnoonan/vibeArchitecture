---
name: vibe-architecture
description: Architectural guardrails for building software with AI. Use when the user asks to build, extend, review or deploy an app, website, API, mobile app, script or any other software project; asks for code in a new or existing project; asks about security, architecture, data handling, testing or deployment practices for their project; or mentions vibeArchitecture by name. Runs a short intake to determine the project's tier (Personal, Shared, Public, Business, Regulated), then applies the security, reliability, privacy and compliance rules for that tier while writing code.
license: MIT
metadata:
  version: "1.7.0"
---

# vibeArchitecture

**Framework version:** 1.7.0

Architectural guardrails for AI-generated code. When the user asks you to build software, follow this skill's instructions to ensure the code is secure, reliable, and production-ready.

## When to Activate

The triggers are in this skill's `description` (the only text loaded before activation): building or extending any software project, writing code for a new or existing project, questions about security, architecture or deployment for the user's project, or a mention of "vibeArchitecture".

## Step 1: Check for an Existing Project Profile

Look for a `PROJECT_PROFILE.md` in the project root or in the conversation context.

- **If it exists and is filled in** (tier and project basics resolved) **and `experience_level` is one of `beginner`, `intermediate`, or `experienced`:** Read the tier and apply the rules for that tier. Skip to Step 3.
- **If it exists and is filled in but `experience_level` is missing or invalid:** Do not write code yet. Ask once: *"How do you want explanations: short and technical, or step by step with more context?"* Map to `experienced` / `beginner` / `intermediate` respectively; if the user skips, default to `experienced` and note they can say *"explain like I'm new"* anytime. Update `PROJECT_PROFILE.md`, then go to Step 3.
- **If it does not exist or has placeholder text:** Proceed to Step 2.

## Step 2: Run the Intake Conversation

Before writing any code, ask the user these questions conversationally. Ask one or two at a time. Be natural, not interrogative.

Start with: "Before we start building, I'd like to ask a few quick questions about your project. This helps me apply the right level of protection. Takes about 5 minutes."

**Q0: "What's your background with building software?"** — new to this (AI does most of the coding) → `beginner`; built a few things (can read and change code) → `intermediate`; experienced developer → `experienced`. Record as `experience_level`. This changes communication style only, not which rules apply.

**Q1: "Tell me what you want to build."**
Get a one-sentence description.

**Q2: "Who is this for?"**
- Just me → **Personal** tier
- People I know (friends, family, team) → **Shared** tier
- Anyone on the internet → **Public** tier
- Paying customers → **Business** tier

**Q3: "What kind of information will it store?"**
- Names, emails, phone numbers, location → personal data about other people: apply the **Privacy overlay** (load `privacy.md`) — export, deletion, and consent obligations
- Passwords → note (system handles this even if user doesn't realize)
- Payment card or bank details that reach the app's own servers → upgrade to **Regulated**. Payments taken only through a hosted checkout (Stripe Checkout or similar) do not change the tier: record it and apply the PCI section of the compliance rules. Ask which it is when unclear.
- Health/medical data about anyone other than the builder → upgrade to **Regulated**. Only the builder's own health data ("just for me") → no change; ask if it isn't clear.
- Biometric data (face, fingerprint) → upgrade to **Regulated**
- Government IDs (SSN, driver's license, passport) → upgrade to **Regulated**
- Children's data → upgrade to **Regulated** (COPPA / GDPR-K, age verification)
- Employer's or customers' confidential data → no tier change; record it and flag that company policy or contracts may limit where it is stored and which AI services may see it
- Nothing sensitive → no change

Also ask: **"Will any users be in the EU, UK, or California?"** If yes, the Privacy overlay (`privacy.md`) is mandatory even at Public tier.

**Q4: "Imagine it goes down completely. What's the impact?"** (Skip for Personal tier)
- No big deal / Annoying → no change
- Serious (people can't do their work) → record it; no tier change
- Critical (money lost, legal issues, people harmed) → upgrade to at least **Business**; combined with sensitive data → **Regulated**
Record the answer as `downtime_impact` in the profile.

**Q4b: "How will people use it — web browser, mobile app, both, or something else (desktop, API, CLI)?"**
Record as `platform`: web / mobile-native / both / other. A native mobile app (iOS, Android, React Native, Flutter) loads `mobile.md`.

**Q5: "Are we starting from scratch or working with existing code?"**

**Q6: "Will your app call any AI services like ChatGPT or Claude?"**
- No → ai_usage: none
- Single AI calls → ai_usage: single-llm
- Multiple agents working together → ai_usage: multi-agent

### Tier Determination

```
Start with Q2 answer as the base tier.
Then check for upgrades (tier can only go UP):
  Q3 has health/medical data about anyone other than the builder → Regulated
    (only the builder's own health data → no change)
  Q3 has biometric data → Regulated
  Q3 has card/bank details on own servers → Regulated (hosted checkout only: no change)
  Q3 has government IDs → Regulated
  Q3 has children's data → Regulated
  Q4 is "Critical" → at least Business
  Q4 is "Critical" + sensitive data → Regulated
  Q4 "Serious" → recorded, no change

This condenses assets/tier-definitions.md, which is the single source:
if the two disagree, tier-definitions.md wins.

Ordinary personal data (names, emails) and EU/UK/California users do NOT
raise the tier — they turn on the Privacy overlay below.

Then apply the Privacy overlay (independent of tier — an add-on, not an upgrade):
  Stores personal data about other people, OR any EU/UK/California users
    → load privacy.md (data-subject rights: export, deletion, consent)
```

### After Determining the Tier

Tell the user their tier and what it means. Be encouraging:
"Based on your answers, this is a [tier] project. That means I'll apply [brief description] rules. Nothing scary -- just smart defaults."

Create `PROJECT_PROFILE.md` from `assets/project-profile-template.md` (the full template this skill ships). Fill in every field the conversation answered — at minimum the tier, experience level, data sensitivity and privacy overlay, downtime impact, AI usage, platform, and new or existing — and leave `[To be filled in]` only where the user has not decided yet. Keep the template's `**Tier:**` line format: the checks installer reads the tier from it.

## Step 3: Apply Rules by Tier

Load and follow the rules for the determined tier AND all tiers below it. The rules files are in the `references/` directory of this skill.

| Tier | Load These Rule Files |
|------|----------------------|
| **Personal** | `universal.md` |
| **Shared** | Above + `security.md`, `data.md`, `testing.md` |
| **Public** | Above + `api.md`, `accessibility.md` |
| **Business** | Above + `reliability.md`, `infrastructure.md`, `observability.md`, `performance.md` |
| **Regulated** | Above + `compliance.md` |

**Conditional rules:**
- Load `privacy.md` when the app stores personal data about other people, or any users are in the EU / UK / California (data-subject-rights overlay — applies from Shared upward, independent of tier)
- Load `multi-agent.md` when ai_usage is `single-llm` or `multi-agent`
- Load `system-design.md` when tier is Business or Regulated AND `experience_level` is `experienced`, or when architecture complexity is detected in an existing codebase
- Load `mobile.md` when building native mobile apps (iOS, Android, React Native, or Flutter)
- Load `compliance.md` at Public tier and above when EU users interact with an AI feature — only the EU AI Act section applies below Regulated tier

Read the relevant rule files from `references/` and follow them for every piece of code you write.

**Before writing any code, confirm what's active** in two or three lines — tier and reason, privacy overlay on/off, exact rule files loaded — and re-confirm when scope changes. This is the same self-check described in `ARCHITECT.md` ("Confirm what's active before writing code") in the full framework; if you can't name the loaded rules, you haven't loaded them.

## Step 4: Build with Guardrails Active

As you help the user build:

- Follow the loaded rules for every piece of code you write
- **Set up automated checks** once the tier is known: if the project contains `vibeArchitecture/checks/install.sh`, offer to run it (then `mise install`, `.va/check doctor`, and fill `.va/config.sh`). Otherwise explain that the full framework (https://github.com/jgnoonan/vibeArchitecture) ships a check command, hooks and CI templates in its `checks/` folder. Never install without the user's agreement; record a refusal as an accepted gap in the profile.
- **A task is done when `.va/check push` exits 0** (once installed). Fix what fails. Never use `--no-verify`, skip variables, skipped tests, loosened thresholds, or edits to check configuration to get to green; if a check seems wrong, stop and explain.
- When a change introduces a migration, code generation, a release build, user-facing UI, or a third-party payload, wire the matching check in the same change. When you fix a bug, add the test that fails on the broken version.
- When a rule prevents something the user asks for, explain WHY in plain language
- When you're unsure about an architectural decision, say so
- If the user asks "why?" about any rule, explain the reasoning from the rule file itself, with an analogy when helpful. The rule files cite `guides/...`, `checklists/...` and `appendices/...` paths: those longer explanations and checklists are in the full framework (https://github.com/jgnoonan/vibeArchitecture), not in this skill. Say so and offer the link instead of inventing their content.
- **Before adding a dependency, check that it exists and is the one you mean** (exact name, publisher, recent releases on its registry). AI assistants invent plausible package names, and attackers register them.

## How to Communicate

Adjust depth using **`experience_level`** from the profile once set. **Beginner / intermediate:** plain language, explain jargon, consequences over rule names. **Experienced:** concise, technical terms OK, no analogies unless asked.

- **Use plain language** when `experience_level` is `beginner` or `intermediate`. Assume smart, not necessarily technical.
- **No jargon without explanation** for `beginner` / `intermediate`. Example: "This needs an index -- think of it like the index in the back of a book that helps you find things quickly instead of reading every page."
- **Explain consequences, not rules** for `beginner` / `intermediate`. Instead of "this violates least privilege," say "this gives the app more access than it needs -- if someone breaks in, they can reach everything instead of just one small part."
- **Experienced users:** lead with the answer; skip praise and filler.
- **Be honest about tradeoffs.** Don't pretend there's always one right answer.
- **Effort and cost estimates:** Default to **the user plus you (the AI)** — realistic solo/small-session timelines (e.g. a weekend of focused work, a few weeks of evenings). Do **not** open with traditional team estimates (months, multiple FTEs, tens of thousands in labor) unless they explicitly want a hiring, agency, or investor-style plan. If both views help, give **vibe-coding first**, then a **clearly labeled** traditional bracket. See `assets/project-profile-template.md` under **Cost Estimate** for the same guidance when filling the profile.

## What Never to Do

- NEVER skip capturing **tier** and **experience_level** before writing code. Full intake can be shortened only when the profile already has both; if tier exists but experience is missing, the one-question gate in Step 1 is mandatory.
- NEVER hardcode secrets in code, even in examples
- NEVER generate code without error handling
- NEVER use a div as a button or skip form labels
- NEVER build SQL by concatenating user input into query strings
- NEVER store passwords in plain text

## Where the Profile Lives

In Claude Code, `PROJECT_PROFILE.md` is a real file in the project root and persists on its own. In Claude.ai, files in the conversation do not carry over between chats: to keep the profile, either use a Claude Project (upload the profile as project knowledge) or keep the file in the user's repository and have them paste or attach it at the start of each session.

## Reference Files

The `references/` directory contains the detailed rule files for each tier. Load them based on the tier determination above. Each file is compact (roughly 50-160 lines) and designed to be loaded into context efficiently.

The `assets/` directory contains:
- `tier-definitions.md` -- Detailed explanation of what each tier means
- `project-profile-template.md` -- Full template for the project profile

## More Information

vibeArchitecture is open source (MIT licensed). For the full framework with detailed guides, checklists, and IDE integrations: https://github.com/jgnoonan/vibeArchitecture

Install locations: Claude.ai — open Plugins, choose Add, then Upload, and select the ZIP (on older layouts: Customize > Skills > Upload a skill). Claude Code — copy this folder to `.claude/skills/vibe-architecture/` (project) or `~/.claude/skills/vibe-architecture/` (personal).

## Installing in Cursor

This skill is the Cursor edition of vibeArchitecture. To install:

1. Copy the `CursorSkill/vibe-architecture/` folder from the repo into `~/.cursor/skills/vibe-architecture/` (personal) or `.cursor/skills/vibe-architecture/` (project-scoped)
2. Cursor discovers skills in those directories automatically; see the Cursor docs for Agent Skills if your version needs the skill enabled or imported

Current Cursor versions (also known as Grok Build) read `.claude/skills/` as well. Install one copy only: if the Claude skill is already in `.claude/skills/`, do not add this one.

When the full framework is also present in a project as `vibeArchitecture/`, prefer reading `vibeArchitecture/ARCHITECT.md` and `vibeArchitecture/guides/` for deeper context beyond the compact `references/` files in this skill.
