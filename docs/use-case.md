# 01 - Use Case and Scope

## Problem

During an incident, on-call engineers spend time searching runbooks, wiki pages and old incident notes for the right procedure. The information exists but is spread across several places and is often out of date or hard to find under pressure.

## Proposed solution

A read-only assistant that answers questions from a curated set of runbooks and summarizes incident notes pasted by the engineer. Answers include a reference to the source document so the engineer can verify them.

## Users

- On-call engineers (primary)
- Support engineers triaging customer-reported issues

## Inputs and outputs

| Input | Output |
|-------|--------|
| Free-text question | Answer with source document references |
| Pasted incident timeline or chat log | Short summary: impact, timeline, suspected cause, open actions |

## In scope (v1)

- Question answering over runbooks stored in S3 (Markdown)
- Incident summary from pasted text
- Source citations in every answer
- Request/response logging for audit

## Out of scope (v1)

- Any write action (no tickets, no restarts, no config changes)
- Access to real monitoring, ticketing or production systems
- Real company data. All runbooks in this repo are fictional sample data.
- Multi-turn memory across sessions
- Web UI (API only, tested with curl or a small CLI)

## Constraints

- Read-only: the agent has no tool that changes state
- Private networking only for calls from the agent to AWS services (VPC endpoints, no NAT)
- Everything deployable and destroyable through Terraform
- Keep monthly cost low enough for a personal AWS account

## Example questions

| # | Question | Expected answer type |
|---|----------|----------------------|
| 1 | Users get HTTP 502 on portal login. What should I check first? | Ordered checklist from the login runbook, with source |
| 2 | How do I roll back the last deployment of the auth service? | Rollback steps from the deployment runbook, with source |
| 3 | Database connection pool is exhausted. What are the likely causes? | List of causes and mitigations from the DB runbook |

| 5 | Is there a runbook for expired TLS certificates? | Yes/no with link to the document, or a clear "not found" |

Question 5 matters: when nothing relevant is found, the agent should say so instead of guessing.

## Open questions

- Vector store for the Knowledge Base. OpenSearch Serverless has a high minimum cost, so evaluate S3 Vectors or Aurora Serverless (pgvector) first.
- API authentication: Cognito JWT authorizer or IAM auth on API Gateway.