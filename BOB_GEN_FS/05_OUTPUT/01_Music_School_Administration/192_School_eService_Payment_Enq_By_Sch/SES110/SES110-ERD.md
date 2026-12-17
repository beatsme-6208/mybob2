# SES110 Entity Relationship Diagram
## School eService Payment Enquiry By School

**Program:** SES110CL / SES110 | **Module S No:** S192  

---

```mermaid
erDiagram
    MENUCTL {
        int CTLKEY PK
        string CTLCTR
    }
    SESXXX {
        string SESTXN PK
        string SESSCH
        string SESSTUS
        decimal SESAMT
        int SESDT
    }
    MENUCTL ||--|| SESXXX : "screen header ref"
```

**Key:** STRDT-ENDDT date range filters SESDT; SESSCH restricts to calling school.

**Source Download Status:** None. All source files already staged locally.
