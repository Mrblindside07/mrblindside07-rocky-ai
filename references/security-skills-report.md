# Web and Application Security Skills Evaluation Report

**Inspection Date:** 2026-12-30
**Target Repository:** `D:\The Code\mrblindside07-rocky-ai`
**Staged Packages Location:** `D:\The Code\mrblindside07-rocky-ai\templates\security-skills\`
**Status:** Staged for user review and confirmation (zero active `skills/`, rule files, or GitHub remotes modified).

## 1. Executive Summary

To cover web and application vulnerability detection, security hardening, and patching/remediation verification without bloating per-turn context or duplicating existing review skills, we evaluated **13 upstream `SKILL.md` specifications across 6 public GitHub repositories** and distilled a complementary, self-contained **3-skill triad**:

| Staged Skill | Security Pillar | Upstream Origin & License | Added Header Tokens |
|---|---|---|---|
| `sec-scan` | Vulnerability detection, OWASP Top 10, secrets, lockfile CVEs, local HTTP checks | `cloudflare/security-audit-skill` (`MIT`) + `--metrics=off` Semgrep safety | `+50` (`177` header chars) |
| `sec-harden` | Preventive hardening (CSP/HSTS/CORS/cookies, auth/RBAC, SSRF, schemas, PII) | `addyosmani/agent-skills` `security-and-hardening` (`MIT`) | `+51` (`181` header chars) |
| `sec-fix` | Minimal invariant patching and baseline-vs-patched exploit/variant/suite proof | `trailofbits/skills` `post-patch-validation` (`CC-BY-SA-4.0`) | `+49` (`176` header chars) |
| **Combined Triad** | **Full lifecycle: Detect, Harden, Patch & Verify** | **3 self-contained `SKILL.md` drafts** | **`+148`** (`534` chars total via `ceil(534 / 3.61)`) |

Note on combined rounding: `ceil(534 / 3.61) = 148` added tokens (`< 150` ceiling), lifting the 25-skill baseline from `1,765` tokens (`8.825%` of `20,000`) to `1,913` projected tokens (`9.565%` of `20,000`, strictly `< 9.6%`).

## 2. Inspected Upstream Repositories and `SKILL.md` Specifications

All repositories, `LICENSE` files, `SKILL.md` specifications, and companion scripts below were fetched directly from `api.github.com` and `raw.githubusercontent.com` on `2026-12-30`.

### 2.1 `cloudflare/security-audit-skill` (91,265 stars, `MIT`)
- **Repository:** `https://github.com/cloudflare/security-audit-skill`
- **Author / Maintainer:** Cloudflare, Inc.
- **License:** `MIT` (`https://raw.githubusercontent.com/cloudflare/security-audit-skill/main/LICENSE`)
- **Inspected `SKILL.md` (289 lines):** `https://raw.githubusercontent.com/cloudflare/security-audit-skill/main/skills/security-audit/SKILL.md` (blob: `https://github.com/cloudflare/security-audit-skill/blob/main/skills/security-audit/SKILL.md`)
- **Also Inspected:** `advise.cjs` (444 lines), `deps/scan-deps.cjs` (1,187 lines), `WEB-PROTOCOL-AND-AUTH.md`
- **Capabilities:** Trust-boundary hunting, diff/unit/lifecycle review, OSV/registry dependency CVE checking (with `--yes` gate), severity calibration, and false-positive elimination (no finding without a concrete lower-trust principal, entry point, and crossed boundary).
- **Dependencies & Trade-offs:** Upstream relies on Node.js helper scripts (`advise.cjs`, `scan-deps.cjs`), 20+ companion `.md` files, and 50 to 150 subagents for full-repo runs. Adapting its trust-boundary hunting core into standalone `sec-scan/SKILL.md` keeps the MIT high-signal audit discipline with zero multi-file or fleet overhead.

