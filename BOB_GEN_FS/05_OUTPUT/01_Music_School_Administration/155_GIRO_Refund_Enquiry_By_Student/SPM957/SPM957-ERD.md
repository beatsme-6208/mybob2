# SPM957 Entity Relationship Diagram
## GIRO Refund Enquiry By Student

**Program:** SPM957CL / SPM957  
**Module S No:** S155  

---

## 1. Overview

SPM957 reads GIRO Refund Header (SPMRFH) and GIRO Refund Work File (SPMRFW) records filtered by student number. The enquiry is read-only.

---

## 2. Entity Relationship Diagram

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
    SPMRFH {
        string RFTTXN PK
        string RFTSTID
        string RFTSTUS
        string RFTTYP
        int RFTBCH
    }
    SPMRFW {
        string RFWMBR PK
        string RFWSTID
        string RFWSTUS
    }
    MENUCTL ||--|| MENUPRF : "provides header"
    MENUPRF }o--|| SPMRFH : "enquires by student"
    SPMRFH ||--o{ SPMRFW : "work records"
```

---

## 3. Entity Descriptions

| Entity | Physical File | Description |
|---|---|---|
| GIRO Refund Header | SPMRFH | GIRO refund request records; filtered by student ID and type='G' |
| GIRO Refund Work File | SPMRFW | Work-in-progress staging records associated with refund header |
| Screen Header Control | MENUCTL | Singleton; school name and date |
| Menu User Profile | MENUPRF | User access level and group |

---

## 4. Source Download Status

None. All source files already staged locally.
