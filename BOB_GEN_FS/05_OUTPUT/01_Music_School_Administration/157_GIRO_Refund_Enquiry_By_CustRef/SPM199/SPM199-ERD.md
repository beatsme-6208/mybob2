# SPM199 Entity Relationship Diagram
## GIRO Refund Enquiry By Customer Reference Number

**Program:** SPM199  
**Module S No:** S157  

---

## 1. Entity Relationship Diagram

```mermaid
erDiagram
    MENUCTL {
        int CTLKEY PK
        string CTLCTR
    }
    SPMRFH {
        string RFTTXN PK
        string RFTCREF
        string RFTSTID
        string RFTSTUS
        decimal RFTAMT
    }
    SPMRFW {
        string RFWMBR PK
        string RFWCREF
    }
    MENUCTL ||--|| SPMRFH : "screen header ref"
    SPMRFH ||--o{ SPMRFW : "work records"
```

---

## 2. Entity Descriptions

| Entity | Physical File | Description |
|---|---|---|
| GIRO Refund Header | SPMRFH | GIRO refund records; RFTCREF is the customer reference number |
| GIRO Refund Work File | SPMRFW | Work-in-progress staging records |
| Screen Header Control | MENUCTL | Singleton; school name and date |

---

## 3. Source Download Status

None. All source files already staged locally.
