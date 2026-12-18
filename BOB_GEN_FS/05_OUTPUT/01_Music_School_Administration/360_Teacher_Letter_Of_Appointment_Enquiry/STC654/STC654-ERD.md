# ERD — Teacher Letter Of Appointment Enquiry (STC654)

**Module:** Teacher Letter Of Appointment Enquiry  
**Program Group:** STC654CL → STC654  
**Document Version:** 1.0  
**Generated:** December 2026  

---

## Entity Relationship Diagram

```mermaid
erDiagram
    TEACHER_MASTER {
        int     TeacherNumber PK
        string  FirstName
        string  LastName
        string  OtherName
        date    JoinedDate
        date    QuitDate
    }

    LETTER_OF_APPOINTMENT {
        int     TeacherNumber PK,FK
        date    EffectiveDate PK
        date    EndDate
        date    SignedDate
        decimal PeakHours
        decimal NonPeakHours
        int     CreatedByUserID
        date    CreatedDate
        int     CreatedTime
        int     UpdatedByUserID
        date    UpdatedDate
        int     UpdatedTime
    }

    USER_MASTER {
        int     UserID PK
        string  UserName
    }

    TEACHER_MASTER          ||--o{ LETTER_OF_APPOINTMENT : "has appointments"
    LETTER_OF_APPOINTMENT   }o--|| USER_MASTER            : "created by"
    LETTER_OF_APPOINTMENT   }o--|| USER_MASTER            : "updated by"
```

*Diagram placeholder: diagrams\fig1_STC654_ERD.jpg*

---

## Entity Descriptions

### Teacher Master
YMS internal teacher master. Provides teacher number, full name (assembled from first/last/other), join date, and quit date. Used to populate the name column in the list and to show employment dates in the detail view.

### Letter of Appointment
Core data entity. Each record represents one Letter of Appointment for a teacher. The composite key is teacher number plus effective date. Stores the end date, signed date, peak hours, non-peak hours, and a full audit trail (created-by/updated-by IDs and timestamps).

### User Master
System user master. Maps user IDs to display names. Referenced twice per LA record — once for the creating user and once for the last-updating user. If the user ID cannot be found, the name field is left blank.

---

## Relationship Notes

- One teacher may have zero or many Letter of Appointment records (representing successive contract terms).
- Each LA record has a unique effective date per teacher.
- The User Master is referenced twice per LA record for audit purposes.
- The list screen shows a calculated "Total Hours" field (peak + non-peak), which is derived and not stored separately.

---

*End of ERD — STC654 Teacher Letter Of Appointment Enquiry*
