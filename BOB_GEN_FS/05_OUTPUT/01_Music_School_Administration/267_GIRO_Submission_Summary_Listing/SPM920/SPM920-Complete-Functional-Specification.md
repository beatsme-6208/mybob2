# Complete Functional Specification -- GIRO Submission Summary Listing

**Program:** SPM920 / SPM920CL | **Module:** School Payment Management | **Version:** 1.0

## Functional Flow

```mermaid
flowchart TD
    A[Invoke SPM920CL] --> B[SGM580 auth]
    B --> C{Authorised}
    C -->|No| Z[End]
    C -->|Yes| D[Selection screen via SPM920]
    D --> E{KEY1}
    E -->|KA| Z2[DLTOVR WRKDBA, ZAPMBR WRKDBAL1, End]
    E -->|Confirm| F[MENU16 opt 8228]
    F --> G[MBRGET, ADDMBR, ADDLFMBR for WRKDBA]
    G --> H[Submit SPM921CL immediately]
    H --> I[MSGJOBQ SPM921CL]
    I --> Z3[End]
```

## Programs

| Program | Role |
|---|---|
| SPM920CL | Entry; auth, work file, batch job |
| SGM580 | Authorisation |
| SPM920 | Selection screen: BTCH#, SDATE |
| MBRGET / ADDMBR / ADDLFMBR | Work file (WRKDBA) allocation |
| ZAPMBR | Work file release on cancel |
| SPM921CL | Batch GIRO submission summary |
| MENU16 opt 8228 | Batch queue |

## Authorisation: SGM580 | SCH | Level 1
