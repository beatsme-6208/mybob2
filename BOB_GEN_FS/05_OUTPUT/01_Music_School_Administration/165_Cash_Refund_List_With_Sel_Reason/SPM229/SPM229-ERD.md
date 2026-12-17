# SPM229 Entity Relationship Diagram
## Cash Refund List With Selected Reason

**Program:** SPM229CL / SPM229  
**Module S No:** S165  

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
        string CSHSTUS
        decimal CSHAMT
    }
    MENUCTL ||--|| SPMCSH : "screen header ref"
```

**Filtering:** Report selects SPMCSH where CSHSCH = MSCH and CSHRSN = MRSN.

**Source Download Status:** None. All source files already staged locally.