### 2.2 `addyosmani/agent-skills` (`security-and-hardening`, 127,501 stars, `MIT`)
- **Repository:** `https://github.com/addyosmani/agent-skills`
- **Author / Maintainer:** Addy Osmani
- **License:** `MIT` (`https://raw.githubusercontent.com/addyosmani/agent-skills/main/LICENSE`)
- **Inspected `SKILL.md` (217 lines):** `https://raw.githubusercontent.com/addyosmani/agent-skills/main/skills/security-and-hardening/SKILL.md` (blob: `https://github.com/addyosmani/agent-skills/blob/main/skills/security-and-hardening/SKILL.md`)
- **Also Inspected:** `references/hardening-patterns.md` (370 lines), `references/shared/security-checklist.md` (254 lines)
- **Capabilities:** STRIDE threat modeling, three-tier rules (`Always Do`, `Ask First`, `Never Do`), OWASP Top 10 (2025) and OWASP LLM Top 10 (2025), parameterized queries, XSS encoding, IDOR checks, `bcrypt`/`scrypt`/`argon2`, cookie flags, CSP/HSTS/CORS headers, SSRF allowlists + private IP rejection, symlink-safe path checks, install-script gating, and PII minimization.
- **Dependencies & Trade-offs:** Pure agent workflow (optional native `npm audit` / `pip-audit`). Upstream `SKILL.md` links to external `references/` files; folding the concrete controls directly into `sec-harden/SKILL.md` makes it 100% self-contained.

### 2.3 `trailofbits/skills` (6 Inspected Security Skills, 9,226 stars, `CC-BY-SA-4.0`)
- **Repository:** `https://github.com/trailofbits/skills`
- **Author / Maintainer:** Trail of Bits
- **License:** `CC-BY-SA-4.0` (`https://raw.githubusercontent.com/trailofbits/skills/main/LICENSE`)
- **Inspected `SKILL.md` Files:**
  1. **`post-patch-validation`** (262 lines): `https://raw.githubusercontent.com/trailofbits/skills/main/plugins/post-patch-validation/skills/post-patch-validation/SKILL.md` (blob: `https://github.com/trailofbits/skills/blob/main/plugins/post-patch-validation/skills/post-patch-validation/SKILL.md`). Covers 7-class baseline-vs-patched proof (`control`, `exploit`, `variant`, `behavior`, `regression`, `security`, `suite`), sibling root-cause variant checks, and honest `source`/`build`/`runtime` evidence labeling. Trade-off: upstream uses `uv`/Python scripts and Claude-specific `Workflow(...)` calls; adapted into cross-platform `sec-fix/SKILL.md` with required `CC-BY-SA-4.0` attribution and ShareAlike notice.
  2. **`differential-review`** (226 lines): `https://raw.githubusercontent.com/trailofbits/skills/main/plugins/differential-review/skills/differential-review/SKILL.md`. Git-blame diff security review and caller blast-radius scoring. Trade-off: overlaps local `ponytail-review` and links to 4 external `.md` files plus a subagent.
  3. **`sharp-edges`** (294 lines): `https://raw.githubusercontent.com/trailofbits/skills/main/plugins/sharp-edges/skills/sharp-edges/SKILL.md`. API/config footgun analysis. Trade-off: narrow scope and 15+ external reference links.
  4. **`static-analysis/semgrep`** (274 lines, plus `scripts/run-scans.sh` 787 lines): `https://raw.githubusercontent.com/trailofbits/skills/main/plugins/static-analysis/skills/semgrep/SKILL.md`. Semgrep orchestration enforcing `--metrics=off` (prevents default CLI telemetry) and explicit plan approval. Trade-off: hard dependency on `semgrep`, `uv`, and POSIX Bash `run-scans.sh`.
  5. **`patching-bugs`** (153 lines): `https://raw.githubusercontent.com/trailofbits/skills/main/plugins/patching-bugs/skills/patching-bugs/SKILL.md`. Multi-agent patch workflow coupled to `regression-hunt`, `uv`, and HTML report rendering. Trade-off: unnecessarily heavy compared to `post-patch-validation`.
  6. **`supply-chain-risk-auditor`** (123 lines): `https://raw.githubusercontent.com/trailofbits/skills/main/plugins/supply-chain-risk-auditor/skills/supply-chain-risk-auditor/SKILL.md`. Dependency metadata audit (`npm`, `PyPI`, `Go`) via `uv` and `gh` CLI. Trade-off: unsupported for `yarn.lock`/`pnpm-lock.yaml` and omits source scanning.

