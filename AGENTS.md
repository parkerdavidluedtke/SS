# AGENTS.md

Guidance for AI agents working in this repository.

## Project status

**Secure System (SS)** is described in `README.md` as a personal Mac mini cybersecurity toolkit (time-series tools/nodes for scanning, screening, securing, etc.). As of the initial commit, the repository contains only `README.md` and a standard Python `.gitignore` — no application source, dependency manifests, Docker/Compose, CI, or runnable services.

## Standard commands (when code exists)

| Task | Command | Notes |
|------|---------|--------|
| Install deps | TBD | Add `pyproject.toml` or `requirements.txt` when implementing |
| Lint | TBD | Add ruff/flake8/mypy config as appropriate |
| Test | TBD | Add pytest or project test runner |
| Run app | TBD | Document in README when entrypoints exist |

Until manifests and scripts land, there is nothing to lint, test, build, or run beyond verifying the repo and host toolchain.

## Intended direction (from README + `.gitignore`)

- **Platform:** Mac mini (primary); cloud VMs can develop portable Python/shell components but cannot run macOS-only security APIs locally.
- **Stack bias:** Python (Django/Flask/Celery patterns appear only in generic `.gitignore` comments, not project config).

## Related ecosystems (research)

When implementing, these open-source Mac security projects are useful references (not dependencies of this repo):

- [usnistgov/macos_security](https://github.com/usnistgov/macos_security) — mSCP baselines (YAML + Python)
- [fullstacksushil/mac-security-audit](https://github.com/fullstacksushil/mac-security-audit) — single-file Mac Mini / AI workstation audit script
- [dredozubov/hazmat](https://github.com/dredozubov/hazmat) — macOS agent containment (Go + shell)

## Mac scripts

| Script | Purpose |
|--------|---------|
| `scripts/mac-firewall-audit-bind.sh` | Enable firewall; log `bound_user`, `bound_uid`, Hardware UUID, optional pasted audit text |

Run on the Mac mini as your user: `sudo ./scripts/mac-firewall-audit-bind.sh` (not from `sudo su`).

## Cursor Cloud specific instructions

- **No services to start** in this checkout: there are no `docker-compose` files, dev servers, databases, or workers.
- **Update script** is a no-op (`true`) until dependency files exist; do not add `pip install` or similar until `requirements.txt` / `pyproject.toml` is committed.
- **Smoke check:** `python3 --version`, `git status`, and reading `README.md` are sufficient to confirm the workspace; full E2E requires application code and Mac-specific run instructions.
- **Python on the VM:** Python 3.12+ is available system-wide; prefer a project virtualenv once dependencies are defined.
- **Do not assume hot reload** for processes that do not exist yet; when adding a long-running service, document its start command here.
