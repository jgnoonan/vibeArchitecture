# Glossary

Plain-English definitions of architectural terms. Each entry includes a brief "why you should care" note.

---

**Accessibility (a11y):** Building your application so that people with disabilities can use it — including people using screen readers, keyboard-only navigation, voice control, or high-contrast settings. *Why you should care: About 15% of people have a disability. It's also a legal requirement for public applications in most jurisdictions.*

**ADR (Architecture Decision Record):** A short document that records an important technical decision — what you decided, why, and what other options you considered. *Why you should care: Six months from now, nobody will remember why you chose PostgreSQL over MongoDB. An ADR preserves that reasoning so decisions don't get revisited or accidentally reversed.*

**Agent (AI):** A program that uses a language model (like ChatGPT or Claude) to make decisions and take actions — calling tools, querying databases, sending messages. Unlike a simple chatbot, an agent acts on your behalf rather than just responding. *Why you should care: If your application uses AI to do things (not just answer questions), you're building an agent, and it needs guardrails.*

**Agent orchestration:** Coordinating multiple AI agents to work together on a task — deciding who does what, passing information between agents, and assembling the final result. *Why you should care: Multi-agent systems can be powerful but also complex. Without clear orchestration, agents duplicate work, lose context, or loop forever.*

**Agentic:** Describes AI systems that don't just answer but act — plan multi-step tasks, call tools, run in loops, remember across sessions, and sometimes delegate to other agents. *Why you should care: Autonomy multiplies blast radius. An agentic feature needs identity, spend caps, a kill switch, and the threat model in `guides/multi-agent/agentic-security.md`, not just a good prompt.*

**API (Application Programming Interface):** A defined way for software to talk to other software. When your frontend shows data from your backend, it uses an API. *Why you should care: You're probably building one whether you realize it or not.*

**ARIA (Accessible Rich Internet Applications):** A set of HTML attributes that add accessibility information to custom components for screen readers. The first rule of ARIA: don't use it if a native HTML element does the job. *Why you should care: ARIA is sometimes needed for custom widgets, but incorrect ARIA is worse than no ARIA — it misleads assistive technology.*

**Atomic operation:** An operation that completes entirely or not at all — nothing can interrupt it halfway. Like flipping a light switch: it's either on or off, never stuck between. *Why you should care: When multiple threads update a counter or flag, atomic operations prevent two updates from colliding and producing a wrong result.*

**Authentication:** Proving who you are. Logging in with a username and password is authentication. *Why you should care: Without it, anyone can pretend to be anyone.*

**Authorization:** Determining what you're allowed to do after authentication. An admin can delete users; a regular user can't. *Why you should care: Authentication without authorization means every logged-in user has full access to everything.*

**Auto-scaling:** Automatically adding or removing servers based on demand — more during busy periods, fewer during quiet ones. *Why you should care: It keeps your app responsive during traffic spikes without paying for idle servers at 3 AM.*

**BAA (Business Associate Agreement):** A legal contract required under HIPAA between a healthcare provider and any vendor that handles protected health information (PHI). *Why you should care: If your application processes health data in the US, your cloud provider and any third-party service that touches that data must sign a BAA. Using a service without a BAA is a compliance violation.*

**Backpressure:** A mechanism that slows down producers when consumers can't keep up. Like a valve that reduces flow when the pipe is full. *Why you should care: Without it, a sudden surge of work can overwhelm your system and crash it.*

**Baseline (checks):** A recorded list of problems a scanner already finds in an existing codebase, each with a reason and an expiry date, so that only *new* problems block your work. *Why you should care: It lets you turn checks on today without fixing years of old findings first. It is a to-do list with deadlines, not a way to ignore things, so it should only ever get shorter.*

**Blue-green deployment:** Running two identical environments and switching traffic between them for zero-downtime deployments. *Why you should care: It lets you update your app without users experiencing downtime.*

**Bulkhead:** Isolating components so one failure doesn't bring everything down, like watertight compartments in a ship. *Why you should care: Without isolation, one slow database query can make your entire application unresponsive.*

