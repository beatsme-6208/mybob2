# Complete Functional Specification -- Students With No GIRO or Deposit Listing

**Program:** SST805 / SST805CL | **Module:** School Payment Management | **Version:** 1.0

## Functional Flow

```mermaid
flowchart TD
    A[Invoke SST805CL] --> B[SGM580 auth]
    B --> C{Authorised}
    C -->|No| Z[End]
    C -->|Yes| D[Selection screen via SST805]
    D --> E{KEY1}
    E -->|KA| Z2[End]
    E -->|Confirm| F[MENU16 opt 8228 for queue]
    F --> G[Submit SST806JQ immediately]
    G --> H[MSGJOBQ SST806JQ]
    H --> Z3[End]
```

## Programs

| Program | Role |
|---|---|
| SST805CL | Entry point |
| SGM580 | Authorisation |
| SST805 | Selection screen: REQDTE, SCHNO, INNUMB |
| SST806JQ | Batch listing |
| MENU16 opt 8228 | Batch queue |

## Authorisation: SGM580 | SCH | Level 1
