# Regulated Deployment: When Compliance Shapes Where and How You Deploy

> For the compact rules, see `rules/infrastructure.md` and `rules/compliance.md`.

## Why Deployment Is Different for Regulated Apps

For most applications, picking a hosting platform is a straightforward decision — choose something that fits your stack and budget. For Regulated-tier applications, the choice is constrained by law.

You can't just deploy a healthcare app to whichever cloud platform has the nicest free tier. You can't store EU customer data on a server in Virginia because it was cheaper. You can't have a single developer push code straight to production when auditors will ask who approved the change.

Compliance requirements don't just affect your application code — they determine where your infrastructure lives, how deployments happen, and who is allowed to touch production.

## How Compliance Constrains Your Hosting Choice

The obligations themselves — audit trails, encryption, retention, breach notification — are in `rules/compliance.md`; this guide only covers what they mean for *where and how you deploy*. In one line each:

- **HIPAA:** the platform must sign a BAA, and only its HIPAA-eligible services are usable for PHI.
- **PCI DSS:** if you touch card data, the platform must support network segmentation of the cardholder data environment (and, as `rules/compliance.md` says, you should be using a processor so you don't).
- **SOC 2:** no platform requirement, but the platform should publish its own SOC 2 report or you'll be asked why you chose it.
- **GDPR:** you must know where personal data is stored and processed, and cross-border transfers need a legal mechanism.

### Who Signs a BAA (check current plans — this changes)

Platform offerings move every year; every line below is "as last checked" and must be re-verified on the platform's compliance page before you commit.

- **AWS, Google Cloud, Microsoft Azure** — BAA available through your account. Only specific services are covered: for AWS, check the [HIPAA Eligible Services list](https://aws.amazon.com/compliance/hipaa-eligible-services-reference/); GCP and Azure publish equivalents.
- **Supabase** — BAA on the Team plan and above (not Pro). Enable the HIPAA add-on and review their shared-responsibility list.
- **Render** — BAA available on Organization/Enterprise plans.
- **Vercel** — BAA available on Enterprise. If only your frontend is on Vercel and no PHI passes through it, you may not need one there — but "no PHI in the frontend" is a claim you must be able to prove (logs, edge functions, analytics).
- **Fly.io** — BAA available on enterprise arrangements; not self-serve.
- **Railway and most other small PaaS** — historically no BAA. Check.

**The practical impact:** a BAA is a legal requirement, not a preference. Using a service without one to process PHI is a violation regardless of how secure the service is. Plans that include a BAA are typically the most expensive tier, which is a real cost input to the platform decision.

### GDPR Transfer Mechanisms

Transferring EU personal data outside the EU/EEA requires one of:

- an **adequacy decision** for the destination country (the UK, Switzerland, Japan, and others);
- the **EU-US Data Privacy Framework** (2023) — for US recipients that have self-certified; check the recipient's certification and scope, and note the framework has been challenged in court before;
- **Standard Contractual Clauses (SCCs)** plus a transfer impact assessment.

The simplest approach is still to host EU user data in an EU region and avoid the question.

## Data Residency

Data residency means your data must physically exist in specific geographic locations. This isn't about where your users are — it's about where the servers storing their data are located.

### When Data Residency Matters

- **GDPR:** EU personal data should stay in the EU unless you have a legal basis for transfer. While transfer mechanisms exist, hosting in an EU region avoids the complexity entirely.
- **Healthcare regulations:** Some countries require health data to stay within national borders.
- **Financial regulations:** Certain jurisdictions require financial records to be stored domestically.
- **Government contracts:** Often require data to stay within the country's borders.

### How to Implement Data Residency

**Choose the right region at setup time.** Every major cloud provider lets you select a region. Pick one that satisfies your regulatory requirements:
- EU data → EU region (eu-west-1, europe-west1, West Europe)
- US healthcare data → US region
- Country-specific requirements → region in that country (if available)

**Check where managed services replicate data.** Some managed services replicate data across regions for redundancy. Verify that replication doesn't send data outside your required geography. Most providers let you configure replication regions.

**Watch for hidden data flows:**
- **CDN caches** — If you use a CDN, cached content may be stored at edge locations worldwide. For sensitive data served through a CDN, restrict cache locations to compliant regions.
- **Backups** — Verify that automated backups are stored in a compliant region. Cross-region backup replication is a common default that may violate data residency requirements.
- **Logging and monitoring services** — Log data that contains personal information inherits the same residency requirements. Check where your logging service stores data.
- **Third-party services** — Every service that processes your data (email providers, analytics, error tracking) is a potential data residency concern. Know where they store data.
- **AI model APIs** — Every prompt is a data transfer to the provider. Three things to check: (1) **Inference region** — most major providers now offer EU (and some other regional) inference endpoints or region-pinned deployments via the cloud marketplaces; use them for EU personal data, and make sure your *fallback* model is pinned the same way. (2) **Retention** — providers typically keep API inputs/outputs for a period (often around 30 days) for abuse monitoring; regulated workloads usually need a **zero-data-retention** tier or contractual ZDR, which is a separate agreement from the DPA. (3) **Training** — confirm in writing that API traffic is not used for training. Rules: `rules/multi-agent.md` (LLM Call Hygiene).

**Document your data flow.** Create a diagram showing where data enters your system, where it's stored, where it's processed, and where it exits. This is a requirement for most compliance frameworks and makes data residency auditing straightforward.

## Deployment Audit Trails

For Regulated applications, every production deployment must be traceable. Auditors will ask: who deployed this change, what was changed, when, and who approved it.

### What to Log for Every Deployment

- **Who triggered it** — the person or automated system that initiated the deploy
- **What was deployed** — the git commit hash, branch, and a summary of changes
- **When it happened** — timestamp
- **Approval status** — who reviewed and approved the changes before deployment
- **Success or failure** — did the deployment complete, and were there any errors
- **Rollback events** — if a deployment was rolled back, log that too with the reason

### CI/CD as Your Audit Trail

The best way to create deployment audit trails is to make your CI/CD pipeline the only way to deploy to production. When no one can deploy manually:

- Every deploy is automatically logged by the CI/CD system
- Every deploy is tied to a git commit (traceable to specific code changes)
- Every deploy went through whatever approval gates you've configured
- The audit trail is generated as a side effect of the process, not as an extra step someone might forget

**GitHub Actions, GitLab CI, and similar platforms** automatically log every pipeline run with timestamps, triggers, and outcomes. This log becomes your deployment audit trail.

**Never deploy to production by running a command from your laptop.** In a Regulated environment, manual deploys are unauditable. Even if you log them manually, auditors will question why the process allows bypassing the pipeline.

## Separation of Duties in Deployment

The principle: the person who writes a change should not be the sole person who puts it into production. This prevents a single compromised or malicious actor from introducing and deploying harmful changes.

### How to Implement With Small Teams

You don't need a dedicated release management team. For small teams (even two people), separation of duties means:

1. **Required pull request reviews.** Configure your repository so that no code merges to the main branch without at least one approval from someone other than the author. GitHub, GitLab, and Bitbucket all support this as a branch protection rule.

2. **Automated deployment from the main branch.** Once code is merged (reviewed and approved), the CI/CD pipeline deploys automatically. The developer wrote the code. A colleague approved it. The pipeline deployed it. That's three actors — sufficient separation for most compliance frameworks.

3. **No direct pushes to main.** Protect the main branch so that all changes go through pull requests. This is a repository setting, not a policy you hope people follow.

### For Larger Teams

- **Deployment approvals in CI/CD.** Some pipelines support manual approval gates — the pipeline builds and tests, then waits for an authorized person to approve before deploying to production.
- **Environment-specific access.** Developers can deploy to staging freely. Production deployment requires additional approval or a restricted set of authorized deployers.
- **Emergency procedures.** Document a break-glass process for urgent production fixes that bypasses normal approval. The process must still be audited — log who invoked it, why, and what was changed. Review every break-glass event afterward.

## Environment Isolation

Regulated environments require strict separation between production and non-production:

### Production Data Never Leaves Production

- Development and staging databases must not contain real regulated data (real patient records, real credit card numbers, real personal information).
- Use **synthetic data** (generated fake data that resembles real data in structure) or **anonymized data** (real data with identifying information removed) for non-production environments.
- If you need to debug a production issue with realistic data, do it in a secured environment with production-level access controls — not on a developer's laptop.

### Separate Everything

- **Separate credentials.** Production and development use different API keys, database passwords, and service accounts. There should be zero chance that a development action touches production data.
- **Separate access controls.** Not everyone who can access the development environment should have access to production. Production access should be limited and logged.
- **Separate networks.** Production infrastructure should be in a different network (VPC, security group) from development infrastructure. A misconfigured dev server should not be a path into production.

### Evidence for Auditors

Auditors will ask you to demonstrate that environments are isolated. Be prepared to show:
- Different credentials per environment (not the values — the fact that they're different)
- Access control lists showing who can reach production vs. development
- Network diagrams showing separation
- Your process for generating test data without using real regulated data

## Backup and Recovery Under Compliance

Backups of regulated data inherit all the compliance requirements of the original data.

### Backup Requirements

- **Encrypt backups.** If the data must be encrypted at rest, the backup must be encrypted at rest. This includes database dumps, file backups, and any exported data.
- **Store backups in compliant locations.** If data residency requires data in the EU, backups must also be in the EU. Cross-region backup replication can violate this.
- **Retention periods.** Different regulations mandate different retention:
  - HIPAA: 6 years
  - SOC 2: Typically 1 year (varies by trust service criteria)
  - PCI-DSS: 1 year
  - GDPR: Only as long as necessary for the processing purpose — which means you may need to delete backups when a user exercises their right to erasure (this is genuinely hard; plan for it)
- **Access control on backups.** Who can access backup files? Who can restore them? Log access to backups the same way you log access to production data.

### Tested Recovery

A backup you've never restored is not a backup — it's a hope. For Regulated applications, this is doubly true because auditors will ask.

- **Test restores regularly.** At least quarterly, restore a backup to a separate environment and verify the data is intact and the application works.
- **Document the test.** Record when you tested, what you tested, and the result. This becomes evidence for auditors.
- **Measure your recovery time.** How long does it take to go from "production is down" to "restored from backup and serving traffic"? This is your actual RTO — compare it to what you promised.

## Choosing a Platform: The Decision Framework

```
Is this HIPAA (healthcare data)?
  → Does the platform offer a BAA?
    → No → You cannot use this platform for PHI. Full stop.
    → Yes → Proceed to other checks.

Is this PCI-DSS (direct card handling)?
  → Use Stripe/Square instead if at all possible.
  → If you must handle cards: does the platform support network segmentation?
    → No → Find one that does.

Does data residency apply?
  → Can you select and restrict the deployment region?
    → No → Find a platform that supports region selection.

Does SOC 2 apply?
  → Does the platform publish a SOC 2 report?
    → No → You'll need to justify this choice to auditors.

For all Regulated deployments:
  → Does the platform support CI/CD integration (no manual deploys)?
  → Can you configure access controls and audit logging?
  → Does the platform support encrypted backups in compliant regions?
```

For most Regulated applications, the practical answer is **AWS, GCP, or Azure** — they support all major compliance frameworks, offer BAAs, provide region selection, and have extensive documentation for compliance configurations. The PaaS platforms are catching up but aren't there yet for most Regulated use cases.

That said, if your Regulated requirement is "only" GDPR and you're on a platform that lets you select an EU region and has a DPA (Data Processing Agreement), that may be sufficient. GDPR is less prescriptive about infrastructure than HIPAA or PCI-DSS.

**When in doubt, consult a compliance professional before choosing your hosting platform.** The cost of expert advice is a fraction of the cost of migrating platforms after an auditor flags a problem.

## Regulatory Timelines (checked December 2026)

The compact rules in `rules/compliance.md` keep one operative date per regime. This section holds the full phase-in tables, thresholds, and reporting clocks behind those lines. The dated items here were re-checked in December 2026 (the retention and FedRAMP entries were not re-verified); regulations move, so verify before relying on any date. None of this is legal advice.

### Audit-Log and Documentation Retention

- **HIPAA:** the 6-year rule applies to required *documentation* (policies, procedures, risk analyses, BAAs), measured from creation or last effective date. Audit-log retention is not fixed by the rule; it is set by your own risk analysis, and many organizations choose 6 years to match.
- **SOC 2:** typically 1 year of evidence.
- **PCI DSS:** 1 year, with the most recent 3 months immediately available for analysis.
- **GDPR:** as long as necessary for the processing purpose, then delete.

### HIPAA

- **Breach notification.** Individuals: without unreasonable delay and no later than 60 days after discovery. HHS: within 60 days if the breach affects 500 or more individuals; smaller breaches are logged and reported annually, within 60 days of the calendar year end. Media: notify prominent outlets when a breach affects more than 500 residents of a single state or jurisdiction.
- **Security Rule NPRM (January 2025).** Proposes making most "addressable" safeguards mandatory: MFA, encryption at rest and in transit, a technology asset inventory and network map, annual compliance audits, and the ability to restore systems within 72 hours. As of December 2026 it is still proposed: HHS's regulatory agenda now targets July 2027 and lists it as a long-term action, so the date may slip again. Building to it now is the cheap option, because every item is already good practice.
- **Privacy Rule final rule (November 2026).** HHS finalized changes to the right of access: record requests must be answered within 15 calendar days (was 30; one written extension is allowed), and individuals can direct their electronic PHI to a personal health application of their choice. Reported dates are an effective date in January 2027 and a compliance date in July 2027; confirm both against the Federal Register text. Architecturally: the PHI export path must be fast and able to deliver electronically to a third-party app the patient names, without identity-verification hurdles beyond what is reasonable.

### PCI DSS v4.0.1

- v4.0.1 is the current version. v4.0's future-dated requirements became mandatory on 31 March 2025.
- Requirements 6.4.3 and 11.6.1: 6.4.3 requires an inventory of every script on payment pages, written authorization for each, and integrity checking; 11.6.1 requires a mechanism that detects unauthorized changes to payment-page HTTP headers and content. The PCI SSC removed both from SAQ A in its January 2025 revision (effective 31 March 2025). In their place, a merchant using a processor's iframe or redirect must confirm that its site is not susceptible to attacks from scripts that could affect its e-commerce system. The two requirements still apply in full to SAQ A-EP, SAQ D, and service providers, and they remain the practical way for an SAQ A merchant to support that confirmation. The drop-in iframe reduces scope; it does not make the hosting page someone else's problem.

### GDPR

- **Transfer mechanisms:** adequacy decision, the EU-US Data Privacy Framework (for certified US recipients), or Standard Contractual Clauses; see GDPR Transfer Mechanisms above.
- **Digital Omnibus package.** The Commission's proposal would amend the GDPR on pseudonymized-data scope, a legitimate-interest basis for AI training, and cookie rules. Still proposed as of December 2026: the Council adopted its negotiating position in October 2026 (keeping the current GDPR definition of personal data and keeping cookies under the ePrivacy framework with more consent-free purposes), and Parliament has not yet voted. Track it, don't build to it.
- **UK.** The Data (Use and Access) Act 2025 is fully commenced. Since 19 June 2026 every controller must offer a way to complain about data handling, acknowledge complaints within 30 days, and report the outcome (`rules/privacy.md`, Transparency & Retention).

### COPPA (amended rule)

- Effective 23 June 2025; compliance deadline 22 April 2026, so fully in force.
- Verifiable parental consent before collecting personal information, and a **separate** consent for disclosing it to third parties or using it for targeted advertising. A single bundled consent no longer suffices.
- A written, published data retention policy (what, why, how long); retain only as long as reasonably necessary for the stated purpose.
- A written information security program with a named coordinator, risk assessments, and safeguards proportionate to the data.
- Biometric identifiers (face, voice, fingerprint) and government IDs are personal information under the rule.
- Outside the US: GDPR sets the digital consent age at 16 (member states may lower it to 13); the UK Age Appropriate Design Code applies to services likely to be accessed by under-18s.
- **Age signals and minors' design rules (US states).** Texas's App Store Accountability Act is being enforced while litigation continues: app developers are expected to consume the age category and parental-consent status that app stores pass to them. California has enacted laws taking effect during 2027 on device-level age signals, addictive feeds and autoplay for younger users, and companion chatbots available to minors. Design for it now: read the platform's age signal where one exists, and make feeds, autoplay, and companion features switchable per age band. Exact thresholds and dates vary by statute; confirm them before relying on any.
- **Pending in the EU.** The Commission proposed a child online-safety regulation in September 2026 (age verification, limits on addictive design for minors). It is a proposal: track it, don't build to it.

### EU AI Act

The Act phases in. The Digital Omnibus on AI (Regulation (EU) 2026/1744, published in the Official Journal 24 July 2026, in force 27 July 2026) shifted the high-risk dates, added a prohibition, and reworded the AI-literacy duty.

| Obligation | Date | Notes |
|---|---|---|
| Prohibited practices (Art. 5) | 2 February 2025 | Emotion recognition in workplaces and schools, social scoring, manipulative techniques exploiting vulnerabilities, untargeted facial-image scraping. |
| Prohibited practices added by the Omnibus | 2 December 2026 (live) | AI systems that generate child sexual abuse material or non-consensual intimate or sexual depictions of identifiable people. Providers and deployers are both covered; a general-purpose image, video, or audio generator needs effective technical safeguards against producing such material. |
| AI-literacy duty (Art. 4) | 2 February 2025 | Providers and deployers take measures to support AI literacy among staff and others operating AI systems for them (the Omnibus kept the duty but dropped the "sufficient level" wording). For a small team: document what your AI features do, their limits, and who is responsible. |
| General-purpose AI model obligations | 2 August 2025 | Fall mainly on model providers; if you fine-tune and redistribute a model, check whether you've become a GPAI provider. |
| Transparency (Art. 50) | 2 August 2026 (live) | Users told they are interacting with AI unless obvious from context; AI-generated or manipulated content (synthetic text published to inform the public, images, audio, video, deepfakes) disclosed as such, machine-readably where feasible (content credentials/watermarks: `guides/multi-agent/llm-security.md`, LLM09). Systems already on the market before 2 August 2026 had until 2 December 2026 for the machine-readable marking duty; that grace period has ended. The Commission has published Art. 50 guidelines and a Code of Practice on AI-generated content; follow them. |
| High-risk, stand-alone (Annex III) | 2 December 2027 (deferred) | Hiring, credit scoring, education access, essential services, law enforcement, and similar. Risk management, data governance, human oversight, logging, documentation, registration. |
| High-risk embedded in regulated products (Annex I) | 2 August 2028 (deferred) | Medical devices, toys, vehicles. AI-enabled machinery is now handled under the Machinery Regulation instead. |

Roles: **providers** (who build or substantially modify an AI system) carry heavier obligations than **deployers** (who use one). Building a product on a model API typically makes you a deployer of the model but can make you a provider of your overall system.

### US State AI Laws

There is no federal AI statute; watch for federal preemption efforts.

| Law | Operative date | Scope |
|---|---|---|
| Colorado ADMT law (SB 26-189, signed May 2026; repealed and replaced the Colorado AI Act, SB 24-205) | 1 January 2027 | Covers automated decision-making technology that materially influences consequential decisions (employment, credit, housing, healthcare, education, insurance, legal). Developer documentation for deployers, notice at the point of interaction, a plain-language explanation within 30 days of an adverse decision, data access and correction, human review on request, 3-year records. The earlier duty-of-care and impact-assessment model is gone. The Attorney General must adopt rules by 1 January 2027 (proposed August 2026), and a federal court case has paused enforcement; check both. |
| Texas TRAIGA | 1 January 2026 | Prohibits specific harmful uses (manipulation to self-harm, unlawful discrimination, certain biometric uses); requires disclosure when consumers interact with AI in healthcare and government contexts; includes a regulatory sandbox. |
| California SB 243 (companion chatbots) | 1 January 2026 | Chatbots that simulate companionship must disclose they are AI, run self-harm protocols, and for minors remind users to take breaks and avoid sexual content. Annual reporting from July 2027. |
| California AI Transparency Act (SB 942, amended by AB 853 in 2025 and SB 1000 in 2026) | 2 August 2026 (in force); SB 1000 changes from 30 September 2026 | SB 1000 removed the 1-million-monthly-user threshold, so the act reaches anyone offering a publicly accessible generative-AI system in California: latent (embedded) and manifest (visible) disclosures on AI-generated content plus a free "disclosure verification tool" (the renamed detection tool). Large-platform provenance obligations begin 1 January 2027. Check the chaptered text for the exact scope. |
| CCPA ADMT regulations | Adopted September 2025; ADMT duties from 1 January 2027 | Pre-use notice, opt-out, and access to the logic of automated decision-making technology used for significant decisions. Risk assessments done in 2026-2027 are filed by 1 April 2028; cybersecurity-audit certifications are due 1 April 2028, 2029, or 2030 depending on revenue. See `rules/privacy.md` (Data-Subject Rights). |
| Illinois, Utah, New York City, others | Various | Narrower AI hiring and disclosure laws. If you do automated employment decisions, assume one applies. |
| State laws taking effect during 2027 | 1 January to 1 July 2027 | Reported by law-firm trackers; confirm each before relying on it. California: human corroboration and employee data access when automated systems drive discipline or termination; age assurance and child-safety measures for companion chatbots available to minors; large businesses may not pass a customer-service chatbot off as human. Colorado: duties for conversational-AI operators. New York: obligations on frontier-model developers. Washington and Connecticut: companion-chatbot rules. |

### EU Cyber Resilience Act

| Milestone | Date |
|---|---|
| In force | 10 December 2024 |
| Reporting obligations (apply to products already on the market) | 11 September 2026 (live) |
| Full application | 11 December 2027 |

Reporting clocks for an actively exploited vulnerability or a severe incident affecting product security: **24-hour** early warning and **72-hour** notification for both. The final report differs: for an exploited vulnerability, within **14 days** after a corrective measure is available; for a severe incident, within **one month** of the 72-hour notification. Reports go through ENISA's Single Reporting Platform to the CSIRT of the member state where the manufacturer has its main establishment, with ENISA receiving them at the same time. The duty has been live since 11 September 2026, so the runbook and contact path must exist now (`guides/reliability/incident-response.md`). Open-source software stewards come into scope on 11 December 2027. The Commission published guidance in July 2026 on scope, open source, and remote data processing; read it before concluding that a SaaS product is out of scope. Full application adds secure-by-default requirements, an SBOM (`guides/security/supply-chain.md`), a coordinated vulnerability disclosure process, security updates for the support period (at least 5 years unless the product's life is shorter), conformity assessment (self-assessment for most products; third-party for "important" and "critical" classes), and CE marking.

### FedRAMP

FedRAMP (Federal Risk and Authorization Management Program) applies when US federal agencies use your application. It requires hundreds of NIST 800-53 controls, a third-party assessment organization (3PAO), dedicated compliance staff, and typically costs $500K+ and takes months to years. Engage a compliance firm that specializes in federal authorization before making architectural decisions.

### AI Governance Frameworks

- **NIST AI RMF 1.0** (Govern / Map / Measure / Manage) is the current final version; a 2.0 draft is out for comment until 8 February 2027, so keep mapping to 1.0 until it is final. **NIST AI 600-1**, the Generative AI Profile, is the practical checklist of GenAI-specific risks (confabulation, data privacy, information integrity, human-AI configuration) with suggested actions.
- **ISO/IEC 42001**: the certifiable AI management system standard (the AI analog of ISO 27001), relevant when enterprise customers ask for evidence of AI governance.

### Dates to Re-check Next

These were known in December 2026. Walk the list at the next framework refresh, and sooner if one of them governs your product.

| When | What |
|---|---|
| Expected December 2026 or January 2027 | EN 301 549 v4.1.1 (WCAG 2.2) cited in the EU Official Journal, replacing v3.2.1 as the presumption-of-conformity standard. |
| 1 January 2027 | Colorado ADMT law; CCPA ADMT duties; California platform-provenance, opt-out-signal, and minors' feed rules; Oklahoma and Louisiana privacy laws; New York, Washington, and Connecticut AI laws. |
| January 2027, then July 2027 | HIPAA Privacy Rule final rule: effective date, then compliance date. |
| 8 February 2027 | Comment period closes on the NIST AI RMF 2.0 draft. |
| 26 April 2027 | ADA Title II web rule for governments serving 50,000 or more people (smaller entities: 26 April 2028). |
| 1 May 2027 | Alabama privacy law. |
| 1 July 2027 | California employment-decision and minors' companion-chatbot laws; SB 243 annual reporting begins. |
| July 2027 (target) | HHS target for the HIPAA Security Rule final rule. |
| 2 December 2027 | EU AI Act high-risk obligations (Annex III). |
| 11 December 2027 | Cyber Resilience Act full application, including open-source steward reporting. |
| 31 December 2027, then 1 April 2028 | CCPA risk assessments for processing that predates 2026, then the first filings. |
| 2 August 2028 | EU AI Act high-risk obligations for regulated products (Annex I). |
| No fixed date | Digital Omnibus (GDPR and cookies) negotiations; Court of Justice ruling on the EU-US Data Privacy Framework appeal; next PCI DSS revision; US federal AI preemption bills; Colorado's final ADMT rules and the related court case; the EU child online-safety proposal. |
