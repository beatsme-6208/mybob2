# SST943 -- Course Unit With No Active Student -- ERD

**Module:** S39 | **Primary Program:** SST943CL
**Document Standard:** Business View v2 | **Date:** December 2026

---

## Entity Relationship Diagram

```mermaid
erDiagram
    CourseUnitMaster ||--o{ StudentEnrolmentRecord : "has enrolments"
    StudentEnrolmentRecord }o--|| StudentMaster : "belongs to student"
    CourseUnitAlphaView }o--|| CourseUnitMaster : "indexed view"
    SystemOptions ||--|| JobQueueConfig : "provides job queue"
    WorkFileCourseUnits }o--o{ CourseUnitMaster : "multi-select staging"

    CourseUnitMaster {
        int     UnitNumber
        string  UnitShortName
        string  UnitDescription
    }

    CourseUnitAlphaView {
        string  UnitShortName
        int     UnitNumber
    }

    StudentEnrolmentRecord {
        int     StudentNumber
        int     UnitNumber
        date    CommencementDate
        date    TerminationDate
        string  EnrolmentStatus
    }

    StudentMaster {
        int     StudentNumber
        string  StudentName
        string  ActiveStatus
    }

    SystemOptions {
        int     OptionCode
        string  OptionValue
    }

    JobQueueConfig {
        string  JobQueueName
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
| CourseUnitMaster to StudentEnrolmentRecord | One-to-Many | Each course unit may have many student enrolments |
| StudentEnrolmentRecord to StudentMaster | Many-to-One | Each enrolment belongs to one student |
| CourseUnitAlphaView to CourseUnitMaster | View-to-Base | Sorted logical view used for search positioning |
| WorkFileCourseUnits to CourseUnitMaster | Many-to-Many (staging) | Temporary files hold multi-selected units for batch |

---

## Database Design Findings

1. **Batch program SST944JQ not staged** -- The entities StudentEnrolmentRecord and
   StudentMaster are inferred from the module's purpose. The actual tables read by
   SST944JQ are not determinable from available source files.

2. **Cut-off date logic is in the batch program** -- The SST943 selection screen
   collects the cut-off date but does not perform the "no active student" check
   itself. The cut-off date is passed as a character string (YYYYMMDD) to SST944JQ.

3. **Work file WRKDPT uses MBRGET/ADDMBR pattern** -- Members are allocated per
   run. If SST943CL exits normally (via Cmd 07), the ZAPMBR cleanup occurs via
   SST944JQ or at end of batch. If the user cancels (Cmd 01), ZAPMBR is called in
   END1 label before the program ends.

4. **No school-level authentication** -- SST943 does not call SGM580. This is
   intentional for a central administration report, but means any user who can
   reach the menu option can run the report for all course units.

5. **Date default is today via DATE10** -- DATE10 (CTLSRC utility) provides the
   system date with century. This is distinct from DAT508 used by most other modules.
   The result is functionally equivalent; the difference is the utility program used.
