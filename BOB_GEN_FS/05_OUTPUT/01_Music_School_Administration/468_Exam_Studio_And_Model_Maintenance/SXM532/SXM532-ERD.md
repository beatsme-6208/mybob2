# Exam Studio & Model Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Exam Studio & Model Maintenance (SXM532CL / SXM532)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMSTD, TBLSTR, SGMSTD, SGMBSE, SCHUSR, MENUCTL, SCHUAL (commented out)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

---

## 1. Entity Overview

Six database files are accessed by the SXM532 module. The central entity is the
**Exam Studio & Model Availability** record (SXMSTD), which is read, added, changed, and
deleted. The other files are reference masters used for store, studio, and base
classification lookup, user-name resolution, and screen headers.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Studio & Model Availability | SXMSTD | Unable to determine from source code (not staged) | 4-part: Store Number + Studio Number + Instrument Type + Instrument Model | Central -- loaded, added, changed, deleted on the full key; roll keys read adjacent records |
| Store/School Table | TBLSTR | Not staged | Store Number (inferred from chained usage) | Store validation; supplies the store short description |
| Studio Master | SGMSTD | Not staged | Store Number + Studio Number (inferred) | Studio validation; supplies the studio description |
| Studio Base Classification | SGMBSE | Not staged | Instrument Type + Base + Category + Sub-Category (inferred) | Base classification lookup; supplies the instrument base name |
| School User Master | SCHUSR | Staged in _SUBPROGRAMS | School User Number | Create/Update By name resolution on the detail screen |
| System Control | MENUCTL | CTLSRC (staged in _SUBPROGRAMS) | Key 1 | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attribute names are business terms.

---

