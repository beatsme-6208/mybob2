# SGM682 -- Course Fee Enquiry By School -- ERD

**Module:** S33 | **Primary Program:** SGM682CL
**Document Standard:** Business View v2 | **Date:** December 2026

---

## Entity Relationship Diagram

```mermaid
erDiagram
    CourseUnitMaster ||--o{ CourseFeeRecord : "has fee bands"
    CourseUnitMaster }o--|| CourseCode : "belongs to"
    CourseFeeRecord }o--|| SchoolLocation : "fee applies to school"
    CourseFeeRecord ||--o| SuspendedClassFee : "may have suspension"
    CourseFeeRecord }o--|| FeeTermsRecord : "uses fee term months"
    SuspendedClassFee }o--o| SpecialBillingRecord : "overrides fee terms"
    SchoolLocation }o--|| UserSchoolAccessLevel : "access controlled by"
    CourseFeeRecord }o--|| GSTRate : "rate applied at display"

    CourseUnitMaster {
        int     UnitNumber
        string  UnitShortName
        string  UnitDescription
        int     CourseCodeNumber
    }

    CourseCode {
        int     CourseCodeNumber
        string  CourseShortName
        string  CourseDescription
    }

    CourseFeeRecord {
        int     UnitNumber
        int     SchoolNumber
        string  ClassHourType
        date    FeeStartDate
        date    FeeEndDate
        decimal TuitionFee
        decimal FacilityFee
        string  RecordStatus
        int     CreatedByUserId
        date    CreatedDate
        int     UpdatedByUserId
        date    UpdatedDate
    }

    SuspendedClassFee {
        int     UnitNumber
        int     SchoolNumber
        string  ClassHourType
        date    FeeStartDate
        date    SuspendEffectiveDate
        string  RecordStatus
    }

    FeeTermsRecord {
        int     SchoolNumber
        int     CourseBaseNumber
        int     FeeTermMonths
    }

    SpecialBillingRecord {
        int     UnitNumber
        int     SchoolNumber
        int     FeeTermMonths
    }

    SchoolLocation {
        int     SchoolNumber
        string  SchoolName
        string  SchoolShortName
    }

    UserSchoolAccessLevel {
        int     UserNumber
        int     SchoolNumber
        int     AccessLevel
    }

    GSTRate {
        string  OptionCode
        decimal GSTRatePercent
    }
```

---

---

## Relationship Notes

| Relationship | Type | Notes |
|---|---|---|
| CourseUnitMaster to CourseFeeRecord | One-to-Many | One course unit may have multiple fee bands (by school, type, date) |
| CourseFeeRecord to SuspendedClassFee | One-to-Zero-or-One | A fee record may optionally have a suspension record |
| CourseFeeRecord to FeeTermsRecord | Many-to-One | Multiple fee records for a school share the same fee term months |
| SuspendedClassFee to SpecialBillingRecord | Zero-or-One | Special billing overrides standard fee months; not always present |
| SchoolLocation to UserSchoolAccessLevel | One-to-Many | One school accessed by multiple users at varying levels |
| CourseFeeRecord to GSTRate | Many-to-One | GST rate is a single system-wide value applied at runtime |

---

## Database Design Findings

1. **No primary key constraint visible** -- The course fee record uses a composite key
   (unit number + school + class hour type + fee start date). No explicit uniqueness
   constraint enforced at database level; reliance on application logic only.

2. **GST computed at display, not stored** -- The GST-inclusive amount is calculated
   at runtime and never persisted. If the GST rate changes, historical fee displays
   would reflect the new rate rather than the rate at the time of the original fee entry.

3. **Special billing override is silent** -- There is no flag on the fee record or the
   display screen indicating that special billing is in effect. This creates a hidden
   data dependency that could mislead users comparing fees across periods.

4. **Fee term months from two sources** -- The number of fee payment months is sourced
   from either FeeTermsRecord (standard) or SpecialBillingRecord (override). No single
   canonical field on the fee record stores the effective months value.

5. **Suspended class fee table is an extension** -- The SuspendedClassFee entity
   shares the same composite key as CourseFeeRecord but is a physically separate file.
   Orphan risk exists if a fee record is deleted without also deleting the suspension record.

6. **School number 0 means all authorised schools** -- A school number of zero in the
   search filter is treated as "all schools the user is authorised for," relying on the
   user access control table (UserSchoolAccessLevel) to filter results at display time.
