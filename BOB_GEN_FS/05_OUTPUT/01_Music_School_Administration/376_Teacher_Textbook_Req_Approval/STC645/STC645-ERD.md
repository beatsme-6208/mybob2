# ERD — Teacher Textbook Req Approval (STC645)

**Module:** Teacher Textbook Req Approval | **Document Version:** 1.0 | **Generated:** December 2026

---

## Entity Relationship Diagram

```mermaid
erDiagram
    SEMINAR_MASTER {
        int     SeminarNumber PK
        char    SeminarStatus
        int     UpdatedByUserID
        date    UpdatedDate
    }

    TEACHER_REQUISITION_HEADER {
        int     RequisitionNumber PK
        int     SeminarNumber FK
        char    RequisitionStatus
    }

    AR_SALESPERSON {
        int     SalespersonID PK
        string  SalespersonName
        decimal DiscountCommission
    }

    SEMINAR_MASTER            ||--o{ TEACHER_REQUISITION_HEADER : "has requisitions"
    SEMINAR_MASTER            }o--|| AR_SALESPERSON              : "approved by"
```

*Diagram placeholder: diagrams\fig1_STC645_ERD.jpg*

---

## Entity Descriptions

### Seminar Master
Status is updated from Pending ('P') to Completed ('C') on approval. The approving user ID and date are recorded.

### Teacher Requisition Header
All records linked to the seminar with status 'X' are updated to 'W' (Work) on approval, enabling textbook fulfilment.

### AR Salesperson
Provides the approver's name and discount commission authority. Used in both the approval authority check and the on-behalf-of display.

---

*End of ERD — STC645 Teacher Textbook Req Approval*
