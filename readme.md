# secure-bedrock-agent

A read-only AI assistant for on-call engineers. It answers questions from runbooks and cites the source document, so you get to the right troubleshooting steps faster.

Built on AWS Bedrock, deployed with Terraform, and checked by a GitHub Actions pipeline with security scanning.

## How it works

1. An engineer sends a question to the API.
2. A Lambda running in a private VPC calls Bedrock.
3. Bedrock searches the runbooks in a Knowledge Base (S3) and returns an answer with sources.
4. Guardrails filter prompts and responses.

Details: [data flow diagram](docs/02-data-flow.md)

## Stack

- AWS: Bedrock, Lambda, API Gateway, S3, VPC endpoints, KMS, CloudWatch
- Terraform
- Python
- GitHub Actions (fmt, validate, Checkov, gitleaks, Bandit)

## Security

- Read-only agent, no write actions
- Least-privilege IAM, one role per function
- No NAT or internet route, AWS calls go through VPC endpoints
- No static AWS keys, CI uses GitHub OIDC

Details: [threat model](docs/03-threat-model.md)

## Docs

- [Use case](docs/use-case.md)
- [Data flow](docs/data-flow.md)
- [Threat model](docs/threat-model.md)

## Status

In progress.

- [x] Use case, data flow, threat model
- [ ] Terraform baseline (state, VPC, endpoints)
- [ ] Agent runtime and Knowledge Base
- [ ] Guardrails
- [ ] CI security pipeline
- [ ] Observability and cost controls


## Note

All runbooks in this repo are sample data.
