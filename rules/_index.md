# Rules Index

Read the project tier from `PROJECT_PROFILE.md`. Load ALL rule files listed for that tier. Each tier includes everything from lower tiers.

Rule ids such as `SEC-004` or `UNI-039` (cited by check output and the changelog) are not printed in the rule files. Look one up in the matrix, which gives the start of the rule's text: `grep -n 'SEC-004' vibeArchitecture/rules/verification.toml`.

## Personal

- `rules/universal.md`
- `rules/multi-agent.md` *(Cost Controls section only — load when the app calls an LLM API)*
- `rules/mobile.md` *(Secure Storage section only — load when building a native mobile app)*

## Shared

- `rules/universal.md`
- `rules/security.md`
- `rules/data.md`
- `rules/testing.md`
- `rules/privacy.md` *(load when the app stores personal data about other people, or any users are in the EU / UK / California)*
- `rules/multi-agent.md` *(load when ai_usage is `single-llm` or `multi-agent`)*
- `rules/mobile.md` *(load when building native mobile apps — iOS, Android, React Native, or Flutter)*
- `rules/compliance.md` *(only the sections named under "Compliance Sections Below Regulated")*

## Public

- `rules/universal.md`
- `rules/security.md`
- `rules/data.md`
- `rules/testing.md`
- `rules/api.md`
- `rules/accessibility.md`
- `rules/privacy.md` *(load when the app stores personal data about other people, or any users are in the EU / UK / California)*
- `rules/multi-agent.md` *(load when ai_usage is `single-llm` or `multi-agent`)*
- `rules/mobile.md` *(load when building native mobile apps — iOS, Android, React Native, or Flutter)*
- `rules/compliance.md` *(only the sections named under "Compliance Sections Below Regulated")*

## Business

- `rules/universal.md`
- `rules/security.md`
- `rules/data.md`
- `rules/testing.md`
- `rules/api.md`
- `rules/accessibility.md`
- `rules/reliability.md`
- `rules/infrastructure.md`
- `rules/observability.md`
- `rules/performance.md`
- `rules/privacy.md` *(load when the app stores personal data about other people, or any users are in the EU / UK / California)*
- `rules/system-design.md` *(load when experience_level is `experienced`, or when architecture complexity is detected in an existing codebase)*
- `rules/multi-agent.md` *(load when ai_usage is `single-llm` or `multi-agent`)*
- `rules/mobile.md` *(load when building native mobile apps — iOS, Android, React Native, or Flutter)*
- `rules/compliance.md` *(only the sections named under "Compliance Sections Below Regulated")*

## Regulated

- `rules/universal.md`
- `rules/security.md`
- `rules/data.md`
- `rules/testing.md`
- `rules/api.md`
- `rules/accessibility.md`
- `rules/reliability.md`
- `rules/infrastructure.md`
- `rules/observability.md`
- `rules/performance.md`
- `rules/privacy.md`
- `rules/system-design.md` *(load when experience_level is `experienced`, or when architecture complexity is detected in an existing codebase)*
- `rules/multi-agent.md` *(load when ai_usage is `single-llm` or `multi-agent`)*
- `rules/mobile.md` *(load when building native mobile apps — iOS, Android, React Native, or Flutter)*
- `rules/compliance.md`

## Compliance Sections Below Regulated

Below Regulated tier, load only the named section of `rules/compliance.md`, and only when its trigger applies:

- **PCI DSS (Payment Card Data)** — the app takes card payments through a hosted checkout, redirect, or iframe (Shared and above). Card numbers reaching your own servers make the project Regulated.
- **EU AI Act** — EU users interact with an AI feature (Public and above).
- **US AI and State Laws** — US users interact with an AI feature, or AI informs decisions about people (Public and above).
- **EU Cyber Resilience Act** — you ship installable software or a connected product to EU customers (Public and above).
- **SOC 2** — business customers ask for a SOC 2 report or send security questionnaires (Business).

Health data about anyone other than the builder, payment card data, government IDs, biometric data, and children's data make the project Regulated: the whole file loads.

## Enforcement

- Rules are enforced by automated checks where they can be (`rules/verification.toml` says how each rule is verified; `checks/` holds the tooling). Set up checks at intake with `checks/install.sh`, and run `check push` before reporting a task done.
- When a rule conflicts with what the user asks for, explain the rule and the consequence of ignoring it in plain language.
- If the user insists on overriding a rule after understanding the risk, document the decision and the accepted risk in a code comment or project note.
- For detailed explanations of any rule, consult the corresponding file in `guides/`.
- For operations guides (cost management, day-2 operations, email deliverability, internationalization) see `guides/operations/` — not tier-gated rules, but consult them at Public tier and above when the topic comes up.