### Figure 4 -- Core Structure: Availability Records, Reference Masters, and User Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_STUDIO_MODEL {
        numeric StoreNumber FK
        numeric StudioNumber FK
        numeric InstrumentType FK
        string InstrumentModel PK
        string Description
        string RecordStatus
        numeric CreateBy
        numeric CreateDate
        numeric CreateTime
        numeric UpdateBy
        numeric UpdateDate
        numeric UpdateTime
    }
    STORE_SCHOOL {
        numeric StoreNumber PK
        string StoreShortName
    }
    STUDIO_MASTER {
        numeric StoreNumber PK
        numeric StudioNumber PK
        string StudioDescription
    }
    STUDIO_BASE {
        numeric InstrumentType PK
        numeric BaseCode PK
        numeric Category PK
        numeric SubCategory PK
        string BaseName
    }
    SCHOOL_USER_MASTER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_STUDIO_MODEL }o--|| STORE_SCHOOL : "held by store"
    EXAM_STUDIO_MODEL }o--|| STUDIO_MASTER : "located in studio"
    EXAM_STUDIO_MODEL }o--|| STUDIO_BASE : "classified by instrument base"
    EXAM_STUDIO_MODEL }o--o| SCHOOL_USER_MASTER : "created and updated by"
    SYSTEM_CONTROL ||--o{ EXAM_STUDIO_MODEL : "screen header for"
```

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources. Only fields actually used by SXM532 are listed.

---

### 3.1 Exam Studio & Model Availability (SXMSTD)

**Purpose:** The central data store. Each record ties a store/school, studio, instrument
type, and instrument model together into one availability record with a description, a
record status ('A' = Active, 'I' = Inactive), and full create/update audit fields. Read,
added, changed, and deleted by this module.

> **Gap:** the SXMSTD physical file source is not staged. The fields below are those
> provable from SXM532.RPG usage only. Full record layout: Unable to determine from
> source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | SXSTR# | Numeric 3,0 (inferred) | Key 1 | Store/School; validated against TBLSTR |
| Studio Number | SXSNUM | Numeric 3,0 (inferred) | Key 2 | Studio within the school; validated against SGMSTD |
| Instrument Type | SXITYP | Numeric 3,0 (inferred) | Key 3 | Resolved via base classification (SGMBSE) |
| Instrument Model | SXIMDL | Character 15 | Key 4 | Free text; part of the record key |
| Description | SXIDSC | Character 40 (inferred) | -- | Instrument description; changeable in change mode |
| Record Status | SXISTS | Character 1 | -- | 'A' = Active, 'I' = Inactive; only these two values accepted |
| Created By | SXICID | Numeric 5,0 (inferred) | -- | User number from the controller; resolved to a name |
| Created Date | SXICDT | Numeric 8,0 (inferred) | -- | System date at add time (YYYYMMDD) |
| Created Time | SXICTI | Numeric 6,0 (inferred) | -- | System time at add time |
| Updated By | SXIUID | Numeric 5,0 (inferred) | -- | User number from the controller; resolved to a name |
| Updated Date | SXIUDT | Numeric 8,0 (inferred) | -- | System date at save time |
| Updated Time | SXIUTI | Numeric 6,0 (inferred) | -- | System time at save time |

**Key design facts:**
- The record is addressed by Store + Studio + Instrument Type + Instrument Model; one
  studio can hold many model records under many instrument types.
- Add path: WRITE when the key is not found; change path: UPDATR when found (only
  description and status change).
- Delete path: Cmd24 in change mode only.
- Roll up/down: sequential SETLL+READ / READP+SETGT over SXMSTD wrapping at file
  boundaries.

---

### 3.2 Store/School Table (TBLSTR)

**Purpose:** Register of stores/schools. Read-only. Chained by the store number to
validate the store and fill the store short description.

> **Gap:** the TBLSTR file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | Unable to determine from source code | Numeric 3,0 (inferred) | PK (inferred) | Chain key from the screen store number |
| Store Short Name | STSHRT | Character 8 (inferred) | -- | Shown as "School / Store" description |

---

### 3.3 Studio Master (SGMSTD)

**Purpose:** Register of studios per school. Read-only. Chained by store + studio to
validate the studio and fill the studio description.

> **Gap:** the SGMSTD file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | Unable to determine from source code | Numeric 3,0 (inferred) | Key part (inferred) | Chain key part 1 |
| Studio Number | Unable to determine from source code | Numeric 3,0 (inferred) | Key part (inferred) | Chain key part 2 |
| Studio Description | STDDSC | Character 40 (inferred) | -- | Shown as "Studio Number" description on both screens |

---

### 3.4 Studio Base Classification (SGMBSE)

**Purpose:** Base classification for instrument types. Read-only. Chained by instrument
type + base + category + sub-category (the values returned by the SGM539 base
classification search) to fill the instrument base name.

> **Gap:** the SGMBSE file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Instrument Type | Unable to determine from source code | Numeric 3,0 (inferred) | Key part 1 (inferred) | Chain key part 1 |
| Base Code | Unable to determine from source code | Numeric (inferred) | Key part 2 (inferred) | From SGM539 search |
| Category | Unable to determine from source code | Numeric (inferred) | Key part 3 (inferred) | From SGM539 search |
| Sub-Category | Unable to determine from source code | Numeric (inferred) | Key part 4 (inferred) | From SGM539 search |
| Base Name | SGBSNM | Character 8 (inferred) | -- | Shown as the Instrument Base field |

---

### 3.5 School User Master (SCHUSR)

**Purpose:** Resolves Created By and Updated By user numbers to user names on the
detail screen. Read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School User Number | Unable to determine from source code | Numeric 5,0 (inferred) | PK (inferred) | Chain key from audit fields |
| School User Name | SCHNAM | Character 40 (inferred) | -- | Displayed as Creation By / Updated By |

---

### 3.6 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header |
| Screen Title | CTLSCR | Character 78 | Screen footer line |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**. No database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Studio & Model Availability | Store/School Table | SXMSTD -> TBLSTR | Many-to-one, read-only | Confirmed | Every availability record belongs to a store; the master validates the store and supplies its short name. |
| R-002 | Exam Studio & Model Availability | Studio Master | SXMSTD -> SGMSTD | Many-to-one, read-only | Confirmed | Each record is located in a studio of the store; the master validates the studio and supplies its description. |
| R-003 | Exam Studio & Model Availability | Studio Base Classification | SXMSTD -> SGMBSE | Many-to-one, read-only | Confirmed | The instrument type + base classification chain supplies the base name shown on screen. |
| R-004 | Exam Studio & Model Availability | School User Master | SXMSTD -> SCHUSR | Many-to-one (conditional), read-only | Confirmed | Created By and Updated By are resolved to user names on the detail screen. |
| R-005 | Exam Studio & Model Availability | System Control | SXMSTD -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read at program startup. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| 4-part composite key | An availability record is addressed by Store + Studio + Instrument Type + Instrument Model. |
| Add vs change on one flow | Cmd07 on SCRN1 requires an existing record (change); Cmd09 opens a blank Add form; save chains the key to decide UPDATE vs WRITE. |
| Change mode cannot alter identity | Only description and record status are enterable outside Add mode. |
| School access checked twice | SGM527 gates store use (BR-002) and re-runs before an Add-mode save (BR-003). |
| Status values | 'A' = Active, 'I' = Inactive; any other value is rejected on save. |
| Display dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts to DD/MM/YYYY for display; DATE10 supplies the screen system date. |
| Audit stamping | Created and Updated By = user number from the controller; dates = system date; times = system time. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Central file definition not staged | SXMSTD source is absent; full layout and key definition cannot be confirmed. | Migration risk -- file must be recovered or rebuilt from the live system |
| Reference masters not staged | TBLSTR, SGMSTD, SGMBSE definitions are absent; chain key layouts are inferred. | Lookup logic can be inferred but full layouts cannot |
| SCHUAL declared but commented out | The 07/2007 change commented out the school-user-authorisation file and its reads; SGM527 now performs the check. | Dead declaration; verify on the live system |
| SXM533 not staged | The Cmd02 search program has no staged source. | Search behaviour documented from the call interface only |
| No database-level referential integrity | R-001 to R-004 are application-enforced. | Data-integrity risk for direct database operations |
| Shared utility dependencies | SGM580, SGM527, SRM504, SGM539, SXM533, DEV500, DATE10, DAT507 are external programs. | Deployment dependency on utility libraries |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Availability records, reference masters, and user files (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SXM532 from staged source (Business View v2) |

---

*End of SXM532 ERD -- Business View v2.0*
*SXMSTD/TBLSTR/SGMSTD/SGMBSE partially inferred from SXM532.RPG usage (file sources not staged); SCHUSR and MENUCTL staged in _SUBPROGRAMS*
*Document standard: Business View v2 | December 2026*