# SPM185 Entity Relationship Diagram
## GIRO Refund Enquiry By Account Number

**Program:** SPM185  
**Module S No:** S156  

---

## 1. Overview

SPM185 accesses GIRO refund data through SPMRFQL2, a logical view on the GIRO refund records keyed by bank account number. This allows retrieval of all refunds associated with a specific bank account regardless of student.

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
        string RFTBKAC
        string RFTSTUS
        decimal RFTAMT
    }
    SPMRFQL2 {
        string RFQBKAC PK
        string RFQTXN
    }
    SPMRFW {
        string RFWMBR PK
        string RFWBKAC
    }
    MENUCTL ||--|| SPMRFH : "screen header ref"
    SPMRFQL2 ||--|| SPMRFH : "logical view by account"
    SPMRFH ||--o{ SPMRFW : "work records"
```

---

## 3. Entity Descriptions

| Entity | Physical File | Description |
|---|---|---|
| GIRO Refund Header | SPMRFH | GIRO refund request records; primary data source |
| GIRO Refund Logical by Account | SPMRFQL2 | Logical view on refund data, keyed by bank account number |
| GIRO Refund Work File | SPMRFW | Work-in-progress staging records |
| Screen Header Control | MENUCTL | Singleton; school name and date |

---

## 4. Key Design Point

The use of SPMRFQL2 (not SPMRFH directly) allows the program to avoid a full file scan when searching by account number. SPMRFQL2 provides a keyed path directly to refund records for a given account, making the enquiry efficient for high-volume files.

---

## 5. Source Download Status

None. All source files already staged locally.
