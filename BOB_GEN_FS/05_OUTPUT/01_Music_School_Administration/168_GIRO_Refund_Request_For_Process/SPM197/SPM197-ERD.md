# SPM197 Entity Relationship Diagram
## GIRO Refund Request For Process

**Program:** SPM197  
**Module S No:** S168  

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
        string RFTBRN
        decimal RFTAMT
        int RFTSEL
    }
    MENUCTL ||--|| SPMRFH : "screen header ref"
```

**Note:** RFTSEL represents the batch selection flag set by SPM196.

**Source Download Status:** None. All source files already staged locally.
