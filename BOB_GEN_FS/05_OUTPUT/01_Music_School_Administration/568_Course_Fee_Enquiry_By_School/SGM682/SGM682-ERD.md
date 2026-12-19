# Course Fee Enquiry By School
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
| Course Unit Fee | SGMCUF | Available (staged) | Course unit + store + fee peak status + start date (unique) | Central -- the fee records listed, combined across the school-specific and all-school scopes |
| Course Unit | SGMCCU | Available (staged) | Course unit (unique); logical SGMCCUL1 keyed on short name | The course units the school offers; source of name/description |
| Suspended Course Fee | SGMCFX | Available (staged) | Course unit + store + fee peak status + suspend effective date (unique); logical SGMCFXL1 selects status "A" | Flags suspended rows; target of the "S" drill-down |
| School Fee Term | SGMFTM | Available (staged) | Fee term code (unique) | Number of chargeable months for the total-fee calculation |
| Store / School | TBLSTR | Not staged (usage only) | Store/school number (key, inferred) | Resolves the school name; the "store" in the fee key |
| School User | SCHUAL | Available (staged logical SCHUALL1) | User/school number + default flag (desc) + store (logical) | Defaults the screen school to the user's own school |
| Menu Profile | MENUPRF | Available (staged) | User profile (unique) | Resolves the user number for the school-user lookup |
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
    SUSPENDED_COURSE_FEE {
        numeric CourseUnit FK
        numeric StoreNo
        string FeePeakStatus
        numeric SuspendEffectiveDate
        string Status
    }
    SCHOOL_FEE_TERM {
        numeric FeeTermCode PK
        string FeeTermDescription
        numeric StartingMonth
        numeric MonthsToCharge
        string ChargesIndicator
    }
    STORE {
        numeric StoreNo PK
        string StoreShortName
    }
    SCHOOL_USER {
        numeric UserNumber
        string DefaultFlag
        numeric StoreNo
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    COURSE_UNIT ||--o{ COURSE_UNIT_FEE : "has fee records for"
    COURSE_UNIT ||--o{ SUSPENDED_COURSE_FEE : "has suspensions for"
    COURSE_UNIT_FEE }o--|| COURSE_UNIT : "belongs to course unit"
    COURSE_UNIT_FEE }o--|| STORE : "applies to store, 0 for all"
    COURSE_UNIT_FEE }o--o| SCHOOL_FEE_TERM : "months from fee term"
    SCHOOL_USER }o--|| STORE : "defaults to school"
    SYSTEM_CONTROL ||--o{ COURSE_UNIT_FEE : "screen header for"
```

## 3. Entity Definitions

### 3.1 Course Unit Fee (SGMCUF)

**Purpose:** One fee record per course unit / store / fee peak status / start date. This
is the record the module lists. Staged definition: unique file, record RSGMCUF
"Course Unit Fee", keyed on course unit + store + fee peak status + start date. Read
in this module with SETLL/READE under two key lists (the school-specific and the
all-school scope).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Number | SGUNUM | Numeric 6,0 | PK part 1 | Links the fee to its course unit |
| Store Number | STRNUM | Numeric 3,0 | PK part 2 | 0 = applies to all schools |
| Course Fee Peak Status | SCFPEK | Character 1 | PK part 3 | Peak / off-peak fee flag |
| Course Fee Start Date | SCFSDT | Numeric 8,0 | PK part 4 | YYYYMMDD |
| Course Tuition Fee | SCFTUT | Numeric 7,2 | -- | Fee component |
| Course Facility Fee | SCFFAC | Numeric 7,2 | -- | Fee component |
| Course Misc Fee | SCFMSC | Numeric 7,2 | -- | Fee component |
| Course Assessment Amt | SCFASF | Numeric 7,2 | -- | Fee component |
| Course Royalty Payable % | SCRYPP | Numeric 5,2 | -- | Not used by this module |
| Course Fee End Date | SCFEDT | Numeric 8,0 | -- | YYYYMMDD; zero = no end; drives Active/Inactive |
| Creation / Update audit | SCFCDT, SCFCTI, SCFCID, SCFUDT, SCFUTI, SCFUID | -- | -- | Not used by this module |

### 3.2 Course Unit (SGMCCU)

**Purpose:** Course unit definitions. Staged definition: unique file, record RSGMCCU
"Course Unit Master", keyed on course unit. The logical SGMCCUL1 is keyed on the short
name and is used to position from the "start at course unit" value.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit | SGUNUM | Numeric 6,0 | PK | Returned to the caller on selection |
| Course Number | SGCNUM | Numeric 6,0 | -- | Used to reach the fee-term month |
| Level Number | SGULVL | Numeric 2,0 | -- | -- |
| Class Type | SGUTYP | Character 1 | -- | Part of the fee key lists |
| Description | SGUDSC | Character 40 | -- | Shown on the row |
| Short Name | SGUSNM | Character 8 | LF key (SGMCCUL1) | The "start at course unit" input |
| Next Course Unit | SGUNCU | Numeric 6,0 | -- | Not used by this module |
| Certificate Type | SGUCTY | Character 1 | -- | Not used by this module |
| Maximum / Minimum Size | SGUMAX, SGUMIN | Numeric 3,0 | -- | Not used by this module |
| Creation / Update audit | SGUCDT, SGUCTI, SGUCID, SGUUDT, SGUUTI, SGUUID | -- | -- | Not used by this module |

### 3.3 Suspended Course Fee (SGMCFX)

**Purpose:** Suspension records for course units. Staged definition: unique file,
record RSGMCFX "Suspended Course Fee", keyed on course unit + store + fee peak status
+ suspend effective date. The logical SGMCFXL1 selects only active suspensions (status
"A") and is what the module chains to flag a row as suspended.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit | SFXUNM | Numeric 6,0 | PK part 1 | The suspended course unit |
| Store Number | SFXSTR | Numeric 3,0 | PK part 2 | Store |
| Course Fee Peak Status | SFXPEK | Character 1 | PK part 3 | Peak / off-peak |
| Suspend Effective Date | SFXEFD | Numeric 8,0 | PK part 4 | YYYYMMDD; shown on the flagged row; target of the "S" drill-down |
| Status | SFXSTS | Character 1 | LF select | "A" = active (the logical view filters on this) |
| Creation / Update audit | SFXCDT, SFXCTI, SFXCID, SFXUDT, SFXUTI, SFXUID | -- | -- | Not used by this module |

### 3.4 School Fee Term (SGMFTM)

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

### 3.5 Store / School (TBLSTR)

**Purpose:** Resolves a school name from a store/school number; also the "store" value
in the fee key. Not staged.

> **Gap:** the TBLSTR file source is not staged. Only the fields provable from SGM682
> usage are listed; the full record layout is Unable to determine from source code.

| Business Field Name | Physical Field (inferred) | Type (inferred) | Notes |
|---|---|---|---|
| Store / School Number | (chain key) | Numeric 3,0 | Chain key |
| Store Short Name | STSHRT | Character (8 on screen) | Displayed as the school name |

### 3.6 School User (SCHUAL / logical SCHUALL1)

**Purpose:** Maps a user to a school so the screen can default to the user's own
school. Staged logical SCHUALL1 over SCHUAL, key: user/school number, default flag
(descending), store number. The physical SCHUAL definition is not staged in this set;
the logical key is staged.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| User / School Number | SCHNUM | (numeric) | Logical key 1 |
| Default (flag) | SCHDFS | (1 char) | Logical key 2 (descending); "Y" = the user's default school |
| Store Number | STRNUM | Numeric 3,0 | Logical key 3; the user's school |

### 3.7 Menu Profile (MENUPRF)

**Purpose:** The per-user profile. Staged definition: unique file, record RMENUPRF,
keyed on user profile. Used to resolve the user number (MENUSR) for the school-user
lookup.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | The signing-on user id |
| Default Menu | MENDEF | Character 6 | -- | Not used by this module |
| User Number | MENUSR | Numeric 5,0 | -- | Used for the school-user chain |

### 3.8 System Control (MENUCTL)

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
| R-001 | Course Unit Fee | Course Unit | SGMCUF -> SGMCCU | Many-to-one, read-only | Confirmed (staged key on the fee) | Each fee record belongs to one course unit. The module chains the course-unit master per row for the name and description. |
| R-002 | Suspended Course Fee | Course Unit | SGMCFX -> SGMCCU | Many-to-one, read-only | Confirmed (staged key) | A suspension references one course unit; the module chains the active-suspension logical to flag rows. |
| R-003 | Course Unit Fee | School Fee Term | SGMCUF -> SGMFTM | Many-to-one, read-only, best effort | Confirmed (usage); reached via the course-unit course number | The fee-term month count (chargeable months) is resolved per row for the total-fee calculation. |
| R-004 | Course Unit Fee | Store / School | SGMCUF -> TBLSTR | Many-to-one, read-only, best effort | Confirmed (usage); file not staged | The store/school on the fee row is resolved to a school name; a missing store shows "All Sch". |
| R-005 | School User | Store / School | SCHUAL -> TBLSTR | Many-to-one, read-only | Confirmed (usage) | The user's school (from the school-user table) is resolved to a name and used as the default screen school. |
| R-006 | Course Unit Fee | System Control | (screen) -> MENUCTL | n/a (screen header) | Confirmed | Screen header/footer text, read once at program start. |

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Dual-scope fee lookup | For each course unit, two keyed lookups run into the fee table: the school-specific fee (store = the school) and the all-school fee (store = 0). Both are listed. |
| Period-based status | Active/Inactive is derived at runtime from the fee's start/end dates against the system date; a zero end date is treated as "no end" (99999999 for comparison). |
| In-memory working file | The listing is staged through the WRKPAY work file (the school's course-unit options), which is cleared and rebuilt on every search. |
| GST and months in-program | The displayed total fee is computed in-program: (tuition + facility + misc + assessment) x (1 + GST rate) x chargeable months. |
| Read-only module | No inserts, updates, or deletes on any master file; the only file write is the WRKPAY work file. |
| Dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts to DMY for display. |

## 6. Known Gaps and Migration Notes

- SGMCCT, SGMCCY, TBLSTR, TBLFLD, INVDAT, OPTIONS and WRKPAY are not staged; their full
  layouts and deeper semantics are Unable to determine from source code.
- The fee-term month multiplier and the SGMCCY (course-change) chain (added 06/06/05)
  are inferred from field names and the calculation.
- The subfile is small (6 rows / 5 per page) and the Roll-Up paging handler is
  commented out; the full set of matching rows may not all be reachable on screen --
  Unable to determine from source code how the user reaches the rest.

## Diagram File Index

| Figure | File | Description |
|---|---|---|
| fig4 | `diagrams/fig4_erd.jpg` | Entity Relationship Diagram (to be rendered separately) |

## Version History

| Version | Date | Notes |
|---|---|---|
| 1.0 | December 2026 | Initial ERD generated from staged source (Business View v2 prompt) |
| 2.0 | December 2026 | Business View v2: UPPER_SNAKE business-term entities, staged physical layouts for SGMCUF / SGMCCU / SGMCFX / SGMFTM / MENUPRF, relationship table |
