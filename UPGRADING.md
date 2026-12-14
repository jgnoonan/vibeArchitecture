# Upgrading vibeArchitecture

vibeArchitecture is versioned — [CHANGELOG.md](CHANGELOG.md) lists what changed in each release. Your installed copy shows its version at the top of `ARCHITECT.md` (or `BOOTSTRAP.md` / `SKILL.md`). Releases are tagged on GitHub (`v1.6.0`, `v1.7.0`, ...); the [Releases](https://github.com/jgnoonan/vibeArchitecture/releases) page lists them, and each carries a ready-made `vibe-architecture.zip` for the Claude Skill.

## How to update

How you update depends on how you installed (the options are described in the [README](README.md#get-started)):

| How you use it | How to update |
|---|---|
| **Skill, Claude Code plugin (Option A)** | `claude plugin update vibe-architecture@vibe-architecture` |
| **Skill, Claude.ai upload (Option A)** | Uploaded skills are snapshots. Download `vibe-architecture.zip` from the [latest release](https://github.com/jgnoonan/vibeArchitecture/releases/latest) and upload it in place of the old one. |
| **Skill, copied folder (Option A)** | Replace the folder (`.claude/skills/`, `~/.claude/skills/`, `.cursor/skills/`, `~/.cursor/skills/`, or `.agents/skills/`) with the one from the new release. |
| **Paste one prompt (Option B)** | The prompt names a release tag. Copy the current prompt from the README to move to the new version. |
| **Full setup, git submodule (Option C)** | `git -C vibeArchitecture fetch --tags && git -C vibeArchitecture checkout vX.Y.Z`, then commit the updated submodule pointer. |
| **Full setup, copied folder (Option C)** | Download the new release's source ZIP and replace your project's `vibeArchitecture/` folder. Your `PROJECT_PROFILE.md` lives in your project root, not inside the framework folder, so it's untouched. |

If you installed the automated checks, run `vibeArchitecture/checks/install.sh --update` after replacing the framework folder. It refreshes the rules and scripts under `.va/` and leaves your configuration alone.

Integration files (`CLAUDE.md`, `AGENTS.md`, `.cursor/rules/`) are thin pointers into the framework folder — you don't need to re-copy them unless the CHANGELOG says so.

After updating, ask your AI: *"vibeArchitecture was updated — read the CHANGELOG and tell me what's new for this project's tier."*

## Coming from 1.6.0 or earlier

- **Tier rules changed.** Card or bank details that reach your own servers and government-issued IDs now mean Regulated; hosted checkout does not change the tier; health data means Regulated unless it is only your own. If any of that describes your project, ask your AI to re-run the data question from the intake and update `PROJECT_PROFILE.md`.
- **Update the checks.** Run `vibeArchitecture/checks/install.sh --update` to pick up the fixed check command, agent guard and rules (it now keeps your tier). `mise.toml`, `.githooks/` and the CI workflow are yours and are not overwritten: copy the new tool versions from `vibeArchitecture/checks/templates/mise.toml` (the older `uv` and mise pins have security advisories), and replace `.githooks/pre-push` with the new template (or add `unset VA_BASE` near its top).
- **Passwords.** New projects require 15 characters when the password is the only factor. Existing apps: raise the minimum for new and changed passwords.
- **The ChatGPT GPT (Vibe Code Guardian) is retired.** Use the skill, the paste-one-prompt option, or the full setup instead.
- **The `.cursorrules` template is gone.** If your project still has a `.cursorrules` file from an earlier version, replace it with a project-root `AGENTS.md` or `.cursor/rules/vibeArchitecture.mdc` (README, Option C, Step 2) and delete it.

## Coming from 1.5.0? Turn on the checks

1.6.0 added automated checks (`checks/`). Nothing breaks if you skip them, but they're the part that catches what the AI misses. After replacing the framework folder, ask your AI: *"Install the vibeArchitecture checks for this project"* (or run `vibeArchitecture/checks/install.sh`).

## Coming from 1.4.0 or earlier? Two more one-time steps

1. **The skill was renamed** from `vibeArchitecture` to `vibe-architecture`. Remove the old skill, then install the new one: in Claude.ai, delete the old skill and upload the new ZIP; in Claude Code, delete `.claude/skills/vibeArchitecture/` (or the copy under `~/.claude/skills/`); in Cursor, do the same under `.cursor/skills/` or `~/.cursor/skills/`. Leaving both installed means two skills compete.
2. **Re-copy your integration file.** The first line of `AGENTS.md` / `CLAUDE.md` changed so tools that don't understand `@` imports still read the framework. Run the copy command from README Option C, Step 2 again for your tool (keep any project-specific notes you added below the marker line).

Profiles written before 1.5.0 may lack the *Platform* and *Downtime impact* fields. Add them by hand from `PROJECT_PROFILE.template.md`, or ask your AI to re-run the intake questions for those two fields.
