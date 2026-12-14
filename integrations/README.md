# Integration Templates

These are ready-to-use configuration files that tell your AI coding agent to use vibeArchitecture. Copy the one that matches your tool into your **project root** (the top-level directory of your project, alongside the `vibeArchitecture/` folder).

## Setup

Most tools now read a project-root `AGENTS.md`, so that one file covers nearly everything. The other templates exist for tools that want their own file name. Tool behaviour changes often; where a note below is about another vendor's product, check that product's docs if something doesn't match.

### Claude Code

Copy `CLAUDE.md` to your project root:

```bash
cp vibeArchitecture/integrations/CLAUDE.md ./CLAUDE.md
```

Claude Code reads `CLAUDE.md` at the start of every session. The template uses `@./vibeArchitecture/ARCHITECT.md` to inline the framework entry point in tools that support imports; other tools fall back to the plain first line of the file.

Recent Claude Code versions also read `AGENTS.md` when the project has no `CLAUDE.md`, so a team that already has an `AGENTS.md` can use that alone. If both files exist, Claude Code reads `CLAUDE.md` and ignores `AGENTS.md` — keep the vibeArchitecture instructions in whichever one it will read.

**Skill instead of (or as well as) a file:** see the main README, Option A. The plugin install is two commands and updates through the plugin manager.

**Upgrading from 1.4.0 or earlier?** Every template now opens with the plain line "Read `vibeArchitecture/ARCHITECT.md` before writing any code…" so tools that don't expand `@` imports still find the framework. Re-copy your integration file once; anything you added below the `<!-- Add project-specific instructions below this line -->` marker can be pasted back.

### Cursor

Cursor (also known as Grok Build; the `.cursor/` paths here still apply) reads a project-root `AGENTS.md` natively, so the `AGENTS.md` instructions below work as-is. If you prefer a Cursor-specific rule, copy the rule file into `.cursor/rules/`:

```bash
mkdir -p .cursor/rules
cp vibeArchitecture/integrations/cursor/vibeArchitecture.mdc .cursor/rules/
```

The rule uses `alwaysApply: true`. Cursor does not inline the `@./…` line inside a rule; the plain first line covers it.

**Cursor Skill (optional):** install `CursorSkill/vibe-architecture/` to `~/.cursor/skills/vibe-architecture/` (or `.cursor/skills/vibe-architecture/` for one project) for skill-based activation without per-project setup. Cursor also reads `.claude/` skills and hooks, so if the Claude skill is already installed under `.claude/skills/`, don't add the Cursor copy as well — two copies compete. The skill was named `vibeArchitecture` before 1.5.0; remove that older folder if it's still present.

The legacy `.cursorrules` file is no longer shipped: current Cursor documentation doesn't mention it. If your project still has one, replace it with `AGENTS.md` or the rule file above.

### GitHub Copilot

Copy `AGENTS.md` to your project root:

```bash
cp vibeArchitecture/integrations/AGENTS.md ./AGENTS.md
```

Copilot's coding agent, Copilot CLI, and Copilot in VS Code read `AGENTS.md`. Copilot Chat in other IDEs (Visual Studio, JetBrains, Xcode, Eclipse) reads only `.github/copilot-instructions.md`, so add that copy if anyone on the project uses one of them:

```bash
mkdir -p .github && cp vibeArchitecture/integrations/AGENTS.md .github/copilot-instructions.md
```

### Codex, Devin Desktop, Antigravity, Cline, Kiro, Amp, Junie, Zed, and other AGENTS.md-aware tools

Any tool that reads a project-root `AGENTS.md` works with the same file:

```bash
cp vibeArchitecture/integrations/AGENTS.md ./AGENTS.md
```

- **Devin Desktop** is the new name for Windsurf. It still reads a root `AGENTS.md`; its own rules folder is for rule files in its format, not for this file.
- **Antigravity** is Google's successor to Gemini CLI for many accounts and reads `AGENTS.md` (and `GEMINI.md`) natively.
- **Zed** reads the first instructions file it finds, checking a few other names before `AGENTS.md`. If the project also has a `.rules` or `.github/copilot-instructions.md`, put the vibeArchitecture line there too.

### Gemini CLI

Gemini CLI reads `GEMINI.md` from the project root:

```bash
cp vibeArchitecture/integrations/CLAUDE.md ./GEMINI.md
```

