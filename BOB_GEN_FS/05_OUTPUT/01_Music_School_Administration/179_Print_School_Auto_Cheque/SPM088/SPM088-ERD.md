# SPM088 Entity Relationship Diagram
## Print School Auto-Cheque

**Program:** SPM088CL / SPM088 | **Module S No:** S179  

---

```mermaid
erDiagram
    SPMCHQ {
        string CHQNUM PK
        string CHQSTUS
        int CHQFCHQ
        int CHQLCHQ
        decimal CHQAMT
    }
    SPM088RP {
        string RPFMT PK
        string RPDESC
    }
    SPMCHQ ||--|| SPM088RP : "printed to stationery"
```

**Key:** FCHQ# to LCHQ# range determines which SPMCHQ records are printed.

**Source Download Status:** None. All source files already staged locally.
