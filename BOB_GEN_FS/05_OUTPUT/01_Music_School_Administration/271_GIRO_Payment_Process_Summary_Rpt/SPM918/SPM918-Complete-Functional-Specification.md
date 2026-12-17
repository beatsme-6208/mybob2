# Complete Functional Specification -- GIRO Payment Process Summary Report

**Program:** SPM918 / SPM918CL | **Module:** School Payment Management | **Version:** 1.0

## Functional Flow

```mermaid
flowchart TD
    A[Invoke SPM918CL] --> B[SGM580 auth]
    B --> C{Authorised} -->|No| Z[End]
    C -->|Yes| D[Selection: SPM918]
    D --> E{KEY1} -->|KA| Z2[End]
    E -->|Confirm| F[MENU16 opt 8228]
    F --> G[MBRGET, ADDMBR, ADDLFMBR for WRKDBA]
    G --> H[Submit SPM919CL immediately] --> I[MSGJOBQ] --> Z3[End]
```

## Programs
SPM918CL (entry), SGM580 (auth), SPM918 (selection: BTCH#, SDATE), MBRGET/ADDMBR/ADDLFMBR (WRKDBA), SPM919CL (batch process summary).
## Authorisation: SGM580 | SCH | Level 1
