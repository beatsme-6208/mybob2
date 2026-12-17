# SPM173 Entity Relationship Diagram
## Download School Cash Refund Detail

**Program:** SPM173CL / SPM173  
**Module S No:** S166  

---

```mermaid
erDiagram
    MENUCTL {
        int CTLKEY PK
        string CTLCTR
    }
    SPMCSH {
        string CSHREF PK
        string CSHSTID
        string CSHRSN
        string CSHSCH
        decimal CSHAMT
        int CSHDT
    }
    MENUCTL ||--|| SPMCSH : "screen header ref"
```

**Output:** Flat file or spool, filtered by CSHSCH and date range.

**Source Download Status:** None. All source files already staged locally.
