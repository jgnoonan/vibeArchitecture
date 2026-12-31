# vibeArchitecture

**Your AI writes the code. This makes sure it doesn't fall apart.**

AI coding tools build fast. But they don't think about security, data protection, or what happens when real users show up. That's how you end up with API keys anyone can steal, passwords stored in plain text, and apps that break the moment two people use them at the same time.

vibeArchitecture is two things:

- **Rules your AI reads before it writes code.** It asks what you're building, then applies the security, data, and reliability practices that fit: light for a personal project, strict for an app that takes payments.
- **Checks that don't rely on the AI remembering.** Once you turn them on, a secret scan, a dependency audit, and 80+ code patterns run on every commit, on push, and in CI. Hooks for Claude Code and Cursor block the usual ways of switching the checks off to get to green.

You don't have to be an engineer to use it; your AI does the work. If you are one, see [Under the Hood](#under-the-hood).

---

## The Difference

**The prompt:** *"Build me a login API for my recipe sharing app. Users sign up with email and password."*

**Without vibeArchitecture**, the code looks fine and works:

```javascript
router.post('/login', async (req, res) => {
  const { email, password } = req.body;
  const user = await db.query(
    `SELECT * FROM users WHERE email = '${email}' AND password = '${password}'`
  );
  if (user.rows.length) {
    res.json({ token: jwt.sign({ id: user.rows[0].id }, 'my-secret-key-123') });
  } else {
    res.status(401).json({ error: 'Invalid credentials' });
  }
});
```

It also has SQL built from user input, passwords stored in plain text, and a signing secret sitting in the source code.

**With vibeArchitecture**, the AI asks who will use the app first, then follows its rules for that level:

- It uses an established authentication library instead of writing login by hand
- Passwords are hashed with a memory-hard function, and the secret comes from the environment
- Login and signup are rate limited, and sessions live in `httpOnly` cookies
- If one of the patterns above reaches a commit anyway, the automated checks (when installed) flag it

This is a condensed illustration. The full version, with the code on both sides, is in [examples/before-and-after.md](examples/before-and-after.md).

---

## Try It in One Minute

Nothing to install. Copy this into Claude, Cursor, Copilot, Codex, or any other AI coding tool:

> **Read https://raw.githubusercontent.com/jgnoonan/vibeArchitecture/v1.7.0/BOOTSTRAP.md and follow its instructions before we start building. Ask me the intake questions first.**

Your AI asks a few questions about what you're building (about five minutes), then builds with the right guardrails. To keep it on in every project, or to add the automated checks, see [Get Started](#get-started).

> **Note:** this relies on your AI tool being able to fetch a URL. If it says it can't open the link, use [Option C](#option-c-full-setup): download the framework into your project and point the AI at the local `BOOTSTRAP.md` or `ARCHITECT.md` instead.

---

## See It In Action

New here? These three files show exactly what changes after vibeArchitecture is active:

| | |
|--|--|
| **[5-minute walkthrough](examples/first-success-walkthrough.md)** | Prompt → intake questions → profile → first feature |
| **[Sample PROJECT_PROFILE.md](examples/sample-PROJECT_PROFILE.md)** | What the AI generates after intake (Recipe Box, Shared tier) |
| **[Before / after code](examples/before-and-after.md)** | Same login API request — with and without guardrails |

