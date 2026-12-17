# SPM209 Entity Relationship Diagram
## GIRO Refund Submitted Batch Enquiry

**Program:** SPM209  
**Module S No:** S154  

---

## 1. Overview

SPM209 reads GIRO Refund Batch Header records (SPMGRH) for display in a location-based subfile. The program is read-only; no updates occur.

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
    SPMGRH {
        int GRHBCH PK
        int GRHSDT
        string GRHSTUS
        decimal GRHTAMT
        int GRHRCNT
    }
    MENUCTL ||--|| MENUPRF : "provides header"
    MENUPRF }o--|| SPMGRH : "enquires"
```

---

## 3. Entity Descriptions

| Entity | Physical File | Description |
|---|---|---|
| GIRO Refund Batch Header | SPMGRH | One record per submitted GIRO refund batch; contains batch number, submission date, status, total amount, record count |
| Screen Header Control | MENUCTL | Singleton; provides school name and system date |
| Menu User Profile | MENUPRF | User group and access level |

---

## 4. Data Access Pattern

| Operation | File | Mode |
|---|---|---|
| Chain key=1 | MENUCTL | Read-only (screen header) |
| Read user record | MENUPRF | Read-only |
| SETLL / READP / READ | SPMGRH | Read-only (reverse order since 18/04/2022) |

---

## 5. Key Finding: No Direct Relationship to SPMRFH

SPMGRH (batch header) is the summary file. The individual refund detail records within a batch are stored in SPMRFD (GIRO Refund Detail). SPM209 displays batch-level summaries only; drill-down to individual refunds would require a separate program.

---

## 6. Source Download Status

None. All source files already staged locally.