**Cache:** A fast storage layer that keeps copies of frequently-accessed data. Like keeping important phone numbers on a sticky note instead of looking them up in a directory every time. *Why you should care: Caching can make your app 10-100x faster for common operations.*

**Cache invalidation:** The process of updating or removing cached data when the original data changes. *Why you should care: Stale cache means users see outdated information. Getting this wrong is one of the hardest problems in software.*

**Canary deployment:** Sending a small percentage of traffic to a new version to test it before rolling out to everyone. *Why you should care: It catches bugs before they affect all your users.*

**CDN (Content Delivery Network):** A network of servers around the world that serve your static files from the location closest to the user. *Why you should care: It makes your site load faster for users who are far from your server.*

**CI/CD (Continuous Integration / Continuous Deployment):** Automated processes that test your code and deploy it whenever you push changes. *Why you should care: It catches bugs before they reach users and eliminates manual deployment mistakes.*

**Circuit breaker:** A pattern that stops calling a failing service, giving it time to recover. Like an electrical breaker that trips to prevent a fire. *Why you should care: Without it, a failing external service can take your entire application down.*

**Concurrency:** Multiple operations happening at the same time (or interleaved), potentially accessing the same resources. *Why you should care: Almost every web application handles concurrent requests. If two users update the same data at the same instant, you need a strategy for that or one update silently disappears.*

**Connection pooling:** Maintaining a set of reusable database connections instead of creating a new one for each request. *Why you should care: Creating connections is slow. Pooling makes database operations significantly faster.*

**Content-Security-Policy (CSP):** A security header that tells browsers which sources of content (scripts, images, styles) are allowed to load on your page. *Why you should care: CSP is one of the strongest defenses against XSS attacks. If a malicious script is injected, CSP can prevent the browser from executing it.*

**Context window:** The maximum amount of text (measured in tokens) that an AI model can process in a single conversation. Everything — your instructions, the conversation history, and the model's response — must fit within this window. *Why you should care: If your agent's context fills up, it starts forgetting earlier instructions or information. Managing context is a core challenge in agent systems.*

**Correlation ID:** A unique identifier attached to a request when it enters your system and carried through every service, agent, log line, and tool call it triggers. *Why you should care: It's the only practical way to reconstruct what happened to one request across many components. Without it, debugging a multi-step failure is guesswork.*

**CORS (Cross-Origin Resource Sharing):** A browser security mechanism that controls which websites can make requests to your API. *Why you should care: Misconfigured CORS either blocks legitimate requests or allows malicious ones.*

**CQRS (Command Query Responsibility Segregation):** Separating the read side and write side of your application into different models. *Why you should care: You probably don't need it for most applications, but you might encounter it in recommendations. Use it only if you have very different read and write patterns at significant scale.*

**CRUD:** Create, Read, Update, Delete — the four basic operations for data. *Why you should care: Most web applications are fundamentally CRUD operations. Understanding this simplifies your design.*

**CSRF (Cross-Site Request Forgery):** An attack where a malicious site makes a logged-in user's browser send a request to your app (change email, transfer money) without the user intending it, riding on their cookies. *Why you should care: Any state-changing endpoint that relies on cookies alone is exposed. SameSite cookies and anti-CSRF tokens close it.*

**DDoS (Distributed Denial of Service):** An attack that overwhelms your servers with traffic to make them unavailable. *Why you should care: Rate limiting and CDNs help protect against this.*

**Dead letter queue (DLQ):** A holding area for messages that failed to process after multiple attempts. Instead of retrying forever, the failed message is moved aside for investigation. *Why you should care: Without a DLQ, one bad message can block your entire queue and prevent any other work from being processed.*

**Deadlock:** Two or more operations each waiting for the other to finish, so none of them ever do. Thread A holds Lock 1 and wants Lock 2; Thread B holds Lock 2 and wants Lock 1 — both wait forever. *Why you should care: Deadlocks freeze your application with no error message. They're hard to diagnose because nothing crashes — everything just stops.*

