# SPM204 Entity Relationship Diagram
## Upload/Update GIRO Return From Bank

**Program:** SPM204  
**Module S No:** S171  

---

```mermaid
erDiagram
    APBANK {
        string APBKID PK
        string APBKPATH
        string APBKFMT
    }
    MENUCTL {
        int CTLKEY PK
        string CTLCTR
    }
    MENUPRF {
        string MPUID PK
        int MPULVL
    }
    SPMRFH {
        string RFTTXN PK
        string RFTSTUS
        int RFTBCH
    }
    SPMRFD {
        string RFDTXN PK
        string RFDSTUS
        string RFDRSN
    }
    APBANK ||--|| SPMRFH : "configures bank return path"
    SPMRFH ||--o{ SPMRFD : "has detail"
    MENUCTL ||--|| MENUPRF : "provides header"
```

**Source Download Status:** None. All source files already staged locally.
