# Entity Relationship Diagram: Course Unit Enquiry

**Module:** SGM551 - Course Unit Enquiry
**Business Domain:** Music School Administration - Course Catalogue
**Document Standard:** Business View v2
**Last Updated:** December 2026

---

## Diagram

```mermaid
erDiagram
    SYSTEM_CONTROL {
        string CompanyName
        string ControlScreen
    }

    COURSE {
        int CourseNumber PK
        string CourseCode
        string CourseDescription
    }

    COURSE_UNIT {
        int UnitNumber PK
        string UnitCode
        string UnitDescription
        int Level
        string ClassType
        int MinSize
        int MaxSize
        string CertificateType
        int NextUnitNumber FK
        int ParentCourseNumber FK
        date CreationDate
        int CreatedByUserID FK
        date UpdatedDate
        int UpdatedByUserID FK
    }

    COURSE_UNIT_AGE_ATTRIBUTES {
        int UnitNumber PK
        decimal AgeFrom
        decimal AgeTo
        int LessonsPerMonth
    }

    SYSTEM_USERS {
        int UserID PK
        string FullName
    }

    CODE_TABLE {
        string TableName PK
        string CodeValue PK
        string Description
    }

    CALLING_PROGRAM {
        int ReturnedUnitNumber
        string ReturnedUnitCode
    }

    SYSTEM_CONTROL ||--o{ COURSE_UNIT : "provides header"
    COURSE ||--o{ COURSE_UNIT : "contains"
    COURSE_UNIT ||--o| COURSE_UNIT_AGE_ATTRIBUTES : "has age attributes"
    COURSE_UNIT }o--|| CODE_TABLE : "type decoded via"
    COURSE_UNIT ||--o| COURSE_UNIT : "followed by"
    COURSE_UNIT ||--o| SYSTEM_USERS : "created by"
    COURSE_UNIT ||--o| SYSTEM_USERS : "updated by"
    COURSE_UNIT ||--o| CALLING_PROGRAM : "selected entry returned to"
```

---

## Entity Descriptions

### SYSTEM_CONTROL
Represents the system-wide control record (MENUCTL). Provides the company name shown in the screen header. Read once at startup; not modified.

### COURSE
Represents the parent course record (physical file: SGMCCT). Each Course Unit belongs to exactly one Course. The Course Code and Description are shown in both the results list and the detail screen.

### COURSE_UNIT
The primary entity searched in this enquiry (physical file: SGMCCU; logical files: SGMCCUL1 keyed by Unit Code, SGMCCUL2 keyed by Course Number, SGMCCTJ1 join by Course Code). Each record represents one specific instructional unit. The Level, Class Type, minimum and maximum class size, and Certificate Type describe the unit's teaching format. The Next Unit Number links to the following unit in the curriculum sequence.

### COURSE_UNIT_AGE_ATTRIBUTES
A supporting record (physical file: SGMCCA) chained by Unit Number for every row loaded. Provides the Age From, Age To, and Lessons per Month values displayed in both the results list and the detail screen.

### SYSTEM_USERS
Provides full user names for the Created By and Updated By fields displayed on the detail screen (physical file: SCHUSR). If the user ID is not found, the name field is blank.

### CODE_TABLE
A shared lookup entity (via TBLF04 utility, using MMSRC) that decodes short codes into plain-language descriptions. Used to decode Class Type (SGUTYP) and Certificate Type (SGUCTY) on the detail screen.

### CALLING_PROGRAM
Represents the external programme that invokes this enquiry in Selection mode. It receives the Unit Number and Unit Code of the selected unit. In Enquiry-Only mode, no value is returned.

---

## Relationships

| Relationship | Type | Description |
|---|---|---|
| SYSTEM_CONTROL to COURSE_UNIT | One-to-many | Control record provides header for any number of units |
| COURSE to COURSE_UNIT | One-to-many | Each unit belongs to exactly one course |
| COURSE_UNIT to COURSE_UNIT_AGE_ATTRIBUTES | One-to-zero-or-one | A unit may have one age attribute record; displayed in list and detail view |
| COURSE_UNIT to CODE_TABLE | Many-to-many | Class Type and Certificate Type codes are decoded separately |
| COURSE_UNIT to COURSE_UNIT (self) | One-to-zero-or-one | A unit may reference its successor unit in the curriculum sequence |
| COURSE_UNIT to SYSTEM_USERS | Many-to-one (x2) | Created By and Updated By user IDs resolved to full names |
| COURSE_UNIT to CALLING_PROGRAM | One-to-zero-or-one | At most one unit selected and returned per session |

---

## Key Attributes

| Attribute | Business Meaning | Source File |
|---|---|---|
| UnitNumber | 6-digit numeric unit identifier | SGMCCU (SGUNUM) |
| UnitCode | 8-character short name for the unit | SGMCCU (SGUSNM) |
| UnitDescription | Full descriptive name | SGMCCU (SGUDSC) |
| Level | Teaching level | SGMCCU (SGULVL) |
| ClassType | Type code (decoded via TBLF04/SGUTYP) | SGMCCU (SGUTYP) |
| MinSize | Minimum class size | SGMCCU (SGUMIN) |
| MaxSize | Maximum class size | SGMCCU (SGUMAX) |
| CertificateType | Certificate code (decoded via TBLF04/SGUCTY) | SGMCCU (SGUCTY) |
| NextUnitNumber | Successor unit number in curriculum | SGMCCU (SGUNCU) |
| ParentCourseNumber | Owning course number | SGMCCU (SGCNUM) |
| AgeFrom | Minimum student age for this unit | SGMCCA (SGAAFR) |
| AgeTo | Maximum student age for this unit | SGMCCA (SGAATO) |
| LessonsPerMonth | Total lessons per calendar month | SGMCCA (SGALE#) |

---

*ERD derived from source analysis of SGM551 (OPM RPG, IBM i). Entity names are business terms; physical file names are noted in Key Attributes for traceability.*
