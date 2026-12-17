# 02 - Data Flow and Trust Boundaries

## Diagram

```mermaid
flowchart LR
    user([Engineer])

    subgraph internet[Zone 1: Internet / untrusted]
        user
    end

    subgraph aws[AWS account]
        apigw[API Gateway<br/>+ authorizer]

        subgraph vpc[Zone 2: VPC, private subnets]
            agent[Agent Lambda<br/>Python]
            vpce[VPC endpoints<br/>Bedrock, S3, Logs,<br/>Secrets Manager]
        end

        subgraph managed[Zone 3: AWS managed services]
            guard[Bedrock Guardrails]
            llm[Bedrock model<br/>Converse API]
            kb[Bedrock Knowledge Base]
            s3[(S3<br/>runbooks)]
            logs[(CloudWatch Logs)]
        end
    end

    user -- "1. question (HTTPS)" --> apigw
    apigw -- "2. validated request" --> agent
    agent -- "3. via endpoint" --> vpce
    vpce --> guard
    guard -- "4. filtered prompt" --> llm
    llm -- "5. retrieve" --> kb
    kb -- "6. read" --> s3
    llm -- "7. answer + citations" --> guard
    guard -- "8. filtered response" --> agent
    agent -- "9. response" --> apigw
    apigw -- "10. answer" --> user
    agent -. "audit logs" .-> logs
```

## Trust boundaries

| Boundary | Between | Why it matters |
|----------|---------|----------------|
| TB1 | Internet and API Gateway | All user input is untrusted |
| TB2 | API Gateway and VPC | Only authenticated, size-limited requests reach the Lambda |
| TB3 | VPC and AWS managed services | Traffic stays on the AWS network through VPC endpoints |
| TB4 | Model and Knowledge Base content | Retrieved runbook text is data, not instructions, but the model cannot reliably tell them apart |

## Data crossing each boundary

| Flow | Data | Sensitivity |
|------|------|-------------|
| 1 to 2 | User question, pasted incident text | May contain internal hostnames or customer identifiers |
| 3 to 4 | Prompt = system prompt + question + retrieved chunks | Contains runbook content |
| 6 | Runbook documents | Internal (fictional in this repo) |
| 7 to 10 | Generated answer with citations | Derived from the above |
| Logs | Request metadata, tool calls, guardrail results | Should not store full prompts with sensitive data without review |

## Notes

- The agent Lambda has no internet route. Every AWS call goes through an interface or gateway endpoint.
- The model is not given any tool that writes data in v1. Retrieval through the Knowledge Base is the only data access.
- Source for this diagram is the Mermaid block above. If an exported PNG is needed, generate it from this block and commit both.