# Studio Charges Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Studio Charges Enquiry (SRM509CL / SRM509, companion SRM510)
> **S Number:** S567
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SGMSRH, SGMSRD, INVDPT, MENUCTL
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

The central structure is a **Booking Charge Header** to **Booking Charge Detail**
one-to-many: one studio booking charge (SGMSRH) has zero or more booking rows per store
(SGMSRD). The module lists headers, filters them by status/period, and drills into
details. Instrument department names and instrument model descriptions are resolved
through the instrument department table (INVDPT) and the shared lookup-table utility
(table 'STIMOD'), and screen text comes from System Control (MENUCTL).

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Booking Charge Header | SGMSRH | SCSRC | Charge number (unique) | Central -- listed from the starting charge number; source of the returned charge number on selection |
| Booking Charge Detail | SGMSRD | SCSRC | Charge number + store + hours indicator + start date (unique); logical SGMSRDL1: store, start date descending, charge number | Drilled into on 'I'; used for the status/period filter of the header listing |
| Instrument Department | INVDPT | SCSRC | Instrument department code (+ qualifier fields; definition not staged) | Department short name per header row |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Charge Header, Booking Detail, and References

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    BOOKING_CHARGE_HEADER {
        numeric ChargeNumber PK
        string StudentIndicator
        string GroupIndividualIndicator
        string Purpose
        numeric InstrumentDeptCode FK
        string InstrumentModelCode
        string Description
        numeric MinBookingHours
        string ChargeStatus
    }
    BOOKING_CHARGE_DETAIL {
        numeric ChargeNumber FK
        numeric StoreNumber
        string HoursIndicator
        numeric StartDate
        numeric EndDate
        numeric BookingRate
    }
    INSTRUMENT_DEPARTMENT {
        numeric DepartmentCode PK
        string DepartmentShortName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    BOOKING_CHARGE_HEADER ||--o{ BOOKING_CHARGE_DETAIL : "has booking rows for"
    BOOKING_CHARGE_HEADER }o--|| INSTRUMENT_DEPARTMENT : "billed under instrument dept"
    SYSTEM_CONTROL ||--o{ BOOKING_CHARGE_HEADER : "screen header for"
```

---

## 3. Entity Definitions

Field lists below come from the staged file definitions (SGMSRH.pf, SGMSRD.pf,
SGMSRDL1.lf) where available; for INVDPT only the fields provable from usage are listed.

---

### 3.1 Booking Charge Header (SGMSRH)

**Purpose:** One record per studio booking charge. Staged definition: unique file,
record RSGMSRH "Booking Charge Header", keyed on SRHNUM. Read-only in this module
(SETLL + READ for the listing; CHAIN for the starting-charge description and in SRM510
for the header description).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Charge Number | SRHNUM | Numeric 6,0 | PK (K SRHNUM) | Returned to the caller on 'X' selection; SETLL key |
| Student Indicator | SRHSTU | Character 1 | -- | Blank = organisation charge (skipped in listing); non-blank = studio (student) charge with drill-down |
| Group/Individual Indicator | SRHGRP | Character 1 | -- | Displayed in the Grp/Ind column |
| Purpose | SRHUSG | Character 1 | -- | Displayed in the Usage column |
| Instrument Department Code | STIDPT | Numeric 3,0 | -- | Used (with zeroed qualifiers) to chain the Instrument Department table |
| Instrument Model Code | STIMOD | Character 3 | -- | Translated to a description via the shared table lookup (table 'STIMOD') |
| Description | SRHDSC | Character 40 | -- | Charge description; also shown for the starting charge on SCRN1 |
| Min Booking Hours | SRHHRS | Numeric 5,2 | -- | Minimum booking hours; shown on header rows and the detail screen |
| Charge Status | SRHSTS | Character 1 | -- | A / I (compared against the user's status filter) |
| GL Interface Number | SGLNUM | Numeric 6,0 | -- | Not used by this module |
| Created Date | SRHCDT | Numeric 8,0 | -- | Audit; not used by this module |
| Created Time | SRHCTI | Numeric 6,0 | -- | Audit; not used |
| Created By | SRHCID | Numeric 5,0 | -- | Audit; not used |
| Updated Date | SRHUDT | Numeric 8,0 | -- | Audit; not used |
| Updated Time | SRHUTI | Numeric 6,0 | -- | Audit; not used |
| Updated By | SRHUID | Numeric 5,0 | -- | Audit; not used |

---

### 3.2 Booking Charge Detail (SGMSRD)

**Purpose:** Booking rows under a charge: the store, the booking date range, the hours
indicator, and the hourly rate. Staged definition: unique file, record RSGMSRD
"Booking Charge Detail", keyed on SRHNUM + STDSTR + SRDHRI + SRDSDT.

Staged logical SGMSRDL1 (record RSGMSRD, PFILE SGMSRD): key store number, start date
(descending), charge number.

Read-only in this module: SRM509 uses SETLL/READE by charge number for the status
filter; SRM510 uses SETLL/READE by charge number for the detail listing.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Charge Number | SRHNUM | Numeric 6,0 | PK part 1 (K) | Links the row to its charge header |
| Store Number | STDSTR | Numeric 3,0 | PK part 2 (K); LF key 1 | Store where the booking applies; returned to maintenance callers on selection |
| Hours Indicator | SRDHRI | Character 1 | PK part 3 (K) | Shown per row; returned to maintenance callers on selection |
| Start Date | SRDSDT | Numeric 8,0 | PK part 4 (K); LF key 2 (descending) | YYYYMMDD; booking period start; returned to maintenance callers on selection |
| End Date | SRDEDT | Numeric 8,0 | -- | YYYYMMDD; zero = open-ended; drives the Active/Inactive filtering |
| Booking Rate | SRDRAT | Numeric 7,2 | -- | Hourly booking rate shown on the detail screen |
| Created Date | SRDCDT | Numeric 8,0 | -- | Audit; not used by this module |
| Created Time | SRDCTI | Numeric 6,0 | -- | Audit; not used |
| Created By | SRDCID | Numeric 5,0 | -- | Audit; not used |
| Updated Date | SRDUDT | Numeric 8,0 | -- | Audit; not used |
| Updated Time | SRDUTI | Numeric 6,0 | -- | Audit; not used |
| Updated By | SRDUID | Numeric 5,0 | -- | Audit; not used |

---

### 3.3 Instrument Department (INVDPT)

**Purpose:** Lookup of instrument department short names. Read-only (CHAIN) in this
module, keyed by the header's instrument department code plus three zeroed qualifier
fields (store/class qualifiers per the call-site key list).

> **Gap:** the INVDPT file source is not staged. Only the fields provable from SRM509.RPG
> usage are listed below; the full record layout is Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Department Short Name | DPTSHT | Character 8 | Displayed in the Dept column of the header listing |
| Instrument Department Code | STIDPT (chain key) | Numeric 3,0 | Chain key (with three zeroed qualifier fields) |

---

### 3.4 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on the
screens. Accessed as a single control record (chain on key 1) by both SRM509 and SRM510.
Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at SCRN3 row 23 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Booking Charge Detail | Booking Charge Header | SGMSRD -> SGMSRH | Many-to-one, read-only | Confirmed (unique key on SRHNUM in the detail file) | Each booking row belongs to one charge. The header listing walks SGMSRH and examines the matching SGMSRD rows (SETLL/READE by charge number) to apply the status filter. |
| R-002 | Booking Charge Header | Instrument Department | SGMSRH -> INVDPT | Many-to-one, read-only, best effort | Confirmed (usage); file layout unconfirmed | The department short name is resolved per header row; a failed chain leaves the field blank. |
| R-003 | Booking Charge Header | System Control | SGMSRH -> MENUCTL | n/a (screen header) | Confirmed | Screen header/footer text, read once per program start. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Header/detail one-to-many | SGMSRH (unique by charge number) to SGMSRD (unique by charge number + store + hours indicator + start date). The staged logical SGMSRDL1 orders details by store, start date descending, charge number -- used by other programs; this module reads by the physical key. |
| Organisation vs studio charges | A blank student indicator on the header marks an organisation charge; such rows are excluded from the listing and have no drill-down. |
| Period-based status filtering | Active/Inactive is derived at runtime from the detail rows' start/end dates against the system date; zero end date = open-ended (treated as 99999999 for the header-level test). |
| Best-effort name resolution | Department short name (INVDPT chain) and instrument model description (TBLF04 table 'STIMOD') both fall back to blank when the lookup fails. |
| Read-only module | No inserts, updates, or deletes in SRM509 or SRM510; the only row writes are clearing selection marks. |
| Dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts the screen date to YMD for comparisons and row dates to DMY for display. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| INVDPT file definition not staged | Only the short-name field and the chain key usage are provable. | Migration risk -- file must be recovered or rebuilt from the live system |
| STIMOD lookup-table contents not staged | The instrument model table resolved by TBLF04 is not part of the staged source; its rows cannot be confirmed. | Migration risk |
| No database-level referential integrity | R-001/R-002 are application-enforced. | Data integrity risk |
| Shared utilities | DATE10, DAT507, TBLF04 are external shared programs required for dates and descriptions. | Deployment dependency on utility library |
| Staged logical SGMSRDL1 not used by this module | The module reads SGMSRD by its physical key; the staged logical (store, start date descending, charge number) indicates another consumer pattern. | No direct impact; noted for completeness |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: charge header, booking detail, and references (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder
> once the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SRM509/SRM510 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate; physical defs SGMSRH/SGMSRD/SGMSRDL1 used from staging |

---

*End of SRM509 ERD -- Business View v2.0*
*Physical field names confirmed from staged sources: SGMSRH.pf, SGMSRD.pf, SGMSRDL1.lf; INVDPT layout inferred from SRM509.RPG usage (file source not staged)*
*Document standard: Business View v2 | December 2026*
