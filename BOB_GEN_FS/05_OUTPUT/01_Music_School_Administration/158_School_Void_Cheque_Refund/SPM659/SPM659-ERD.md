# SPM659 Entity Relationship Diagram
## School Void Cheque Refund

**Program:** SPM659CL / SPM659  
**Module S No:** S158  

---

## 1. Entity Relationship Diagram

```mermaid
erDiagram
    MENUCTL {
        int CTLKEY PK
        string CTLCTR
    }
    MENUPRF {
        string MPUID PK
        int MPULVL
    }
    SPMCHQ {
        string CHQNUM PK
        string CHQSTUS
        string CHQSTID
        decimal CHQAMT
        string CHQVUID
        int CHQVDT
    }
    MENUCTL ||--|| MENUPRF : "provides header"
    MENUPRF ||--o{ SPMCHQ : "user voids"
```

---

## 2. Status Lifecycle

| Status | Meaning |
|---|---|
| I | Issued (eligible for void) |
| V | Void (set by this module) |
| P | Processed |
| C | Cancelled |

---

## 3. Source Download Status

None. All source files already staged locally.