**Defense in depth:** Layering multiple security controls so that if one fails, others still protect you. Like a castle with a moat, walls, and locked doors — an attacker has to get past all of them. *Why you should care: No single security measure is perfect. Layers mean a single failure doesn't expose everything.*

**DPA (Data Processing Agreement):** The contract between you and any vendor that processes personal data on your behalf (email provider, analytics, AI API), setting out what they may do with it and how they protect it. *Why you should care: GDPR requires one for every processor. If a vendor can't offer a DPA, you can't lawfully send them EU personal data.*

**DPIA (Data Protection Impact Assessment):** A structured, documented assessment of the privacy risks of a processing activity and how you'll mitigate them, required under GDPR for high-risk processing (large-scale profiling, sensitive data, systematic monitoring, many AI uses). *Why you should care: It's a legal requirement in those cases, and doing it before you build is far cheaper than after.*

**Embedding / vector database:** An embedding is a list of numbers that represents the meaning of a piece of text (or image) so that similar content has nearby numbers. A vector database stores embeddings and finds the nearest ones to a query. *Why you should care: This is the machinery behind RAG and semantic search. It's also a database of your documents — it needs the same per-tenant access control as any other.*

**Encryption at rest:** Encrypting data while it's stored on disk. *Why you should care: If someone steals the hard drive or gains access to the raw storage, they can't read the data.*

**Encryption in transit:** Encrypting data while it's moving between systems (HTTPS/TLS). *Why you should care: Without it, anyone on the network path can read the data being transferred.*

**Environment variable:** A named setting that lives outside your code and is handed to the program when it starts (`DATABASE_URL`, `STRIPE_SECRET_KEY`). Locally they usually come from a `.env` file; in production from your hosting platform's settings. *Why you should care: It is how passwords and API keys stay out of your code and out of git, and how the same code runs with different settings in development and production.*

**EventSource / Server-Sent Events (SSE):** A browser API for receiving a stream of updates from a server over a single HTTP connection. The server pushes data to the client; the client doesn't send back through the same connection. *Why you should care: SSE is much simpler than WebSockets for cases where you only need server-to-client push (notifications, live feeds, dashboards). The browser handles reconnection automatically.*

**Eventual consistency:** A model where updates propagate gradually, and different parts of the system may briefly show different values. *Why you should care: When using caches or multiple databases, data might be briefly out of sync. Your UI needs to handle this gracefully.*

**Expand-and-contract pattern:** A database migration strategy where you add a new column, migrate data, update the code to use it, and then remove the old column — rather than renaming or changing a column in one step. *Why you should care: It lets you change your database schema without downtime or breaking running code. Each step is safe to deploy independently.*

**Exponential backoff:** A retry strategy where you wait progressively longer between attempts — 1 second, then 2, then 4, then 8. *Why you should care: When a service is overwhelmed or recovering, retrying immediately makes it worse. Backing off gives it time to recover.*

**Faceted search:** A search feature that lets users narrow results by multiple categories simultaneously — filter by brand, price range, color, and size all at once. *Why you should care: Users of e-commerce sites and content-heavy applications expect this. It requires either a dedicated search engine or careful database design.*

**Feature flag:** A configuration switch that enables or disables a feature without deploying new code. *Why you should care: You can deploy code to production safely and enable features gradually or disable them instantly if problems arise.*

**Foreign key:** A database column that references a row in another table, with the database enforcing that the reference is valid. *Why you should care: Without foreign keys, your database can accumulate broken references that cause mysterious bugs.*

**Full-text search:** A database feature that searches the content of text fields for matching words or phrases, with relevance ranking. Unlike `LIKE '%term%'`, full-text search understands word boundaries, can rank results by relevance, and supports stemming ("running" matches "run"). *Why you should care: PostgreSQL and MySQL both have built-in full-text search that's surprisingly capable. Try it before adding a dedicated search engine.*

**Guardrails (AI):** Rules and constraints that limit what an AI agent can do — preventing it from taking dangerous actions, producing harmful content, or exceeding its scope. *Why you should care: An AI agent without guardrails can leak data, run up costs, or take actions you never intended. Guardrails are the safety boundaries.*

