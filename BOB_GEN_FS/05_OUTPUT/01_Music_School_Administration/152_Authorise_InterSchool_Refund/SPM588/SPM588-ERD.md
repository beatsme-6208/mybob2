# SPM588 Entity Relationship Diagram
## Authorise InterSchool Refund

**Program:** SPM588CL / SPM588  
**Module S No:** S152  

---

## 1. Overview

SPM588 reads GIRO Refund Header records (SPMRFH) filtered to inter-school refund transactions and updates the status to Authorised. Supporting files provide screen header data and user profile resolution.

---

## 2. Entity Relationship Diagram

```mermaid
erDiagram
    MENUCTL {
        int CTLKEY PK
        string CTLCTR
        string CTLSCR
    }
    MENUPRF {
        string MPUID PK
        string MPUGRP
        int MPULVL
    }
    SPMRFH {
        string RFTTXN PK
        string RFTSTUS
        string RFTTYP
        string RFTSTID
        string RFTAUID
        int RFTAUDT
    }
    MENUCTL ||--|| MENUPRF : "provides header"
    MENUPRF ||--o{ SPMRFH : "authorises"
```

---

## 3. Entity Descriptions

| Entity | Physical File | Description |
|---|---|---|
| GIRO Refund Header | SPMRFH | Refund request records; RFTSTUS transitions from pending to 'A' on authorisation |
| Screen Header Control | MENUCTL | Singleton; provides school name and date |
| Menu User Profile | MENUPRF | User access level and group |

---

## 4. Status Lifecycle

| Status | Meaning |
|---|---|
| (blank/pending) | Raised, awaiting authorisation |
| A | Authorised (set by this module) |
| P | Processed (batch run completed) |
| C | Cancelled |

---

## 5. Source Download Status

None. All source files already staged locally.
