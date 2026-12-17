# Complete Functional Specification -- GIRO Applications Waiting Listing

**Program:** SPM777 / SPM777CL | **Module:** School Payment Management | **Version:** 1.0

---

## Functional Flow

```mermaid
flowchart TD
    A[Invoke SPM777CL] --> B[SGM580 auth]
    B --> C{Authorised}
    C -->|No| Z[End]
    C -->|Yes| D[Selection screen via SPM777]
    D --> E{KEY1}
    E -->|KA| Z2[End]
    E -->|Confirm| F[MENU16 opt 8228 for batch queue]
    F --> G[Submit SPM778CL immediately]
    G --> H[MSGJOBQ]
    H --> Z3[End]
```

## Programs

| Program | Role |
|---|---|
| SPM777CL | Entry point |
| SGM580 | Authorisation |
| SPM777 | Selection screen: FRDTE, TODTE, CHOICE, STATUS |
| SPM778CL | Batch report (immediate, no schedule) |
| MENU16 opt 8228 | Batch queue |

## Authorisation
SGM580 | Module: SCH | Minimum level: 1