No install needed to read them. To try it yourself, paste the [prompt above](#try-it-in-one-minute) into any AI coding tool.

---

## What It Actually Does

**1. Asks your AI the right questions first.**
Before writing a single line of code, your AI asks what you're building, who will use it, and what data is involved. A personal project gets light guidance. An app handling payments gets serious guardrails.

**2. Enforces best practices automatically.**
Your AI follows rules that experienced engineers learned the hard way — proper security, input validation, error handling, database design, and deployment practices. You don't need to know what these are. The AI just does them.

**3. Catches problems before they matter.**
Missing input validation? The AI won't skip it. Hardcoded API keys? The AI will use environment variables instead. No error handling? The AI adds it. The same mistakes that take down real apps are prevented before they start.

**4. Checks what actually gets committed.**
Rules in a conversation can be forgotten. Automated checks run every time code is committed and pushed, and again in CI: leaked keys, vulnerable packages, and 80+ code patterns that break vibeArchitecture's rules (SQL built from user input, tokens in localStorage, passwords hashed with SHA-256, money stored as floats), mostly for JavaScript/TypeScript and Python. Agent hooks for Claude Code and Cursor block the usual ways of switching the checks off to get to green, and once CI is a required check, nobody can merge around them.

---

## What Happens Without It

These are real patterns in AI-generated code:

- **API keys in the source code** — visible to anyone who inspects the page or reads the repository
- **No input validation** — a single malicious form submission can delete your database
- **Passwords stored in plain text** — one data breach and every user's password is exposed
- **No error handling** — one failed API call crashes the entire app
- **No rate limiting** — a bot hits your API 10,000 times per minute and you get a $2,000 cloud bill

vibeArchitecture is built to stop these before they ship. It steers the AI as it writes the code, and the optional checks catch what slips through. Neither is a guarantee, so reviewing what the AI produces still matters.

---

## Five Levels of Guidance

Not every project needs the same rigor. The intake conversation determines the right level:

| Level | Who's Using It | Example | What's Enforced |
|-------|---------------|---------|-----------------|
| **Personal** | Just you | A todo app, a personal dashboard | Basic hygiene |
| **Shared** | People you know | A family app, a team tool | + Security, data protection, testing |
| **Public** | Anyone online | A blog, a community forum | + API design, accessibility |
| **Business** | Paying customers | A SaaS product, an e-commerce store | + Reliability, infrastructure, monitoring, performance (system design when you're an experienced developer or the codebase is already complex) |
| **Regulated** | Legal requirements | Healthcare, finance | + Compliance, audit logging |

Each level builds on the one below it.

**Plus a privacy overlay.** Independent of tier, if your app stores personal data about other people — or any of your users are in the EU, UK, or California — the AI also applies data-subject-rights rules (data export, deletion on request, consent). GDPR and CCPA are triggered by *who your users are*, not by how big the app is, so even a small Public app gets these.

---

## Get Started

Three ways to use it. Pick the row that sounds like you. Each path ends the same way: your AI asks a few questions about what you're building (about five minutes), then builds with the right guardrails.

| If you... | Use |
|---|---|
| Use Claude or Cursor and want it to "just work" in every project | **[Option A](#option-a-install-the-skill)** — install the skill |
| Want to try it once, in any AI tool, with nothing to install | **[Option B](#option-b-paste-one-prompt-any-ai-tool)** — paste one prompt |
| Want the guides, checklists, and automated checks in your project | **[Option C](#option-c-full-setup)** — full setup |

Not sure? Start with Option B. New to Git and GitHub? There's a short primer at the bottom of this page.

Throughout this README, **project root** means the top-level folder of your app — the one that holds your `package.json`, `pyproject.toml`, `.git/`, or equivalent.

### Option A: Install the skill

A skill is a small package your AI loads by itself whenever you start building. No prompt to paste and nothing to copy into each project.

**Claude Code** — install it as a plugin, so updates arrive with `claude plugin update`:

```bash
claude plugin marketplace add jgnoonan/vibeArchitecture
claude plugin install vibe-architecture@vibe-architecture
```

**Claude.ai (browser or desktop app)** — download `vibe-architecture.zip` from the [latest release](https://github.com/jgnoonan/vibeArchitecture/releases/latest), then upload it where Claude.ai manages skills (**Plugins > Add > Upload plugin**; on older layouts, **Customize > Skills**). The menu has moved more than once, so follow [Anthropic's current instructions](https://support.claude.com/en/articles/12512180-use-skills-in-claude) if yours looks different.

<details>
<summary><strong>Cursor, other tools, and manual install</strong></summary>

- **Cursor** (also known as Grok Build; the `.cursor/` paths below still apply): copy `CursorSkill/vibe-architecture/` to `~/.cursor/skills/vibe-architecture/` (all projects) or `.cursor/skills/vibe-architecture/` (one project). Cursor also reads `.claude/` skills and hooks, so install the skill in one place, not both.
- **Claude Code without the plugin:** copy `ClaudeSkill/vibe-architecture/` to `.claude/skills/vibe-architecture/` (one project) or `~/.claude/skills/vibe-architecture/` (all projects).
- **Other skill-aware tools** (Codex, Copilot, Gemini CLI, and others that follow the Agent Skills convention): copy `ClaudeSkill/vibe-architecture/` to `.agents/skills/vibe-architecture/` in your project. Support varies by tool and version; check its docs.
- **One copy only.** A skill enabled in Claude.ai can sync into Claude Code, and a second copy under `~/.claude/skills/` then competes with it.
- **Building the ZIP yourself:** zip the `vibe-architecture/` folder inside `ClaudeSkill/` so `SKILL.md` sits at `vibe-architecture/SKILL.md` in the archive.

**Keeping your profile between chats:** in Claude Code and Cursor, `PROJECT_PROFILE.md` is a real file in your project. A Claude.ai chat doesn't see files from a previous chat — keep the profile in a Claude Project (as project knowledge) or in your repository, and attach it when you start a new chat.

</details>

The skill carries the rules and the intake. For the detailed guides, the checklists, and the automated checks, add Option C as well.

### Option B: Paste one prompt (any AI tool)

This is the prompt under [Try It in One Minute](#try-it-in-one-minute) at the top of this page. The link in it points at a tagged release, so what your AI reads doesn't change underneath you; see [UPGRADING.md](UPGRADING.md) when a new version comes out.

### Option C: Full setup

The complete framework in your project: detailed guides, checklists, tool-specific integration files, and the automated checks.

<details>
<summary><strong>Click to expand full setup instructions</strong></summary>

#### Step 1: Get vibeArchitecture

**Recommended — copy a release in and gitignore it:**

1. Open the [latest release](https://github.com/jgnoonan/vibeArchitecture/releases/latest) and download **Source code (zip)**
2. Unzip and copy the folder into your project root as `vibeArchitecture/`
3. Add a `vibeArchitecture/` line to your project's `.gitignore` (the AI does this for you on the first session)

The framework is a development tool, not part of your app, so it stays out of your repository. That also means a teammate, a fresh clone, or a cloud agent won't have it: each needs its own copy, or use the submodule below.

**Alternative — git submodule (for teams, CI, and cloud agents; pins the version in the repo):**

```bash
git submodule add https://github.com/jgnoonan/vibeArchitecture.git vibeArchitecture
git -C vibeArchitecture checkout v1.7.0   # the release you want; then commit
```

With a submodule you do **not** gitignore `vibeArchitecture/` — the submodule pointer is what gets committed. Tell the AI it's a submodule so it skips the gitignore step.

#### Step 2: Set up your AI tool

Copy the integration file for your tool into your project root:

| Tool | Command |
|------|---------|
| **Claude Code**, VS Code (Claude extension), Xcode (Claude Agent) | `cp vibeArchitecture/integrations/CLAUDE.md ./CLAUDE.md` |
| **Cursor** | `cp vibeArchitecture/integrations/AGENTS.md ./AGENTS.md` — or `mkdir -p .cursor/rules && cp vibeArchitecture/integrations/cursor/vibeArchitecture.mdc .cursor/rules/` |
| **GitHub Copilot** | `cp vibeArchitecture/integrations/AGENTS.md ./AGENTS.md` — plus `.github/copilot-instructions.md` for Copilot Chat outside VS Code (see [integrations](integrations/README.md)) |
| **Codex, Devin Desktop (formerly Windsurf), Antigravity, Cline, Kiro, Amp, Junie, Zed** | `cp vibeArchitecture/integrations/AGENTS.md ./AGENTS.md` |
| **Gemini CLI** | `cp vibeArchitecture/integrations/CLAUDE.md ./GEMINI.md` |
| **Android Studio** | `cp vibeArchitecture/integrations/android-studio/AGENTS.md ./AGENTS.md` |
| **Other tools** | Tell the agent: "Read vibeArchitecture/ARCHITECT.md before we start" |

Every integration file starts with the same plain-text instruction ("read `vibeArchitecture/ARCHITECT.md` before writing any code"), so it works whether or not the tool expands `@` imports. Do **not** gitignore `CLAUDE.md`, `AGENTS.md`, or `PROJECT_PROFILE.md` — those belong to your project. Per-tool notes, including Xcode and Android Studio setup, are in [integrations/README.md](integrations/README.md).

Not sure how to run these commands? Ask your AI: *"Copy the vibeArchitecture integration file for [your tool] into the project root."*

#### Step 3: Start building

**New project:**
> *"Read vibeArchitecture/ARCHITECT.md and let's get started on a new project."*

**Existing project:**
> *"Read vibeArchitecture/ARCHITECT.md. This is an existing project — analyze the codebase and build a project profile."*

The AI handles everything from there.

#### Step 4: Turn on the automated checks

After intake, the AI offers to install vibeArchitecture's checks. They run when you commit, when you push, and in CI: a secret scan, a dependency audit, vibeArchitecture's own code rules, your linter and your tests.

> **What you need**
>
> - **A git repository** for your project (`git init` if you don't have one).
> - **bash and python3.** Both come with macOS and Linux. On Windows, use [WSL](https://learn.microsoft.com/windows/wsl/install); the installer and hooks are shell scripts and don't run in PowerShell or cmd.
> - **mise**, which installs the pinned scanners: `curl https://mise.run | sh`, or `brew install mise` on a Mac ([other ways](https://mise.jdx.dev/getting-started.html)).
>
> **What the code rules cover:** the pattern rules are mostly for JavaScript/TypeScript and Python, with a few for SQL, Dockerfiles, and Android (Kotlin/Java). In other languages you still get the secret scan, the dependency audit, your own linter and tests, but few vibeArchitecture-specific patterns.

To do it yourself:

```bash
vibeArchitecture/checks/install.sh   # reads your tier from PROJECT_PROFILE.md
mise install                         # installs the pinned scanners
.va/check doctor                     # confirms everything is wired up
```

See [checks/README.md](checks/README.md) for how it works and [guides/testing/automated-checks.md](guides/testing/automated-checks.md) for why.

</details>

### Updating

Releases are tagged (`v1.7.0`, `v1.6.0`, ...) and listed in [CHANGELOG.md](CHANGELOG.md). How to update each install option, and the one-time steps when coming from an older version, are in **[UPGRADING.md](UPGRADING.md)**.

---

## Under the Hood

vibeArchitecture is a set of Markdown files your AI agent reads, plus optional automated checks built on standard open-source scanners. No build step, no lock-in.

- **Rules layer** (about 50–155 lines per file): Compact rules loaded into the AI's context every session. Uses roughly 1 to 14% of a 200K context window depending on tier.
- **Guides layer** (50+ files): Detailed explanations loaded only when the AI or user needs deeper context. Never loaded preemptively.
- **Intake system**: Adaptive questionnaire that determines project tier and generates a `PROJECT_PROFILE.md`.
- **Integration files**: Drop-in `AGENTS.md` / `CLAUDE.md` configs for Claude Code, Cursor, Copilot, Codex, Gemini CLI, Xcode, Android Studio, and other tools that read them.
- **Checks layer** (`checks/`): one `.va/check` command run by git hooks, CI, and the AI, using gitleaks, osv-scanner, Semgrep (with vibeArchitecture's own rules), actionlint, and zizmor at pinned versions. `rules/verification.toml` records how every rule is verified: by a tool, a code pattern, a test, a runtime check, review, or attestation.

### Token Usage

Measured from file sizes (bytes ÷ 4) at release 1.7.0. The figures count the rule files a tier loads. They do not count `ARCHITECT.md` and `rules/_index.md`, which load in every session on top of these.

| Tier | Est. tokens | % of 200K window |
|------|-------------|-------------------|
| Personal | ~2,700 | ~1.3% |
| Shared | ~10,300 | ~5.2% |
| Public | ~14,300 | ~7.2% |
| Business | ~21,100 | ~10.6% |
| Regulated | ~28,800 | ~14.4% |

Conditional rule sets add to these when they apply: privacy overlay ~2,200, multi-agent ~2,300, mobile ~1,300, system-design ~1,800, compliance ~3,600. The checks (`checks/`, `rules/verification.toml`) run outside the AI's context and cost no tokens. Guides average ~2,900 tokens each and are loaded on demand; a typical session pulls one or two at most.

### What's Covered

Rules and guides exist for: security (including SSRF, CSRF, MFA, auth with passkeys/OAuth, fail-closed guards, device-scoped authorization, abuse/bot controls, threat modeling, secrets management, input validation, and client state management), cryptography and end-to-end encryption (including hybrid post-quantum key agreement against harvest-now-decrypt-later), data integrity, schema design and data lifecycle, data privacy (GDPR/CCPA data-subject rights, plus metadata-plane auditing for privacy-marketed products), testing (unit/integration strategy, testing AI systems, and adversarial review of AI-built codebases with an assurance register), API design and versioning, payment/webhook integration, accessibility (web and native mobile), reliability (failure modes, resilience patterns, high availability, concurrency, incident response), infrastructure (cloud fundamentals, containers, deployment, serverless/edge realities, regulated deployment), local-first and peer-to-peer architectures, real-time patterns, async patterns, observability (logging, monitoring), performance (caching, database performance, scaling, search architecture), system design and architecture styles, multi-agent/LLM systems (including the OWASP LLM Top 10 2026 and Agentic Top 10, MCP patterns, orchestration, agent observability, agent sandboxing, and agentic security — `guides/multi-agent/agentic-security.md`), mobile-native apps (including app-store review and push-payload privacy), day-2 operations (cost management, runbooks, email deliverability, internationalization), supply chain security (including SBOM and SAST), automated checks (secret scanning, dependency audit, vibeArchitecture Semgrep rules, git and agent hooks, CI templates, baselines, and a verification matrix for every rule), and compliance (GDPR, EU AI Act, EU Cyber Resilience Act, HIPAA, PCI-DSS, SOC 2). See `appendices/standards-mapping.md` for how the rules line up with OWASP (Top 10 2025, LLM 2026, Agentic 2026), ASVS 5, MASVS 2, NIST SSDF, NIST AI RMF, SLSA, and CIS Controls.

<details>
<summary><strong>File structure</strong></summary>

```
vibeArchitecture/
├── ARCHITECT.md                  # AI reads this first (version in file header)
├── BOOTSTRAP.md                  # Condensed one-file version
├── CHANGELOG.md                  # Framework version history
├── CONTRIBUTING.md               # How to contribute + the sync workflow
├── SECURITY.md                   # How to report a vulnerability
├── UPGRADING.md                  # How to update each install option
├── LICENSE                       # MIT
├── PROJECT_PROFILE.template.md   # Template for intake (saved as PROJECT_PROFILE.md in projects)
├── intake/                       # Adaptive intake questionnaire + tier definitions
├── rules/                        # Compact rules by tier (canonical source; includes privacy overlay)
│   └── verification.toml         #   How each rule is verified (tool, pattern, test, runtime, review, attest)
├── checks/                       # Automated checks: Semgrep rules, .va/check, hooks, CI templates, audit
├── guides/                       # Detailed explanations (on demand)
├── checklists/                   # Human-readable action items
├── appendices/                   # Anti-patterns, glossary, standards mapping, further reading,
│                                 #   ADR template, assurance register template
├── integrations/                 # Drop-in configs for AI tools
├── examples/                     # Walkthrough, sample profile, before/after
├── ClaudeSkill/vibe-architecture/  # Installable Claude Skill (Claude.ai + Claude Code)
├── CursorSkill/vibe-architecture/  # Installable Cursor Agent Skill (generated from ClaudeSkill)
├── .claude-plugin/               # Plugin marketplace manifest (installs the Claude Skill)
├── scripts/sync.sh               # Keeps skill packages + integration files in sync
├── scripts/test-semgrep-rules.py # Proves every Semgrep rule fires and stays quiet on its fixtures
├── scripts/verify-matrix.py      # Keeps rules/verification.toml in step with rules/*.md
├── docs/history/                 # Historical design notes (reference only)
└── .github/                      # CI (sync, markdownlint, links, rule tests, matrix, secrets, workflows), templates
```

</details>

<details>
<summary><strong>New to GitHub and Git?</strong></summary>

**GitHub** is a website where people store and share code — like Google Drive for code. **Git** is a tool on your computer that tracks changes to your files so you can undo mistakes.

**Do you need git to use vibeArchitecture?** No. Download the ZIP (Option C, Step 1), copy the folder in, and skip git entirely. (The automated checks in Step 4 do need git.)

**Should you use git for your project?** Yes, when you're ready. It protects you from losing work and is required for most hosting platforms. Ask your AI: *"Help me set up git for this project."*

**Setting up git yourself:**

1. Install git: Mac (`git --version` in Terminal — installs automatically), Windows ([git-scm.com](https://git-scm.com/download/win)), Linux (`sudo apt install git`)
2. Set your name: `git config --global user.name "Your Name"`
3. Set your email: `git config --global user.email "your@email.com"`
4. In your project folder: `git init && git add . && git commit -m "Initial commit"`

From there, your AI can handle git for you.

</details>

---

## Contributing

Contributions welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## Security

Found a vulnerability in the framework or its tooling? Please use coordinated disclosure — see [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)
