# SPM102 Entity Relationship Diagram
## Cheque Refund Enquiry By Student

**Program:** SPM102  
**Module S No:** S161  

---

```mermaid
erDiagram
    MENUCTL {
        int CTLKEY PK
        string CTLCTR
    }
    SPMCHQ {
        string CHQNUM PK
        string CHQSTID
        string CHQSTUS
        decimal CHQAMT
    }
    MENUCTL ||--|| SPMCHQ : "screen header ref"
```

**Source Download Status:** None. All source files already staged locally.