### 2.4 `semgrep/skills` (2 Inspected Skills, 366 stars, `Semgrep Rules License v1.0`)
- **Repository:** `https://github.com/semgrep/skills`
- **Author / Maintainer:** Semgrep, Inc.
- **License:** `Semgrep Rules License v1.0` (`https://raw.githubusercontent.com/semgrep/skills/main/LICENSE`)
- **Inspected `SKILL.md` Files:**
  1. **`code-security`** (83 lines): `https://raw.githubusercontent.com/semgrep/skills/main/skills/code-security/SKILL.md`. Thin index linking to 28 unbundled `rules/*.md` files.
  2. **`semgrep`** (322 lines): `https://raw.githubusercontent.com/semgrep/skills/main/skills/semgrep/SKILL.md`. Semgrep CLI/MCP scanning and YAML rule writing. Trade-off: uses `semgrep --config auto` without `--metrics=off` and requires Semgrep CLI/MCP plus a restrictive rules license.

### 2.5 `lufox-digital/security-audit-skill` (87 stars, `MIT AND CC-BY-SA-4.0`)
- **Repository:** `https://github.com/lufox-digital/security-audit-skill`
- **Author / Maintainer:** Lufox Digital GmbH
- **Inspected `SKILL.md` (76 lines):** `https://raw.githubusercontent.com/lufox-digital/security-audit-skill/main/skills/security-audit/SKILL.md`
- **Trade-offs:** Broad OWASP/IaC/CWE checklist, but heavily focused on PHP/TYPO3 and coupled to Bash-only scripts, `uv` Python 3.12+ hooks, and external `references/*.md` files.

### 2.6 `edwinsamar/skills` (`MIT`) and `zavora-ai/skill-security-vulnerability-management` (`Apache-2.0`)
- **`edwinsamar/skills` (`security-hardening`, 75 lines, 0 stars, `MIT`):** `https://raw.githubusercontent.com/edwinsamar/skills/main/skills/security-hardening/SKILL.md`. Concise hardening checklist, superseded in depth by `addyosmani/agent-skills`.
- **`zavora-ai/skill-security-vulnerability-management` (50 lines, 1 star, `Apache-2.0`):** `https://raw.githubusercontent.com/zavora-ai/skill-security-vulnerability-management/main/SKILL.md`. Hard-coupled to an external `mcp-security-advisory` MCP server.

## 3. Supply-Chain Vetting Findings

All 13 `SKILL.md` files and 7 companion scripts/references (`advise.cjs`, `scan-deps.cjs`, `run-scans.sh`, `WEB-PROTOCOL-AND-AUTH.md`, `hardening-patterns.md`, `security-checklist.md`) passed pattern and manual auditing:

- **`curl | bash` / `wget | sh` / unpinned remote installers:** `0` findings across all inspected files.
- **Telemetry / outbound network endpoints:**
  - `semgrep/skills` (`semgrep/SKILL.md`) recommends `semgrep --config auto` without `--metrics=off` (Semgrep phones home by default). Staged `sec-scan` explicitly requires `--metrics=off` and explicit rulesets whenever `semgrep` is invoked.
  - `cloudflare/security-audit-skill` (`scan-deps.cjs`) queries `api.osv.dev` and public package registries only with explicit `--yes` consent and filters out private scopes. Staged `sec-scan` requires user confirmation before running `npm audit`, `pip-audit`, or `osv-scanner`.
