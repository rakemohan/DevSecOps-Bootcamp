# Code to Cloud Security

```mermaid
flowchart LR
    Dev[Developer] -->|signed commit| Repo[Azure Repos\nbranch policy]
    Repo --> Pipe[Azure Pipeline\nsecurity gates]
    Pipe -->|managed identity| ACR[Azure Container Registry\nsigned image + scan]
    Pipe -->|Bicep/ARM| ARM[Azure Resource Manager\nPolicy as Code]
    ACR --> App[App Service / AKS]
    ARM --> App
    KV[Key Vault] -->|managed identity| App
    App --> Mon[Azure Monitor + Defender for Cloud]
    Mon -.alerts.-> Dev

    classDef az fill:#e3f2fd,stroke:#1565c0;
    class Repo,Pipe,ACR,ARM,App,KV,Mon az;
```

Trust flows from a **signed commit** all the way to a **monitored** runtime, with no stored
secrets (managed identity + Key Vault).
