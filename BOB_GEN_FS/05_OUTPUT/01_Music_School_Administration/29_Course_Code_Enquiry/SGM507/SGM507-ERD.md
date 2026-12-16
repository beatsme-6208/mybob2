# Entity Relationship Diagram: Course Code Enquiry

**Module:** SGM507 - Course Code Enquiry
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
        string CourseCode PK
        int CourseNumber
        string CourseDescription
        string Status
        string CourseType
        int FeeTerm
        int MaxLevel
        string PartyType
        string MOEFlag
        int RoyaltyCode
        int BaseNumber FK
        int SubBaseNumber FK
        int CategoryNumber FK
        int SubCategoryNumber FK
    }

    BASE_CLASSIFICATION {
        int BaseNumber PK
        int SubBaseNumber PK
        int CategoryNumber PK
        int SubCategoryNumber PK
        string ShortName
    }

    CALLING_PROGRAM {
        string ReturnedCourseCode
        int ReturnedCourseNumber
    }

    SYSTEM_CONTROL ||--o{ COURSE : "provides header"
    COURSE }o--|| BASE_CLASSIFICATION : "belongs to"
    COURSE ||--o| CALLING_PROGRAM : "selected entry returned to"
```

---

## Entity Descriptions

### SYSTEM_CONTROL
Represents the system-wide control record (MENUCTL). Provides the company name shown in the screen header. Read once at startup; not modified.

### COURSE
The primary entity searched in this enquiry (logical file: SGMCCTL1 keyed by Course Short Name). Each Course has a unique Course Code (short name) and Course Number. The Status field determines whether a course is active and visible in search results. Additional attributes describe the teaching structure (type, level, party type), fee arrangement, MOE registration, and royalty classification. Each course references a Base Classification via its Base, Sub-Base, Category, and Sub-Category numbers.

Only courses with Active status are displayed.

### BASE_CLASSIFICATION
A supporting entity (physical file: SGMBSE) that provides the Base Short Name to display alongside each Course row. The look-up uses the course's Base number only (Sub-Base, Category, Sub-Category are set to zero for the cross-reference read). If no matching record is found, the Short Name is left blank.

### CALLING_PROGRAM
Represents the external programme that invokes this enquiry. This is a logical participant: it may supply a starting Course Code on entry, and receives the selected Course Code and Course Number when the user makes a selection.

---

## Relationships

| Relationship | Type | Description |
|---|---|---|
| SYSTEM_CONTROL to COURSE | One-to-many | Control record provides header info displayed with the course list |
| COURSE to BASE_CLASSIFICATION | Many-to-one | Each course belongs to one Base Classification; Base Short Name is shown per course row |
| COURSE to CALLING_PROGRAM | One-to-zero-or-one | At most one course is selected and returned per session |

---

## Key Attributes

| Attribute | Business Meaning | Source File |
|---|---|---|
| CourseCode | Short name identifier (Course Code) | SGMCCTL1 (SGCSNM) |
| CourseNumber | Numeric course identifier | SGMCCTL1 (SGCNUM) |
| Status | Active (A) or inactive; only Active shown | SGMCCTL1 (SGCSTS) |
| CourseType | Two-character type code | SGMCCTL1 (SGCTYP) |
| FeeTerm | Number of fee terms | SGMCCTL1 (SGCFTM) |
| MaxLevel | Maximum course level | SGMCCTL1 (SGCMLV) |
| PartyType | Individual or group indicator | SGMCCTL1 (SGCPTY) |
| MOEFlag | Ministry of Education registration | SGMCCTL1 (SGCREG) |
| RoyaltyCode | Royalty fee indicator | SGMCCTL1 (SGCROY) |
| BaseShortName | Abbreviated Base Classification label | SGMBSE (SGBSNM) |

---

*ERD derived from source analysis of SGM507 (OPM RPG, IBM i). Entity names are business terms; physical file names are noted in Key Attributes for traceability.*