- **Blanket `allowed-tools: Bash(*)`:** `0` findings across all inspected files. None of the staged `SKILL.md` drafts include `Bash(*)` or Claude-only `hooks`.
- **Unvalidated `!command` shell injection:** `0` findings across all inspected files; strictly excluded from all staged `SKILL.md` drafts.
- **Registry provenance caution:** Public security advisories (December 2026) documented trojanized skills on community leaderboards such as `skills.sh`. All staged drafts trace exclusively to canonical upstream GitHub repositories (`cloudflare`, `addyosmani`, `trailofbits`).

## 4. Overlap Analysis Against Existing Repository Skills

| Existing Skill | Current Scope & Limitations | Overlap Verdict |
|---|---|---|
| `skills/ponytail-audit/SKILL.md` (tracked, 122 chars) | Whole-repo code quality audit (`Bug`, `Risk`, `Scale`, `Missing test`, `Speed`, `Lean`). Contains only one brief `Risk` line for injection/secrets/weak randomness; read-only; lacks OWASP Top 10/API/LLM depth, CSP/HSTS/CORS/cookie checks, lockfile CVE reachability, hardening, or patch verification. | **Low overlap.** `sec-scan` handles deep security auditing and CVE/HTTP checks. |
| `skills/ponytail-review/SKILL.md` (tracked, 121 chars) | Read-only diff review for bugs, scale, missing tests, and lean code. | **Low overlap.** Does not cover preventive hardening or baseline-vs-patched exploit/variant proof. |
| `skills/deploy/SKILL.md` (untracked, 326 chars) | 7-stage deploy checklist; Stage 2 checks only `.env`, `.gitignore`, privacy page, and 3 basic key regexes. | **Negligible overlap.** `sec-scan` and `sec-harden` deliver real audit and hardening rigor prior to Stage 2 sign-off. |
| `skills/audit/SKILL.md` & `skills/site-review/SKILL.md` (untracked) | Workspace Four Cs audit and Rielcode client website quoting/inventory. | **Zero overlap.** |

## 5. Frontmatter and Header-Token Budget Measurements

Calibrated baseline (`25` tracked skills in `git ls-files skills/`): `6,370` serialized `<skills>` header chars excluding trailing newlines (`6,395` including newlines), `1,765` baseline header tokens (`8.825%` of `20,000` budget; `3.61` chars/token). Python/`tiktoken` is not installed on PATH on this host, so `ceil(chars / 3.61)` is the authoritative measurement.

| Skill Slug | `desc_chars` | `frontmatter_chars` | `simulated_header_line_chars` | Lines | License |
|---|---|---|---|---|---|
| `sec-scan` | `100` | `136` | `177` | `75` | `MIT` |
| `sec-harden` | `100` | `138` | `181` | `70` | `MIT` |
| `sec-fix` | `101` | `136` | `176` | `64` | `CC-BY-SA-4.0` |
| **Added Total** | **`+301`** | **`+410`** | **`+534`** | `209` | `MIT` + `CC-BY-SA-4.0` |

- **Authoritative Added Header Tokens:** `ceil(534 / 3.61) = 148` tokens (strictly `< 150` target).
- **Projected Active Total (28 tracked skills):** `1,765 + 148 = 1,913` tokens (`6,904` serialized header chars; **`9.565%`** of `20,000` budget, strictly `< 9.6%`).
- **Operator Awareness (Decoupled Live Directory):** `C:\Users\mrblindside07\.gemini\config\skills` currently exists as a decoupled 33-subdirectory folder (`9,242` serialized chars excluding newlines, `~2,561` tokens at `3.61` chars/token), not a junction to `D:\The Code\mrblindside07-rocky-ai\skills` (`61` subdirectories, `36` untracked). Installing these 3 skills locally adds `+534` chars (`+148` tokens) to that live folder (`9,776` chars, `~2,709` tokens) until extra untracked folders are triaged.
- **Alternative 2-Skill Consolidation Option:** If wider token headroom is preferred over separate `MIT` and `CC-BY-SA-4.0` skill boundaries, `sec-harden` and `sec-fix` can be merged into one `sec-harden-fix` skill under `CC-BY-SA-4.0` alongside `sec-scan`, reducing added overhead to `~110` to `115` tokens (`~9.4%` of `20,000`). The 3-skill triad is recommended as default for clean single-responsibility triggering and isolated licensing.

