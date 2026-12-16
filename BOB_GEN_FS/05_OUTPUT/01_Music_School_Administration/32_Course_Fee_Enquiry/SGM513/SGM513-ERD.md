# Entity Relationship Diagram: Course Fee Enquiry

**Module:** SGM513 - Course Fee Enquiry
**Menu Description:** Course Fee Enquiry
**Business Domain:** Music School Administration - Course Fees
**Document Standard:** Business View v2
**Last Updated:** December 2026 (Session 28)

---

## Diagram

> **Diagram placeholder** — regenerate with mermaid.ink and embed as `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_CONTROL {
        string CompanyName
    }

    COURSE_UNIT {
        int UnitNumber PK
        string UnitCode
        string UnitDescription
        string ClassType
        int ParentCourseNumber FK
    }

    COURSE {
        int CourseNumber PK
        string CourseCode
        int FeeTermCode FK
    }

    FEE_TERM {
        int FeeTermCode PK
        int MonthCount
    }

    SCHOOL {
        int SchoolNumber PK
        string SchoolShortName
    }

    FEE_RECORD {
        int UnitNumber PK
        int SchoolNumber PK
        string HoursIndicator PK
        int StartDate PK
        decimal TuitionFee
        decimal FacilityFee
        decimal MiscFee
        decimal AssessmentFee
        int EndDate
    }

    SPECIAL_BILLING {
        int UnitNumber PK
        int FeeTermCode FK
    }

    GST_RATE {
        int EffectiveDate PK
        decimal GSTRate
    }

    SCHOOL_USER {
        int UserNumber PK
        string UserName
        int SchoolNumber FK
    }

    SYSTEM_CONTROL ||--o{ COURSE_UNIT : "provides header"
    COURSE_UNIT }o--|| COURSE : "belongs to"
    COURSE }o--|| FEE_TERM : "has standard fee term"
    FEE_RECORD }o--|| COURSE_UNIT : "fee for"
    FEE_RECORD }o--|| SCHOOL : "applies at"
    SPECIAL_BILLING }o--|| COURSE_UNIT : "overrides fee term for"
    SPECIAL_BILLING }o--|| FEE_TERM : "uses special fee term"
    GST_RATE ||--o{ FEE_RECORD : "applied to"
    SCHOOL_USER }o--|| SCHOOL : "belongs to"
```

---

## Entity Descriptions

### SYSTEM_CONTROL
Represents the system-wide control record (MENUCTL). Provides the company name shown in the screen header. Read once at startup; not modified.

### COURSE_UNIT
The primary entity searched in this enquiry (logical file: SGMCCUL1 keyed by Unit Code; physical file: SGMCCU). Each Course Unit has a unique numeric identifier and an 8-character code. The Class Type determines whether a unit is taught individually or in a group. Each unit belongs to exactly one Course.

### COURSE
Represents the parent course record (physical file: SGMCCT). Each Course has a standard Fee Term Code that determines how many months form one billing period.

### FEE_TERM
Holds the number of months in a fee term (physical file: SGMFTM). Used to calculate the Total Period Fee from the monthly fee.

### SCHOOL
Represents a school or store location (physical file: TBLSTR). Each fee record is associated with one school. The School Short Name is displayed in the results list.

### FEE_RECORD
The central entity of this enquiry (physical file: SGMCUF). Each record defines the fee for a specific Course Unit at a specific School during specific hours (peak or off-peak), effective from a given start date. The key is Unit Number + School Number + Hours Indicator + Start Date. Fee records with an end date before today are hidden from the enquiry. The fee is composed of four components: tuition, facility, miscellaneous, and assessment. GST is applied to the sum of these components at runtime.

### SPECIAL_BILLING
An optional override record (physical file: SGMCCY) that associates a Course Unit with a different fee term, overriding the standard fee term for that unit. Added June 2025.

### GST_RATE
Represents the current applicable GST rate retrieved via the GETGST utility at programme startup, based on the invoice date and the GST qualification code from the system options.

### SCHOOL_USER
Represents the authenticated school user. Access is verified by SGM580 before the programme opens.

---

## Relationships

| Relationship | Type | Description |
|---|---|---|
| SYSTEM_CONTROL to COURSE_UNIT | One-to-many | Control record provides header for the displayed fee list |
| COURSE_UNIT to COURSE | Many-to-one | Each unit belongs to one course; the course determines the standard fee term |
| COURSE to FEE_TERM | Many-to-one | The standard number of months per billing period |
| FEE_RECORD to COURSE_UNIT | Many-to-one | Multiple fee records may exist per unit (by school, hours type, start date) |
| FEE_RECORD to SCHOOL | Many-to-one | Each fee record applies to one specific school |
| SPECIAL_BILLING to COURSE_UNIT | Zero-or-one to one | Optionally overrides the fee term for a specific unit |
| SPECIAL_BILLING to FEE_TERM | Many-to-one | The special billing fee term used in place of the course standard |
| GST_RATE to FEE_RECORD | Conceptual many | GST rate is applied to all fee records at runtime; not a physical join |
| SCHOOL_USER to SCHOOL | Many-to-one | User is associated with a school; access controlled by SGM580 |

---

## Key Attributes

| Attribute | Business Meaning | Source File |
|---|---|---|
| UnitCode | 8-character short name of the course unit | SGMCCUL1 (SGUSNM) |
| UnitNumber | Numeric unit identifier | SGMCCU (SGUNUM) |
| UnitDescription | Full name of the course unit | SGMCCU (SGUDSC) |
| ClassType | Individual or group class indicator | SGMCCU (SGUTYP) |
| SchoolNumber | Numeric school identifier | SGMCUF (STRNUM) |
| SchoolShortName | Abbreviated school name | TBLSTR (STSHRT) |
| HoursIndicator | Peak or off-peak class hours code | SGMCUF (SCFPEK) |
| TuitionFee | Tuition component of monthly fee | SGMCUF (SCFTUT) |
| FacilityFee | Facility component of monthly fee | SGMCUF (SCFFAC) |
| MiscFee | Miscellaneous fee component | SGMCUF (SCFMSC) |
| AssessmentFee | Assessment fee component | SGMCUF (SCFASF) |
| StartDate | Fee effective start date (YYYYMM format) | SGMCUF (SCFSDT) |
| EndDate | Fee expiry date; records before today are hidden | SGMCUF (SCFEDT) |
| FeeTermMonths | Number of months in fee term (standard or special billing override) | SGMFTM (SFTMNU) |
| GSTRate | Current GST percentage applied to base monthly fee | GETGST / OPTIONS / INVDAT |
| MonthlyFeeWithGST | Base monthly fee plus GST | Calculated at runtime |
| TotalPeriodFee | Monthly fee with GST multiplied by fee term months | Calculated at runtime |

---

*ERD derived from source analysis of SGM513 (OPM RPG, IBM i). Entity names are business terms; physical file names are noted in Key Attributes for traceability.*
