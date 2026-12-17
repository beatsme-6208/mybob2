# Complete Functional Specification -- GIRO Submission Detail Listing

**Program:** SPM925 / SPM925CL | **Module:** School Payment Management | **Version:** 1.0

## Functional Flow

```mermaid
flowchart TD
    A[Invoke SPM925CL] --> B[SGM580 auth]
    B --> C{Authorised}
    C -->|No| Z[End]
    C -->|Yes| D[Selection screen via SPM925]
    D --> E{KEY1}
    E -->|KA| Z2[End]
    E -->|Confirm| F[MENU16 opt 8228]
    F --> G[Submit SPM926 immediately]
    G --> H[MSGJOBQ SPM926]
    H --> Z3[End]
```

## Programs
SPM925CL (entry), SGM580 (auth), SPM925 (selection: BTCH#, SDATE), SPM926 (batch detail listing).
## Authorisation: SGM580 | SCH | Level 1
