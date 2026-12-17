# SPM726 Entity Relationship Diagram
## Payment Mode Enquiry

**Program:** SPM726CL / SPM726 | **Module S No:** S188  

---

```mermaid
erDiagram
    SPMPYH {
        string PYHREF PK
        string PYHSTID
        string PYHTYP
        decimal PYHCSH
        decimal PYHGRO
        decimal PYHCHQ
    }
    MENUCTL {
        int CTLKEY PK
        string CTLCTR
    }
    MENUCTL ||--|| SPMPYH : "screen header ref"
```

**Key:** PYHCSH = cash amount, PYHGRO = GIRO amount, PYHCHQ = cheque amount.

**Source Download Status:** None. All source files already staged locally.
