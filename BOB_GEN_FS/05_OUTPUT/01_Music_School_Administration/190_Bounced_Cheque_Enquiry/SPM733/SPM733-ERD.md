# SPM733 Entity Relationship Diagram
## Bounced Cheque Enquiry

**Program:** SPM733CL / SPM733 | **Module S No:** S190  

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
    SPMPYH {
        string PYHREF PK
        string PYHSTID
        string PYHBNCRSN
        string PYHSTUS
        decimal PYHAMT
    }
    MENUCTL ||--|| MENUPRF : "provides header"
    MENUPRF }o--|| SPMPYH : "enquires bounced"
```

**Key:** PYHBNCRSN = bank return reason code; PYHSTUS = 'B' (bounced).

**Source Download Status:** None. All source files already staged locally.