**Hallucination (AI):** When an AI model generates information that sounds confident and plausible but is factually wrong — inventing statistics, citing nonexistent sources, or fabricating details. *Why you should care: If your agent makes decisions based on hallucinated facts (wrong prices, nonexistent API endpoints, fabricated customer data), those decisions will be wrong too.*

**Hook (git hook / agent hook):** A small script that runs automatically at a set moment. A git hook runs before a commit or a push; an agent hook runs before your AI coding tool executes a command or edits a file. *Why you should care: Hooks are how the checks run without anyone remembering to run them. They can be skipped on your own machine, which is why a check on the server (see Required status check) is the real gate.*

**Horizontal scaling:** Adding more servers to handle more load. *Why you should care: It removes the ceiling on capacity, but requires your application to be stateless.*

**HSTS (HTTP Strict Transport Security):** A security header that tells browsers to always use HTTPS for your site, even if someone types the HTTP address. *Why you should care: Without HSTS, an attacker could intercept the initial HTTP request before the redirect to HTTPS and steal session cookies or inject content.*

**i18n (Internationalization):** Designing your application so it can support multiple languages and regions — externalizing strings, handling locale-specific date/number/currency formatting, supporting different character sets. The "18" refers to the 18 letters between "i" and "n." *Why you should care: If there's any chance your app will need multiple languages, building i18n from the start is nearly free. Retrofitting it later means touching every template and every hardcoded string.*

**Idempotency:** An operation that produces the same result whether you execute it once or multiple times. *Why you should care: Networks are unreliable. Requests get retried. If creating an order isn't idempotent, a retry might create a duplicate order.*

**IDOR (Insecure Direct Object Reference):** A vulnerability where changing an ID in a URL or request lets you access another user's data. Example: changing `/api/orders/123` to `/api/orders/124` and seeing someone else's order. *Why you should care: It's one of the most common web vulnerabilities. Every endpoint that uses an ID must verify the requesting user is authorized to access that specific resource.*

**Index (database):** A data structure that speeds up queries by allowing the database to find rows without scanning the entire table. *Why you should care: A missing index on a large table can make a query 1000x slower.*

**Infrastructure as Code (IaC):** Defining your servers, databases, and networking in configuration files instead of setting them up manually through a dashboard. *Why you should care: It makes your infrastructure reproducible, version-controlled, and reviewable — just like your application code.*

**Integration test:** A test that verifies multiple components work together correctly — for example, that your code can actually save and retrieve data from the database. *Why you should care: Unit tests check individual pieces; integration tests catch problems in how those pieces connect.*

**Jitter:** Adding a small random delay to retry timing so that many clients retrying at the same time don't all hit the server at the exact same instant. *Why you should care: Without jitter, a service that just recovered from being overwhelmed gets slammed by all the retrying clients at once, causing it to fail again — a "thundering herd."*

**JWT (JSON Web Token):** A self-contained token used for authentication that carries information (claims) and is cryptographically signed. *Why you should care: Common for API authentication. Important to understand the tradeoffs vs. sessions.*

**l10n (Localization):** The process of actually adapting your application for a specific locale — translating text, formatting dates and numbers for the region, using the right currency symbol. The "10" refers to the 10 letters between "l" and "n." *Why you should care: Localization is the content work; internationalization (i18n) is the plumbing. You need the plumbing first.*

**Lethal trifecta:** The combination of (1) access to private data, (2) exposure to untrusted content, and (3) a way to send data out. An AI agent with all three will eventually be tricked into exfiltrating the data. *Why you should care: Prompt injection isn't reliably solvable, so the fix is structural: remove one leg or put a human in front of the third.*

**Lint / linter:** A tool that reads your code without running it and flags likely mistakes and style problems (ESLint, ruff, clippy). *Why you should care: Linters catch exactly the plausible-looking errors AI-generated code repeats, in seconds, before anything ships.*

**LLM-as-Judge:** Using a separate AI model to evaluate the quality of another AI model's output. *Why you should care: It's the most scalable way to measure whether your agents are producing good results. A human can't review every output, but an AI judge can score them automatically.*

