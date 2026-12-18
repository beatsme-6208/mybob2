# ERD — Seminar Stock Requisition (STC633)

**Module:** Seminar Stock Requisition  
**Program Group:** STC633CL → STC633  
**Document Version:** 1.0  
**Generated:** December 2026  

---

## Entity Relationship Diagram

```mermaid
erDiagram
    SEMINAR_MASTER {
        int     SeminarNumber PK
        char    SeminarStatus
        string  Description
    }

    SEMINAR_SESSION_ASSIGNMENT {
        int     SeminarNumber FK
        int     MemberNumber
    }

    STOCK_REQUISITION_HEADER {
        int     SeminarNumber FK
        date    PurchaseExpiryDate
        int     CreatedByUserID
        date    CreatedDate
    }

    SEMINAR_MASTER            ||--o{ SEMINAR_SESSION_ASSIGNMENT : "has assignments"
    SEMINAR_MASTER            ||--o| STOCK_REQUISITION_HEADER   : "creates"
```

*Diagram placeholder: diagrams\fig1_STC633_ERD.jpg*

---

## Entity Descriptions

### Seminar Master
The seminar record. Must be in Work status and have at least one teacher assignment before a stock requisition can be created.

### Seminar Session Assignment
Pre-condition: at least one assignment must exist before STC633 will accept the requisition request.

### Stock Requisition Header
Created by the downstream STC634CL program when STC633 Cmd 07 is accepted. Linked to the seminar with the purchase expiry date.

---

*End of ERD — STC633 Seminar Stock Requisition*
