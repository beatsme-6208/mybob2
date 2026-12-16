# SGM690 -- Course Unit Fee Listing -- ERD

**Module:** S37 | **Primary Program:** SGM690CL
**Document Standard:** Business View v2 | **Date:** December 2026

---

## Entity Relationship Diagram

```mermaid
erDiagram
    CourseUnitMaster ||--o{ CourseFeeRecord : "has fee records"
    CourseFeeRecord }o--|| SchoolLocation : "fee applies to school"
    SchoolLocation }o--|| UserSchoolAccessLevel : "access controlled by"
    SystemOptions ||--|| JobQueueConfig : "provides job queue"
    WorkFileSchools }o--o{ SchoolLocation : "multi-select staging"
    WorkFileCourseUnits }o--o{ CourseUnitMaster : "multi-select staging"

    CourseUnitMaster {
        int     UnitNumber
        string  UnitShortName
        string  UnitDescription
        date    CreatedDate
    }

    CourseFeeRecord {
        int     UnitNumber
        int     SchoolNumber
        date    EffectiveDateFrom
        decimal TuitionFee
        decimal FacilityFee
        string  RecordStatus
        date    CreatedDate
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
| CourseUnitMaster to CourseFeeRecord | One-to-Many | One course unit may have multiple fee records per school and date |
| CourseFeeRecord to SchoolLocation | Many-to-One | Each fee record is associated with one school |
| SchoolLocation to UserSchoolAccessLevel | One-to-Many | Access to schools controlled per user |
| WorkFileSchools to SchoolLocation | Many-to-Many (staging) | Temporary files hold multi-selected schools for the batch run |
| WorkFileCourseUnits to CourseUnitMaster | Many-to-Many (staging) | Temporary files hold multi-selected units for the batch run |

---

## Database Design Findings

1. **Work files are runtime ephemeral** -- WRKDLC and WRKDPT are temporary member-based
   files allocated per job run. Their schema is not derivable from the SGM690 source alone;
   the ADDMBR utility defines the actual member layout.

2. **Batch report program not staged** -- The actual batch report program called by the CL
   is not identified in the available source. The CourseFeeRecord entity above is inferred
   from the selection parameters passed to it.

3. **Activity status (Y/N/Blank) is not stored on a lookup table** -- The active records
   flag is handled as a free-text entry and validated in the RPG flow; it is not decoded
   from a reference table, unlike most other status fields in this module family.

4. **Effective date and creation date filters are independent** -- The two date filters
   (effective date from and creation date range) can be used independently or together.
   The batch program is assumed to combine them with AND logic, but this cannot be
   confirmed without the batch source.

5. **Screen was last updated April 2016 (TAYLH)** -- The DSPF source tag indicates
   version 7.1 tools and an April 2016 modification; no prior version history is
   available in the staged files.
