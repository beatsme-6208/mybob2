# SPM626 Entity Relationship Diagram
## School Manual Cheque Refund Entry

**Program:** SPM626CL / SPM626 | **Module S No:** S181  

---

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
        string CHQSTID
        string CHQSTUS
        string CHQTYP
        decimal CHQAMT
        string CHQCUID
        int CHQCDT
    }
    MENUCTL ||--|| MENUPRF : "provides header"
    MENUPRF ||--o{ SPMCHQ : "user creates manual refund"
```

**Source Download Status:** None. All source files already staged locally.
