# Secure SDLC

```mermaid
flowchart LR
    A[Plan\nThreat modeling] --> B[Code\nSecure coding + pre-commit]
    B --> C[Build\nSAST + SCA]
    C --> D[Test\nDAST + IaC scan]
    D --> E[Release\nSigning + approvals]
    E --> F[Deploy\nPolicy as Code]
    F --> G[Operate\nDefender + Monitor]
    G -->|feedback| A

    classDef sec fill:#e8f5e9,stroke:#2e7d32;
    class B,C,D,E,F,G sec;
```

Security is embedded in **every** phase, not bolted on at the end.
