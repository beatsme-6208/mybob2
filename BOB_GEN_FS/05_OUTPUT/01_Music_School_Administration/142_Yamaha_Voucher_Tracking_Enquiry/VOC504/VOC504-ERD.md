# VOC504 — Yamaha Voucher Tracking Enquiry
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STORE-MASTER {
        string StoreCode PK
        string StoreName
    }
    VOUCHER-HEADER {
        string VoucherNumber PK
        string StoreCode FK
        date IssueDate
        string Status
    }
    VOUCHER-DETAIL {
        string DetailID PK
        string VoucherNumber FK
        string ItemDescription
        decimal Amount
    }

    STORE-MASTER ||--o{ VOUCHER-HEADER : "has"
    VOUCHER-HEADER ||--o{ VOUCHER-DETAIL : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Store Master (TBLSTR) | Store validated and displayed in the enquiry |
| Voucher Header (VOCHDR) | Voucher headers displayed in the subfile |
| Voucher Detail (VOCDTL) | Detail records for a selected voucher |

---

### Relationships

- A Store has multiple Voucher Headers.
- Each Voucher Header has one or more Voucher Detail records.
- Enquiry is keyed by store and date via VOCHDRL2.

---

### Critical Findings

- NO CLP wrapper - direct RPG call.
- Read-only subfile enquiry keyed by store and date.
- VOCHDRL2 is a logical file over VOCHDR (RVOCHDR renamed HDRL2).
