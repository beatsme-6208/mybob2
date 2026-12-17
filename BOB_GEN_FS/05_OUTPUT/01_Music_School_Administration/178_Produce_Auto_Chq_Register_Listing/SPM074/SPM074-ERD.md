# SPM074 Entity Relationship Diagram
## Produce Auto-Cheque Register and Listing

**Program:** SPM074CL / SPM074 | **Module S No:** S178  

---

```mermaid
erDiagram
    MENUCTL {
        int CTLKEY PK
        string CTLCTR
    }
    SPMCHQ {
        string CHQNUM PK
        string CHQSTUS
        int CHQSEL
        decimal CHQAMT
        int CHQGENDT
    }
    WRKLBL {
        string WLBMBR PK
        string WLBDATA
    }
    MENUCTL ||--|| SPMCHQ : "screen header ref"
    WRKLBL }o--|| SPMCHQ : "staging for register"
```

**Key:** SPM074 assigns sequential cheque numbers (CHQNUM) starting from QPWCHQ.

**Source Download Status:** None. All source files already staged locally.
