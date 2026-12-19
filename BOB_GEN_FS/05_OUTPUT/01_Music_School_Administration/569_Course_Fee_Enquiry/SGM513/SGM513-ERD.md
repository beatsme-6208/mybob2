# Course Fee Enquiry
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

## 1. Entity Overview

| Business Entity | Physical File | Availability | Key | Role in this module |
|---|---|---|---|---|
| Course Unit | SGMCCU | Available (staged) | Course unit (unique); logical SGMCCUL1 keyed on short name | Browsed in short-name order; source of name/description; the "start at course unit" |
| Course Unit Fee | SGMCUF | Available (staged) | Course unit + store + fee peak status + start date (unique) | Central -- the fee records listed per course unit (ended fees skipped) |
| School Fee Term | SGMFTM | Available (staged) | Fee term code (unique) | Chargeable month count for the total-fee calculation |
| Fee Term Link | SGMCCT | Not staged (usage only) | Course number (key, inferred) | Links a course number to its fee term |
| Course Change | SGMCCY | Not staged (usage only) | Course unit (key, inferred) | "Special billing" resolution of the month count |
| Store / School | TBLSTR | Not staged (usage only) | Store/school number (key, inferred) | Resolves the store/school short name per fee row |
| System Control | MENUCTL | Available (CTLSRC) | (accessed by position) | Screen header and footer text |