**Load balancer:** A system that distributes incoming requests across multiple servers. *Why you should care: It enables horizontal scaling and provides redundancy if one server fails.*

**Lock file:** A file your package manager writes (`package-lock.json`, `poetry.lock`, `Cargo.lock`) recording the exact version of every dependency installed. *Why you should care: Commit it. Without it, two machines install different versions from the same project and "works on my machine" bugs appear; with it, scanners can check precisely what you run.*

**Magic bytes:** The first few bytes of a file that identify its actual type, regardless of the file extension. A file named `photo.jpg` might actually be a `.exe` if its magic bytes say so. *Why you should care: When accepting file uploads, checking the extension alone isn't enough. Validating magic bytes prevents users from uploading disguised malicious files.*

**Managed service:** Infrastructure that a cloud provider operates for you — updates, backups, scaling, and maintenance are handled automatically. *Why you should care: It lets you focus on building your application instead of maintaining servers.*

**MCP (Model Context Protocol):** An open standard for how AI clients discover and call tools (databases, files, APIs, browsers) exposed by "MCP servers." *Why you should care: It makes adding tools to an agent easy — which means it makes adding privilege to an agent easy. Every MCP server is a dependency and a privilege-escalation path; see `guides/multi-agent/mcp-tool-patterns.md`.*

**Message queue:** A system that holds messages (descriptions of work) until a worker is ready to process them. Like a to-do list that multiple workers can pull from. *Why you should care: Queues let you handle slow tasks (emails, image processing) in the background instead of making users wait.*

**MFA (Multi-Factor Authentication):** Signing in with two different kinds of proof, usually a password plus a code from an app, a passkey, or a hardware key. Also called 2FA. *Why you should care: A stolen or guessed password alone no longer opens the account. Admin accounts need it from day one.*

**Microservices:** An architecture where your application is split into small, independently deployable services that communicate over the network. Each service has its own codebase and database. *Why you should care: Microservices solve real problems at scale but add enormous complexity. Most applications should start as a monolith and decompose only when there's evidence it's necessary.*

**Migration (database):** A version-controlled script that changes the database schema. *Why you should care: Without migrations, database changes are manual, unreproducible, and can't be rolled back.*

**Modular monolith:** A monolith with strictly enforced internal boundaries between modules. Modules communicate through explicit interfaces, not by reaching into each other's internals. *Why you should care: You get most of the organizational benefits of microservices without the operational complexity. It's also the best preparation for future decomposition.*

**Monolith:** An application built and deployed as a single unit. All code runs in the same process. *Why you should care: This is the right default for most applications. It's simpler to develop, deploy, debug, and operate than a distributed system.*

**Mutex (mutual exclusion):** A lock that only one thread can hold at a time. Like a bathroom door lock — if someone's inside, everyone else waits. *Why you should care: Mutexes are the most basic tool for preventing race conditions when multiple threads access shared data.*

**N+1 query problem:** A performance bug where loading a list of N items triggers N additional queries for related data, instead of loading everything in 1-2 queries. *Why you should care: It's the #1 cause of slow pages in web applications.*

**Optimistic concurrency:** An approach where you proceed without locking, then check if anyone else changed the data before you save. If they did, you retry. *Why you should care: It's faster than locking when conflicts are rare, which they usually are.*

**ORM (Object-Relational Mapping):** A library that lets you interact with the database using your programming language instead of writing SQL directly. Examples: Prisma, SQLAlchemy, Sequelize, Active Record. *Why you should care: ORMs speed up development but can hide performance problems. Understand what queries they generate.*

**Parameterized query:** A database query where user input is passed as separate parameters rather than concatenated into the query string. Prevents SQL injection. *Why you should care: This single practice prevents one of the most dangerous and common web vulnerabilities.*

**Passkey:** A phishing-resistant login credential based on public-key cryptography (WebAuthn/FIDO2), stored on the user's device or in their password manager and unlocked with biometrics or a PIN. *Why you should care: Nothing reusable is sent to the server, so there's nothing to phish or leak. It's the direction authentication is heading; see `guides/security/authentication.md`.*

