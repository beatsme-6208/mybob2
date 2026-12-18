# ERD — Teacher Seminar Stock Inquiry (STC638)

**Module:** Teacher Seminar Stock Inquiry | **Document Version:** 1.0 | **Generated:** December 2026

---

## Entity Relationship Diagram

```mermaid
erDiagram
    SEMINAR_MASTER {
        int     SeminarNumber PK
        int     CourseNumber FK
        int     RequestorTeacherNumber FK
        int     SpeakerTeacherNumber FK
        int     LocationCode FK
    }

    TEACHER_REQUISITION_HEADER {
        int     RequisitionNumber PK
        int     SeminarNumber FK
        int     MemberNumber FK
        char    RequisitionType
        date    StartDate
        date    ExpiryDate
        char    RequisitionStatus
    }

    MEMBER_MASTER {
        int     MemberNumber PK
        string  MemberName
        string  MemberType
    }

    SEMINAR_MASTER            ||--o{ TEACHER_REQUISITION_HEADER : "has requisitions"
    TEACHER_REQUISITION_HEADER }o--|| MEMBER_MASTER              : "belongs to"
```

*Diagram placeholder: diagrams\fig1_STC638_ERD.jpg*

---

## Entity Descriptions

### Seminar Master
Header of the display. Provides course, requestor, trainer, and location context for the subfile.

### Teacher Requisition Header (logical file access by seminar)
Core subfile entity. Each row represents one teacher requisition linked to the seminar, keyed by seminar number.

### Member Master
Provides member name and type for display in the subfile.

---

*End of ERD — STC638 Teacher Seminar Stock Inquiry*
