# Before You Deploy

Your app works on your machine. Before you put it on the internet, walk through this list. Not every item applies to every project — skip what's clearly irrelevant to yours.

---

## Security

- [ ] Are all API keys, passwords, and secrets stored in environment variables (NOT in your code)?
- [ ] Double-check: is your `.env` file in `.gitignore`? Run `git status` and make sure it doesn't show up.
- [ ] Search your code for any hardcoded passwords, API keys, or tokens. (Ask your AI to help: "Search the codebase for hardcoded secrets.")
- [ ] Is your app served over HTTPS? (Most hosting platforms handle this automatically. Confirm it's on.)
- [ ] If users log in: are passwords hashed (not stored in plain text)?
- [ ] If users log in: does logging out actually end the session?
- [ ] If users log in: is there a limit on failed login attempts? (Someone guessing passwords should get slowed down or locked out.)
- [ ] Do forms and buttons that change data reject requests forged from other websites? (Ask your AI: "Is CSRF protection enabled for every state-changing route?")
- [ ] If a permission check or rate limiter fails for a technical reason, does the app deny the request instead of letting it through? (Ask your AI: "Do our guards fail closed?")
- [ ] Have you tested what happens when someone enters garbage into your forms? (Random characters, extremely long strings, script tags, blank required fields.)
- [ ] Have you run a static analysis scan on your code? (Enable CodeQL if you're on GitHub, or run Semgrep. Fix the high-severity findings before deploying.)
- [ ] If you define infrastructure in code (Terraform, CloudFormation, etc.): have you scanned it (Checkov or Trivy) and fixed high-severity findings? (Misconfigured infrastructure is how databases and storage buckets end up public.)

## Data

- [ ] Is your database backed up? Do you know how to restore it?
- [ ] If your database were deleted right now, would you lose everything? If yes, fix that before deploying.
- [ ] Have you tested with more data than "just a couple of test records"? Some problems only show up with real-world amounts of data.
- [ ] Are database migrations up to date and committed to your repository?
- [ ] Can you run the migrations twice without breaking anything? (Try it on a copy. A deploy that dies halfway through a migration will re-run it.)
- [ ] Have you decided how much downtime and how much lost data you could live with? (Even a rough "an hour and a day's data" tells you how often to back up.)

## Error Handling

- [ ] Does your app show a helpful error page instead of crashing with a technical error message?
- [ ] If an external service (API, database, email) goes down, does your app handle it gracefully or crash?
- [ ] Try accessing a URL that doesn't exist in your app. Do you get a proper "not found" page?
- [ ] Try submitting a form with missing or invalid data. Does the app show a clear error message or does it break?

## Environment

- [ ] Is your production environment set up separately from your development environment? (Different database, different secrets, etc.)
- [ ] Are your environment variables configured in your hosting platform? (They won't read your local `.env` file.)
- [ ] Have you set your app to "production" mode? (Many frameworks have a development mode that shows debug info — you don't want that public.)
- [ ] If you deploy with GitHub Actions: are the actions pinned to full commit SHAs, and does the workflow log in to your cloud with OIDC instead of a long-lived access key stored as a secret?
- [ ] When tests run before deploy, can you see how many were skipped? (A test suite that silently skips its database tests looks like it passed.)
- [ ] Have you removed or disabled any test/debug features? (Debug panels, test accounts, development-only API endpoints.)

## Access and Accounts

- [ ] If your app has admin features: is the admin area properly protected? (Not just a hidden URL — actually requiring authentication.)
- [ ] Do admin accounts use multi-factor authentication? (An authenticator app or passkey. Admin passwords get phished; a second factor stops most of it.)
- [ ] Have you changed any default passwords? (Database admin, hosting dashboard, CMS admin, etc.)
- [ ] If you created a test account with a simple password during development, delete it or change the password.

## Performance Basics

- [ ] Does the main page load in a reasonable time? (Under 3 seconds on a normal connection is a good target.)
- [ ] If your app loads images: are they reasonably sized? (A 5MB photo as a thumbnail will make your site crawl.)
- [ ] Are large lists paginated? (If a page tries to show 10,000 items at once, it will freeze the browser.)

## Monitoring

- [ ] Will you know if your app goes down? (Set up a free uptime monitor like UptimeRobot, Better Stack, or your hosting platform's built-in monitoring.)
- [ ] Can you see error logs from your deployed app? (Know where they are and how to access them.)
- [ ] Do you have a way to check if requests are succeeding or failing? (Even basic access logs help.)

## Accessibility (If the Public Will Use Your App)

- [ ] Can you navigate the core user flow using only the keyboard? (Tab through the app without touching the mouse.)
- [ ] Do all images have alt text? (Ask your AI: "Check all images for missing alt attributes.")
- [ ] Do all form fields have visible labels (not just placeholder text)?
- [ ] Can you see which element is focused when Tabbing? (There should be a visible outline or highlight.)
- [ ] Run a Lighthouse accessibility audit in Chrome DevTools. Fix any critical issues.

## Legal (If the Public Will Use Your App)

- [ ] If you collect personal data: do you have a privacy policy? (Even a basic one.)
- [ ] If required: do you have terms of service?
- [ ] If you use cookies beyond essential ones: are you providing a cookie notice where required?
- [ ] If your app has AI features: do users know when they're talking to an AI or reading AI-generated content?
- [ ] If you sell software in the EU: do you know how you'd report an actively exploited vulnerability within 24 hours? (The EU Cyber Resilience Act has required this since 11 September 2026.)

## Automated Checks

- [ ] Does `.va/check full` pass? (Ask your AI to run it. It's the same set of checks your CI runs.)
- [ ] Has your AI run the coverage audit (`python3 vibeArchitecture/checks/audit.py`)? It lists the checks your tier expects that aren't set up yet, and the rules a person has to confirm.
- [ ] Is the CI check required before anything reaches your main branch? (On GitHub this is a "required status check". Without it, anyone, including your AI, can skip the checks.) Required at Business tier and above; strongly recommended from Public.
- [ ] If you adopted checks on existing code, is the baseline recorded with expiry dates, and is it getting smaller?

## The Final Test

- [ ] Have you tried using your app as if you were a brand-new user? (Sign up, perform the core actions, make mistakes.)
- [ ] Have you had someone else try it? (Fresh eyes catch things you've become blind to.)
- [ ] Do you know how to push an update if you need to fix something quickly?
- [ ] Do you know how to roll back to the previous version if an update breaks things?
