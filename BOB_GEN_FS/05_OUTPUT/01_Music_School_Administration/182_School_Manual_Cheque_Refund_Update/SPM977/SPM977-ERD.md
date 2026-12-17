# SPM977 Entity Relationship Diagram
## School Manual Cheque Refund Update

**Program:** SPM977CL / SPM977 | **Module S No:** S182  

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
        int CHQISDT
        string CHQUUID
        int CHQUDT
    }
    MENUCTL ||--|| MENUPRF : "provides header"
    MENUPRF ||--o{ SPMCHQ : "user updates"
```

**Key:** SPM977 updates CHQSTUS from 'R' to 'I', records CHQISDT (issued date) and CHQNUM.

**Source Download Status:** None. All source files already staged locally.