## 2. ERD Diagrams

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_UNIT {
        numeric CourseUnit PK
        numeric CourseNumber
        numeric Level
        string ClassType
        string Description
        string ShortName
        numeric NextCourseUnit
        string CertificateType
    }
    COURSE_UNIT_FEE {
        numeric CourseUnit FK
        numeric StoreNo FK
        string FeePeakStatus
        numeric StartDate
        numeric TuitionFee
        numeric FacilityFee
        numeric MiscellaneousFee
        numeric AssessmentFee
        numeric RoyaltyPayablePct
        numeric EndDate
    }
    SCHOOL_FEE_TERM {
        numeric FeeTermCode PK
        string FeeTermDescription
        numeric StartingMonth
        numeric MonthsToCharge
        string ChargesIndicator
    }
    FEE_TERM_LINK {
        numeric CourseNumber PK
        numeric FeeTermCode FK
    }
    COURSE_CHANGE {
        numeric CourseUnit PK
        numeric FeeTermCode FK
    }
    STORE {
        numeric StoreNo PK
        string StoreShortName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    COURSE_UNIT ||--o{ COURSE_UNIT_FEE : "has fee records for"
    COURSE_UNIT_FEE }o--|| COURSE_UNIT : "belongs to course unit"
    COURSE_UNIT_FEE }o--|| STORE : "applies to store, 0 for all"
    COURSE_UNIT ||--o| FEE_TERM_LINK : "course number links to fee term"
    FEE_TERM_LINK }o--|| SCHOOL_FEE_TERM : "points to fee term"
    COURSE_UNIT ||--o| COURSE_CHANGE : "special billing course change"
    COURSE_CHANGE }o--o| SCHOOL_FEE_TERM : "points to fee term"
    SYSTEM_CONTROL ||--o{ COURSE_UNIT : "screen header for"
```

## 3. Entity Definitions

### 3.1 Course Unit Fee (SGMCUF)

**Purpose:** One fee record per course unit / store / fee peak status / start date. This
is the record the module lists. Staged definition: unique file, record RSGMCUF
"Course Unit Fee", keyed on course unit + store + fee peak status + start date. Read in
this module with SETLL/READE by course unit, skipping ended fees.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Number | SGUNUM | Numeric 6,0 | PK part 1 | Links the fee to its course unit; the SETLL/READE key |
| Store Number | STRNUM | Numeric 3,0 | PK part 2 | 0 = applies to all schools; shown per row |
| Course Fee Peak Status | SCFPEK | Character 1 | PK part 3 | Peak / off-peak fee flag (the "Sts" column) |
| Course Fee Start Date | SCFSDT | Numeric 8,0 | PK part 4 | YYYYMMDD; shown (DMY) on the row |
| Course Tuition Fee | SCFTUT | Numeric 7,2 | -- | Fee component |
| Course Facility Fee | SCFFAC | Numeric 7,2 | -- | Fee component |
| Course Misc Fee | SCFMSC | Numeric 7,2 | -- | Fee component |
| Course Assessment Amt | SCFASF | Numeric 7,2 | -- | Fee component |
| Course Royalty Payable % | SCRYPP | Numeric 5,2 | -- | Not used by this module |
| Course Fee End Date | SCFEDT | Numeric 8,0 | -- | YYYYMMDD; zero = no end; ended fees are skipped |
| Creation / Update audit | SCFCDT, SCFCTI, SCFCID, SCFUDT, SCFUTI, SCFUID | -- | -- | Not used by this module |

### 3.2 Course Unit (SGMCCU)

**Purpose:** Course unit definitions. Staged definition: unique file, record RSGMCCU
"Course Unit Master", keyed on course unit. The logical SGMCCUL1 is keyed on the short
name and is what the listing browses and positions from.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit | SGUNUM | Numeric 6,0 | PK | -- |
| Course Number | SGCNUM | Numeric 6,0 | -- | Used to reach the fee-term month |
| Level Number | SGULVL | Numeric 2,0 | -- | -- |
| Class Type | SGUTYP | Character 1 | -- | -- |
| Description | SGUDSC | Character 40 | -- | Shown on the row |
| Short Name | SGUSNM | Character 8 | LF key (SGMCCUL1) | The browse/position key; the "start at course unit" input |
| Next Course Unit | SGUNCU | Numeric 6,0 | -- | Not used by this module |
| Certificate Type | SGUCTY | Character 1 | -- | Not used by this module |
| Maximum / Minimum Size | SGUMAX, SGUMIN | Numeric 3,0 | -- | Not used by this module |
| Creation / Update audit | SGUCDT, SGUCTI, SGUCID, SGUUDT, SGUUTI, SGUUID | -- | -- | Not used by this module |

### 3.3 School Fee Term (SGMFTM)

**Purpose:** Fee-term definitions. Staged definition: unique file, record RSGMFTM
"School Fee Term Table", keyed on fee term code. Used to obtain the number of
chargeable months for the total-fee calculation.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Fee Term Code | SFTCHC | Numeric 2,0 | PK | -- |
| Fee Term Desc | SFTDSC | Character 40 | -- | Not used by this module |
| Starting Month | SFTSTN | Numeric 2,0 | -- | Not used by this module |
| No. Of Month Charge | SFTMNU | Numeric 2,0 | -- | The months multiplier shown per row |
| Charges Indicator | SFTIND | Character 1 | -- | Not used by this module |
| Creation / Update audit | SFTCDT, SFTCTI, SFTCID, SFTUDT, SFTUTI, SFTUID | -- | -- | Not used by this module |

### 3.4 Fee Term Link (SGMCCT)

**Purpose:** Links a course number to its fee term so the chargeable-month count can be
resolved. Not staged.

> **Gap:** the SGMCCT file source is not staged. Only the fields provable from SGM513
> usage are listed; the full record layout is Unable to determine from source code.

| Business Field Name | Physical Field (inferred) | Type (inferred) | Notes |
|---|---|---|---|
| Course Number | (chain key) | Numeric 6,0 | Chain key (from the course unit's course number) |
| Fee Term Code | SGCFTM | Numeric 2,0 | Resolved to the fee-term table |

### 3.5 Course Change (SGMCCY)

**Purpose:** The "special billing" / course-change record (added 06/06/25) used to
resolve the month count in the special-billing case. Not staged.

> **Gap:** the SGMCCY file source is not staged. Only the fields provable from SGM513
> usage are listed; the full record layout is Unable to determine from source code.

| Business Field Name | Physical Field (inferred) | Type (inferred) | Notes |
|---|---|---|---|
| Course Unit | (chain key) | Numeric 6,0 | Chain key (the course unit) |
| Fee Term Code | SGYCHC | Numeric 2,0 | Resolved to the fee-term table |

### 3.6 Store / School (TBLSTR)

**Purpose:** Resolves a store/school short name from a store number. Not staged.

> **Gap:** the TBLSTR file source is not staged. Only the fields provable from SGM513
> usage are listed; the full record layout is Unable to determine from source code.

| Business Field Name | Physical Field (inferred) | Type (inferred) | Notes |
|---|---|---|---|
| Store / School Number | (chain key) | Numeric 3,0 | Chain key (the fee row's store) |
| Store Short Name | STSHRT | Character 8 | Displayed as the store/school name |

### 3.7 System Control (MENUCTL)

**Purpose:** Provides the centred system name (header) and screen title (footer).
Accessed as a single control record (chain on key 1).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer line |

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Course Unit Fee | Course Unit | SGMCUF -> SGMCCU | Many-to-one, read-only | Confirmed (staged key on the fee) | Each fee record belongs to one course unit. The module browses the course units (SGMCCUL1) and, per unit, reads its fee records (SGMCUF). |
| R-002 | Course Unit Fee | Store / School | SGMCUF -> TBLSTR | Many-to-one, read-only, best effort | Confirmed (usage); file not staged | The store/school on the fee row is resolved to a short name; a failed chain leaves it blank. |
| R-003 | Course Unit | School Fee Term | SGMCCU -> SGMCCT -> SGMFTM | Many-to-one, read-only, best effort | Confirmed (usage); link files not staged | The course number is linked to a fee term, which gives the chargeable-month count. |
| R-004 | Course Unit | School Fee Term | SGMCCU -> SGMCCY -> SGMFTM | Many-to-one, read-only, best effort | Confirmed (usage, special billing); files not staged | In the special-billing case, the course unit's course-change record is linked to a fee term for the month count. |
| R-005 | Course Unit Fee | System Control | (screen) -> MENUCTL | n/a (screen header) | Confirmed | Screen header/footer text, read once at program start. |

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Course-unit-driven listing | The listing browses course units (SGMCCUL1, short-name order) and, per unit, reads its fee records. It is not a school-scoped listing. |
| Ended-fee filter | The only filter is "not ended": a fee with an end date before today is skipped; a zero end date is treated as "no end". |
| GST and months in-program | The displayed total fee is computed in-program: (tuition + facility + misc + assessment) x (1 + GST rate) x chargeable months. |
| Read-only module | No inserts, updates, or deletes; the only row write is clearing a selection mark. |
| Dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts to DMY for display. |

## 6. Known Gaps and Migration Notes

- SGMCCT, SGMCCY, TBLSTR, INVDAT and OPTIONS are not staged; their full layouts and
  deeper semantics are Unable to determine from source code.
- The exact fallback ordering of the chargeable-month resolution (course-number path vs
  the special-billing path, and the effect of a failed chain) is Unable to determine
  from source code.
- The school number passed by the controller is not used by the listing logic.

## Diagram File Index

| Figure | File | Description |
|---|---|---|
| fig4 | `diagrams/fig4_erd.jpg` | Entity Relationship Diagram (to be rendered separately) |

## Version History

| Version | Date | Notes |
|---|---|---|
| 1.0 | December 2026 | Initial ERD generated from staged source (Business View v2 prompt) |
| 2.0 | December 2026 | Business View v2: UPPER_SNAKE business-term entities, staged physical layouts for SGMCCU / SGMCUF / SGMFTM, relationship table |
