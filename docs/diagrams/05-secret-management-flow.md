# Secret Management Flow

```mermaid
sequenceDiagram
    participant Dev as Developer
    participant KV as Azure Key Vault
    participant Pipe as Azure Pipeline
    participant MI as Managed Identity
    participant App as App Service

    Dev->>KV: Store secret (DB-PASSWORD)
    Note over Dev,App: Secret NEVER stored in code, repo, or pipeline YAML
    Pipe->>KV: Read via variable group (service connection identity)
    KV-->>Pipe: Secret at runtime only
    App->>MI: Request token
    MI-->>App: Access token
    App->>KV: Get secret using token
    KV-->>App: Secret (no credential in app)
```

Secrets live **only** in Key Vault and are fetched at runtime via managed identity.
