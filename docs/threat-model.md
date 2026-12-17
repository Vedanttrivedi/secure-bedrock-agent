# 03 - Threat Model

Method: STRIDE, applied to the data flow in `02-data-flow.md`. This is a v1 threat model covering the three risks that drive most design decisions. Other risks (cost abuse, log exposure, dependency vulnerabilities) are handled by standard controls in the observability and CI stories.

Rating: L / M / H for likelihood and impact.

## Threats

| ID | Threat | STRIDE | Likelihood | Impact | Mitigation | Implemented in |
|----|--------|--------|------------|--------|------------|----------------|
| T1 | Prompt injection. A user, or a poisoned runbook in the Knowledge Base, includes instructions that override the system prompt or leak it. | Tampering, Info disclosure | H | M | Bedrock Guardrails prompt-attack filter. No secrets in the system prompt. Agent is read-only, so the worst case is a wrong answer. Runbook bucket is versioned with restricted write access. Injection test cases documented. | Guardrails story |
| T2 | Over-permissioned IAM. The Lambda role has more access than it needs, so a bug or compromise reaches other resources. | Elevation of privilege | M | H | Dedicated role per function. No wildcard actions or resources. Checkov in CI fails the build on violations. | Least-privilege story, CI story |
| T3 | Leaked pipeline credentials. Long-lived AWS keys stored in GitHub are stolen and used against the account. | Spoofing, Elevation of privilege | M | H | GitHub OIDC with a role limited to this repo and branch. No static keys. gitleaks scan on every PR. | CI story |

## Residual risks

- Prompt injection cannot be fully blocked by filters. Keeping the agent read-only limits the impact.
- Model answers can be wrong. Every answer cites a source so the engineer can verify it.
