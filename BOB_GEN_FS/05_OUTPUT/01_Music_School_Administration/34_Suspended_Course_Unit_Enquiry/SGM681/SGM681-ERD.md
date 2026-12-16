# SGM681 -- Suspended Course Unit Enquiry -- ERD

**Module:** S34 | **Primary Program:** SGM681CL
**Document Standard:** Business View v2 | **Date:** December 2026

---

## Entity Relationship Diagram

```mermaid
erDiagram
    CourseUnitMaster ||--o{ SuspendedClassFeeRecord : "has suspension records"
    SuspendedClassFeeRecord }o--|| SchoolLocation : "suspension applies to school"
    SuspendedClassFeeRecord }o--|| ClassHourTypeReference : "decoded by"
    SuspendedClassFeeRecord }o--|| FeeStatusReference : "status decoded by"
    SuspendedClassFeeRecord }o--|| SchoolUserMaster : "created by"
    SuspendedClassFeeRecord }o--|| SchoolUserMaster : "updated by"
    SchoolLocation }o--|| UserSchoolAccessLevel : "access controlled by"

    CourseUnitMaster {
        int     UnitNumber
        string  UnitShortName
        string  UnitDescription
    }

    SuspendedClassFeeRecord {
        int     UnitNumber
        int     SchoolNumber
        string  ClassHourType
        date    SuspendEffectiveDate
        string  RecordStatus
        int     CreatedByUserId
        date    CreatedDate
        time    CreatedTime
        int     UpdatedByUserId
        date    UpdatedDate
        time    UpdatedTime
    }

    SchoolLocation {
        int     SchoolNumber
        string  SchoolName
        string  SchoolShortName
    }

    ClassHourTypeReference {
        string  TableName
        string  TypeCode
        string  TypeDescription
    }

    FeeStatusReference {
        string  TableName
        string  StatusCode
        string  StatusDescription
    }

    SchoolUserMaster {
        int     UserNumber
        string  UserName
    }

    UserSchoolAccessLevel {
        int     UserNumber
        int     SchoolNumber
        int     AccessLevel
    }
```

---

---

## Relationship Notes

| Relationship | Type | Notes |
|---|---|---|
| CourseUnitMaster to SuspendedClassFeeRecord | One-to-Many | One course unit may have suspension records across multiple schools and dates |
| SuspendedClassFeeRecord to SchoolLocation | Many-to-One | Each suspension record belongs to one school |
| SuspendedClassFeeRecord to ClassHourTypeReference | Many-to-One | Type decoded at runtime from shared reference table SOPTYP |
| SuspendedClassFeeRecord to FeeStatusReference | Many-to-One | Status decoded at runtime from shared reference table SZSTSF |
| SuspendedClassFeeRecord to SchoolUserMaster | Many-to-One | Created-by and updated-by user numbers resolved to names |

---

## Database Design Findings

1. **Composite key with no enforced uniqueness** -- The suspension record is keyed on
   unit number + school + class hour type + effective date. No database constraint
   enforces uniqueness; the application relies on key logic to prevent duplicates.

2. **Audit trail stored as user numbers, not names** -- The created-by and updated-by
   fields store numeric user identifiers. User names are resolved at runtime by
   chaining to the school user master file. If a user record is deleted, names
   become blank without warning.

3. **Status codes decoded from a shared reference table** -- The record status (SZSTSF)
   is a shared lookup used across multiple modules. Any change to the reference table
   values affects all consuming programs simultaneously.

4. **Class hour type decoded from SOPTYP table** -- The class hour type meaning is
   not stored on the suspension record itself; it must be decoded at runtime.
   This creates a silent gap if the SOPTYP reference table is not kept in sync.

5. **No delete cascade** -- The source code does not show any cascade-delete logic.
   If a course unit master record is removed, its suspension records may remain as
   orphans in the database.
