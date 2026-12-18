# ERD — Teacher Seminar Master Inquiry (STC637)

**Module:** Teacher Seminar Master Inquiry | **Document Version:** 1.0 | **Generated:** December 2026

---

## Entity Relationship Diagram

```mermaid
erDiagram
    SEMINAR_MASTER {
        int     SeminarNumber PK
        char    SeminarStatus
        string  Description
        int     RequestorTeacherNumber FK
        int     SpeakerTeacherNumber   FK
        int     LocationCode           FK
        int     CourseNumber           FK
        date    StartDate
        date    EndDate
        int     CreatedByUserID
        date    CreatedDate
        int     UpdatedByUserID
        date    UpdatedDate
    }

    TEACHER_MASTER {
        int     TeacherNumber PK
        string  Name
    }

    LOCATION_REF {
        int     LocationCode PK
        string  LocationName
    }

    COURSE_CODE_TABLE {
        int     CourseNumber PK
        string  CourseDescription
    }

    SEMINAR_MASTER     }o--||  TEACHER_MASTER     : "requested by"
    SEMINAR_MASTER     }o--||  TEACHER_MASTER     : "speaker is"
    SEMINAR_MASTER     }o--||  LOCATION_REF       : "held at"
    SEMINAR_MASTER     }o--||  COURSE_CODE_TABLE  : "associated with"
```

*Diagram placeholder: diagrams\fig1_STC637_ERD.jpg*

---

## Entity Descriptions

Same as STC628 — STC637 is a read-only inquiry view of the same Seminar Master entity. No data is written.

---

*End of ERD — STC637 Teacher Seminar Master Inquiry*