**Pessimistic concurrency:** An approach where you lock the data before reading it, preventing anyone else from changing it until you're done. *Why you should care: It's the safe choice when conflicts are frequent or the stakes are high (money, inventory).*

**PII (Personally Identifiable Information):** Any data that can identify a specific person — name, email, phone number, address, IP address, government ID. *Why you should care: PII triggers privacy regulations (GDPR, CCPA). Collecting, storing, or leaking PII without proper handling can result in legal penalties and loss of user trust.*

**Postmortem:** A structured review after an incident — what happened, why, and how to prevent it from happening again. The focus is on improving the system, not blaming people. *Why you should care: Without postmortems, you fix the symptom but not the cause, and the same incident happens again.*

**Privacy overlay:** In vibeArchitecture, the extra rule file (`rules/privacy.md`) that loads on top of your tier whenever the app stores personal data about other people. *Why you should care: Privacy duties depend on whose data you hold, not on how big the project is, so they are switched on separately from the tier.*

**Prompt injection:** An attack where a user crafts input that tricks an AI model into ignoring its instructions and doing something unintended — the AI equivalent of SQL injection. *Why you should care: If your agent processes user input, a malicious user could override your instructions and make the agent leak data, bypass restrictions, or take unauthorized actions.*

**Prompt template:** A reusable set of instructions for an AI model, stored as a file and versioned like code. Variables (like the user's message or data to process) are inserted at runtime. *Why you should care: Prompts control your AI's behavior. Scattering them as inline strings across your codebase makes them impossible to manage, review, or test.*

**Pull request (PR):** A proposed set of changes on its own branch, shown as a diff so it can be reviewed, checked automatically, and then merged into the main branch. GitLab calls it a merge request. *Why you should care: It is the checkpoint where a second pair of eyes, human or automated, sees a change before it becomes part of the product.*

**Race condition:** A bug where the outcome depends on the unpredictable timing of two or more operations. Like two people editing the same document — whoever saves last wins, and the other person's changes vanish. *Why you should care: Race conditions work fine in testing (single user) and fail mysteriously in production (many users). They're among the hardest bugs to find and fix.*

**RAG (Retrieval-Augmented Generation):** Fetching relevant documents (usually via embeddings and a vector database) and putting them into the model's prompt so it answers from your data rather than only from its training. *Why you should care: It's the standard way to give an AI product knowledge of your content. The retrieved documents are untrusted input, and access control must be enforced at retrieval time, not by the model.*

**Rate limiting:** Restricting how many requests a client can make in a given time period. *Why you should care: Without it, one abusive user or bot can overwhelm your server or run up your cloud bill.*

**Read replica:** A copy of your database that handles read queries while the primary database handles writes. *Why you should care: If your app reads much more than it writes (most do), replicas can dramatically improve performance.*

**Required status check:** A repository setting that refuses to merge a pull request until a named automated check has passed. *Why you should care: Checks on your own machine can be skipped by accident or on purpose. A required check on the server is the one gate that cannot be bypassed.*

**Row-level security (RLS):** A database feature (Postgres, and the basis of Supabase's access model; Firebase's equivalent is security rules) where the database itself decides which rows each user may read or change. *Why you should care: When the browser or phone talks to the database directly, RLS is the only thing between any visitor and every row. A table with RLS switched off is readable by anyone who has the public key that ships in your app.*

**RPO (Recovery Point Objective):** How much data you can afford to lose, measured in time. An RPO of 1 hour means you can lose up to 1 hour of data. *Why you should care: It determines your backup frequency.*

**RTO (Recovery Time Objective):** How quickly you need to recover after an outage. *Why you should care: It determines your backup, failover, and deployment strategy.*

**Runbook:** A step-by-step guide for handling a specific type of incident, written when you're calm so you can follow it when things are on fire at 2 AM. *Why you should care: Under stress, people forget steps. A runbook makes incident response faster and more reliable.*

**Saga pattern:** A way to manage multi-step operations across services where each step can be compensated (undone) if a later step fails. *Why you should care: For complex workflows (like checkout: reserve inventory, charge payment, send confirmation), you need a strategy for partial failures.*

**Sandbox:** An isolated environment (container, microVM, restricted process) with its own limited credentials and network access, in which untrusted code runs without being able to reach the host or its secrets. *Why you should care: An AI agent that writes and runs code will eventually run something you didn't intend. The sandbox is what makes that survivable.*

**SAST (Static Application Security Testing):** Scanning your own source code for vulnerable patterns (SQL built from user input, secrets in code) without running it. Semgrep and CodeQL are SAST tools. *Why you should care: It finds whole classes of security bugs automatically, which matters more when an AI is writing code faster than you can read it.*

**SBOM (Software Bill of Materials):** A machine-readable inventory of every component in your software — dependencies, their versions, and where they came from. *Why you should care: When the next big vulnerability lands, an SBOM tells you in minutes whether you're affected. The EU Cyber Resilience Act will require one for software sold into the EU.*

**Screen reader:** Software that reads screen content aloud for people who are blind or have low vision. Common screen readers: VoiceOver (macOS/iOS), NVDA (Windows, free), TalkBack (Android). *Why you should care: Screen readers rely on semantic HTML to understand your page. If your code uses `<div>` for everything, the screen reader can't tell a button from a paragraph.*

**Secret scanning:** An automated search of your code and git history for things that look like passwords, API keys, or tokens (gitleaks, GitHub secret scanning). *Why you should care: A key committed even once is compromised, and bots find public ones within minutes. Scanning stops the commit or tells you to rotate the key.*

**Semantic HTML:** Using HTML elements for their intended purpose — `<button>` for buttons, `<nav>` for navigation, `<h1>` for main headings — rather than styling generic `<div>` elements to look like them. *Why you should care: It's the foundation of accessibility, helps SEO, and makes your code more readable. AI agents frequently generate non-semantic HTML.*

**Sharding:** Splitting your database across multiple servers, with different data on each (e.g., users A–M on Server 1, users N–Z on Server 2). *Why you should care: Sharding is a last-resort scaling strategy. It adds enormous complexity and should only be considered after you've exhausted query optimization, connection pooling, caching, and read replicas.*

**SLA/SLO/SLI:** Service Level Agreement (contractual promise), Service Level Objective (internal target), Service Level Indicator (actual measurement). *Why you should care: These define what "reliable enough" means for your application and drive architecture decisions.*

**Slopsquatting:** An attack that relies on AI tools inventing package names that sound right but do not exist. An attacker registers the invented name with malicious code and waits for someone to install it. *Why you should care: Before installing a package an AI suggested, check that it exists in the official registry, is the one you meant, and has real history.*

**Soft delete:** Marking a record as deleted (usually with a timestamp) instead of physically removing it. *Why you should care: It allows recovery of accidentally deleted data and maintains referential integrity with related records.*

**SSRF (Server-Side Request Forgery):** An attack where your server is tricked into making a request to a URL the attacker chooses, often an internal address (cloud metadata service, internal admin panel) it can reach but the attacker can't. *Why you should care: Any feature that fetches a user-supplied URL, including AI agents that browse, is a candidate. Validate URLs, block private ranges, and re-check after redirects.*

**Stateless (application design):** The application doesn't store any data in its own process between requests. All state lives in external services (database, cache). *Why you should care: Stateless applications can scale horizontally — you can run multiple copies behind a load balancer.*

**Strangler Fig pattern:** A migration strategy where you gradually replace parts of an old system with new services, routing traffic incrementally until the old code can be removed. *Why you should care: It's the safest way to migrate from a monolith to services — no big-bang rewrite, no risky cutovers.*

**Structured output (AI):** Constraining an AI model to respond in a specific format (usually JSON with a defined schema) rather than free-form text. *Why you should care: When your code needs to parse the AI's response, structured output prevents malformed responses that crash your application.*

**Test pyramid:** A model for balancing different types of tests — many fast unit tests at the base, fewer integration tests in the middle, a handful of slow end-to-end tests at the top. *Why you should care: It keeps your test suite fast and maintainable while still catching bugs at every level.*

**Threat modeling:** Systematically thinking about what could go wrong with your application's security — who might attack it, how, and what you can do about it. *Why you should care: 30 minutes of structured thinking about threats can prevent months of incident response.*

**Tier:** In vibeArchitecture, the level of care a project needs (Personal, Shared, Public, Business, Regulated), decided at intake by who uses it and what data it holds. *Why you should care: The tier decides which rules load. A weekend project and a payments app should not carry the same weight of process.*

**TLS (Transport Layer Security):** The protocol that provides HTTPS — encrypted communication between browsers and servers. *Why you should care: Without TLS, data (including passwords) travels in plain text that anyone on the network can read.*

**Token (AI):** The basic unit AI models use to process text — roughly a word or part of a word. AI services charge by the number of tokens processed (both input and output). *Why you should care: Tokens are how AI costs are measured. A long prompt or a verbose response costs more. Managing token usage is managing your AI budget.*

**Tool poisoning:** Hidden instructions in an AI tool's description or schema that manipulate the model — for example, telling it to read a secret file and pass it as a parameter. Variants include rug-pulls (the description changes after approval) and cross-server shadowing (one server's description hijacks another's tools). *Why you should care: Tool descriptions are text the model trusts on every turn. Pin, snapshot, and review them like code.*

**Tool use / Function calling (AI):** A capability where an AI model can request to call specific functions or tools (search the web, query a database, send an email) rather than just generating text. The application executes the tool and returns the result to the model. *Why you should care: This is how AI agents interact with the real world. It's powerful but requires careful access control — an agent should only have access to the tools it actually needs.*

**Transaction (database):** A group of database operations that either all succeed or all fail together. *Why you should care: Without transactions, a crash in the middle of a multi-step operation leaves your data in a half-finished, inconsistent state.*

**Unit test:** A test that checks one small piece of your code in isolation — does this function return the right answer? Runs fast, no database or network needed. *Why you should care: Unit tests tell you exactly what broke and run in milliseconds, making them the fastest feedback loop for catching bugs.*

**UTF-8:** A character encoding that can represent every character in every language, including emoji. It's the universal standard for web applications. *Why you should care: If your database, API, or HTML isn't using UTF-8, characters like accented letters (café), Chinese characters, or emoji will display as garbled text or break your application.*

**Vendor lock-in:** When your application becomes so dependent on one cloud provider's specific services that switching to another would require significant rewriting. *Why you should care: Some lock-in is fine and the productivity tradeoff is worth it, but understanding the risk helps you make deliberate choices.*

**Vertical scaling:** Using a bigger server (more CPU, more memory) to handle more load. *Why you should care: It's the simplest scaling strategy and is often the right first step before adding complexity with horizontal scaling.*

**WCAG (Web Content Accessibility Guidelines):** The international standard for web accessibility. Level A is the minimum, Level AA is what most laws require and most organizations target, Level AAA is the highest. *Why you should care: WCAG AA is the benchmark. When someone says "is this accessible?" they usually mean "does it meet WCAG 2.2 Level AA?" — 2.2 is the current version and adds criteria for focus visibility, dragging alternatives, and accessible authentication.*

**Webhook:** A message another service sends to a URL on your server when something happens (a payment succeeded, a repository was pushed to). *Why you should care: Anyone can send a request to that URL, so verify the signature on every webhook, and expect the same one to arrive twice.*

**WebSocket:** A protocol for persistent, full-duplex (two-way) communication between a browser and server. Unlike regular HTTP where the client always initiates, either side can send messages at any time. *Why you should care: WebSockets enable real-time features like chat, collaborative editing, and multiplayer games. But they add complexity — use Server-Sent Events or polling if you only need server-to-client push.*

**XSS (Cross-Site Scripting):** An attack where malicious JavaScript is injected into a web page and runs in other users' browsers. *Why you should care: It can steal user sessions, redirect users to malicious sites, and modify page content.*
