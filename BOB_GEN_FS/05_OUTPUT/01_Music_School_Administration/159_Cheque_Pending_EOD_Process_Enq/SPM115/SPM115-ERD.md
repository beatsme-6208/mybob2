# SPM115 Entity Relationship Diagram
## Cheque Pending For EOD Process Enquiry

**Program:** SPM115  
**Module S No:** S159  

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
        int CHQRQDT
    }
    MENUCTL ||--|| MENUPRF : "provides header"
    MENUPRF }o--|| SPMCHQ : "enquires EOD-pending"
```

---

## 2. Source Download Status

None. All source files already staged locally.
