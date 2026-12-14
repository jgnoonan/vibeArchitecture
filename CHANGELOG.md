# Changelog

All notable changes to vibeArchitecture are documented here. The framework uses [Semantic Versioning](https://semver.org/) for its documentation releases.

## [1.7.0] - 2026-12-14

Hardening and currency release. The 1.6.0 checks had several ways to pass when they should fail; those are closed. Standards and regulatory content is re-checked against publisher sources (December 2026), tier determination has a single source, and the ChatGPT GPT option is retired. What to do when upgrading: `UPGRADING.md`.

### Changed tier rules (re-run intake if these apply to you)

- **Card or bank details that reach your own servers, and government-issued IDs, now make a project Regulated** (was "at least Business" in the questionnaire, `BOOTSTRAP.md` and the skill). Payments taken only through a hosted checkout (Stripe Checkout or similar) do not change the tier; they load the PCI section of `rules/compliance.md`
- **Health data makes a project Regulated unless it is only the builder's own data**
- **Downtime impact:** only "Critical" raises the tier (to at least Business); "Serious" is recorded
- `intake/tier-definitions.md` is the single source for the decision table; the questionnaire, `BOOTSTRAP.md` and the skill condense it and say so

### Fixed (checks)

- **Agent guard** (`.va/hooks/guard.sh`): multi-line commands, tabs and line continuations are now matched (a `--no-verify` on the second line of a command was allowed); quoted flags, `sh -c` / `bash -c` / `eval` wrappers, git aliases, flags held in a variable and command substitution are caught; `.claude/settings.local.json`, `.git/config`, `.git/hooks`, the whole `.va` and `.githooks` folders (not only files inside them) and every `va-*.yml` workflow are protected, case-insensitively; `VA_BASE=` and `git config --remove-section core` are denied; growing the baseline and writing a suppression through the shell ask first; more suppression markers are recognised (`# type: ignore`, `pragma: no cover`, `xfail`, `it.todo`, `biome-ignore`, `shellcheck disable`). False denies removed: reading `core.hooksPath`, `git log -n`, `git commit -uno`, `SKIP=` without git, text that only mentions a flag, `fit(` in Python, edits that keep an existing suppression. `PowerShell` and `Shell` tools are handled. Tests: 37 to 93 cases
- **`.va/check`**: a project command that exits 3 was recorded "not applicable" and the run passed; any non-zero exit now fails. `git commit -a`, `-am` and `git commit <path>` were not secret-scanned at pre-commit (the hook's temporary index was discarded); they are now. CI is detected before `.va/config.sh` is read and on more systems (Azure Pipelines, Jenkins, TeamCity, Buildkite, Bitbucket, CodeBuild). An unknown step name in `VA_SKIP` is an error. The migration check covers every migrations directory, ignores tool bookkeeping files (Drizzle `meta/`, Prisma `migration_lock.toml`), and warns loudly when there is no base commit
- **`checks/install.sh`**: `--update` re-derived the tier, defaulted to Shared and removed higher-tier rules; it now keeps the installed tier (`VA_TIER` in `.va/config.sh`). Tier lines written as `- **Tier:** Business` or `**Tier:** 4 (Business)` are read, and an unreadable one stops the install. A `.gitignore` without a final newline is no longer corrupted. An existing `core.hooksPath` (husky, lefthook) is left alone with instructions, and existing hooks that would stop running are reported. A settings file with comments no longer aborts the install halfway. Workflow triggers use the default branch, not the branch the checks were added on
- **Baselines** (`.va/baseline.py`): `--expires` must be a real date at most 365 days ahead; an entry without a readable expiry counts as expired; Semgrep `HIGH` and `CRITICAL` findings block (registry packs use them)
- **Pre-push hook**: `VA_BASE` from the environment is ignored; a tag on an already-pushed commit can be pushed from any checkout
- **Semgrep rules**: false positives on ordinary code removed (webhook HMAC checks, pydantic DTOs, fixed-host URLs, pagination tokens, columns such as `feedback_score`, `WHERE timestamp > now()`, sanitized HTML, `EncryptedSharedPreferences`), and missed variants added (SQL built in a variable then passed, `promisify(exec)`, `spawn("sh", ["-c", x])`, `asyncio.create_subprocess_shell`, named `verify` imports, `requests.Session()`, constant storage keys). Sanitizer name checks no longer accept `unsafe…` / `invalid…`; the Dockerfile rule looks at each stage. Still 83 rules, about 100 new fixture lines
- **Templates**: `uv` 0.13.15 and mise v2026.12.8 (both older pins have security advisories), osv-scanner 2.7.1, semgrep 1.189.0 (no Intel Mac binaries after 1.182: use Docker there), zizmor 1.33.1, shellcheck 0.12.0, mise-action v5.6.0, claude-code-action v1.0.298 with `--permission-mode default`; the AI review workflow skips Dependabot PRs and refuses a moved release tag (`.va/COMMIT`); GitLab default-branch pipelines pass a diff base; `.va/CODEOWNERS.example`; the header smoke test checks the redirect target, cookie attributes and takes `SMOKE_AUTH_HEADER`. `scripts/sync.sh --check` fails when template pins drift from the ones this repository runs

### Changed (standards and regulations, checked December 2026)

- **Passwords** (`rules/security.md`, authentication guide, `BOOTSTRAP.md`): NIST SP 800-63B-4 requires 15 characters when the password is the only factor and allows 8 only with MFA (was "8 minimum, 15+ recommended")
- **OWASP Top 10:2025**: SSRF maps to A01, not A02. **RateLimit headers**: still an Internet-Draft and the syntax changed (`a`/`w`). **SLSA v1.2** (Source Track). **NIST IR 8547** final. **RFC 10024** for X25519MLKEM768. **WebAuthn Level 3**. **OWASP LLM Top 10 2026** date corrected
- New mappings and reading: OWASP API Security Top 10, OWASP AI Security Verification Standard, OWASP Agentic Skills Top 10, OWASP MCP Top 10 (beta), CISA agentic AI guidance, OpenSSF guide for AI code assistant instructions. NIST AI RMF 1.0 stays the cited version; a 2.0 draft is on the watch list
- **EU Cyber Resilience Act** reporting is in force (11 September 2026), with the final-report clocks corrected and routing through ENISA's Single Reporting Platform. **EU AI Act**: prohibition on generating CSAM or non-consensual intimate imagery (2 December 2026), end of the Art. 50 marking grace period, machinery moved out of the Annex I examples
- **PCI DSS**: SAQ A no longer lists 6.4.3 / 11.6.1 (eligibility requires confirming the page is not susceptible to script attacks). **HIPAA**: Security Rule still proposed (July 2027 target); new Privacy Rule 15-day access bullet. **Accessibility**: Section 508 cites WCAG 2.0; EN 301 549 v4.1.1 moves to WCAG 2.2
- **US**: the Colorado AI Act was replaced (SB 26-189, obligations from 1 January 2027); California AI Transparency Act threshold removed; CCPA ADMT dates; more state privacy laws; app-store and device age signals. **UK**: complaint channel under the Data (Use and Access) Act
- Several of these rest on secondary sources because official pages refused automated access; they are worded conservatively and listed in the Regulatory Timelines section of `guides/infrastructure/regulated-deployment.md` with the dates to re-check next

### Added

- **Rules every project gets** (`rules/universal.md`, "Untrusted Input"): parameterized queries, input validation at the boundary, no shell or `eval` with input, output encoding, nothing secret in the client, and row-level security for backend-as-a-service used from the client (UNI-046 to UNI-051). The Personal tier previously had none of these
- **Coding-agent safety** (UNI-052 to UNI-055, `guides/security/coding-agent-safety.md`): least-permission mode, no production credentials in the agent's shell, treat what the agent reads as untrusted, review agent pull requests like any other
- **Slopsquatting**: check that a package the AI proposes exists and is the intended one before installing it. **Rollback** at every tier (UNI-045). **Two instances** and **graceful shutdown** as canonical rules (REL-041, REL-042); `BOOTSTRAP.md` and the checklists already stated them
- **Compliance sections below Regulated** (`rules/_index.md`): PCI for hosted-checkout payments, EU AI Act, US AI and state laws, Cyber Resilience Act and SOC 2 load on their own triggers. LLM cost controls and mobile secure storage apply at every tier
- **Claude Code plugin marketplace** (`.claude-plugin/marketplace.json`): install and update the skill with two commands
- `UPGRADING.md`; glossary entries for the checks vocabulary; three anti-patterns; issue templates for Semgrep rule reports and missing topics; "Pull requests from AI agents" in `CONTRIBUTING.md`; `guard-macos` runs in its own workflow
- New matrix entries: COMP-073, COMP-074, PRIV-030 (663 rules classified)

### Changed

- **README** restructured around three install paths, with a "What you need" box for the checks and an honest statement of Semgrep language coverage (mostly JavaScript/TypeScript and Python). Install commands name the release tag instead of `main`. Token table re-measured at 1.7.0
- **`examples/before-and-after.md`** rewritten: the "with" version broke several of the framework's own rules (account enumeration, a JWT returned to the client, bcrypt truncation, no rate limiting, hand-rolled auth). It now leads with an auth library configuration and shows real check output on the naive version
- **`SECURITY.md`** rewritten: the installer, hooks, scripts and CI templates run on user machines and are in scope
- **`BOOTSTRAP.md`**: CSRF and security headers at Shared (matching the rules), payment-webhook rule, definition of done, how to obtain the checks, profile block fields. **`ARCHITECT.md`**: what to do when the `vibeArchitecture/` folder is missing (teammates, CI, cloud agents), and a pinned install recommended with collaborators
- **Skill**: activation triggers moved into the frontmatter `description`, `license` and `metadata.version` added, Claude.ai install path updated
- **Integrations**: Devin Desktop (formerly Windsurf), Antigravity alongside Gemini CLI, Claude Code reading `AGENTS.md` natively, `.agents/skills/` as an install target, Cursor noted as also known as Grok Build (it reads `.claude/` skills and hooks: install one copy). MCP guide updated to the 2026-07-28 revision (issuer validation is the client's job; Tasks is an extension; stateless protocol)
- Rule wording: main-branch protection applies with collaborators or from Public tier; encryption at rest, migrations at startup, CORS and Cache-Control duplicates reconciled; vague rules made concrete (secret rotation, secret-access logging)
- Releases go through a pull request and the merge commit is tagged (`CONTRIBUTING.md`)

### Removed

- **ChatGPT custom GPT** (Vibe Code Guardian, `CodeGuardian/`, README Option A): OpenAI retired custom GPTs in December 2026
- `integrations/cursorrules` (deprecated `.cursorrules` template) and the Roo Code row (extension shut down)

### Known limits

- The guard remains a guardrail for an honest agent: variable indirection and obfuscated commands can still get past it, and Cursor's edit interception is not wired. The required status check on the server is what enforces
- The matrix does not yet check that a rule marked "pattern" has its Semgrep rule installed at that rule's tier; the new Personal-tier input rules (UNI-046 to UNI-049) are "review" until the Shared-tier Semgrep rules are also installed at Personal

## [1.6.0] - 2026-09-27

Enforcement release: the rules gain automated checks that verify committed code, in the places a CI practitioner expects (git hooks, CI, a required status check), using standard scanners. Replaces the unimplemented "progressive guards" proposal.

### Added

- **Verification matrix** (`rules/verification.toml`): every one of the 647 rule bullets is classified by how it is verified: tool, pattern, test, runtime, review, attest, or guidance, with stable ids (`SEC-004`, `DATA-012`, ...). `scripts/verify-matrix.py` fails CI when a rule is unclassified, a match goes stale, or a "pattern" rule has no Semgrep rule behind it; `--summary` prints automation coverage per tier (roughly 36 to 55% of in-scope rules are decided by a tool, pattern, test or runtime check)
- **vibeArchitecture Semgrep ruleset** (`checks/semgrep/`): 83 rules in tier directories covering injection (SQL, XSS, shell, eval, path traversal, SSRF, open redirect), mass assignment, JWT validation, token storage, timing-unsafe comparison, password hashing, weak randomness, cookie flags, CSRF, CORS, weak crypto, disabled TLS verification, unsafe deserialization, XXE, archive extraction, secrets behind public env prefixes, sensitive values in logs, LLM calls (token caps, system-prompt interpolation, model output into eval/SQL), money as float, timestamps without time zone, blocking and destructive migrations, Android/iOS transport and storage settings, error leakage, 200-with-error responses, in-memory rate limiting, accessibility (missing alt, click handlers on divs, zoom disabled), HTTP timeouts, and Dockerfile hygiene. Every rule cites the VA rule it enforces and ships fixtures proving it fires and stays quiet; `scripts/test-semgrep-rules.py` enforces that (plain `semgrep --test` reports success on config errors and untested rules)
- **The check command** (`checks/templates/.va/check`): one entry point with `fast` (pre-commit), `push` (pre-push), `full` (CI) and `release` profiles; runs gitleaks, osv-scanner (plus lockfile presence per ecosystem), the VA Semgrep rules (diff-aware at pre-push), lint, tests, database tests that fail instead of skipping (`VA_REQUIRE_DB=1`), migrate-twice, migration immutability, actionlint + zizmor, and codegen drift. Every tool runs bare (no pipes); a missing tool fails the step; `doctor`, `list`, and a logged, CI-refused `VA_SKIP`
- **Baselines** (`.va/baseline.py`): adopt checks on an existing codebase: record today's findings once, each with an expiry; only new findings block, the file only shrinks, additions need a reason and expiry, expired entries block again
- **Agent guard** (`.va/hooks/guard.sh`) for Claude Code (PreToolUse) and Cursor (beforeShellExecution): denies `--no-verify` (and the abbreviations git accepts), `git commit -n`, `core.hooksPath` changes in any case, and skip variables; asks the user before check, linter or `.gitignore` configuration is edited or new text adds a suppression or a skipped/focused test. POSIX sh with no GNU extensions, no jq/python; tested on Linux and macOS in CI
- **Installer and audit**: `checks/install.sh` (tier from `PROJECT_PROFILE.md`, stack detection for lint/test/format commands, framework-owned vs project-owned files, merges agent hook config, `--update`, `--dry-run`); `checks/audit.py` reports which checks the tier expects are wired, unconfigured or missing and lists the review/attest rules for the assurance register
- **CI templates**: GitHub Actions workflow (SHA-pinned, least privilege, `persist-credentials: false`, logs kept as evidence, weekly run for new advisories), a ruleset requiring the `check` job, an optional AI review workflow for Business tier and above, a GitLab CI job, a post-deploy security-header smoke test, and `mise.toml` pinning every scanner
- **Invariant-test templates** (`checks/invariant-tests/`): import boundaries, release artifact free of debug features, third-party payload allowlists, and loud database-test skips, each with a negative control
- **New rules** (`rules/universal.md`): release builds have no debug features (UNI-039); a new "Automated Checks" section (UNI-040..044): one check command, layered gates with the server as the enforcement point, done means `check push` passes and checks are never bypassed or weakened, baselines only shrink, every fixed bug gets a check, removing CI is a migration
- **Guide** `guides/testing/automated-checks.md`: why rules need checks, the layers and their time budgets, per-tier requirements, the author-is-the-enforcer problem, baselines, checks that can't fail, incidents to checks, evidence
- This repository now runs its own checks: `scripts/check.sh` + `.githooks/pre-push`, and CI jobs for the matrix, rule tests, agent-guard tests, shellcheck, an end-to-end test that installs the checks into a scratch project and plants violations (`scripts/test-install.sh`), and gitleaks/actionlint/zizmor on the repo

### Changed

- `ARCHITECT.md` Step 3 sets up checks after intake (with the user's agreement); Step 4 adds the definition of done (`.va/check push` passes, never bypassed), wiring the matching check when a change introduces migrations, codegen, release builds, UI or third-party payloads, and a check for every fixed bug. Mirrored in `BOOTSTRAP.md`, the Claude/Cursor skill, `integrations/AGENTS.md` (and generated files), `.cursorrules`, and the GPT instructions
- Rule wording is host-neutral where it said "in CI": tests at Public tier run in CI or a blocking pre-push check; SAST and dependency scanning run in the `check` command; Business tier requires CI as a required check (`rules/testing.md`, `rules/universal.md`, `rules/security.md`)
- `rules/security.md` (SEC-080): project-scoped agent config (`.claude/settings.json`, `.cursor/hooks.json`) is committed and must stay secret-free; local files (`.claude/settings.local.json`, `claude_desktop_config.json`) are gitignored. The previous wording told projects to gitignore all of `.claude/`
- Checklists: before-you-build (install checks), before-you-deploy (new Automated Checks section), production-readiness (required status check, coverage audit), something-broke (write the check that would have caught it)
- `PROJECT_PROFILE.template.md` gains a **Checks** section; the assurance register gains a **Checks** table; intake's Existing Project Analysis inspects hooks and CI and offers the checks
- `CONTRIBUTING.md`: how to add or change a rule (classify it, and write the Semgrep rule with fixtures when a pattern can catch it); local checks table; PR template checkboxes
- `.github/workflows/validate.yml`: `persist-credentials: false` on every checkout (zizmor artipacked finding)
- README: Option C step 4, "Coming from 1.5.0", checks in "What It Actually Does", "How It Works", "What's Covered" and the file structure; token table re-measured at 1.6.0

### Removed

- `docs/proposal-progressive-guards.md`: superseded by this release's design

## [1.5.0] - 2026-08-27

Standards-refresh and agentic-security release: an end-to-end review of the framework against mid-2026 standards, correction of every verified defect, one new domain (agentic AI security), and tooling that catches drift automatically.

### Added

- **Agentic AI security** — new `guides/multi-agent/agentic-security.md` mapped to the OWASP Top 10 for Agentic Applications (2026), plus an "Agentic Systems" rule section in `rules/multi-agent.md`: agent identity and delegated scoped credentials (no shared master key), inter-agent trust boundaries, memory/context poisoning, tool-description poisoning and MCP server vetting, computer-use/browser agents, hard spend caps with a kill switch, loop caps, streaming (never act on a partial tool call), guardrail/moderation layer, prompt-caching cost mechanics; matching anti-patterns (The God Key, Trusting the Other Agent, Memory That Anyone Can Write, No Kill Switch)
- **MCP spec currency** (`guides/multi-agent/mcp-tool-patterns.md`) — revision 2026-07-28: OAuth 2.1 resource servers (RFC 9728/8707/9207), Dynamic Client Registration deprecated, tool annotations as untrusted hints, elicitation, structured output, tasks
- **Security rules and guide sections** (`rules/security.md`, `rules/api.md`, `guides/security/*`, `guides/api/*`): session fixation and log-out-everywhere, password-reset and email-change flows, account-enumeration defenses, NIST SP 800-63B-4 password policy, WebAuthn configuration, JWT validation per RFC 8725, OAuth per RFC 9700 / OAuth 2.1 with refresh-token rotation, DPoP, device authorization and token exchange flows, API key hygiene, multi-tenancy isolation (tenant_id + Postgres RLS), open redirect, prototype pollution, ReDoS, XXE/deserialization, request smuggling, cache poisoning/deception, GraphQL hardening, WebSocket Origin checks, `Idempotency-Key` storage rules, RFC 9457 Problem Details, IETF `RateLimit` headers, OpenAPI as contract, batch per-item authorization, outbound webhook signing, file-upload hardening (zip-slip, decompression bombs, polyglots, separate origin, presigned URLs), CSP nonces/`strict-dynamic`, COOP/CORP, subdomain takeover, secrets leaking through AI tool surfaces and client-exposed env prefixes
- **Mobile** (`rules/mobile.md`, `guides/security/mobile-security.md`): deep-link/Universal Link hijacking, PKCE via system browser, WebView hardening, Play Integrity / App Attest, biometric-bound Keychain items, screenshot/clipboard protection
- **Data and infrastructure** (`rules/data.md`, `rules/infrastructure.md`, `rules/reliability.md`, `rules/observability.md`, `rules/performance.md`, `rules/system-design.md` and guides): multi-tenancy, `timestamptz`/UTC and money rules, UUIDv7 primary keys, partial indexes, zero-downtime migration mechanics, transactional outbox, event sourcing/CQRS "don't by default", object storage with presigned URLs, CDN cache invalidation and `Cache-Control: private`, idempotency-key implementation, cron reliability (overlap locks, dead-man's switch), domain/DNS hygiene, build-image secrets, SLO error budgets and burn-rate alerts, trace sampling, chaos/game days, read-your-own-writes on replicas, feature-flag implementation, semantic/hybrid search with pgvector, Postgres-native queues, hard cloud spend caps
- **Compliance and privacy** (`rules/compliance.md`, `rules/privacy.md`): COPPA amended rule (compliance deadline 22 Apr 2026), US state AI laws (Colorado, Texas, California SB 243/SB 942, CCPA ADMT), EU AI Act timeline after the Digital Omnibus (Art. 50 transparency live 2 Aug 2026; high-risk deferred to Dec 2027 / Aug 2028), EU CRA reporting obligations from 11 Sep 2026, HIPAA Security Rule NPRM note, EU-US Data Privacy Framework, model-API data residency, Global Privacy Control, automated-decision rights, AI disclosure to all users at Public tier, training-data opt-out disclosure, NIST AI RMF / AI 600-1 and ISO/IEC 42001 references
- **Accessibility** (`rules/accessibility.md`, `guides/accessibility/accessibility-basics.md`): WCAG 2.2 AA target (2.4.11, 3.3.7, 3.3.8 Accessible Authentication, 2.5.8), EN 301 549, ADA Title II deadlines (Apr 2027 / Apr 2028), Section 508, CI accessibility gates
- **Standards mapping** (`appendices/standards-mapping.md`): OWASP Top 10 2025, OWASP LLM Top 10 2026, OWASP Agentic Top 10 2026, NIST AI RMF, ISO 42001, NIST SSDF v1.1 + SP 800-218A, SLSA v1.1, CIS Controls v8.1, GDPR/CCPA, EU CRA tables; MASVS-PLATFORM row corrected
- **Glossary**: MCP, RAG, embeddings/vector database, lethal trifecta, DPA, DPIA, SBOM, correlation ID, sandbox, SSRF, CSRF, passkey, agentic, tool poisoning
- **Operations guides** now reachable from `rules/universal.md` (Operations section) and `rules/_index.md`; `guides/operations/*` were previously orphaned
- **Checklists**: admin MFA, CSRF, fail-closed guards, migrate-twice test, loud skipped tests, RTO/RPO, keyless deploys, SHA-pinned Actions, adversarial review + assurance register, AI disclosure, CRA readiness, ADA Title II
- **Repo hygiene**: `SECURITY.md`, `.github/CODEOWNERS`, `.github/dependabot.yml`, issue and PR templates, `.editorconfig`, `.markdownlint.json`, `.lycheeignore`; CI now has least-privilege `permissions`, SHA-pinned actions, a weekly link check, a markdownlint job; `scripts/sync.sh` derives the rule list from `rules/*.md`, rejects unknown arguments, checks the skill version stamp and the 8,000-character GPT instruction limit
- Integrations: plain "Read `vibeArchitecture/ARCHITECT.md` first" line in `AGENTS.md` for tools that don't expand `@` imports; README rows for GitHub Copilot (`.github/copilot-instructions.md`), Gemini CLI (`GEMINI.md`), Windsurf, and any AGENTS.md-aware tool; Claude Code skill install path; "which option?" table and "project root" definition at the top of the README

### Changed

- **Claude/Cursor skill renamed** to `vibe-architecture` (directories `ClaudeSkill/vibe-architecture/`, `CursorSkill/vibe-architecture/`) to satisfy the Agent Skills naming rules; skill version stamp now tracked by `sync.sh`
- **Tier decisions made consistent across every file**: children's data → Regulated; admin MFA at Shared; login/signup/reset throttling at Shared (general API rate limiting at Public); encryption at rest at Business; secrets manager preferred at Shared and required at Business; JWT access tokens 15 min–1 h; ordinary GDPR/EU users → privacy overlay, not Regulated; critical downtime + sensitive data → Regulated; tier-upgrade logic identical in questionnaire, skill, tier definitions, BOOTSTRAP, and GPT
- **Password hashing**: argon2id first (bcrypt 72-byte limit noted); account lockout replaced by progressive per-IP + per-account throttling
- **Retries**: retry 5xx/429/408 honoring `Retry-After`; never other 4xx or 501/505 (was "never retry 4xx", contradicting the 429 rule)
- **Health checks**: shallow public liveness; deep dependency checks network-restricted
- **Alerting**: Page = >5% errors for 5 min; Ticket = sustained 1–5%, fix next business day (undefined band removed)
- **Decomposition signals**: guide aligned to the rule's four signals, "2+ → seriously evaluate; modular monolith first"
- **Composite-index rule** rewritten (equality before range, left-prefix) — "most selective column first" was wrong
- **Security headers**: CSP `frame-ancestors` primary, `X-Frame-Options` legacy fallback; Permissions-Policy in the baseline
- **CI pinning**: GitHub Actions by full commit SHA, not tag; `tfsec` dropped (merged into Trivy); "Terraform or OpenTofu"; "Redis or Valkey"
- **Tooling refresh**: Node 24/22 and Postgres 18 in examples; `npm ci --omit=dev`; Supavisor; Cloudflare TCP/Hyperdrive and Vercel Fluid Compute caveats; PlanetScale/Railway/AWS free-tier descriptions; Cloud Run functions; BullMQ; Microsoft Agent Framework replaces AutoGen; current agent SDKs listed; Outlook.com sender requirements; Gmail 0.1% spam target
- **Model references**: dated model IDs replaced with tier language plus one "example only" ID; fallback providers must be under the same DPA/BAA and residency constraints
- **Supply chain**: current incident examples (xz-utils, polyfill.io, tj-actions/changed-files, Shai-Hulud), npm trusted publishing, install cooldowns, `--ignore-scripts`, workflow `permissions:`
- **Rules layer compressed ~17%** (37.6K → 31.2K tokens across `rules/*.md`) by moving rationale, RFC lists, and regulatory timelines into the guides (notably a new "Regulatory Timelines (checked August 2026)" section in `guides/infrastructure/regulated-deployment.md` and "WCAG 2.2 Criteria Behind the Rules" in `guides/accessibility/accessibility-basics.md`); every rule line is preserved
- **Release procedure and local checks** documented in `CONTRIBUTING.md`; releases are tagged `vX.Y.Z` and ship a pre-built `vibe-architecture.zip`; README gains a "Coming from 1.4.0 or earlier" migration section
- **Deduplication**: single canonical homes for sessions-vs-JWT and token storage (`state-management.md`), prompt injection (`llm-security.md` LLM01), LLM-as-judge tips, budget alerts, retry/circuit-breaker config (`resilience-patterns.md`), idempotency (`concurrency.md`), alerting (`monitoring.md`), connection pooling (`database-performance.md`), incident lifecycle (`incident-response.md`); `regulated-deployment.md` no longer restates `rules/compliance.md`; the "confirm what's active" paragraph lives in `ARCHITECT.md`
- `ARCHITECTURAL_FRAMEWORK_OUTLINE.md` moved to `docs/history/` (it described a layout that never shipped and was the largest file at the repo root)
- README install guidance: copy-and-gitignore is the default, submodule the alternative (do not gitignore a submodule); Option B prompt uses the raw `BOOTSTRAP.md` URL; token-usage table re-measured; "What's Covered" lists every guide topic
- `BOOTSTRAP.md` and `CodeGuardian/gpt-instructions.md` condensed rules updated for 1.4.0 items that were missing (restart-safe migrations, loud skipped tests, exit codes, lock hierarchies, metadata-plane privacy) and for 1.5.0; GPT knowledge-file list now includes `rules/mobile.md`
- Intake: platform and downtime-impact questions asked everywhere the profile records them; Q0 wording unified; question list-order and duplicate step numbers fixed; AI SDK list refreshed

### Fixed

- `LICENSE`: copyright holder name and year corrected
- `guides/api/api-security.md`: same-origin policy explanation (SOP blocks reading responses, not sending them; CORS does not prevent CSRF); the real CORS bug is a reflected `Origin` with credentials, not `*` with credentials (also in `rules/security.md`, `rules/api.md`, `appendices/anti-patterns.md`)
- `guides/security/authentication.md`: in-memory JS tokens are not "safe from XSS"
- `guides/api/api-versioning.md`: `Sunset` takes an HTTP-date; `Deprecation` is RFC 9745 (`@unix-timestamp`)
- `guides/api/payments.md`: grant entitlement only when `payment_status == "paid"` or on `checkout.session.async_payment_succeeded`; PCI DSS 4.0.1 and SAQ A script-integrity requirements named
- `guides/infrastructure/containers.md`: multi-stage build no longer ships devDependencies
- `guides/performance/search-architecture.md`: `tsvector` column is now a generated column (the previous example never populated it)
- `guides/performance/database-performance.md`: Postgres syntax for the year example; `= ANY($1)` for large IN lists
- `guides/system-design/real-time-patterns.md`: cookies do work on the WebSocket handshake; the actual risk is cross-site WebSocket hijacking (validate `Origin`); `?token=` in URLs lands in logs; the six-connection limit is HTTP/1.1 only
- `guides/multi-agent/llm-architecture.md`: cost arithmetic; "log everything" contradiction with the observability rules; duplicate table rows
- `guides/multi-agent/testing-ai-systems.md`: tool-call checks are deterministic, tool-call decisions are not
- `guides/infrastructure/regulated-deployment.md`: Supabase BAA is Team plan and above; Render, Vercel, and Fly.io do offer BAAs on higher plans
- `rules/compliance.md`: HIPAA six-year rule applies to documentation, not audit logs; breach-notification thresholds; CRA timeline made concrete
- `rules/mobile.md`: AndroidX `EncryptedSharedPreferences` is deprecated; Sign in with Apple guideline 4.8 wording
- `guides/data/data-integrity.md`: soft delete does not satisfy GDPR/CCPA erasure (matches the rules)
- `appendices/glossary.md`: corrupted "Horizontal scaling"/"HSTS" and "Integration test"/"Jitter" entries repaired; alphabetical order restored
- `appendices/further-reading.md`: six Well-Architected pillars; Signal SPQR/Triple Ratchet; FIPS 205 and HQC; HTTPS link
- `examples/sample-PROJECT_PROFILE.md`: privacy overlay is on (it stores other people's names and emails)
- `intake/tier-definitions.md`: ordinary EU personal data no longer listed as Regulated; Shared tier no longer told it needn't worry about rate limiting

## [1.4.0] - 2026-07-29

Field-lessons release: distills recurring defect classes and verification practices from a year of adversarial reviews of production systems — including peer-to-peer and end-to-end-encrypted architectures — into rules, guides, and anti-patterns.

### Added

- **Fail-closed guards** (`rules/security.md` Authorization) — an errored authorization/validation check returns "denied," never "allowed"; matching **Fail-Open Guard** anti-pattern with code example
- **Device/session-scoped authorization** (`rules/security.md`) — client-supplied IDs (device, session, workspace) must be verified as belonging to the authenticated principal; the multi-device sibling of IDOR and a real account-takeover class in recovery flows
- **Self-attested data rules** (`rules/security.md` Input Validation) — never verify a signature against a key that arrived with the payload; validate untrusted input before it reaches a path, allocation, or decoder; matching **Trusting Self-Attested Data** anti-pattern
- **Cryptography section** (`rules/security.md`) and new **`guides/security/cryptography.md`** — established E2EE protocol patterns over invented ones, **hybrid post-quantum key agreement (X25519 + ML-KEM-768)** against harvest-now-decrypt-later, security-argument comments, anti-replay persistence, context binding, cryptographic deletion, out-of-band verification, and a practical note on formal verification (ProVerif/CryptoVerif)
- **Adversarial review method** — new **`guides/testing/adversarial-review.md`** (review by failure class, verify findings before believing them, close every finding or close it in writing, field-verify on devices) plus a "Reviewing an AI-Built Codebase" section in `rules/testing.md`; positioned as the solo developer's substitute for PR review
- **Assurance register template** (`appendices/assurance-register-template.md`) — the found/closed evidence table auditors and buyers actually ask for
- **Local-first & peer-to-peer guide** (`guides/system-design/local-first-and-p2p.md`) — key-loss recovery before launch, ciphertext backups, cryptographic deletion, multi-device as its own authorization plane, mobile-as-server realities, sync-conflict design
- **Metadata-plane privacy** (`rules/privacy.md` "If You Claim Privacy, Audit the Metadata") — operator threat model for privacy-marketed products, push payloads as third-party sharing, delete-don't-deprecate transition paths; companion "The Operator in the Mirror" section in `guides/security/threat-modeling.md`
- **Native mobile accessibility** (`rules/accessibility.md`) — Flutter/SwiftUI/Compose/React Native rules: accessible names, no bare gesture handlers, announced errors, computed contrast in both themes, 200% font-scale survival, 44pt/48dp targets, no unbounded animation
- **OWASP MASVS v2 mapping** (`appendices/standards-mapping.md` new section; baseline note in `rules/mobile.md`) — the mobile analog of ASVS, verified with MASTG
- **Push notification rules** (`rules/mobile.md`) — payloads transit APNs/FCM: opaque wake signals, content fetched on-device; push is best-effort
- **Restart-safe migrations** (`rules/data.md`) — startup-run migrations crash-loop production when they fail; guard re-run DDL, add a migrate-twice test, take an advisory lock for multi-instance startup
- **Silently-skipped tests** (`rules/testing.md`) — suites that skip without infrastructure read as green; make skips loud and confirm the database-backed tier actually ran
- **Toolchain and CI hygiene** (`rules/universal.md`) — lint/format gates as blocking; self-assessable vs. certification-grade standards distinction; **verify exit codes, not pipes** (with a matching anti-pattern); commit both sides of code generation with a CI drift check
- **Lock hierarchies** (`rules/reliability.md` Concurrency) — define one acquisition order across lock domains or never nest; matching **Lock-Order Inversion** anti-pattern
- **Localization working rules** (`guides/operations/internationalization.md`) — externalize user-visible strings (including accessibility labels) from day one; never extract log/developer strings; role-based key naming; machine-draft + native-review workflow

### Changed

- `BOOTSTRAP.md` condensed rules updated with fail-closed guards, device-scoped authorization, self-attested data, E2EE/post-quantum pointer, adversarial review at Business tier, and mobile push-payload + accessibility lines
- README coverage listing expanded (cryptography/E2EE/post-quantum, adversarial review, local-first/P2P, MASVS)

## [1.3.0] - 2026-07-16

Gap-analysis release: closes coverage gaps against OWASP Top 10 / ASVS / LLM Top 10 (2025), NIST SSDF, SLSA, CIS Controls, GDPR, the EU AI Act, and the EU Cyber Resilience Act.

### Added

- **SSRF rules** (`rules/security.md` Server-Side Requests) with attack explainer in `guides/security/input-validation.md` and an agent cross-reference in `rules/multi-agent.md`
- **MFA requirements** — mandatory for admin accounts at Shared tier and above; second-factor, recovery-code, and support-bypass guidance in `guides/security/authentication.md`
- **OAuth/OIDC flow rules** — authorization code flow with PKCE only, token validation, exact-match redirect URIs, `state` parameter
- **Mass assignment rules** (`rules/security.md`) and anti-pattern example (`appendices/anti-patterns.md`)
- **SAST requirements** (`rules/universal.md` Code Scanning) — CodeQL/Semgrep in CI, merge blockers at Public tier and above; setup guidance in `guides/security/supply-chain.md`
- **RTO/RPO disaster-recovery objectives** (`rules/reliability.md` Disaster Recovery)
- **GDPR lawful bases and DPIA guidance** (`rules/privacy.md` Lawful Basis section)
- **EU AI Act section** (`rules/compliance.md`) — transparency obligations, prohibited practices, provider vs. deployer, high-risk escalation
- **EU Cyber Resilience Act paragraph** (`rules/compliance.md`)
- **SBOM, artifact provenance, and SLSA** guidance (`guides/security/supply-chain.md`)
- **Agent execution isolation rules and the "lethal trifecta"** (`rules/multi-agent.md`, `guides/multi-agent/mcp-tool-patterns.md`, `guides/multi-agent/llm-security.md`)
- **OpenTelemetry as the Business-tier instrumentation standard** (`rules/observability.md`, `guides/observability/monitoring.md`)
- **IaC scanning rules** (`rules/infrastructure.md`) — Checkov/tfsec/Trivy in CI
- **Branch protection and PR review rules** (`rules/universal.md` Version Control)
- **Modern security headers** — `Referrer-Policy`, `Permissions-Policy`, `__Host-` cookie prefix, Subresource Integrity (`rules/security.md`)
- **Load testing requirement** at Business tier (`rules/testing.md`, `checklists/production-readiness.md`)
- **Field-level envelope encryption guidance** at Business tier (`rules/data.md`)
- **Standards traceability appendix** (`appendices/standards-mapping.md`) mapping rules to OWASP Top 10, ASVS v5, OWASP LLM Top 10, and NIST SSDF
- **Keyless CI/CD deploys** — OIDC federation preferred over long-lived cloud keys (`rules/infrastructure.md`, `guides/security/supply-chain.md`)

### Changed

- `rules/compliance.md` applicability widened: the EU AI Act section applies at Public tier and above whenever EU users interact with an AI feature (`rules/_index.md` and the skill manifest updated); everyday GDPR/CCPA obligations below Regulated tier live in the `rules/privacy.md` overlay
- Checklists (`before-you-deploy.md`, `production-readiness.md`) gained SAST, IaC scanning, and load-testing line items
- README token estimates updated for grown rules files; added an "Updating From a Previous Version" section
- `BOOTSTRAP.md` refreshed with condensed v1.3.0 rules; `scripts/sync.sh` now fails when the ARCHITECT.md and BOOTSTRAP.md version stamps drift

## [1.2.0] - 2026-07-06

### Added

- **Privacy overlay** (`rules/privacy.md`) — data-subject-rights rules (export, deletion, consent, retention) that load whenever the app stores personal data about other people or has EU/UK/California users, independent of tier. Fixes GDPR/CCPA being reachable only at Regulated tier.
- **Payments guide** (`guides/api/payments.md`) — webhook signature verification, granting access on the verified webhook (not the client redirect), idempotency, and PCI scope reduction. Matching rules added to `rules/api.md`.
- **Email deliverability guide** (`guides/operations/email-deliverability.md`) — SPF/DKIM/DMARC, transactional providers, and the 2024 Gmail/Yahoo bulk-sender requirements.
- **Serverless & edge guide** (`guides/infrastructure/serverless-and-edge.md`) — translates long-server reliability advice (graceful shutdown, two instances, connection pooling, in-memory rate limiting) to serverless/edge realities.
- **CSRF and abuse/bot controls** in `rules/security.md`; **passkeys/WebAuthn, magic links, and OAuth pitfalls** in `guides/security/authentication.md`; **dual-secret rotation** in `guides/security/secrets-management.md`.
- **App Store review** guidance in `guides/security/mobile-security.md` and **background jobs for solo/serverless** in `guides/system-design/async-patterns.md`.
- Biometric and children's-data tier triggers, and a user-region question, in the intake.

### Changed

- **OWASP LLM Top 10 updated to the 2025 list** (`guides/multi-agent/llm-security.md`) — adds System Prompt Leakage and Vector/Embedding Weaknesses, reframes Overreliance→Misinformation and Model DoS→Unbounded Consumption.
- `scripts/sync.sh` now also generates the Cursor `SKILL.md` and the derived integration files (`CLAUDE.md`, Android `AGENTS.md`, Cursor `.mdc`) from their canonical sources — closing the silent-drift gap. CI `--check` covers all of them.
- **BOOTSTRAP.md now applies the data-driven tier upgrades** (health→Regulated, payments→Business, etc.) it previously dropped, so the condensed path no longer under-tiers sensitive projects.
- `intake/tier-definitions.md` realigned with the rules' actual gating: testing at Shared, accessibility at Public, monitoring and deployment at Business (were mislabeled Public).
- Reconciled the forward-only vs. down-migration guidance and the soft-delete vs. real-deletion tension across `rules/data.md`, `rules/universal.md`, and the privacy overlay.
- Solo-operator alerting guidance in `rules/observability.md`; DPA/BAA rule for sending personal data to model providers in `rules/multi-agent.md`.
- README: softened the "prevents everything automatically" claim, added an Option B URL-fetch caveat, corrected the guide count, and expanded coverage/structure listings.

### Fixed

- GDPR/CCPA data-subject rights were unreachable through the intake (only health data routed to Regulated).
- `SKILL.md` and the integration entry-point files could drift silently — they were outside sync/CI coverage.

## [1.1.0] - 2026-06-13

### Added

- **Framework version** stamp in `ARCHITECT.md`
- **Cursor integration** via `integrations/cursor/vibeArchitecture.mdc` (modern `.cursor/rules/` format)
- **CursorSkill/** installable skill package (mirrors Claude Skill for Cursor IDE)
- **Mobile rules** (`rules/mobile.md`) and guide (`guides/security/mobile-security.md`)
- **Supply chain security** guide (`guides/security/supply-chain.md`) and expanded universal dependency rules
- **LLM security** guide mapping OWASP LLM Top 10 (`guides/multi-agent/llm-security.md`)
- **MCP / tool-use patterns** guide (`guides/multi-agent/mcp-tool-patterns.md`)
- **`scripts/sync.sh`** to keep skill references in sync with `rules/`
- **GitHub Actions** for sync validation and markdown link checking
- **`CHANGELOG.md`** for framework versioning

### Changed

- Renamed `PROJECT_PROFILE.md` → `PROJECT_PROFILE.template.md` (generated profiles still save as `PROJECT_PROFILE.md` in project roots)
- Updated all integration templates with production-readiness and incident checklists
- Integration templates (`CLAUDE.md`, `AGENTS.md`, Android Studio) now use `@./vibeArchitecture/ARCHITECT.md` import pattern
- Refreshed `BOOTSTRAP.md` with AI usage, experience level, and vibe-coding cost guidance
- Claude Skill and Cursor Skill now include `system-design.md` and conditional mobile rules
- Updated README and `integrations/README.md` with Cursor rules and Cursor Skill install steps
- Strengthened historical-only banner on `ARCHITECTURAL_FRAMEWORK_OUTLINE.md`
- CONTRIBUTING.md documents sync workflow for maintainers

### Fixed

- Claude Skill was missing `system-design.md` in `references/` (drift from main `rules/`)

## [1.0.0] - 2025

Initial public release: tiered rules, guides, intake questionnaire, checklists, IDE integrations, and Claude Skill.
