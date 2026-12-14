# Before and After: What vibeArchitecture Changes

Same user request. Same AI tool. Different outcome.

**User prompt:** *"Build me a login API for my recipe sharing app. Users sign up with email and password."*

---

## Without vibeArchitecture

The AI optimizes for speed. The code often *looks* fine.

```javascript
// routes/auth.js
const express = require('express');
const router = express.Router();

router.post('/signup', async (req, res) => {
  const { email, password } = req.body;
  const user = await db.query(
    `INSERT INTO users (email, password) VALUES ('${email}', '${password}') RETURNING *`
  );
  res.json({ user: user.rows[0] });
});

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

module.exports = router;
```

**What's wrong (even if it "works"):**

| Problem | Real-world consequence |
|---------|------------------------|
| SQL built from user input | SQL injection — attacker can read or wipe the database |
| Password stored in plain text | One breach exposes every user's password |
| JWT secret hardcoded in source | Anyone with repo access can forge login tokens |
| No input validation | Garbage input crashes the route or corrupts data |
| Full user row returned on signup | May leak internal fields later |
| Generic error on login | Fine here, but often becomes "user not found" vs "wrong password" (email enumeration) |

This is not a caricature. These patterns show up constantly in AI-generated auth code.

---

## With vibeArchitecture (Shared tier)

The AI runs intake first, sees **Shared tier** (family accounts, real emails), and loads `security.md` + `data.md` before writing code. The first thing those rules say about login is *don't build it yourself*: use an established authentication library or service.

So the answer is mostly configuration. This sketch uses Better Auth, one such library for Node; a hosted service (Clerk, Auth0, Supabase Auth) is configured the same way in spirit. Option names are the library's own and change between versions, so check its current documentation.

```javascript
// lib/auth.js
const { betterAuth } = require('better-auth');
const { pool } = require('./db');

const auth = betterAuth({
  database: pool,
  secret: process.env.BETTER_AUTH_SECRET,
  emailAndPassword: {
    enabled: true,
    minPasswordLength: 15, // the password is the only factor
    maxPasswordLength: 128,
    requireEmailVerification: true,
  },
  rateLimit: {
    enabled: true,
    storage: 'database', // shared counters, not process memory
    customRules: {
      '/sign-in/email': { window: 900, max: 5 },
      '/sign-up/email': { window: 3600, max: 5 },
    },
  },
  session: { expiresIn: 60 * 60 * 24 }, // 24-hour absolute lifetime
  advanced: { useSecureCookies: true },
});

module.exports = { auth };
```

```javascript
// app.js
const { toNodeHandler } = require('better-auth/node');
const { auth } = require('./lib/auth');

app.all('/api/auth/*', toNodeHandler(auth)); // signup, login, logout, email verification
```

The library hashes passwords with a memory-hard function, keeps the session in an `httpOnly` cookie, and has had far more review than a login route written in an afternoon.

### What the library is doing for you

You should not ship the code below; it is here so you can see the rules the library is following. Each comment is one of them.

```javascript
// routes/auth.js: an illustration of what the library does on every request.
const express = require('express');
const argon2 = require('argon2');
const { z } = require('zod');
const { rateLimit } = require('express-rate-limit');
const { RedisStore } = require('rate-limit-redis');
const { db, redis } = require('../lib/db');
const { sendSignupEmail } = require('../lib/email');
const { isBreachedPassword } = require('../lib/pwned');
const logger = require('../lib/logger'); // pino: JSON lines, password and cookie fields redacted
const router = express.Router();

// Counters live in Redis, so they survive restarts and count across instances.
const limit = (prefix, max, key) =>
  rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: max,
    keyGenerator: key,
    store: new RedisStore({ prefix, sendCommand: (...args) => redis.sendCommand(args) }),
  });
const perIp = limit('auth-ip:', 20, (req) => req.ip);
const perAccount = limit('auth-acct:', 5, (req) => String(req.body?.email).toLowerCase());

const signupSchema = z.object({
  email: z.string().email().max(255),
  // Length only: 15 or more because the password is the only factor. No composition rules.
  password: z.string().min(15).max(128),
});
// Login accepts whatever was once valid; the password policy applies at signup only.
const loginSchema = z.object({
  email: z.string().max(255),
  password: z.string().min(1).max(128),
});

const SIGNUP_ACCEPTED = { message: 'Check your email to finish signing up.' };
const LOGIN_FAILED = { error: 'Invalid email or password' };
// An argon2id hash of a random value: an unknown email costs the same time as a wrong password.
const DUMMY_HASH = process.env.DUMMY_PASSWORD_HASH;

router.post('/signup', perIp, perAccount, async (req, res) => {
  const parsed = signupSchema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(400).json({ error: 'Enter a valid email and a password of 15 to 128 characters.' });
  }
  const { email, password } = parsed.data;
  if (await isBreachedPassword(password)) {
    return res.status(400).json({ error: 'That password has appeared in a data breach. Choose another.' });
  }

  try {
    const passwordHash = await argon2.hash(password, { type: argon2.argon2id });
    const result = await db.query(
      'INSERT INTO users (email, password_hash) VALUES ($1, $2) ON CONFLICT (email) DO NOTHING RETURNING id',
      [email, passwordHash]
    );
    // New address: a verification link. Existing address: a "you already have an account" note.
    await sendSignupEmail(email, { isNew: result.rows.length === 1 });
  } catch (err) {
    logger.error({ err, route: 'signup' }, 'signup failed');
    return res.status(500).json({ error: 'Something went wrong. Please try again.' });
  }
  // The same response whether or not the address already had an account.
  return res.status(202).json(SIGNUP_ACCEPTED);
});

router.post('/login', perIp, perAccount, async (req, res, next) => {
  const parsed = loginSchema.safeParse(req.body);
  if (!parsed.success) return res.status(401).json(LOGIN_FAILED);
  const { email, password } = parsed.data;

  try {
    const result = await db.query(
      'SELECT id, password_hash FROM users WHERE email = $1 AND email_verified_at IS NOT NULL',
      [email]
    );
    const user = result.rows[0];
    // Always verify against a hash, real or dummy, so timing does not reveal which emails exist.
    const passwordOk = await argon2.verify(user ? user.password_hash : DUMMY_HASH, password);
    if (!user || !passwordOk) return res.status(401).json(LOGIN_FAILED);

    // New session ID on login; the ID travels in an httpOnly cookie, never in the response body.
    return req.session.regenerate((err) => {
      if (err) return next(err);
      req.session.userId = user.id;
      return res.status(204).end();
    });
  } catch (err) {
    logger.error({ err, route: 'login' }, 'login failed');
    return res.status(500).json({ error: 'Something went wrong. Please try again.' });
  }
});

module.exports = router;
```

