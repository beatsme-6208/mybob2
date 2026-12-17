# SPM935 Entity Relationship Diagram
## Cancel CHQ/GIRO Refund Request

**Program:** SPM935CL / SPM935  
**Module S No:** S151  

---

## 1. Overview

This module reads and updates refund records stored in SPMRFH (GIRO Refund Header) and SPMCHQ (Cheque Refund Record). The cancellation function transitions eligible records from Requested to Cancelled status.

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
        int RFTBCH
        string RFTTYP
        string RFTSTID
        string RFTCNC
    }
    SPMCHQ {
        string CHQNUM PK
        string CHQSTUS
        int CHQBCH
        string CHQSTID
        string CHQCNC
    }
    MENUPRF ||--o{ SPMRFH : "user cancels"
    MENUPRF ||--o{ SPMCHQ : "user cancels"
    MENUCTL ||--|| MENUPRF : "provides header"
```

---

## 3. Entity Descriptions

| Entity | Physical File | Description |
|---|---|---|
| GIRO Refund Header | SPMRFH | Stores GIRO refund request records; status field (RFTSTUS) transitions from 'R' to 'C' on cancellation |
| Cheque Refund Record | SPMCHQ | Stores cheque refund request records; same status lifecycle as SPMRFH |
| Screen Header Control | MENUCTL | Provides school name and system date for the screen header; keyed on constant 1 |
| Menu User Profile | MENUPRF | Stores user group and access level; read by SGM580 auth and by the main program |

---

## 4. Key Relationships

| Relationship | Type | Business Meaning |
|---|---|---|
| MENUPRF -> SPMRFH | Update | Authenticated user updates refund header status |
| MENUPRF -> SPMCHQ | Update | Authenticated user updates cheque refund status |
| MENUCTL -> MENUPRF | Reference | Screen header resolved at runtime |

---

## 5. Status Lifecycle

| Status Code | Meaning | Transition |
|---|---|---|
| R | Requested | Eligible for cancellation (input state for this module) |
| C | Cancelled | Set by this module on user selection |
| P | Processed | Not eligible -- batch has already run |
| A | Authorised | Not eligible -- awaiting batch |

---

## 6. Source Download Status

None. All source files already staged locally.
