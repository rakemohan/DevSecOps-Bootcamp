# CI/CD Security Gates

```mermaid
flowchart TD
    Start[Commit / PR] --> G1{Secret scan\nGitleaks}
    G1 -- found --> Fail1[❌ Fail build]
    G1 -- clean --> G2{SAST\nBandit/Semgrep}
    G2 -- critical --> Fail2[❌ Fail build]
    G2 -- pass --> G3{SCA\npip-audit / Dependency-Check}
    G3 -- critical CVE --> Fail3[❌ Fail build]
    G3 -- pass --> G4{IaC scan\nCheckov/Trivy}
    G4 -- high --> Fail4[❌ Fail build]
    G4 -- pass --> G5{Container scan\nTrivy/Grype}
    G5 -- critical --> Fail5[❌ Fail build]
    G5 -- pass --> Sign[Sign image\ncosign]
    Sign --> Approve{Env approval}
    Approve -- approved --> Deploy[✅ Deploy to Azure]
```

Every gate is **build-failing**. See `pipelines/azure-pipelines-secure.yml`.
