# Repo rules: Emruz/emruz-brand

Tier: **Full** (public repo, organization on the Free plan). GitHub can enforce rulesets, required checks, code scanning, secret scanning and push protection.

Run 2026-12-17 by repo-rules-audit for #14. Read-only. Reads the session's API proxy refused were run by the owner on 2026-12-17 and are marked "owner read".

| # | Check | Result | Read |
|---|---|---|---|
| 1 | Branch rules on main (PR required, no force push or deletion) | Fail | No rulesets (`[]`), branch not protected (404) |
| 2 | Required checks vs workflow jobs | Not applicable | No `.github/workflows/`, so no checks to require. Add `pr-review-record` and any test job once a workflow exists and has run green |
| 3 | CODEOWNERS | Not applicable | None. The repo holds brand JSON, docs and assets: no auth, payments, deletion, migrations or workflows. Add one with the first workflow or ship script (code owner review stays off, solo repo) |
| 4 | Secret scanning and push protection | Fail | Both disabled (`security_and_analysis`). Free on public repos |
| 5 | Dependabot alerts | Fail | Owner read: vulnerability alerts disabled (404). No package manifests today, so this guards future ones |
| 6 | Access | Pass | Owner read: push only shahinpirooz, 0 deploy keys, 0 webhooks |
| 7 | Org 2FA | Fail | Owner read: org Emruz plan free, two_factor_requirement_enabled false |
| 8 | Actions permissions | Fail | Owner read: default token write, Actions can approve PRs. No workflows yet, so nothing breaks if set to read |
| 9 | Repo settings | Pass | auto-merge off, delete_branch_on_merge off, forking allowed (public repo) |
| 10 | Tokens and backup | Owner to confirm | No classic `repo` tokens: to confirm. Backup or mirror: none recorded |

## Fix commands

Default branch ruleset (solo repo: 0 approvals, code owner review off; no required checks until a workflow exists):

```sh
gh api -X POST repos/Emruz/emruz-brand/rulesets --input LAUNCH/ruleset-main.json
```

Security settings:

```sh
gh api -X PATCH repos/Emruz/emruz-brand -f 'security_and_analysis[secret_scanning][status]=enabled' -f 'security_and_analysis[secret_scanning_push_protection][status]=enabled'
gh api -X PUT repos/Emruz/emruz-brand/vulnerability-alerts
gh api -X PUT repos/Emruz/emruz-brand/actions/permissions/workflow -f default_workflow_permissions=read -F can_approve_pull_request_reviews=false
```

Org 2FA: github.com/organizations/Emruz/settings/security, "Require two-factor authentication" (turn on 2FA on your own account first; members without it are removed).

Tokens: revoke any classic token with `repo` scope (github.com/settings/tokens). Backup: mirror the repo somewhere you control, for example a periodic `git clone --mirror`.

## Upgrade triggers

None apply: public repo (Full tier on Free), one person with push access, not sold. Staying on Free is fine.

## Verdict

Enforced on GitHub today: nothing on main. Enforced locally once hooks are on: gitleaks on commit, no pushes to main, no force pushes, and the review record check before ship. Open: the main ruleset, secret scanning and push protection, Dependabot alerts, Actions token permissions, org 2FA, tokens and backup.
