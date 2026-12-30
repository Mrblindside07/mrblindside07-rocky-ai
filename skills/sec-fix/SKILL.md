---
name: sec-fix
description: Use to apply minimal security patches and verify fixes against exploits, root variants, and rechecks.
---

## Scope and Guardrails

- **Targeted remediation and verification:** Fix confirmed vulnerabilities or CVEs with minimal diffs, and validate human or AI-generated security patches before acceptance or merge.
- **Local/authorized execution only:** Run reproducer harnesses and test suites only in local or explicitly authorized environments with dummy fixtures. Never probe live production systems.
- **Minimal invariant patch rule:** Fix the underlying security invariant at the last trusted decision point without unrelated refactoring.
- **Safe dependency upgrades:** Never run forced breaking auto-fixes (`npm audit fix --force`) blindly; inspect version ranges, changelogs, lockfile diffs, and tests.
- **Honest evidence labeling:** Label verified scope strictly as `source`, `build`, or `runtime`. Report unexecuted runtime checks as `needs_validation`.

## Step-by-Step Workflow

### 1. Pin Baseline and Reproduce Before Editing

1. Record the vulnerable base state (`git rev-parse HEAD` or clean diff snapshot) and run the project's existing build/test command to establish a clean baseline.
2. Write or run a minimal local check proving the vulnerability on the unpatched baseline (or trace the exact failing safety assertion in source if runtime execution is unavailable).
3. Confirm the baseline failure is caused by the security assertion itself, not a broken import or missing fixture.

### 2. Map Root-Cause Variants and Sibling Paths

Before writing the patch, trace all code sharing the same root cause so the fix does not block only one payload:
- Sibling routes, handlers, RPC methods, or callers of the vulnerable helper
- Alternate encodings, negative/zero/empty boundary inputs, and error or cleanup paths
- Bypass paths (alternate content types, case differences, symlink/path normalization gaps)

### 3. Apply Minimal Invariant Patch

1. Implement the smallest source change (or pinned dependency upgrade) that enforces the required security invariant across the primary site and discovered sibling sites.
2. Avoid adding unnecessary wrapper layers, broad try/catch suppression, or unrelated edits outside the finding scope.

### 4. Verify Across All Required Proof Classes

Check every applicable dimension against the patched code (and compare against baseline behavior):

1. **Control:** Benign input exercises the changed component and succeeds on both base and patched code.
2. **Exploit:** Original security assertion fails on base and passes on patched code.
3. **Variant:** At least one distinct root-cause sibling or boundary variant fails on base and passes on patched code.
4. **Behavior:** Unaffected legitimate user behavior produces identical output before and after the patch.
5. **Regression and Security:** Targeted non-security edge cases pass, and the patch introduces no new weakness (e.g., ReDoS, open redirect, broken auth).
6. **Project Suite & Dependency Re-Check:** Run the full local test/build suite (`npm test`, `pytest`, `go test ./...`, etc.) and re-verify lockfile audits offline or with user consent if patching a CVE.

### 5. Cross-Platform Verification Commands

- **Check diff scope:**
  - PowerShell / Bash: `git diff --stat` and `git diff`
- **Re-run test suite:**
  - Node.js: `npm test` (with `npm_config_offline=true` when offline)
  - Python: `pytest` (with `PIP_NO_INDEX=1` when installing local wheels)
  - Go: `go test ./...` (with `GOTOOLCHAIN=local GOPROXY=off` when offline)
- **Fallback when runtime execution is unavailable:** Document exact source-level invariant checks across all callers and mark runtime exploit/variant items `needs_validation` with the exact reproduction command for the owner.

## Output Format

- **Root Cause & Patch (`file:line`):** Invariant enforced and minimal files/lines changed (or dependency version bumped).
- **Verification Matrix:** Pass/fail status and exact command + exit code for `Control`, `Exploit`, `Variant`, `Behavior`, `Regression`, and `Suite`, plus highest honest evidence level (`runtime`, `build`, or `source`).
- **Validation Gaps:** Any unexecuted checks or external deployment assumptions marked `needs_validation`.

## Attribution and License Notice

Adapted from Trail of Bits `post-patch-validation` (`https://github.com/trailofbits/skills/blob/main/plugins/post-patch-validation/skills/post-patch-validation/SKILL.md`), created by Trail of Bits and licensed under Creative Commons Attribution-ShareAlike 4.0 International (`CC-BY-SA-4.0`, `https://creativecommons.org/licenses/by-sa/4.0/`). Under ShareAlike terms, derivatives of `sec-fix/SKILL.md` must retain attribution and be distributed under `CC-BY-SA-4.0` or a compatible license.
