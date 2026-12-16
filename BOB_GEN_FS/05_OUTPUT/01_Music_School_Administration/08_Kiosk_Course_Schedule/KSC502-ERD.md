# Kiosk Course Schedule Upload
## Entity Relationship Diagram (Business View) -- Version 2

**Module:** Kiosk Course Schedule Upload (KSC502CL / KSC502)
**Menu Area:** Music School Administration
**System:** Yamaha Music (Asia) AS/400
**Source Libraries:** BIBASSRC/SCSRC
**Document Standard:** Business View v2 -- entity names show both business term and table name
**Version:** 2.0 | December 2026

> **Change from v1:** Entity names in Mermaid diagrams now use the format `BusinessName_TABLE`
> so rendered diagrams are readable by both business and technical audiences.

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagram](#2-erd-diagram)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Catalogue](#4-relationship-catalogue)
5. [Program-to-Table Access Matrix](#5-program-to-table-access-matrix)
6. [Database Design Findings](#6-database-design-findings)
7. [Recommendations](#7-recommendations)

---

## 1. Entity Overview

Eleven database files are accessed by the KSC502 module. The module reads from the KIOSK Class Schedule source, fully deletes the two KIOSK output tables (header and detail), and rebuilds them from scratch each run. Supporting lookups draw from the Course Master, Fee Term Table, Course Unit Fee, Course Unit Age Info, and Class Master files.

| Entity (Business Name) | Physical File | Library | Role |
|---|---|---|---|
| KIOSK Class Schedule Source (KSCKLD) | KSCKLD | SCSRC | Source input: active class slots to upload; also inactivated by UPDCLD |
| KIOSK Schedule Source Active View (KSCKLDL2) | KSCKLDL2 | SCSRC | Logical file on KSCKLD; filters to active records only (status = Active) |
| KIOSK Schedule Header (KSCKSH) | KSCKSH | SCSRC | Output: one record per store-and-course group; full delete and rebuild each run |
| KIOSK Schedule Detail (KSCKSD) | KSCKSD | SCSRC | Output: one record per active time-slot; full delete and rebuild each run |
| Course Master (SGMCCT) | SGMCCT | SCSRC | Provides course number and description from course short name |
| Course Master Active Name View (SGMCCTL1) | SGMCCTL1 | SCSRC | Logical on SGMCCT keyed by course short name |
| Fee Term Table (SGMFTM) | SGMFTM | SCSRC | Provides number of billing months per fee term code |
| Course Unit Fee (SGMCUF) | SGMCUF | SCSRC | Provides fee components (tuition, facility, misc, assessment) by store, unit, and date range |
| Course Unit Age Info (SGMCCA) | SGMCCA | SCSRC | Provides age-from and age-to limits for birth date computation |
| Class Master (SGMCLS) | SGMCLS | SCSRC | Provides class status, actual start date, billing month, and reserved seat count |
| System Options (OPTIONS) | OPTIONS | -- | Provides GST codes, registration fee, and deposit GST code |
| System Control (MENUCTL) | MENUCTL | CTLSRC | Screen header; read once at startup |

---

## 2. ERD Diagrams

> Entity names use the format `BusinessName_TABLE` so both business meaning and physical
> file name are visible in the rendered diagram.
> The diagram is split into two figures to stay within the mermaid.ink URL size limit.

---

### Figure 1a -- Source and Output Tables

![Figure 1a -- KIOSK source and output table relationships](diagrams/fig4a_erd_v2.jpg)

**Figure 1a:** Shows:
- **KIOSK Class Schedule Source (KSCKLD)** as the central source entity
- One-to-many relationship grouping source records into **KIOSK Schedule Header (KSCKSH)** by store and course
- One-to-one expansion of each source record into **KIOSK Schedule Detail (KSCKSD)**

---

### Figure 1b -- Reference Lookup Tables

![Figure 1b -- Reference lookup relationships](diagrams/fig4b_erd_v2.jpg)

**Figure 1b:** Shows:
- **Course Master (SGMCCT)** providing course number and description via course code lookup
- **Fee Term Table (SGMFTM)** providing billing months per fee term
- **Course Unit Age Info (SGMCCA)** providing age range for birth date computation
- **Class Master (SGMCLS)** providing class status and actual start date

---

### Mermaid Source -- Diagram 1a (Source and Output Tables)

```mermaid
erDiagram
    KioskClassScheduleSource_KSCKLD {
        num StoreNumber PK
        num PublishDate PK
        num RemoveDate PK
        char CourseCode PK
        char CourseUnit PK
        char RecordStatus
        num CourseUnitNumber FK
        num ClassNumber FK
    }
    KioskScheduleHeader_KSCKSH {
        num StoreNumber PK
        char CourseCode PK
        num BirthDateFrom PK
        char CourseDescription
        num BirthDateTo
    }
    KioskScheduleDetail_KSCKSD {
        num StoreNumber PK
        char CourseCode PK
        char DayCode PK
        num StartTime PK
        num EndTime PK
        num CourseFeeExGST
        num BirthDateFrom
    }
    KioskClassScheduleSource_KSCKLD ||--o{ KioskScheduleHeader_KSCKSH : "grouped into header"
    KioskClassScheduleSource_KSCKLD ||--o{ KioskScheduleDetail_KSCKSD : "expanded into detail"
```

### Mermaid Source -- Diagram 1b (Reference Lookup Tables)

```mermaid
erDiagram
    KioskClassScheduleSource_KSCKLD {
        num StoreNumber PK
        char CourseCode PK
        num CourseUnitNumber FK
        num ClassNumber FK
    }
    CourseMaster_SGMCCT {
        num CourseNumber PK
        char CourseShortName
        char FeeTermCode FK
    }
    FeeTermTable_SGMFTM {
        char FeeTermCode PK
        num BillingMonths
    }
    CourseUnitAgeInfo_SGMCCA {
        num CourseUnitNumber PK
        num AgeFrom
        num AgeTo
    }
    ClassMaster_SGMCLS {
        num ClassNumber PK
        char ClassStatus
        num ActualStartDate
    }
    CourseMaster_SGMCCT ||--o{ KioskClassScheduleSource_KSCKLD : "course lookup"
    FeeTermTable_SGMFTM ||--o{ CourseMaster_SGMCCT : "fee term months"
    CourseUnitAgeInfo_SGMCCA ||--o{ KioskClassScheduleSource_KSCKLD : "age range"
    ClassMaster_SGMCLS ||--o{ KioskClassScheduleSource_KSCKLD : "class status"
```

---

## 3. Entity Definitions

Each table shows the business field name, the physical file field name, data type, length, key designation, and a note. This allows both business and technical readers to use the same document.

---

### 3.1 KSCKLD -- KIOSK Class Schedule Source

**Purpose:** The source data table for the KIOSK rebuild. Each record represents one class time-slot published for KIOSK display. Inactivated by the UPDCLD phase; read by the main upload loop.
Source: `01_SOURCE_FILE\KSC_Kiosk_Course_Schedule\KSCKLD.pf`

| Business Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | KSCSTR | Packed 3,0 | PK 1 | School / store identifier |
| Publish Date | KSCSTD | Packed 8,0 | PK 2 | YYYYMMDD; record visible on KIOSK from this date |
| Remove Date | KSCRVD | Packed 8,0 | PK 3 | YYYYMMDD; record removed from KIOSK from this date |
| Course Code | KSCCSN | Char 8 | PK 4 | Short course name; resolved to Course Number via SGMCCTL1 |
| Course Unit | KSCCSU | Char 8 | PK 5 | Course unit short identifier |
| Course Unit Number | KSCCRU | Packed 6,0 | -- | FK to Course Unit Age Info (SGMCCA) |
| Peak/Non-Peak Flag | KSCPEK | Char 1 | -- | Used in fee lookup key |
| Payment Period | KSCPYP | Packed 2,0 | -- | Billing period code |
| Course Type | KSCCTY | Char 1 | -- | I=Individual, G=Group |
| Schedule Date | KSCDTE | Packed 8,0 | -- | YYYYMMDD; date of the specific class session |
| Day Code | KSCDAY | Char 1 | -- | Day of week |
| Start Time | KSCSTM | Packed 4,0 | -- | HHMM |
| End Time | KSCETM | Packed 4,0 | -- | HHMM |
| Birth Date From | KSCBDF | Packed 8,0 | -- | YYYYMMDD; computed from age-to; 0 = no upper age limit |
| Birth Date To | KSCBDT | Packed 8,0 | -- | YYYYMMDD; computed from age-from |
| Class Number | KSCCLS | Packed 8,0 | -- | FK to Class Master (SGMCLS) |
| Allocated Count | KSCALC | Packed 3,0 | -- | Total seats allocated to KIOSK |
| Registered Count | KSCRGC | Packed 3,0 | -- | Seats already registered via KIOSK |
| Balance Count | KSCBLC | Packed 3,0 | -- | Remaining seats; inactivation triggers when 0 |
| Record Status | KSCSTS | Char 1 | -- | A=Active, I=Inactive; KSCKLDL2 filters on A |

---

### 3.2 KSCKSH -- KIOSK Schedule Header

**Purpose:** Output table. One record per unique store-and-course combination. Written by the CRTCSH subroutine. Fully deleted and rebuilt each run.
Source: `01_SOURCE_FILE\KSC_Kiosk_Course_Schedule\KSCKSH.pf`

| Business Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | KSHTRN | Packed 3,0 | PK 1 | School / store identifier |
| Course Code | KSHCSN | Char 8 | PK 2 | Short course name |
| Birth Date From | KSHBDF | Packed 8,0 | PK 3 | Widest birth date from across all detail rows in the group |
| Course Description | KSHCDS | Char 40 | -- | Retrieved from Course Master |
| Birth Date To | KSHBDT | Packed 8,0 | -- | Widest birth date to across all detail rows in the group |

---

### 3.3 KSCKSD -- KIOSK Schedule Detail

**Purpose:** Output table. One record per active class time-slot with all fee, GST, age, and audit fields. Fully deleted and rebuilt each run.
Source: `01_SOURCE_FILE\KSC_Kiosk_Course_Schedule\KSCKSD.pf`

| Business Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | KSDTRN | Packed 3,0 | PK 1 | School / store identifier |
| Course Code | KSDCSN | Char 8 | PK 2 | Short course name |
| Day Code | KSDDCD | Char 1 | PK 3 | Day of week |
| Start Time | KSDSTH | Packed 4,0 | PK 4 | HHMM |
| End Time | KSDENH | Packed 4,0 | PK 5 | HHMM |
| Schedule Date | KSDSDT | Packed 8,0 | PK 6 | YYYYMMDD |
| Course Fee (ex GST) | KSDCSA | Packed 7,2 | -- | Sum of four fee components multiplied by billing months |
| Course Fee GST | KSDCGS | Packed 7,2 | -- | GST on course fee |
| Registration Fee (ex GST) | KSDRGA | Packed 7,2 | -- | From system options key 8202 |
| Registration Fee GST | KSDRGS | Packed 7,2 | -- | Computed from standard GST rate |
| Deposit (ex GST) | KSDDPA | Packed 7,2 | -- | From deposit lookup service (SPM744) |
| Deposit GST | KSDDGS | Packed 7,2 | -- | Computed from deposit GST rate |
| Birth Date From | KSDBDF | Packed 8,0 | -- | YYYYMMDD; 0 = no upper age limit (age-to >= 13) |
| Birth Date To | KSDBDT | Packed 8,0 | -- | YYYYMMDD |

---

### 3.4 SGMCCT -- Course Master

**Purpose:** Provides the numeric course number and course description from the 8-character course short name. SGMCCTL1 (a logical on SGMCCT keyed by short name) is used for the actual lookup.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCCT.pf`

| Business Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Number | SGCNUM | Packed 6,0 | PK | Numeric course identifier |
| Course Short Name | SGCSNM | Char 8 | -- | SGMCCTL1 is keyed on this field |
| Fee Term Code | SGCFTM | Char 4 | -- | FK to Fee Term Table (SGMFTM) |
| Course Description | SGCDSC | Char 40 | -- | Written to KIOSK Schedule Header |

---

### 3.5 SGMFTM -- Fee Term Table

**Purpose:** Provides the number of billing months for a given fee term code. The number of billing months (Billing Months) is used as a multiplier to convert a per-month fee into a per-term fee.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMFTM.pf`

| Business Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Fee Term Code | SFTCHC | Char 4 | PK | Matches the Fee Term Code on the Course Master |
| Billing Months | SFTMNU | Packed 2,0 | -- | Multiplier applied to course fee components |

---

### 3.6 SGMCUF -- Course Unit Fee

**Purpose:** Provides the four fee components for a course unit, by store and effective date range. The store-specific fee is tried first; if not found, the all-store fallback (store number = 0) is used.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCUF.pf`

| Business Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Number | SGUNUM | Packed 6,0 | PK 1 | FK to Course Unit Age Info and Class Master |
| Store Number | STRNUM | Packed 3,0 | PK 2 | 0 = all-store fallback |
| Peak/Non-Peak Flag | SCFPEK | Char 1 | PK 3 | Matches the Peak/Non-Peak Flag on KSCKLD |
| Fee Start Date | SCFSDT | Packed 8,0 | PK 4 | YYYYMMDD; effective from date |
| Fee End Date | SCFEDT | Packed 8,0 | -- | YYYYMMDD; effective to date |
| Tuition Fee | SCFTUT | Packed 7,2 | -- | Component 1 of 4 |
| Facility Fee | SCFFAC | Packed 7,2 | -- | Component 2 of 4 |
| Miscellaneous Fee | SCFMSC | Packed 7,2 | -- | Component 3 of 4 |
| Assessment Fee | SCFASF | Packed 7,2 | -- | Component 4 of 4 |

---

### 3.7 SGMCCA -- Course Unit Age Info

**Purpose:** Provides the minimum and maximum age limits for a course unit. Used by the CMPBFD subroutine to compute the birth date range (Birth Date From / Birth Date To) for KIOSK display.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCCA.pf`

| Business Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Number | SGANUM | Packed 6,0 | PK | FK to KSCKLD Course Unit Number |
| Age From (years) | SGAAFR | Packed 3,0 | -- | Minimum eligible age; used to compute Birth Date To |
| Age To (years) | SGAATO | Packed 3,0 | -- | Maximum eligible age; if >= 13, Birth Date From is set to 0 (Nov 2024 rule) |

---

### 3.8 SGMCLS -- Class Master

**Purpose:** Provides class status, actual start date, last billing month, and reserved seat count. Used in both the inactivation phase (UPDCLD) and the age range computation (CMPBFD).
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCLS.pf`

| Business Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | SCLNUM | Packed 8,0 | PK | FK to KSCKLD Class Number |
| Class Status | SCLSTS | Char 1 | -- | A=Active; non-A triggers inactivation in UPDCLD |
| Actual Start Date | SCLASD | Packed 8,0 | -- | YYYYMMDD; used as base date in birth date computation |
| Last Billing Month | SCLLST | Packed 6,0 | -- | YYYYMM; compared against schedule start month in UPDCLD |
| Fee Term Code | SCTCHC | Char 4 | -- | FK to Fee Term Table |
| Reserved Count | SCLRES | Packed 3,0 | -- | Decremented when a load record is inactivated |

---

## 4. Relationship Catalogue

| Parent (Business Name) | Parent Field | Child (Business Name) | Child Field | Relationship Type | Status | Evidence |
|---|---|---|---|---|---|---|
| KIOSK Class Schedule Source (KSCKLD) | Store Number + Course Code | KIOSK Schedule Header (KSCKSH) | Store Number + Course Code | Many source records to one header | Confirmed | KSC502 CRTCSH subroutine: header written when Store Number or Course Code changes |
| KIOSK Class Schedule Source (KSCKLD) | Store Number + Course Code + Day Code + Start Time | KIOSK Schedule Detail (KSCKSD) | Store Number + Course Code + Day Code + Start Time | One source record to one detail | Confirmed | KSC502 main upload loop: each eligible KSCKLD record produces one KSCKSD detail record |
| Course Master (SGMCCT via SGMCCTL1) | Course Short Name | KIOSK Class Schedule Source (KSCKLD) | Course Code | One course to many schedule records | Confirmed | KSC502 CHAIN SGMCCTL1 by KSCCSN; course not found = record skipped |
| Fee Term Table (SGMFTM) | Fee Term Code | Course Master (SGMCCT) | Fee Term Code | One fee term to many courses | Confirmed | KSC502 CHAIN SGMFTM by SGCFTM; fee term not found = record skipped |
| Course Unit Age Info (SGMCCA) | Course Unit Number | KIOSK Class Schedule Source (KSCKLD) | Course Unit Number | One age range to many schedule records | Inferred | KSC502 CMPBFD CHAIN SGMCCA by KSCCRU |
| Class Master (SGMCLS) | Class Number | KIOSK Class Schedule Source (KSCKLD) | Class Number | One class to many schedule records | Inferred | KSC502 UPDCLD and CMPBFD CHAIN SGMCLS by KSCCLS |
| Course Unit Fee (SGMCUF) | Course Unit Number + Store Number | KIOSK Class Schedule Source (KSCKLD) | Course Unit Number + Store Number | One fee record to many schedule records | Inferred | KSC502 GETFEE reads SGMCUF using KSCCRU and KSCSTR as keys |

---

## 5. Program-to-Table Access Matrix

| Program | Table (Business Name) | Physical File | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|---|
| KSC502 | System Control (MENUCTL) | MENUCTL | Yes | No | No | No | Screen header; read once at startup |
| KSC502 | System Options (OPTIONS) | OPTIONS | Yes | No | No | No | Retrieve GST codes, registration fee, deposit GST code |
| KSC502 | KIOSK Class Schedule Source (KSCKLDL2) | KSCKLDL2 | Yes | No | Yes | No | Inactivation phase: update Record Status and Remove Date |
| KSC502 | Class Master (SGMCLS) | SGMCLS | Yes | No | Yes | No | Inactivation phase: decrement Reserved Count |
| KSC502 | KIOSK Schedule Header (KSCKSH) | KSCKSH | Yes | No | No | Yes + Write | Full delete then rebuild from CRTCSH |
| KSC502 | KIOSK Schedule Detail (KSCKSD) | KSCKSD | Yes | No | No | Yes + Write | Full delete then rebuild from main upload loop |
| KSC502 | Course Master Active Name View (SGMCCTL1) | SGMCCTL1 | Yes | No | No | No | Resolve Course Code to Course Number and Description |
| KSC502 | Fee Term Table (SGMFTM) | SGMFTM | Yes | No | No | No | Retrieve Billing Months for fee multiplier |
| KSC502 | Course Unit Fee (SGMCUF) | SGMCUF | Yes | No | No | No | Retrieve course fee components (GETFEE subroutine) |
| KSC502 | Course Unit Age Info (SGMCCA) | SGMCCA | Yes | No | No | No | Retrieve Age From / Age To for birth date computation |
| KSC502 | Class Master (SGMCLS) | SGMCLS | Yes | No | No | No | Retrieve Actual Start Date for birth date computation (CMPBFD) |

---

## 6. Database Design Findings

| Issue | Table(s) | Severity | Evidence | Recommendation |
|---|---|---|---|---|
| Full delete and rebuild on every run | KSCKSH, KSCKSD | Critical | KSC502 deletes all records before rebuilding; if the program fails between delete and rebuild, the KIOSK shows no schedule | Replace with incremental update (insert new, update changed, delete removed) to eliminate the data gap risk |
| No FK constraints at database level | All tables | Warning | Relationships are application-enforced only; direct database writes bypass all integrity checks | Add referential integrity constraints during modernisation |
| Silent zero fee risk | KSCKSD | Warning | If no course fee is found (store-specific or all-store), Course Fee is written as zero without any error raised | Add an error log entry or job message when fee lookup returns zero |
| Silent zero GST risk | KSCKSD | Warning | If the GST code from Options is not found in the GST rate table, GST is set to zero silently | Add a job log warning when GST lookup returns zero |
| Group ordering assumption | KSCKSH | Warning | Header grouping relies on KSCKLDL2 records arriving in Store Number + Course Code order; a change to the logical file access path could break grouping | Add an explicit ORDER BY or index-based sort to guarantee record order |
| Composite primary key on KSCKLD (5 parts) | KSCKLD | Info | The 5-part key (Store Number + Publish Date + Remove Date + Course Code + Course Unit) is long and complex | Consider adding a surrogate identity key when modernising to SQL |
| Nov 2024 age rule is hard-coded | KSCKSD | Info | The Age To threshold of 13 years for disabling the upper age filter is embedded in source code | Externalise the threshold to the Options file to allow business-driven changes without recompile |
| Processing date not validated | KSCKLD, KSCKSH, KSCKSD | Warning | The date override (INVDAT -> NEXTDATE) is not validated; an incorrect date in NEXTDATE causes all eligibility and inactivation decisions to be wrong | Add a sanity check that the NEXTDATE value is within a reasonable range before processing begins |

---

## 7. Recommendations

| Area | Recommendation |
|---|---|
| Referential integrity | Add FK constraints from KSCKSH and KSCKSD back to KSCKLD; from KSCKLD to SGMCLS and SGMCCA |
| Incremental rebuild | Replace the full-delete-and-rebuild pattern with an incremental update strategy to eliminate the KIOSK data gap during batch runs |
| Fee and GST logging | Add job log messages (or an error log table) when Course Fee or GST rate resolves to zero |
| Processing date validation | Validate the NEXTDATE value at program start and abort with a clear error if the date is unreasonable |
| Age threshold configuration | Move the Age To threshold (currently hard-coded as 13) to the Options file so it can be changed without a source code recompile |
| Index design | Ensure KSCKLDL2 is keyed on Store Number + Course Code to guarantee the grouping order required by the header-writing logic |
| Schema separation | Separate the KIOSK output tables (KSCKSH, KSCKSD) from the source schedule table (KSCKLD) in a modernised schema to reflect their different roles (output vs input) |

---

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD (entity names are physical table names only) |
| 2.0 | December 2026 | Entity names updated to `BusinessName_TABLE` format in Mermaid diagrams. New diagram images fig4a_erd_v2.jpg and fig4b_erd_v2.jpg rendered and embedded. All relationship, inventory, and access matrix sections updated to use full business names throughout. |

---

*End of KSC502 ERD (Business View v2.0)*
*Physical field names confirmed from local DDS source files:*
*01_SOURCE_FILE\KSC_Kiosk_Course_Schedule\KSCKLD.pf*
*01_SOURCE_FILE\KSC_Kiosk_Course_Schedule\KSCKSH.pf*
*01_SOURCE_FILE\KSC_Kiosk_Course_Schedule\KSCKSD.pf*
*01_SOURCE_FILE\_SUBPROGRAMS\SGMCCA.pf, SGMCCT.pf, SGMFTM.pf, SGMCUF.pf, SGMCLS.pf*
*Business descriptions derived from KSC502_Complete_Functional_Specification.md Sections 10, 11, 12*
