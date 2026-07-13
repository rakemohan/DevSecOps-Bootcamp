# DevSecOps Maturity Model

```mermaid
flowchart LR
    L1[Level 1\nInitial\nManual, reactive\nSecrets in code] --> L2[Level 2\nManaged\npre-commit + secret scan\nbasic CI]
    L2 --> L3[Level 3\nDefined\nSAST/SCA/IaC gates\nbranch policies]
    L3 --> L4[Level 4\nMeasured\nContainer + supply chain\nSBOM + signing\nPolicy as Code]
    L4 --> L5[Level 5\nOptimized\nRuntime security\nDefender + Monitor\ncontinuous validation]

    classDef l fill:#fff3e0,stroke:#e65100;
    class L1,L2,L3,L4,L5 l;
```

## Mapping labs to maturity

| Level | Bootcamp modules |
|-------|------------------|
| 1 → 2 | Day 1–2: git labs, secret detection, pre-commit |
| 2 → 3 | Day 3: IaC scanning, Policy as Code, branch policies |
| 3 → 4 | Day 4: container security, SBOM, image signing |
| 4 → 5 | Day 5: secure pipelines, Defender for Cloud/DevOps, Azure Monitor |

The **capstone** requires demonstrating movement from Level 1 to at least Level 4.
