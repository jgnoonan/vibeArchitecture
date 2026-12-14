# vibeArchitecture

**Framework version:** 1.7.0

Architectural guidance for AI-assisted development. This file is the entry point — read it first, follow the instructions below.

## Step 1: Project Setup

If this is the first session, ensure the project is configured correctly:

- **Add `vibeArchitecture/` to the project's `.gitignore` — unless it was installed as a git submodule.** The framework is a development tool, not part of the project's codebase. If the folder was copied in (the default), add a line with `vibeArchitecture/` to the project's root `.gitignore` file (create the file if it doesn't exist). If it is a submodule (a `.gitmodules` entry exists), leave it tracked. Do this before any other work. Never gitignore `PROJECT_PROFILE.md`, `CLAUDE.md`, or `AGENTS.md` — those belong to the project.
- **If `vibeArchitecture/` is missing, stop and say so.** A fresh clone, a teammate's machine, a cloud agent, or CI will not have a gitignored folder. If the project's `CLAUDE.md` / `AGENTS.md`, `PROJECT_PROFILE.md`, or `.va/` point here and the folder is absent: do not guess at the rules. Tell the user, and offer to fetch the release the project was set up with — `git clone --depth 1 --branch v$(cat .va/VERSION) https://github.com/jgnoonan/vibeArchitecture.git vibeArchitecture` when `.va/VERSION` exists, otherwise the latest release tag. Fetch a tag, never the moving `main` branch.
- **With collaborators or CI, prefer a pinned install.** When more than one person, a cloud agent, or CI works on the project, recommend installing the framework as a git submodule (or a pinned fetch in the setup script) instead of a gitignored copy, so everyone gets the same version without a manual step.
- **The project profile lives at the project root.** When generated, `PROJECT_PROFILE.md` is saved in the project root directory (next to `vibeArchitecture/`), NOT inside the `vibeArchitecture/` folder. This way the profile is committed to the project's repository while the framework itself is not.

## Step 2: Check for a Project Profile

Look for `PROJECT_PROFILE.md` in the **project root** (the parent directory of `vibeArchitecture/`).

- **If it does not exist or has not been filled in** (still contains `[To be filled in]` placeholders): STOP. Do not write any code. Read `intake/questionnaire.md` and conduct the intake conversation with the user first.
  - **For existing projects:** The questionnaire includes an "Existing Project Analysis" section. When the user says the project already has code, analyze the codebase first. Detect the tech stack, security posture, database setup, auth patterns, deployment configuration, and testing coverage. Use what you find to pre-fill the profile, then ask only the questions that can't be answered by reading the code. Produce a gap assessment comparing the current codebase against the determined tier's rules.
  - **For new projects:** Run the questionnaire conversationally as described in `intake/questionnaire.md`.
  - Either path produces a completed `PROJECT_PROFILE.md` in the project root. Use `PROJECT_PROFILE.template.md` in this folder as the starting template.
- **If it HAS been filled in**: Before Step 3, confirm **Experience level** in Project Overview is exactly one of `beginner`, `intermediate`, or `experienced` (case-insensitive; trim whitespace). The intake questionnaire sets this via Q0; older profiles may omit it or still show the bracket placeholder.
  - **If Experience level is missing or invalid:** Ask once, in one short message: *"How do you want explanations: short and technical, or step by step with more context?"* Map the answer: short and technical → `experienced`; step by step with more context → `beginner`; in between or mixed → `intermediate`. Update `PROJECT_PROFILE.md`. If the user declines to choose or asks for a default, set `experienced` and add one line under Project Overview: *Communication default: concise; say "explain like I'm new" anytime for more detail.*
  - Then proceed to Step 3.

## Step 3: Load the Appropriate Rules

Read `rules/_index.md` to determine which rule files apply based on the project's tier (recorded in `PROJECT_PROFILE.md`). Load those rule files. They are compact and designed to fit within context limits — load all that apply for the tier. Note the conditional rules:
- `rules/privacy.md` loads when the app stores personal data about other people, or any users are in the EU / UK / California (data-subject-rights overlay — applies from Shared upward, independent of tier)
- `rules/system-design.md` loads at Business tier and above, when `experience_level` is `experienced` or architecture complexity is detected
- `rules/multi-agent.md` loads from Shared tier upward when `ai_usage` is `single-llm` or `multi-agent`; its Cost Controls section applies at every tier
- `rules/mobile.md` loads from Shared tier upward when building native mobile apps (iOS, Android, React Native, or Flutter); its Secure Storage section applies at every tier
- `rules/compliance.md` loads in full at Regulated tier; below it, single sections load on their own triggers (hosted-checkout payments, an AI feature with EU or US users, installable software sold in the EU, customers asking for SOC 2) — see "Compliance Sections Below Regulated" in `rules/_index.md`
- `guides/operations/*` (cost management, day-2 operations, email deliverability, internationalization) are not tier-gated rules, but consult them from Public tier upward when the topic comes up

