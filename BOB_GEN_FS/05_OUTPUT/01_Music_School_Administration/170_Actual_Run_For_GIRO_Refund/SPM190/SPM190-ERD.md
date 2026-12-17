# SPM190 Entity Relationship Diagram
## Actual Run For GIRO Refund Process

**Program:** SPM190CL / SPM190  
**Module S No:** S170  

---

```mermaid
erDiagram
    MENUCTL {
        int CTLKEY PK
        string CTLCTR
    }
    SPMRFH {
        string RFTTXN PK
        string RFTSTUS
        int RFTBCH
        decimal RFTAMT
    }
    SPMRFD {
        string RFDTXN PK
        string RFDSTUS
        int RFDBCH
    }
    SPMGRH {
        int GRHBCH PK
        int GRHSDT
        string GRHSTUS
        decimal GRHTAMT
    }
    MENUCTL ||--|| SPMRFH : "screen header ref"
    SPMRFH ||--o{ SPMRFD : "has detail records"
    SPMGRH ||--o{ SPMRFH : "batch groups refunds"
```

**Key:** SPM190 creates SPMGRH record, updates SPMRFH/SPMRFD to 'P', and generates GIRO file.

**Source Download Status:** None. All source files already staged locally.
