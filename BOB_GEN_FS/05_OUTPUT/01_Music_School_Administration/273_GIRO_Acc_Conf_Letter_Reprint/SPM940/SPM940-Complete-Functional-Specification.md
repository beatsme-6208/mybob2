# Complete Functional Specification -- GIRO Account Confirmation Letter Re-Print

**Program:** SPM940 / SPM940CL | **Module:** School Payment Management | **Version:** 1.0

## Functional Flow

```mermaid
flowchart TD
    A[Invoke SPM940CL] --> B[SGM580 auth]
    B --> C{Authorised} -->|No| Z[End]
    C -->|Yes| D[Display GIRO confirmation subfile via SPM940]
    D --> Z2[End - SPM940 calls SPM941CL per selection]
```

## Programs
SPM940CL (entry), SGM580 (auth), SPM940 (subfile: GIRO confirmation records), SPM941CL (re-prints letter per selection).
## Authorisation: SGM580 | SCH | Level 1
