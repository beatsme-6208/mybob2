# ERD — Teacher Seminar Master Maintenance (STC628)

**Module:** Teacher Seminar Master Maintenance  
**Program Group:** STC628CL → STC628  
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
        int     RequestorTeacherNumber FK
        int     SpeakerTeacherNumber   FK
        int     LocationCode           FK
        int     CourseNumber           FK
        date    SeminarStartDate
        date    SeminarEndDate
        int     CreatedByUserID
        date    CreatedDate
        int     UpdatedByUserID
        date    UpdatedDate
    }

    TEACHER_MASTER {
        int     TeacherNumber PK
        string  FirstName
        string  LastName
        string  OtherName
    }

    LOCATION_REF {
        int     LocationCode PK
        string  LocationName
    }

    COURSE_CODE_TABLE {
        int     CourseNumber PK
        string  CourseDescription
    }

    EDU_USER_MASTER {
        int     EduUserNumber PK
        string  UserName
    }

    SEMINAR_MASTER     }o--||  TEACHER_MASTER     : "requested by"
    SEMINAR_MASTER     }o--||  TEACHER_MASTER     : "speaker is"
    SEMINAR_MASTER     }o--||  LOCATION_REF       : "held at"
    SEMINAR_MASTER     }o--||  COURSE_CODE_TABLE  : "associated with"
    SEMINAR_MASTER     }o--||  EDU_USER_MASTER    : "created by"
    SEMINAR_MASTER     }o--||  EDU_USER_MASTER    : "updated by"
```

*Diagram placeholder: diagrams\fig1_STC628_ERD.jpg*

---

## Entity Descriptions

### Seminar Master
Core entity for this module. Each record represents one seminar event. Status "W" (Work) indicates a seminar under creation that is not yet finalised. Fields include the description, requestor, speaker, location, associated course, seminar dates, and audit trail.

### Teacher Master
YMS teacher records. Referenced twice per seminar — once for the requestor (the person requesting the seminar) and once for the speaker. The full name is assembled and shown beside each field.

### Location Reference
Store/location reference table. Maps location codes to their display names. Used to validate the seminar venue and display the location name.

### Course Code Table
Course number-to-description mapping. Each seminar is associated with one course. The course number is validated and its description shown on the detail screen.

### Education User Master
Education system user records. The creating and updating EDU user IDs are recorded in the seminar master. The EDU user number (not the system user ID) is stored.

---

## Relationship Notes

- One seminar has exactly one requestor teacher and optionally one speaker teacher (both from the same Teacher Master file).
- Each seminar is held at exactly one location and is associated with one course.
- The EDU User Master is referenced twice per seminar record: for the creating user and the last-updating user.
- Seminars are created in Work status (W). The lifecycle beyond Work status is managed by downstream modules.

---

*End of ERD — STC628 Teacher Seminar Master Maintenance*
