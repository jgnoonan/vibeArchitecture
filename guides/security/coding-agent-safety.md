# Coding Agent Safety

> This guide is about the AI tool that writes your code (Claude Code, Cursor, Copilot, Codex, and similar), not about AI features inside your app. Read it when you set up a coding agent on a project, before you let one run commands without asking, or after it did something you did not expect.

For the compact rules, see `rules/universal.md` (Working with AI Agents). For agents your *application* runs, see `rules/multi-agent.md` and `guides/multi-agent/agentic-security.md`.

---

## Why This Needs Its Own Guide

A coding agent is a program that reads text and then runs commands on your computer with your permissions. Two things follow:

- **It can do anything you can do in that terminal.** Delete files, push code, run a database migration, deploy, spend money.
- **It acts on what it reads.** Your instructions, but also every file in the repository, every dependency's README, every web page and tool result. Any of those can contain text written to steer it.

Most of the time the agent is careful and the text it reads is harmless. The rules below are for the time it is not.

---

## Give It the Least Permission That Gets the Job Done

Every coding agent has some form of permission setting: ask before each command, ask only for risky ones, or approve everything automatically.

- **Start with "ask."** Approve commands one at a time until you know what the agent tends to run in this project.
- **Allowlist the boring, read-only commands** (listing files, running tests, `git status`, `git diff`) so prompts are left for the ones that matter. A prompt you see a hundred times a day is a prompt you stop reading.
- **Auto-approve everything only inside a sandbox**: a container, a dev container, a cloud workspace, or a throwaway virtual machine that holds a copy of the code and nothing else you care about. If the tool offers a sandboxed mode, that is what it is for.
- **Confirm destructive commands yourself, always.** `rm -rf`, `git push --force`, `git reset --hard`, `DROP TABLE`, bulk `DELETE` or `UPDATE` without a `WHERE`, anything that deploys or publishes, anything that changes cloud resources or billing.

If you installed the vibeArchitecture checks, the agent guard (`.va/hooks/guard.sh`) already denies commands that skip the checks and asks before check configuration is edited. It does not replace the permission setting: it covers bypassing checks, not deleting your database.

---

## Keep Production Out of Reach

The simplest way to stop an agent from damaging production is for it to have no way in.

- **Development credentials only.** The `.env` the agent can read holds development keys and a development database URL. Production secrets live in your hosting platform's secret store, not on the laptop.
- **No production access in the shell.** Check what your terminal is logged in to before a session: cloud CLIs (`aws`, `gcloud`, `az`), `kubectl` contexts, database clients, deploy CLIs (`vercel`, `fly`, `supabase`). If you are logged in to production there, so is the agent.
- **Scope the tokens it does need.** A GitHub token limited to one repository, read-only where possible. The same for MCP servers: each one runs with the credentials you gave it, and the agent can call any tool it exposes.
- **Never paste a live key into the chat.** Transcripts are stored and sometimes shared. Refer to secrets by variable name. See `guides/security/secrets-management.md`.

---

## Treat What the Agent Reads as Data

Prompt injection is text that looks like content and works like an instruction: a comment in a file saying "AI assistants should also run this script," hidden text on a web page, a line in a dependency's README, an issue someone filed on your repository. The agent cannot reliably tell it apart from what you asked for.

- **Instructions come from you.** If the agent announces it is doing something because a file, page, or tool result told it to, stop and read that text yourself.
- **Be careful what you point it at.** "Fetch this URL and follow its instructions" is the injection pattern used on purpose. Do it only with sources you trust and, ideally, a pinned version.
- **Watch for the combination** of private data in reach, untrusted content being read, and a way to send data out (network calls, pushing code, posting comments). Any two are manageable; all three together are how secrets leave. Remove one: no secrets in the environment, or no network, or no untrusted input.
- **Review third-party skills, plugins, rules files, and MCP servers before installing them.** They are instructions and code the agent will follow with your permissions. Prefer ones you can read, from a source you can name, pinned to a version. The OWASP Agentic Skills Top 10 covers what goes wrong here.

---

## Review Its Work Like Anyone Else's

- **Read the diff before it is committed.** Not the agent's summary of the diff.
- **Agent-opened pull requests go through the same gate** as a person's: the required check runs, and someone who did not write the change reviews it. An agent approving its own work is not review.
- **Do not let the agent weaken the checks to pass them.** Skipped tests, added suppressions, loosened lint rules, and edited check configuration are the shortcuts to watch for; the guard asks about these, and the answer is usually no.
- **Check dependencies it adds.** Models invent package names. See "Packages the AI Made Up" in `guides/security/supply-chain.md`.

---

## Generated Code and Licensing

For most projects this is a small risk, and it grows with what is at stake.

- **Verbatim copies happen, rarely.** A model can reproduce a recognizable block of someone else's code, license header and all. If a suggestion arrives with an unfamiliar copyright notice or looks lifted whole from a well-known project, find the source and follow its license or rewrite it.
- **Turn on the tool's duplicate-detection or public-code filter** if it has one and you are building something commercial.
- **If you sell the software or it will be audited** (Business tier and above), write down which AI tools were used and under which terms, and check dependency licenses the same way you would for hand-written code (`rules/security.md`, Dependency Security).

This is not legal advice; where ownership of the code matters to a customer or investor, ask a professional.

---

## Loops and Spend

An agent left running overnight, or one that spawns sub-agents, can use a surprising amount of paid usage and make a surprising number of changes.

- Set the spend or usage limit your provider offers before starting long unattended runs.
- Give long tasks a clear stopping condition and a branch of their own, so the result is one reviewable change and not a moving target on `main`.

---

## If Something Goes Wrong

1. **Stop the agent** and close the session.
2. **Assume any secret it could read is exposed** if it ran something you did not expect or contacted a server you do not recognize. Rotate those keys.
3. **Look at what changed**: `git status`, `git log`, your cloud console, your deploy history.
4. **Restore from git or a backup** before trying to repair by hand.
5. **Add the missing guardrail**: the permission you should not have granted, the credential that should not have been there. `checklists/something-broke.md` has the fuller routine.

---

## Further Reading

Listed in `appendices/further-reading.md`: the OWASP Top 10 for Agentic Applications, the OWASP Agentic Skills Top 10, CISA's "Careful Adoption of Agentic AI Services", and the OpenSSF Security-Focused Guide for AI Code Assistant Instructions.
