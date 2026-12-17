# SPM105 Entity Relationship Diagram
## Update Cheque Refund Sent Date

**Program:** SPM105 | **Module S No:** S180  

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
        int CHQSNTDT
        decimal CHQAMT
    }
    MENUCTL ||--|| SPMCHQ : "screen header ref"
```

**Key:** CHQSNTDT = sent date field updated by SPM105.

**Source Download Status:** None. All source files already staged locally.
