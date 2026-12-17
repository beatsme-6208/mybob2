# Complete Functional Specification -- GIRO Successful Listing

**Program:** SPM915 / SPM915CL | **Module:** School Payment Management | **Version:** 1.0

## Functional Flow

```mermaid
flowchart TD
    A[Invoke SPM915CL] --> B[SGM580 auth]
    B --> C{Authorised} --> |No| Z[End]
    C -->|Yes| D[Selection: SPM915]
    D --> E{KEY1} -->|KA| Z2[End]
    E -->|Confirm| F[MENU16 opt 8228] --> G[Submit SPM914 immediately] --> H[MSGJOBQ] --> Z3[End]
```

## Programs
SPM915CL (entry), SGM580 (auth), SPM915 (selection: BTCH#, SDATE), SPM914 (batch successful GIRO listing).
## Authorisation: SGM580 | SCH | Level 1
