# Complete Functional Specification -- GIRO Payment Rejection Listing

**Program:** SPM916 / SPM916CL | **Module:** School Payment Management | **Version:** 1.0

## Functional Flow

```mermaid
flowchart TD
    A[Invoke SPM916CL] --> B[SGM580 auth]
    B --> C{Authorised}
    C -->|No| Z[End]
    C -->|Yes| D[Selection screen via SPM916]
    D --> E{KEY1}
    E -->|KA| Z2[End]
    E -->|Confirm| F[MENU16 opt 8228]
    F --> G[Submit SPM917 immediately]
    G --> H[MSGJOBQ SPM917]
    H --> Z3[End]
```

## Programs
SPM916CL (entry), SGM580 (auth), SPM916 (selection: INNBR, SCHDTE, VALUED, STRNO, BTCH#), SPM917 (batch rejection listing).
## Authorisation: SGM580 | SCH | Level 1
