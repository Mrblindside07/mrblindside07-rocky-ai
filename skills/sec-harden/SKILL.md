---
name: sec-harden
description: Use to harden HTTP headers, CSP, CORS, cookies, auth, SSRF, and input validation in web or API apps.
---

## Scope and Guardrails

- **Preventive hardening:** Strengthen web/API security controls, headers, auth, validation, SSRF/path guards, and secrets/privacy hygiene. (Use `sec-scan` for full read-only vulnerability audits; use `sec-fix` for targeted exploit/variant patch verification.)
- **Ask First before breaking contracts:** Confirm with the user before changing login/auth flows, storing new PII/payment categories, adding external services, changing CORS origin policies, adding file uploads, or altering rate limits and privilege roles.
- **Pre/post regression discipline:** Run the repository's build and test suite before and after hardening edits so tighter CSP, CORS, cookies, or schema rules do not break valid user flows.

## Step-by-Step Workflow

### 1. Map Boundaries and Establish Clean Baseline

1. Identify all untrusted input boundaries: HTTP params/headers/bodies, file uploads, webhooks, third-party APIs, env/CLI args, and LLM/model outputs.
2. Run a quick STRIDE pass over high-value assets (credentials, PII, payments, admin actions): Spoofing, Tampering, Repudiation, Information disclosure, Denial of service, Elevation of privilege.
3. Run the existing project build/test command (`npm test`, `pytest`, `go test ./...`, etc.) to record a clean pre-edit baseline.

### 2. Harden Input Validation, Queries, and Access Control

- **Boundary schemas:** Validate shape, type, string length, numeric range, and enums at the route/handler boundary (e.g., Zod, Pydantic, JSON Schema). Return `422` on rejection and pass only parsed data downstream.
- **Parameterized queries:** Replace all string-concatenated SQL/NoSQL queries with parameterized bindings or safe ORM calls; never pass user input to shell commands or `eval`.
- **Output encoding:** Rely on framework auto-escaping for HTML; if raw HTML rendering is mandatory, sanitize with an allowlist sanitizer (e.g., DOMPurify).
- **Authorization (anti-IDOR):** Enforce both authentication and resource ownership/role checks on every protected handler; explicitly pick updateable fields rather than spreading request bodies.

### 3. Harden Auth, Sessions, Headers, and CORS

- **Passwords and secrets:** Hash passwords with `bcrypt` (`>= 12` rounds), `scrypt`, or `argon2`. Load session/JWT signing keys from environment variables; reject startup if missing.
- **Session cookies:** Set `httpOnly: true`, `secure: true` (in HTTPS), `sameSite: 'lax'` or `'strict'`, and bounded `maxAge`. Never store auth tokens in `localStorage`.
- **HTTP security headers:** Configure framework middleware (e.g., `helmet`, Next.js headers, Nginx/Cloudflare headers):
  - `Content-Security-Policy`: start from `default-src 'self'; script-src 'self'; object-src 'none'; base-uri 'self'`
  - `Strict-Transport-Security: max-age=31536000; includeSubDomains`
  - `X-Content-Type-Options: nosniff`
  - `X-Frame-Options: DENY` (or `frame-ancestors 'none'` in CSP)
  - `Referrer-Policy: strict-origin-when-cross-origin`
- **CORS:** Restrict `origin` to an explicit allowlist from config; never combine `*` with `credentials: true`.
- **Rate limiting and errors:** Apply strict rate limits on auth endpoints (backed by a shared store across multi-instance/serverless deployments) and return generic error responses without stack traces.

### 4. Harden SSRF, Uploads, Filesystem Paths, and LLM Inputs

- **SSRF protection:** For server-side URL fetches (webhooks, proxies, imports), allowlist `https:` scheme and approved hosts, disable redirects (`redirect: 'error'`), resolve all DNS records, and reject loopback, private, and link-local (`169.254.169.254`) IPv4/IPv6 ranges (pinning resolved IPs on high-risk paths).
- **File uploads:** Enforce byte-size limits, inspect magic bytes from content (not client `Content-Type` or extension), rename stored files, and store outside the web root.
- **Destructive file paths:** Resolve symlinks (`realpath`), confirm the resolved path sits at least one level under an allowlisted root, and verify ownership before delete/move/overwrite.
- **AI/LLM features:** Treat model output as untrusted input (validate against a schema and encode before DB/DOM/shell use); keep secrets, full system prompts, and cross-tenant data out of untrusted contexts.

### 5. Harden Secrets, Dependencies, and Privacy

- Keep real `.env*` files gitignored and commit only placeholder `.env.example` templates.
- Block unreviewed package install scripts during installs (`npm ci --ignore-scripts` or lockfile-pinned policies) and check staged diffs before committing:
  - PowerShell: `git diff --cached | Select-String -Pattern "password|secret|api[_-]?key|token|BEGIN .*PRIVATE KEY"`
  - Bash: `git diff --cached | grep -inE "password|secret|api[_-]?key|token|BEGIN .*PRIVATE KEY"`
- Minimize PII collection to stated purposes with explicit TTL/deletion paths across primary stores, caches, and logs.

### 6. Verify Post-Hardening Build and Controls

1. Re-run the project's build and test suite and confirm zero regressions.
2. If running a local server, inspect response headers (`Invoke-WebRequest` in PowerShell or `curl -sSI` in Bash) and `Set-Cookie` attributes to verify controls are active in practice.
3. **Pure-agent fallback (when CLI scanners or a live local server are absent):** Audit security middleware ordering, header config files (`helmet`, `next.config.*`, `_headers`, Nginx/Caddy configs), `Set-Cookie` option objects, CORS origin arrays, and route validation schemas directly in source code, and list any runtime-only checks as unverified.

## Output Format

- **Controls Applied (`file:line`):** Hardened headers, validation, auth, SSRF, or dependency rules added.
- **Verification Results:** Exact pre/post build, test, secret-grep, and local header checks with exit codes.
- **Deferred / Ask-First Items:** Any auth, CORS, or deployment-layer changes requiring owner approval or hosting config.

## Attribution

Adapted from Addy Osmani `security-and-hardening` (`https://github.com/addyosmani/agent-skills/blob/main/skills/security-and-hardening/SKILL.md`), licensed under MIT (`Copyright (c) 2025 Addy Osmani`).
