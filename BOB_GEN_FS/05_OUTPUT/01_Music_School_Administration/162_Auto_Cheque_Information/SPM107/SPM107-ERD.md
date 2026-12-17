# SPM107 Entity Relationship Diagram
## Auto-Cheque Information

**Program:** SPM107  
**Module S No:** S162  

---

```mermaid
erDiagram
    MENUCTL {
        int CTLKEY PK
        string CTLCTR
    }
    SPMCHQ {
        string CHQNUM PK
        string CHQBCH
        string CHQSTUS
        decimal CHQAMT
        int CHQGENDT
    }
    MENUCTL ||--|| SPMCHQ : "screen header ref"
```

**Source Download Status:** None. All source files already staged locally.
