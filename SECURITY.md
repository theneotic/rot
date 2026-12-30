# Security Policy

## Supported Versions

Only the latest release line receives security updates and binary patches:

| Version | Supported |
| :--- | :---: |
| `v1.3.x` | Yes |
| `< v1.3.0` | No |

---

## Reporting a Vulnerability

If you discover a security vulnerability in **Rot** (including prebuilt `rotc` / `rotc_self` binaries, generated native/C99/JS output, `raw { ... }` safety boundaries, or the installer script):

1. **Preferred — Private Disclosure via GitHub Security Advisories:**
   - Use the **Security → Advisories → Report a vulnerability** flow at:
     `https://github.com/theneotic/rot/security/advisories/new`
   - Please do **not** publish exploit details publicly before a fix or advisory is ready.

2. **Alternative — GitHub Issues (Non-Sensitive Bugs Only):**
   - For non-sensitive safety bugs or compiler crashes without active security impact, you may open an issue at `https://github.com/theneotic/rot/issues`.

### What to Include

- Affected version (`rotc --version`) and platform
- Target backend (`--native`, `--web`, `--html`, or C99)
- Minimal `.rot` reproduction or steps to reproduce
- Impact assessment (e.g., memory corruption outside `raw`, sandbox/escape issue, code execution)

We aim to acknowledge vulnerability reports within **72 hours** and provide remediation updates as soon as a fix is verified.