## 6. Confirmation-Gated Installation and Sync Instructions

Do **not** install or push until the user explicitly confirms which staged skills to activate.

### Critical Warnings for Current Repository State

1. **DO NOT run `setup-windows.ps1`:** That script executes `Remove-Item -Recurse -Force` on `C:\Users\mrblindside07\.gemini\config\skills` and replaces it with a directory junction to `D:\The Code\mrblindside07-rocky-ai\skills`, which would immediately expose all 61 repo subdirectories (including 36 untracked folders) into active context.
2. **DO NOT run `sync.ps1 -Action push`:** That script runs `git add .` and would stage 36+ untracked skill folders, `skills/.datacloud_skills_manifest`, and cloud-conflict duplicates (`CLAUDE (1).md`, `GEMINI (1).md`, `*(1).md`). Use selective `git add <paths>` only after reviewing status.

### Step-by-Step Installation After User Confirmation

1. **Copy confirmed skill folders into the repository and decoupled live directories:**
   ```powershell
   $slugs = @('sec-scan', 'sec-harden', 'sec-fix')
   foreach ($s in $slugs) {
     Copy-Item -Recurse -Force "D:\The Code\mrblindside07-rocky-ai\templates\security-skills\$s" "D:\The Code\mrblindside07-rocky-ai\skills\"
     Copy-Item -Recurse -Force "D:\The Code\mrblindside07-rocky-ai\templates\security-skills\$s" "C:\Users\mrblindside07\.gemini\config\skills\"
     if (Test-Path "C:\Users\mrblindside07\.claude\skills") {
       Copy-Item -Recurse -Force "D:\The Code\mrblindside07-rocky-ai\templates\security-skills\$s" "C:\Users\mrblindside07\.claude\skills\"
     }
   }
   ```
   (Optional alternative: create per-skill directory junctions from `C:\Users\mrblindside07\.gemini\config\skills\<slug>` to `D:\The Code\mrblindside07-rocky-ai\skills\<slug>` instead of copying.)
2. **Register the new skills in all instruction and rule targets (only upon explicit user confirmation):**
   - `D:\The Code\mrblindside07-rocky-ai\GEMINI.md`
   - `D:\The Code\mrblindside07-rocky-ai\CLAUDE.md`
   - `D:\The Code\mrblindside07-rocky-ai\rules\GEMINI.md`
   - `C:\Users\mrblindside07\.gemini\config\GEMINI.md`
   - `C:\Users\mrblindside07\.gemini\config\CLAUDE.md`
   - `C:\Users\mrblindside07\.claude\CLAUDE.md` (if `.claude` is active)
3. **Selective Git commit and push (only upon explicit user confirmation):**
   ```powershell
   git -C "D:\The Code\mrblindside07-rocky-ai" add references/security-skills-report.md templates/security-skills/ skills/sec-scan/ skills/sec-harden/ skills/sec-fix/ GEMINI.md CLAUDE.md rules/GEMINI.md
   git -C "D:\The Code\mrblindside07-rocky-ai" status -sb
   git -C "D:\The Code\mrblindside07-rocky-ai" commit -m "Add verified web/app security skills (sec-scan, sec-harden, sec-fix)"
   git -C "D:\The Code\mrblindside07-rocky-ai" push
   ```
