# Security Policy

vibeArchitecture is mostly Markdown that AI coding tools read, but it is not only documentation. It also ships code that runs on your machine and in your CI:

- an installer (`checks/install.sh`) that writes files into your project, sets `core.hooksPath`, and merges hook entries into `.claude/settings.json` and `.cursor/hooks.json`
- git hooks and the `.va/check` command, which run on every commit and push
- an agent guard (`.va/hooks/guard.sh`) that Claude Code and Cursor run before tool calls
- Python (`.va/baseline.py`, `checks/audit.py`) and CI workflow templates you copy into your repository
- Semgrep rules, and a plugin manifest that installs the skill

Nothing here runs in your production environment, but a flaw in any of it can matter: a rule that recommends an insecure pattern, a check that passes when it should fail, a guard that can be bypassed, a script that does something unexpected, or a workflow with more permissions than it needs.

## Reporting a vulnerability

Please use coordinated disclosure. Report privately through GitHub's private vulnerability reporting:

**<https://github.com/jgnoonan/vibeArchitecture/security/advisories/new>**

Do not open a public issue for security problems. Include what's affected (file path or workflow), why it's a problem, how to reproduce it, and a suggested fix if you have one.

## What counts

- Rules or guides that recommend an insecure practice, or omit a mitigation in a way that would lead an AI coding tool to generate vulnerable code
- Anything under `checks/**` or `scripts/**`: unsafe shell or file handling in the installer, hooks or check command; a check that can report success when it failed; a way to bypass the agent guard or grow the baseline without the user being asked; a Semgrep rule that is trivially evaded for the pattern it claims to catch
- Problems in `.github/workflows/*` or the CI templates under `checks/templates/` (excessive permissions, unpinned or compromised actions, injection through workflow expressions)
- Prompt-injection or instruction-smuggling risks in the integration files, the skills, or the plugin manifest

The agent guard is a guardrail for an honest agent, not a sandbox; the required status check on the server is what enforces. A bypass that needs deliberate obfuscation is still worth reporting, but it is a hardening issue rather than a vulnerability.

Ordinary factual corrections, outdated advice, Semgrep false positives, and broken links are welcome as regular issues or pull requests — see `CONTRIBUTING.md`.

## Response

You'll get an acknowledgement within a few days. Confirmed issues are fixed on `main`, released in the next tagged version (see `CHANGELOG.md`), and credited if you'd like.

## Supported versions

Only the latest tagged release (`vX.Y.Z` on the [Releases](https://github.com/jgnoonan/vibeArchitecture/releases) page) and `main` receive fixes. Skills, copied-in folders, and installed checks (`.va/`) are snapshots — update them after a security-relevant release (see [UPGRADING.md](UPGRADING.md)).
