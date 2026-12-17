# SPM689C2 Entity Relationship Diagram
## Student AR Enquiry

**Program:** SPM689C2 | **Module S No:** S194  

---

```mermaid
erDiagram
    MENUCTL {
        int CTLKEY PK
        string CTLCTR
    }
    ARINV {
        string ARIREF PK
        int ARISTNUM
        string ARISTTYP
        decimal ARIAMT
        string ARISTUS
    }
    MENUCTL ||--|| ARINV : "screen header ref"
```

**Note:** SPM689C2 is a pass-through CLP wrapper. The actual AR file name(s) are accessed by SPM689CL (not confirmed from staged source).

**Source Download Status:** None. All source files already staged locally.
