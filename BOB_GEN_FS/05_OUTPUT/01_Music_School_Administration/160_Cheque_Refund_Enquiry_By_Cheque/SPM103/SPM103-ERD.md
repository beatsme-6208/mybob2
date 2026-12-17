# SPM103 Entity Relationship Diagram
## Cheque Refund Enquiry By Cheque Number

**Program:** SPM103  
**Module S No:** S160  

---

## 1. Entity Relationship Diagram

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
        int CHQISDT
    }
    MENUCTL ||--|| SPMCHQ : "screen header ref"
```

---

## 2. Source Download Status

None. All source files already staged locally.
