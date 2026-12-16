# SST946 -- Active/Inactive Student By Course Unit -- ERD

**Module:** S40 | **Primary Program:** SST946CL
**Document Standard:** Business View v2 | **Date:** December 2026

---

## Entity Relationship Diagram

```mermaid
erDiagram
    StudentMaster ||--o{ StudentEnrolmentRecord : "has enrolments"
    StudentEnrolmentRecord }o--|| CourseUnitMaster : "enrolled in"
    CourseUnitMaster }o--|| CourseCodeMaster : "belongs to course code"
    StudentEnrolmentRecord }o--|| SchoolLocation : "at school"
    SchoolLocation }o--|| UserSchoolAccessLevel : "access controlled by"
    FeeStatusReference ||--o{ StudentEnrolmentRecord : "status decoded by"
    SystemOptions ||--|| JobQueueConfig : "provides job queue"
    WorkFileSchools }o--o{ SchoolLocation : "multi-select staging"
    WorkFileCourseUnits }o--o{ CourseUnitMaster : "multi-select staging"

    StudentMaster {
        int     StudentNumber
        string  StudentName
        string  ActiveStatus
    }

    StudentEnrolmentRecord {
        int     StudentNumber
        int     UnitNumber
        int     SchoolNumber
        date    CommencementDate
        string  EnrolmentStatus
        string  PaymentMonth
    }

    CourseUnitMaster {
        int     UnitNumber
        string  UnitShortName
        string  UnitDescription
        int     CourseCodeNumber
    }

    CourseCodeMaster {
        int     CourseCodeNumber
        string  CourseCodeShortName
        string  CourseDescription
    }

    SchoolLocation {
        int     SchoolNumber
        string  SchoolName
    }

    UserSchoolAccessLevel {
        int     UserNumber
        int     SchoolNumber
        int     AccessLevel
    }

    FeeStatusReference {
        string  TableName
        string  StatusCode
        string  StatusDescription
    }

    SystemOptions {
        int     OptionCode
        string  OptionValue
    }

    JobQueueConfig {
        string  JobQueueName
    }

    WorkFileSchools {
        string  MemberName
        int     SchoolNumber
    }

    WorkFileCourseUnits {
        string  MemberName
        int     UnitNumber
    }
```

---

---

## Relationship Notes

| Relationship | Type | Notes |
|---|---|---|
| StudentMaster to StudentEnrolmentRecord | One-to-Many | One student may be enrolled in multiple course units |
| StudentEnrolmentRecord to CourseUnitMaster | Many-to-One | Each enrolment is for one course unit |
| CourseUnitMaster to CourseCodeMaster | Many-to-One | Each course unit belongs to one course code |
| StudentEnrolmentRecord to SchoolLocation | Many-to-One | Each enrolment is at one school location |
| FeeStatusReference to StudentEnrolmentRecord | One-to-Many | Status codes decoded via SZSTSF table |
| WorkFileSchools to SchoolLocation | Many-to-Many (staging) | Temporary files hold multi-selected schools for batch |
| WorkFileCourseUnits to CourseUnitMaster | Many-to-Many (staging) | Temporary files hold multi-selected units for batch |

---

## Database Design Findings

1. **Batch program SST947JQ not staged** -- The entities StudentMaster and
   StudentEnrolmentRecord are inferred from the module's purpose. The actual
   tables read by SST947JQ are not determinable from available source files.

2. **Two separate work files** -- Unlike most modules that use only WRKDPT,
   SST946 uses both WRKDLC (for schools) and WRKDPT (for course units).
   Both are allocated by ADDMBR and cleaned up by two ZAPMBR calls.

3. **Course base validation in CHKCRU** -- When a course unit is entered manually,
   the system chains SGMCCT (course code master) to validate that the course unit's
   base course code exists. If not found (error 91 set), ERR,18 is shown.
   This cross-entity validation is unique to SST946 among the batch report modules.

4. **System options code 9322 differs from most modules** -- SST946CL retrieves the
   job queue using option code 9322 rather than the standard 8228 used by SPM854,
   SST943, and SGM690. This suggests SST946 uses a different job queue priority
   or a dedicated batch queue for student activity reports.

5. **Student status uses "?" lookup** -- The SZSTSF status code lookup with "?" cycling
   is consistent with SGM681 and SGM682. If the reference table is not maintained,
   the cycling returns to whatever the TBLF03 utility provides as the first valid code.
