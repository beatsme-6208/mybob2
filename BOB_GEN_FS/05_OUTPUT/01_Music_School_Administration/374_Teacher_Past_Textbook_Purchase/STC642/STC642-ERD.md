# ERD — Teacher Past Textbook Purchase (STC642)

**Module:** Teacher Past Textbook Purchase | **Document Version:** 1.0 | **Generated:** December 2026

---

## Entity Relationship Diagram

```mermaid
erDiagram
    MEMBER_MASTER {
        int     MemberNumber PK
        string  MemberName
        string  MemberType
    }

    TEACHER_REQUISITION_HEADER {
        int     RequisitionNumber PK
        int     MemberNumber FK
        int     SeminarNumber FK
    }

    TEACHER_REQUISITION_DETAIL {
        int     RequisitionNumber FK
        int     SKUNumber         FK
        decimal UnitNetPrice
        int     ReceiptNumber FK
        int     StoreLocation FK
        char    DestinationType
    }

    INVENTORY_MASTER {
        int     SKUNumber PK
        string  Description
        string  ModelNumber
    }

    POS_SALES_HEADER {
        int     ReceiptNumber PK
        int     StoreLocation FK
        date    TransactionDate
    }

    MEMBER_MASTER               ||--o{ TEACHER_REQUISITION_HEADER : "has requisitions"
    TEACHER_REQUISITION_HEADER  ||--o{ TEACHER_REQUISITION_DETAIL  : "has line items"
    TEACHER_REQUISITION_DETAIL  }o--|| INVENTORY_MASTER            : "is a SKU"
    TEACHER_REQUISITION_DETAIL  }o--o| POS_SALES_HEADER            : "receipt"
```

*Diagram placeholder: diagrams\fig1_STC642_ERD.jpg*

---

## Entity Descriptions

### Member Master
Used to validate the membership number and display the member's name and type.

### Teacher Requisition Header
Links the member to their seminar requisitions.

### Teacher Requisition Detail
SKU-level line items for each requisition. Source of the subfile rows.

### Inventory Master
Provides SKU descriptions and model numbers for the subfile rows.

### POS Sales Header
Referenced when "I" is selected to open the POS receipt inquiry.

---

*End of ERD — STC642 Teacher Past Textbook Purchase*
