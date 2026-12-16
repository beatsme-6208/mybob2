# SGM653 -- Listing of Courses Conducted by YMS -- ERD

**Module:** S38 | **Primary Program:** SGM653CL
**Document Standard:** Business View v2 | **Date:** December 2026

---

## Entity Relationship Diagram

```mermaid
erDiagram
    CourseMaster ||--o{ CourseLocationRecord : "has location records"
    CourseMaster }o--|| CourseAlphaView : "indexed as"
    SystemOptions ||--|| JobQueueConfig : "provides job queue"
    WorkFileCourseUnits }o--o{ CourseMaster : "multi-select staging"

    CourseMaster {
        int     CourseNumber
        string  CourseShortName
        string  CourseDescription
    }

    CourseAlphaView {
        string  CourseShortName
        int     CourseNumber
    }

    CourseLocationRecord {
        int     CourseNumber
        int     LocationNumber
        string  LocationName
        string  RecordStatus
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
        int     CourseNumber
    }
```

---

---

## Relationship Notes

| Relationship | Type | Notes |
|---|---|---|
| CourseMaster to CourseLocationRecord | One-to-Many | One course may be conducted at multiple YMS locations |
| CourseMaster to CourseAlphaView | One-to-One | Logical view sorted by short name used for search |
| WorkFileCourseUnits to CourseMaster | Many-to-Many (staging) | Temporary files hold multi-selected courses for the batch run |

---

## Database Design Findings

1. **Batch report program SGM653JQ not staged** -- The actual report entity
   (CourseLocationRecord) is an inference based on the module description; the
   exact tables read by SGM653JQ are unknown from available source files.

2. **Work file is temporary and member-based** -- WRKDPT is allocated per run via
   MBRGET/ADDMBR, holds selected course numbers, and is cleaned up via ZAPMBR.
   The member layout is defined by the utility, not by the SGM653 source.

3. **Multi-course selection uses SST640 popup** -- The SST640 program is a shared
   multi-course-code selection helper used across multiple listing modules.
   It writes directly to the WRKDPT work file.

4. **Program header names the entity "courses conducted by Location"** -- This
   aligns with a physical concept of a course being delivered at a named YMS
   location (school or centre). The term "YMS" in the description refers to
   Yamaha Music School -- the report shows which courses are offered at which
   YMS-operated locations.

5. **Modification history shows July 2011 as only change** -- One amendment added
   schedule date/time support. The core course selection and submission logic is
   unchanged from the original June 2011 implementation.
