# ERD -- Debit Note Enquiry By Customer

**Program:** SPM881 (no CLP)
**Menu Entry:** S No 213 -- Debit Note Enquiry By Customer

---

```mermaid
erDiagram
    DEBIT_NOTE {
        decimal DEBIT_NOTE_NUMBER PK
        decimal CUSTOMER_NUMBER FK
        decimal SCHOOL_NUMBER FK
        decimal DEBIT_DATE
        decimal AMOUNT
        char STATUS
    }
    CUSTOMER_MASTER {
        decimal CUSTOMER_NUMBER PK
        char CUSTOMER_NAME
    }
    DEBIT_NOTE }o--|| CUSTOMER_MASTER : "raised against"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Debit Note | Debit notes raised | Read-only |
| Customer Master | Customer/member details | Chain by customer number |
