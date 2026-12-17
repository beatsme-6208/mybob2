# Entity Relationship Diagram -- GIRO eDDA NETs Terminal ID Enquiry

**Program:** SGM710 | **Module:** School / GIRO Administration

---

```mermaid
erDiagram
    NETS_TERMINAL {
        string terminal_id PK
        string description
        string edda_link_code
        string status
    }
    GIRO_EDDA_RECORD {
        string edda_ref PK
        string terminal_id FK
        string student_number FK
    }

    NETS_TERMINAL ||--o{ GIRO_EDDA_RECORD : "used for"
```

The enquiry provides read-only access to NETs terminal ID records and their eDDA linkages.
