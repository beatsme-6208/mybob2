# SPM566 Entity Relationship Diagram
## Payment Enquiry

**Program:** SPM566CL / SPM566 | **Module S No:** S187  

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
        string PYHTYP
        decimal PYHAMT
        string PYHSTUS
    }
    MENUCTL ||--|| MENUPRF : "provides header"
    MENUPRF }o--|| SPMPYH : "enquires payments"
```

**Source Download Status:** None. All source files already staged locally.
