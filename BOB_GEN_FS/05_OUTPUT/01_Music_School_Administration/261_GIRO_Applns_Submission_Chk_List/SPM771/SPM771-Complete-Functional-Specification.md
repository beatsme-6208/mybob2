# Complete Functional Specification -- GIRO Applications Submission Check List

**Program:** SPM771 / SPM771CL | **Module:** School Payment Management | **Version:** 1.0

---

## Functional Flow

```mermaid
flowchart TD
    A[Invoke SPM771CL] --> B[SGM580 auth]
    B --> C{Authorised}
    C -->|No| Z[End]
    C -->|Yes| D[Selection screen via SPM771]
    D --> E{KEY1}
    E -->|KA| Z2[End]
    E -->|Confirm| F[MENU16 opt 8228 for batch queue]
    F --> G[Submit SPM772CL immediately]
    G --> H[MSGJOBQ]
    H --> Z3[End]
```

## Programs

| Program | Role |
|---|---|
| SPM771CL | Entry point |
| SGM580 | Authorisation |
| SPM771 | Selection screen: PDMY period date, CHOICE |
| SPM772CL | Batch submission check list (immediate) |
| MENU16 opt 8228 | Batch queue |

## Authorisation
SGM580 | Module: SCH | Minimum level: 1