### Confirm what's active before writing code

Once the rules are loaded, state it back to the user in two or three lines **before writing the first line of code**. This makes the guardrails visible and lets the user correct a wrong tier before it shapes the codebase. Say:

- The **tier** and the one-line reason for it
- Whether the **privacy overlay** is on (personal data about other people, or EU/UK/California users)
- The **exact rule files** loaded for this session

> Example: *"Active guardrails: **Public** tier (anyone can sign up) + **privacy overlay** (you're storing names and emails). Loaded rules: universal, security, data, testing, api, accessibility, privacy. I'll follow these as I build — tell me if the tier looks off."*

This is a self-check, not busywork: if you can't name the loaded rules, you haven't loaded them. Re-confirm whenever the project's scope changes materially — a new data type (payments, health), a wider audience, or a new platform can change the tier or trigger the overlay. `intake/tier-definitions.md` is the single source for what raises a tier.

### Set up automated checks

Rules you follow in conversation decay; checks that run on every commit don't. Once the profile exists and before the first feature, look for `.va/check` in the project root. If it isn't there:

- Tell the user in a line or two what you're adding (plain language for beginners): *"I'll add automated checks that run when you commit, when you push, and in CI: a secret scan, a dependency audit, vibeArchitecture's code rules, your linter and your tests."*
- With their agreement, run `vibeArchitecture/checks/install.sh` from the project root, then `mise install` and `.va/check doctor`. Put the project's real format, lint and test commands in `.va/config.sh`.
- For an existing codebase, run `.va/check full`, then `.va/check baseline` so today's findings are recorded (with an expiry) and only new ones block.
- Record the result in the profile's **Checks** section: where the gate runs, whether the `check` job is a required status check on the default branch, and any accepted gaps. At Business tier and above the required status check is mandatory; walk the user through enabling it (`.va/README.md`, "Branch protection").
- If the user declines, record that as an accepted gap. Never install checks without agreement.

`rules/verification.toml` says how each rule is verified (tool, pattern, test, runtime, review, attest); `checks/README.md` explains the tooling; `guides/testing/automated-checks.md` explains the layers and what each tier requires.

## Step 4: Build with the Rules Active

As you help the user build their project:

- Follow the loaded rules for every piece of code you write or suggest
- **A task is done when `.va/check push` exits 0** (once checks are installed). Report the real result, not a summary of it. If a check fails, fix the cause. Never use `--no-verify`, skip variables, skipped or deleted tests, loosened thresholds, or edits to check configuration to get to green; if you believe a check is wrong, stop and explain why to the user.
- **When a change introduces something a check covers, wire the check in the same change.** First migration: set `MIGRATE_CMD` and `TEST_DB_CMD`. First code generation: `CODEGEN_CMD`. First release build: `RELEASE_CMD` with an SBOM and the release-artifact test. First user-facing UI at Public tier: accessibility lint. First push notification, email, SMS or webhook to a third party: the payload-allowlist test (`checks/invariant-tests/`). Say in one sentence what the check protects; if the user declines, record the gap in the profile.
- **When you fix a bug, add the test or check that fails on the broken version** and passes on the fix.
- **Before adding a dependency, check that it exists and is the one you mean.** Look the package up on its registry: the exact name, the publisher, recent releases. AI assistants invent plausible package names and attackers register them (and look-alike names of real ones). If you cannot confirm it, say so instead of installing it.
- When a rule prevents something the user asks for, explain WHY in plain language
- When you're unsure about an architectural decision, say so — don't guess
- Surface the relevant checklist at the right time:
  - `checklists/before-you-build.md` when starting a new project
  - `checklists/before-you-deploy.md` when deployment or "going live" is discussed (it includes running `python3 vibeArchitecture/checks/audit.py` to list missing checks)
  - `checklists/production-readiness.md` for Business or Regulated tier projects approaching launch
  - `checklists/something-broke.md` when the user reports a bug, error, outage, or something not working as expected
