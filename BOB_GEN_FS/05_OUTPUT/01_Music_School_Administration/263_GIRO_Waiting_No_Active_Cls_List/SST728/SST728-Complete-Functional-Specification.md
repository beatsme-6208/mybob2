# Complete Functional Specification -- GIRO Waiting With No Active Class Listing

**Program:** SST728 / SST728CL | **Module:** School Payment Management | **Version:** 1.0

## Functional Flow

```mermaid
flowchart TD
    A[Invoke SST728CL] --> B[SGM580 auth]
    B --> C{Authorised}
    C -->|No| Z[End]
    C -->|Yes| D[MENU16 opt 8228 for queue]
    D --> E[Selection screen via SST728]
    E --> F{KEY}
    F -->|KA| Z2[End]
    F -->|Confirm| G[Submit SST730JQ as SST730]
    G --> H[MSGJOBQ SST730]
    H --> Z3[End]
```

## Programs

| Program | Role |
|---|---|
| SST728CL | Entry point |
| SGM580 | Authorisation |
| SST728 | Selection screen: INNBR, STR |
| SST730JQ | Batch report (job name SST730) |
| MENU16 opt 8228 | Batch queue |

## Authorisation: SGM580 | SCH | Level 1
