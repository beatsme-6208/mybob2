# SPM188 Entity Relationship Diagram
## Trial Run GIRO Refund and Listing

**Program:** SPM188CL / SPM188  
**Module S No:** S169  

---

```mermaid
erDiagram
    MENUCTL {
        int CTLKEY PK
        string CTLCTR
    }
    SPMRFH {
        string RFTTXN PK
        string RFTSTUS
        string RFTBKC
        decimal RFTAMT
        int RFTSEL
    }
    WRKLBL {
        string WLBMBR PK
        string WLBDATA
    }
    MENUCTL ||--|| SPMRFH : "screen header ref"
    WRKLBL }o--|| SPMRFH : "work staging"
```

**Source Download Status:** None. All source files already staged locally.