### Android Studio (AI provider with `AGENTS.md` support)

Recent Android Studio versions support AI providers beyond Gemini, including Anthropic Claude, and read a project-root `AGENTS.md`.

1. Open **Settings > Tools > AI**
2. Select your AI provider and enter its API key
3. Copy the integration file to your **project root**:

```bash
cp vibeArchitecture/integrations/android-studio/AGENTS.md ./AGENTS.md
```

If you already have an `AGENTS.md` in your project root, merge the content rather than overwriting it.

**Note:** Android Studio also has a Rules feature under Settings > Tools > AI > Prompt Library. The `AGENTS.md` file is preferred because it's checked into version control and shared with your team; Rules are stored locally in the IDE.

Then start with: *"Let's get started on a new project. I'm building an Android app with Kotlin."*

### Xcode (coding agents)

Xcode's coding agents read `AGENTS.md` or `CLAUDE.md` automatically.

1. Open **Xcode > Settings > Intelligence**
2. Under **Agents**, click **Get** next to the agent you want (for example Claude Agent), then install it and sign in
3. Copy the integration file to your project root:

```bash
cp vibeArchitecture/integrations/CLAUDE.md ./CLAUDE.md
```

Then start with: *"Let's get started on a new project. I'm building an iOS app with Swift."*

### About `@` imports

The `@./vibeArchitecture/ARCHITECT.md` line inlines the entry point in tools that support imports. Several do and several don't, and the list keeps changing, which is why every template starts with a plain sentence that says the same thing. You never need to know which kind of tool you have.

### Installing the skill for other tools

Tools that follow the Agent Skills convention look for skills in a shared folder. Copy `ClaudeSkill/vibe-architecture/` to `.agents/skills/vibe-architecture/` in your project (or `~/.agents/skills/` for all projects). Claude Code uses `.claude/skills/` instead. Support varies by tool and version.

### Other AI Tools

If your tool uses a different configuration file, the content is the same — adapt the instructions from any of the templates above. The key instruction is: **read `vibeArchitecture/ARCHITECT.md` before writing any code and follow its instructions.**

## What These Templates Do

Each template tells the AI agent to:

1. Add `vibeArchitecture/` to the project's `.gitignore` (first-time setup — skipped when the framework is a git submodule)
2. Read `vibeArchitecture/ARCHITECT.md` at the start of every session
3. Run the intake questionnaire if the project profile hasn't been completed
4. Save `PROJECT_PROFILE.md` to the **project root** (not inside `vibeArchitecture/`)
5. Load and enforce the appropriate rules based on the project's tier
6. Communicate in plain language with the user
7. Consult the detailed guides when deeper explanation is needed
8. Surface checklists at milestones: before-you-build, before-you-deploy, production-readiness (Business/Regulated), and something-broke (incidents)
9. Install and run the automated checks (`.va/check`), with the user's agreement, and treat a task as done only when they pass

The templates are intentionally short. All the logic lives in `ARCHITECT.md` and the framework modules — the integration file just points the AI there.

## Why vibeArchitecture Is Gitignored

The framework is a development tool, not part of your project's source code. When you copy the folder in (the default install), adding `vibeArchitecture/` to `.gitignore` means:

- Your project's repository stays clean — no framework files mixed in
- Updates to the framework don't create noise in your project's git history
- The framework can be updated independently (replace the folder)

The cost: anyone else who clones your project (a teammate, CI, a cloud agent) doesn't get the folder, while `AGENTS.md` / `CLAUDE.md` still point at it. For shared projects, use a submodule pinned to a release tag, or have each person copy the same release in.

If you installed it as a git submodule instead, don't gitignore it — the submodule pointer is what your repository tracks, and you move to a new release by checking out its tag inside the submodule (see `UPGRADING.md`).

Your `PROJECT_PROFILE.md` is saved at the project root (outside `vibeArchitecture/`) so it IS committed to your project's repository — it's project-specific data that the AI needs on every session.

## Customizing

You can add project-specific instructions below the vibeArchitecture section in any of these files. For example:

```markdown
# Project Architecture

[vibeArchitecture instructions — keep these]

# Project-Specific Instructions

- This project uses Next.js 14 with the App Router
- We use Tailwind CSS for styling
- Database is PostgreSQL via Prisma ORM
- Authentication is handled by Clerk
```

Keep the vibeArchitecture instructions at the top so the AI reads them first.
