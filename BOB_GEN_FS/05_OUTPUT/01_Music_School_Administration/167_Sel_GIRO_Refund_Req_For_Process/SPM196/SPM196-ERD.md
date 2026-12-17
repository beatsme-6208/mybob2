# SPM196 Entity Relationship Diagram
## Select GIRO Refund Request For Processing

**Program:** SPM196  
**Module S No:** S167  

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
    BNKCOD {
        string BKCCOD PK
        string BKCNAM
    }
    BNKBRN {
        string BKNBKC PK
        string BKNBRN PK
        string BKNNAM
    }
    SPMRFH {
        string RFTTXN PK
        string RFTBKC
        string RFTBRN
        string RFTSTUS
        decimal RFTAMT
    }
    SPMRFHL5 {
        string RFHBKC PK
        string RFHBRN PK
        string RFHTXN
    }
    SPMPYH {
        string PYHREF PK
        string PYHTXN
        decimal PYHAMT
    }
    MENUCTL ||--|| MENUPRF : "provides header"
    BNKCOD ||--o{ BNKBRN : "has branches"
    SPMRFHL5 ||--|| SPMRFH : "logical view by bank"
    SPMRFH }o--|| SPMPYH : "payment cross-ref"
```

**Source Download Status:** None. All source files already staged locally.
