# ERD — Teacher Seminar Assignment (STC631)

**Module:** Teacher Seminar Assignment  
**Program Group:** STC631CL → STC631  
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
        int     SeminarNumber PK,FK
        int     MemberNumber  PK,FK
        string  MemberType
    }

    MEMBER_MASTER {
        int     MemberNumber PK
        string  MemberName
        string  MemberType
    }

    SEMINAR_MASTER            ||--o{ SEMINAR_SESSION_ASSIGNMENT : "has assignments"
    MEMBER_MASTER             ||--o{ SEMINAR_SESSION_ASSIGNMENT : "assigned to"
```

*Diagram placeholder: diagrams\fig1_STC631_ERD.jpg*

---

## Entity Descriptions

### Seminar Master
Reference for the seminar. Must be in Work status for assignment. Provides the seminar number and description displayed on the assignment screen.

### Seminar Session Assignment
Core entity. Each record links one member (teacher) to one seminar. The member type is stored with the assignment. Members must be of type YMT (YMS Teacher) or TEA (Teacher).

### Member Master (MKTCIR)
Customer/member master. Used to validate member numbers and resolve member names and types. Only members with YMT or TEA type can be assigned to a seminar.

---

## Relationship Notes

- One seminar may have zero or many teacher assignments.
- A teacher (member) may be assigned to multiple seminars.
- Assignment is composite-keyed on seminar number and member number.

---

*End of ERD — STC631 Teacher Seminar Assignment*