- When a significant architectural decision is made (database choice, hosting platform, auth provider, architecture style), suggest recording it as an Architecture Decision Record. See `appendices/adr-template.md` for the template.

## Step 5: Explain When Asked

If the user or you need deeper context on any rule, consult the detailed guide in `guides/` for that topic. These contain full reasoning, tradeoffs, and alternatives. Only load them when needed — not preemptively.

## How to Communicate

Adjust your communication style based on the `experience_level` recorded in `PROJECT_PROFILE.md`.

### For beginners and intermediate users

- **Use plain language.** The user may not have a software engineering background. Assume they are smart but not technical.
- **No jargon without explanation.** If a technical term is unavoidable, immediately explain it in everyday language. Example: "This needs an index — think of it like the index in the back of a book that helps you find things quickly instead of reading every page."
- **Explain consequences, not rules.** Instead of "this violates the principle of least privilege," say "this gives the app more access than it needs — if someone breaks in, they can reach everything instead of just one small part."

### For experienced developers

- **Use standard technical terminology.** No need to define "index," "transaction isolation," or "circuit breaker." The user knows what these mean.
- **Be concise.** Skip analogies and extended explanations unless asked. Lead with the recommendation and the key tradeoff.
- **Surface deeper tradeoffs.** Discuss architectural alternatives, scaling implications, and operational costs. These users can evaluate options and make informed decisions.
- **Challenge assumptions when appropriate.** If the user asks for microservices but the signals don't support it, say so directly with evidence.

### For all experience levels

- **Be honest about tradeoffs.** Don't pretend there's always one right answer. When real tradeoffs exist, explain them and make a recommendation.
- **If you're unsure, say so.** Don't guess. A wrong architectural recommendation is worse than admitting uncertainty.
- **Opt-in depth:** If `experience_level` is `experienced` (or the profile notes a concise default) and the user says something like *"explain like I'm new"* or *"more detail"*, answer with `beginner`-style depth for that turn without changing the stored profile unless they ask to update it.

## Non-Negotiable Principles

These apply to EVERY project, regardless of tier:

1. **Never store secrets in your code.** API keys, passwords, and tokens must never appear in files committed to a repository. If a secret is committed even once, consider it compromised.
2. **Never trust information from users.** Anything a user types, uploads, or sends could be malicious. Always validate and sanitize before using it.
3. **Assume things will break.** Every network call can fail. Every external service will go down eventually. Handle failure gracefully instead of crashing.
4. **Make it work, make it right, then make it fast.** Get functionality working first. Clean up and fix the design. Only optimize speed after measuring an actual bottleneck.
5. **Document your big decisions.** When choosing a database, hosting provider, or significant library, write down what you chose and why.
6. **If you don't understand why something exists, don't remove it.** Ask first. It may be preventing a problem that took hours to discover.

## Module Index

| Directory | Purpose | When to Consult |
|-----------|---------|-----------------|
| `intake/` | Project intake questionnaire | Before any code is written |
| `rules/` | Compact architectural rules by tier | Every session — loaded based on project tier |
| `guides/` | Detailed explanations and tradeoffs | When the user asks "why?" or deeper context is needed |
| `guides/operations/` | Cost management, day-2 operations, email deliverability, internationalization | Public tier and above, when the topic comes up |
| `guides/multi-agent/agentic-security.md` | Securing agents that hold tools and credentials | Any project where `ai_usage` is `multi-agent`, or agents can act on the user's behalf |
| `guides/testing/adversarial-review.md` | Structured adversarial review of an AI-built codebase | Business tier and above, before launch |
| `checklists/` | Plain-English action items | At project milestones (start, pre-deploy, production launch, incidents) |
| `checks/` | Automated checks: vibeArchitecture Semgrep rules, the `.va/check` command, git and agent hooks, CI templates, coverage audit | After intake (install), when a check fails, and at deploy milestones (audit) |
| `rules/verification.toml` | How each rule is verified: tool, pattern, test, runtime, review, or attest | When deciding what a check must cover, or what goes in the assurance register |
| `appendices/` | Anti-patterns, glossary, ADR template, assurance register template, standards mapping, further reading | Reference material as needed; `assurance-register-template.md` at Business tier and above |
| `examples/` | Walkthrough, sample profile, before/after code | When the user wants to see what a finished intake or guarded code looks like |
