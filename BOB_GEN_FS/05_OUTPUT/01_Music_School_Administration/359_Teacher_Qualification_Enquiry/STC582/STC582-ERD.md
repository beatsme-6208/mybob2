# ERD — Teacher Qualification Enquiry (STC582)

**Module:** Teacher Qualification Enquiry  
**Program Group:** STC582CL → STC582  
**Document Version:** 1.0  
**Generated:** December 2026  

---

## Entity Relationship Diagram

```mermaid
erDiagram
    TEACHER_YMS {
        int     TeacherNumber PK
        char    TeacherType
        string  FirstName
        string  LastName
        string  OtherName
    }

    TEACHER_EXTERNAL {
        int     TeacherNumber PK
        char    TeacherType
        string  FirstName
        string  LastName
        string  OtherName
    }

    TEACHER_QUALIFICATION {
        int     TeacherNumber PK,FK
        char    TeacherType  PK
        string  ExamBoard    PK
        int     GradeLevel   PK
        string  QualType     PK
        string  Description
        date    ObtainedDate
        int     CreatedByUserID
        date    CreatedDate
        int     CreatedTime
        int     UpdatedByUserID
        date    UpdatedDate
        int     UpdatedTime
    }

    EXAM_BOARD_INSTITUTION {
        string  ExamBoardCode PK
        string  InstitutionName
    }

    TEACHER_TYPE_REF {
        char    TypeCode PK
        string  TypeDescription
    }

    USER_MASTER {
        int     UserID PK
        string  UserName
    }

    TEACHER_YMS        ||--o{ TEACHER_QUALIFICATION : "has qualifications"
    TEACHER_EXTERNAL   ||--o{ TEACHER_QUALIFICATION : "has qualifications"
    TEACHER_QUALIFICATION }o--|| EXAM_BOARD_INSTITUTION : "issued by"
    TEACHER_QUALIFICATION }o--|| TEACHER_TYPE_REF       : "categorised by"
    TEACHER_QUALIFICATION }o--|| USER_MASTER            : "created by"
    TEACHER_QUALIFICATION }o--|| USER_MASTER            : "updated by"
```

*Diagram placeholder: diagrams\fig1_STC582_ERD.jpg*

---

## Entity Descriptions

### Teacher (YMS)
YMS internal teacher master. Stores first, last, and other names. The combined name is formatted for display using the name assembly utility.

### Teacher (External / Non-YMS)
External teacher master for franchise or non-YMS staff. Same name fields as the YMS master but stored in a separate file.

### Teacher Qualification
Core data entity. Each record represents one qualification held by a teacher. The composite key includes Teacher Number, Teacher Type, Exam Board, Grade/Level, and Qualification Type. Stores the description, obtained date, and full audit trail (created-by/updated-by user IDs and timestamps).

### Exam Board / Institution
Reference table mapping exam board/institution codes to full institution names (e.g. ABRSM, Trinity). Used to resolve the code displayed in the qualification list to a readable name in the detail view.

### Teacher Type Reference
Code table (STCTTY) defining valid teacher types (e.g. YMS, Non-YMS). Used to validate user input and to resolve the type code to a description for display.

### User Master
System user master. Stores the display name for each user ID. Used in the detail view to resolve the created-by and updated-by user IDs to readable names.

---

## Relationship Notes

- One teacher (YMS or external) may have zero or many qualification records.
- Each qualification record is linked to exactly one exam board/institution.
- Teacher Type drives which master file (YMS or External) is used to validate and retrieve the teacher's name.
- The User Master is referenced twice per qualification record: once for the creating user and once for the last-updating user.

---

*End of ERD — STC582 Teacher Qualification Enquiry*
