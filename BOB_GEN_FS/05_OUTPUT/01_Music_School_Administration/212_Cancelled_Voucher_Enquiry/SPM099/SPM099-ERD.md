# ERD -- Cancelled Voucher Enquiry

**Program:** SPM099 (Controller: SPM099CL)
**Menu Entry:** S No 212 -- Cancelled Voucher Enquiry

---

```mermaid
erDiagram
    CANCELLED_VOUCHER {
        decimal STUDENT_NUMBER FK
        char RECORD_TYPE
        decimal VOUCHER_NUMBER PK
        decimal CANCELLATION_DATE
        decimal AMOUNT
        char REASON_CODE
    }
    STUDENT_MASTER {
        decimal STUDENT_NUMBER PK
        char STUDENT_NAME
    }
    CANCELLED_VOUCHER }o--|| STUDENT_MASTER : "issued to"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Cancelled Voucher | Voided/cancelled voucher records | Read-only |
| Student Master | Student details | Chain |