```javascript
// app.js (session part)
const session = require('express-session');
const { RedisStore } = require('connect-redis');
const { redis } = require('./lib/db');

app.use(
  session({
    name: '__Host-session',
    secret: process.env.SESSION_SECRET,
    store: new RedisStore({ client: redis }),
    resave: false,
    saveUninitialized: false,
    rolling: true, // 30-minute idle timeout; a 24-hour absolute limit is checked in middleware
    cookie: { httpOnly: true, secure: true, sameSite: 'lax', path: '/', maxAge: 30 * 60 * 1000 },
  })
);
app.use(csrfProtection); // cookie sessions need an anti-CSRF token on every state-changing request
```

**What changed:**

| vibeArchitecture rule | What the AI did |
|----------------------|-----------------|
| Use an established auth library | Configured one instead of writing login by hand |
| Parameterized queries | `$1, $2` placeholders; no string concatenation |
| Hash passwords | argon2id; no silent truncation of long passwords |
| Password policy | 15 characters minimum (the password is the only factor), up to 128, no composition rules, screened against breached-password lists |
| No account enumeration | Signup and login answer the same way, and take the same time, whether or not the account exists |
| Tokens out of reach of scripts | Session ID in an `httpOnly`, `Secure`, `SameSite` cookie named `__Host-session`; nothing for the page to store |
| Sessions | New ID on login, 30-minute idle and 24-hour absolute lifetime, anti-CSRF token on state-changing requests |
| Rate limit login and signup | Per IP and per account from day one, counted in shared storage |
| Secrets in environment | `process.env.SESSION_SECRET`, not in source |
| Validate input | Schema with length and format checks; login is not held to the signup password policy |
| Handle errors gracefully | try/catch, generic 500 message, structured JSON logs with secrets redacted |
| Don't leak data | No user row and no password hash in any response |

The user didn't ask for any of this. The framework made it default behavior for a Shared-tier project.

---

## What the checks say

Since 1.6.0 the framework also installs automated checks that run before code is pushed. This is the shipped Shared-tier pattern rules (Semgrep) run on the first version above, trimmed:

```text
routes/auth.js
  va-sql-string-building-js   Blocking
  SQL built by string interpolation or concatenation. Pass values as parameters
  (placeholders, a tagged `sql` template, or your ORM's query builder).
  [VA SEC-004, rules/security.md "Input Validation"]

     7┆ const user = await db.query(
     8┆   `INSERT INTO users (email, password) VALUES ('${email}', '${password}') RETURNING *`
    ⋮┆
    15┆ const user = await db.query(
    16┆   `SELECT * FROM users WHERE email = '${email}' AND password = '${password}'`
```

Both queries are flagged, and that alone stops the push. The same rules report nothing on the second version.

Notice what the patterns did **not** flag: the plain-text password and the hardcoded signing secret. Pattern checks decide only part of the rules; the rest are covered by tests, review, and the AI following the rules as it writes. That is why the checks back the rules up and do not replace them.

---

## The difference in one sentence

**Without vibeArchitecture:** the AI ships the happy path.

**With vibeArchitecture:** the AI still ships fast, but assumes input can be hostile and secrets can leak. At Shared tier the users are people you know, yet the app is on the internet and their real emails and passwords are in it.

See [first-success-walkthrough.md](first-success-walkthrough.md) for the full intake → profile → build flow.
