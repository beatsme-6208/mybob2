# SPM957C2 Entity Relationship Diagram
## Refund Request Enquiry (All Types)

**Program:** SPM957C2  
**Module S No:** S163  

---

## 1. Overview

SPM957C2 reads from multiple refund record files simultaneously to display all refund types. Unlike SPM957 (GIRO only), SPM957C2 accesses SPMRFH (GIRO), SPMCHQ (Cheque), and SPMCSH (Cash).

---

## 2. Entity Relationship Diagram

```mermaid
erDiagram
    MENUCTL {
        int CTLKEY PK
        string CTLCTR
    }
    SPMRFH {
        string RFTTXN PK
        string RFTSTID
        string RFTSTUS
        string RFTTYP
    }
    SPMCHQ {
        string CHQNUM PK
        string CHQSTID
        string CHQSTUS
    }
    SPMCSH {
        string CSHREF PK
        string CSHSTID
        string CSHSTUS
    }
    MENUCTL ||--|| SPMRFH : "screen header ref"
    MENUCTL ||--|| SPMCHQ : "screen header ref"
    MENUCTL ||--|| SPMCSH : "screen header ref"
```

---

## 3. Entity Descriptions

| Entity | Physical File | Description |
|---|---|---|
| GIRO Refund Header | SPMRFH | GIRO refund requests |
| Cheque Refund Record | SPMCHQ | Cheque refund requests |
| Cash Refund Record | SPMCSH | Cash refund requests |
| Screen Header Control | MENUCTL | Singleton; school name and date |

---

## 4. Key Design Point

SPM957C2 consolidates views of three separate refund file types into a single subfile display. This is architecturally different from the type-specific enquiry programs (SPM185, SPM103, SPM172) which each access only one file type.

---

## 5. Source Download Status

None. All source files already staged locally.
