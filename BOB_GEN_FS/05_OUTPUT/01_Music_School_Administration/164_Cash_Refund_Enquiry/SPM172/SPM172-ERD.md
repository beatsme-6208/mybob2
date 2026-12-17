# SPM172 Entity Relationship Diagram
## Cash Refund Enquiry

**Program:** SPM172  
**Module S No:** S164  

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
        string CSHSTUS
        decimal CSHAMT
    }
    MENUCTL ||--|| SPMCSH : "screen header ref"
```

**Source Download Status:** None. All source files already staged locally.
