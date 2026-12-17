# Complete Functional Specification -- Print eDDA Payment Costing Summary

**Program:** SPM896 / SPM896CL | **Module:** School Payment Management | **Version:** 1.0

## Functional Flow

```mermaid
flowchart TD
    A[Invoke SPM896CL] --> B[SGM580 auth]
    B --> C{Authorised} -->|No| Z[End]
    C -->|Yes| D[Selection: SPM896]
    D --> E{KEY1} -->|KA| Z2[End]
    E -->|Confirm| F[MENU16 opt 8228] --> G[Submit SPM896JQ immediately] --> H[MSGJOBQ SPM896] --> Z3[End]
```

## Programs
SPM896CL (entry), SGM580 (auth), SPM896 (selection: FRDAT1, TODAT1), SPM896JQ (batch costing summary).

**Note:** MSGJOBQ is called with 'SPM896' (not 'SPM896JQ') -- intentional.
## Authorisation: SGM580 | SCH | Level 1
