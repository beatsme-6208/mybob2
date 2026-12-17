# SPM072 Entity Relationship Diagram
## Cheque Refund Request For Auto-Cheque

**Program:** SPM072 | **Module S No:** S177  

---

```mermaid
erDiagram
    MENUCTL {
        int CTLKEY PK
        string CTLCTR
    }
    SPMCHQ {
        string CHQNUM PK
        string CHQSTUS
        int CHQSEL
        decimal CHQAMT
    }
    MENUCTL ||--|| SPMCHQ : "screen header ref"
```

**Source Download Status:** None. All source files already staged locally.
