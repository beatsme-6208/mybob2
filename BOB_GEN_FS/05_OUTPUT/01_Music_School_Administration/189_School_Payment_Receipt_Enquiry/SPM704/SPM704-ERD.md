# SPM704 Entity Relationship Diagram
## School Payment Receipt Enquiry

**Program:** SPM704CL / SPM704 | **Module S No:** S189  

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
        string PYHRCPT
        decimal PYHAMT
        string PYHSTUS
    }
    MENUCTL ||--|| MENUPRF : "provides header"
    MENUPRF }o--|| SPMPYH : "enquires receipts"
```

**Source Download Status:** None. All source files already staged locally.
