# SES109 Entity Relationship Diagram
## School eService Payment Enquiry

**Program:** SES109 | **Module S No:** S191  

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
    SESXXX {
        string SESTXN PK
        string SESSCH
        string SESSTUS
        decimal SESAMT
        int SESDT
    }
    MENUCTL ||--|| MENUPRF : "provides header"
    MENUPRF }o--|| SESXXX : "enquires eService"
```

**Note:** eService transaction file name not confirmed from staged source (shown as SESXXX above).

**Default filter:** status='P'; records with status='S' excluded.

**Source Download Status:** None. All source files already staged locally.
