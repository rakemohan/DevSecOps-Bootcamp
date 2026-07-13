# Container Security Flow

```mermaid
flowchart LR
    Base[Choose minimal base\ndistroless / slim] --> Multi[Multi-stage build]
    Multi --> NonRoot[Run as non-root USER]
    NonRoot --> NoSecret[No baked secrets\nruntime injection]
    NoSecret --> Scan[Scan\nTrivy · Grype · Docker Scout]
    Scan -- CRITICAL --> Fix[Remediate / rebuild]
    Fix --> Scan
    Scan -- clean --> SBOM[Generate SBOM\nSyft]
    SBOM --> Sign[Sign image\ncosign]
    Sign --> Push[Push to ACR]
    Push --> Runtime[Defender for Containers\nruntime protection]
```

From base image selection to runtime protection — see `containers/`.
