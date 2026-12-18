# ERD — Teacher Requisition Expiry Extension (STC643)

**Module:** Teacher Requisition Expiry Extension | **Document Version:** 1.0 | **Generated:** December 2026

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

*Diagram placeholder: diagrams\fig1_STC643_ERD.jpg*

---

## Entity Descriptions

### Teacher Requisition Header
Core entity. Holds the requisition record with its status (W=Work, P=Partial, C=Complete, V=Void) and expiry date. Only W and P status records can have their expiry extended.

### Member Master
Customer/member record. Used to display the member's name on the extension screen.

---

*End of ERD — STC643 Teacher Requisition Expiry Extension*
