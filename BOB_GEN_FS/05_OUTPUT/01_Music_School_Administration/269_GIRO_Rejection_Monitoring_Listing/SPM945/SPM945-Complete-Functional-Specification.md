# Complete Functional Specification -- GIRO Payment Rejection Monitoring Listing

**Program:** SPM945 / SPM945CL | **Module:** School Payment Management | **Version:** 1.0

## Functional Flow

```mermaid
flowchart TD
    A[Invoke SPM945CL] --> B[SGM580 auth]
    B --> C{Authorised}
    C -->|No| Z[End]
    C -->|Yes| D[Selection screen via SPM945]
    D --> E{KEY1}
    E -->|KA| Z2[End]
    E -->|Confirm| F[MENU16 opt 8228]
    F --> G{Schedule entered}
    G -->|Yes| H[Submit SPM944JQ scheduled]
    G -->|No| I[Submit SPM944JQ immediately]
    H --> J[MSGJOBQ]
    I --> J
    J --> Z3[End]
```

## Programs
SPM945CL (entry), SGM580 (auth), SPM945 (selection: INNBR, BTCH#, schedule), SPM944JQ (batch monitoring listing).
## Authorisation: SGM580 | SCH | Level 1
