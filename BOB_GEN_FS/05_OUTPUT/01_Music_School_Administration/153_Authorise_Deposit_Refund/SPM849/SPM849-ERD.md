# SPM849 Entity Relationship Diagram
## Authorise Deposit Refund

**Program:** SPM849CL / SPM849  
**Module S No:** S153  

---

## 1. Overview

SPM849 operates against a work payment file (WRKPAY / WRKPAYL1) that is populated per user session. The underlying deposit data is linked from the student payment records. MBRGET / ADDMBR / ADDLFMBR provide per-session member isolation.

---

## 2. Entity Relationship Diagram

```mermaid
erDiagram
    WRKPAY {
        string WRKMBR PK
        string WRKTXN
        string WRKSTID
        decimal WRKAMT
        string WRKSTUS
    }
    WRKPAYL1 {
        string WRKMBR PK
        string WRKTXN
    }
    MENUCTL {
        int CTLKEY PK
        string CTLCTR
    }
    MENUPRF {
        string MPUID PK
        int MPULVL
    }
    WRKPAY ||--|| WRKPAYL1 : "logical view"
    MENUCTL ||--|| MENUPRF : "screen header"
    MENUPRF ||--o{ WRKPAY : "user authorises"
```

---

## 3. Entity Descriptions

| Entity | Physical File | Description |
|---|---|---|
| Work Payment File | WRKPAY | Per-session staging file; holds deposit refund data for the interactive session |
| Work Payment Logical | WRKPAYL1 | Logical view on WRKPAY; provides keyed access |
| Screen Header Control | MENUCTL | Singleton; school name and date |
| Menu User Profile | MENUPRF | User access level |

---

## 4. Work File Lifecycle

| Step | Action |
|---|---|
| 1 | MBRGET assigns unique member name |
| 2 | ADDMBR creates member in WRKPAY |
| 3 | ADDLFMBR creates member in WRKPAYL1 |
| 4 | SPM849 populates and processes work file |
| 5 | CL cleans up members after session |

---

## 5. Key Finding

SPM849CL does not call SGM580. This is an **atypical security pattern** in the SPM refund family. All other SPM authorisation programs (SPM588CL, SPM935CL) use SGM580. Access to this function is controlled solely by IBM i menu authority.

---

## 6. Source Download Status

None. All source files already staged locally.
