# ERD — Void Teacher Textbook Requisition (STC646)

**Module:** Void Teacher Textbook Requisition | **Document Version:** 1.0 | **Generated:** December 2026

---

## Entity Relationship Diagram

```mermaid
erDiagram
    TEACHER_REQUISITION_HEADER {
        int     RequisitionNumber PK
        char    RequisitionStatus
        int     MemberNumber FK
        date    ExpiryDate
        int     UpdatedByUserID
        date    UpdatedDate
    }

    MEMBER_MASTER {
        int     MemberNumber PK
        string  MemberName
    }

    TEACHER_REQUISITION_HEADER }o--|| MEMBER_MASTER : "belongs to"
```

*Diagram placeholder: diagrams\fig1_STC646_ERD.jpg*

---

## Entity Descriptions

### Teacher Requisition Header
Core entity. Status is updated from Work/Partial to 'V' (Void) on acceptance. Only non-Completed and non-Voided records can be voided.

### Member Master
Used to display the member's name on the void confirmation screen.

---

*End of ERD — STC646 Void Teacher Textbook Requisition*
