# SPM070 Entity Relationship Diagram
## Select Cheque Refund Request For Auto-Cheque

**Program:** SPM070 | **Module S No:** S176  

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
