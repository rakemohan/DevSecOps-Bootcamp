# Shift Left Pipeline

```mermaid
flowchart LR
    subgraph Dev[Developer workstation]
        A[Write code] --> B[pre-commit hooks\nGitleaks · detect-secrets\nBandit · Black · Flake8]
    end
    B -->|push| C[Pull Request\nCode Owners + 2 reviewers]
    C --> D[CI security gates\nSAST · SCA · IaC · Container]
    D --> E[Merge to main]
    E --> F[Deploy w/ approval]

    B -. cheapest fix .-> A
    D -. expensive fix .-> A
```

The earlier (further **left**) a problem is caught, the cheaper it is to fix.
