# Complete Functional Specification -- eDDA Confirmed By School Listing

**Program:** SPM892 / SPM892CL | **Module:** School Payment Management | **Version:** 1.0

---

## Functional Flow

```mermaid
flowchart TD
    A[Invoke SPM892CL] --> B[SGM580 auth]
    B --> C{Authorised}
    C -->|No| Z[End]
    C -->|Yes| D[Selection screen via SPM892]
    D --> E{KEY1}
    E -->|KA| Z2[End]
    E -->|Confirm| F[MENU16 opt 8228 for batch queue]
    F --> G{Schedule entered}
    G -->|Yes| H[Submit SPM893JQ scheduled]
    G -->|No| I[Submit SPM893JQ immediately]
    H --> J[MSGJOBQ]
    I --> J
    J --> Z3[End]
```

## Programs

| Program | Role |
|---|---|
| SPM892CL | Entry point |
| SGM580 | Authorisation |
| SPM892 | Selection screen: PDMY period date, schedule |
| SPM893JQ | Batch eDDA confirmed listing |
| MENU16 opt 8228 | Batch queue |

## Authorisation
SGM580 | Module: SCH | Minimum level: 1
