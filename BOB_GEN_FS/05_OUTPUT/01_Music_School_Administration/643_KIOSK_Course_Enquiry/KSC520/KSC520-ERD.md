# KIOSK Course Enquiry
## Entity Relationship Diagram (Business View)
> **Module:** KIOSK Course Enquiry (KSC520)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** KSCCSH, SGMCCT, MENUCTL, INVDAT (indirect via DAT508)
> **Document Standard:** Business View v2 -- entity names in UPPER_SNAKE with business-term attributes
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Entity | Physical Object | Key | Role in this module |
|---|---|---|---|
| KIOSK_COURSE_HEADER | KSCCSH | Course short name (SETLL/READ order; definition not staged) | Read: source of the displayed list |
| COURSE_MASTER | SGMCCT | SGCNUM (course number) | Read: course description lookup |
| COURSE_MASTER_BY_SHORT_NAME | SGMCCTL1 (logical on SGMCCT) | SGCSNM (unique) | Read: lookup key used by the program |
| SCREEN_CONTROL | MENUCTL | Key 1 record | Read: screen header text |
| CURRENT_DATE | INVDAT | Key 1 record | Read (indirect, via DAT508): system date with century |

No entity is written: KSC520 is enquiry-only.

## 2. ERD Diagram

> **Figure 4 -- ERD** (rendered image to be created separately:
> `diagrams/fig4_erd.jpg`)

```mermaid
erDiagram
    KIOSK_COURSE_HEADER }o--|| COURSE_MASTER : "course short name matches"
    COURSE_MASTER ||--|| COURSE_MASTER_BY_SHORT_NAME : "keyed by short name"

    KIOSK_COURSE_HEADER {
        string KSSCSE "KIOSK course short name, search key"
        int KSSCS_number "course number"
        string KSSSTS "status, A or I"
    }
    COURSE_MASTER {
        int SGCNUM "course number, primary key"
        string SGCDSC "course description, 40 chars"
        string SGCSNM "course short name, 8 chars"
        string SGCSTS "record status, A or I"
    }
    COURSE_MASTER_BY_SHORT_NAME {
        string SGCSNM "course short name, unique key"
    }
    SCREEN_CONTROL {
        string CTLCTR "system name centered, header"
        string CTLSCR "screen name, 78 chars"
    }
    CURRENT_DATE {
        date INVDAT_date "system date with century"
    }
```

## 3. Entity Definitions

### KIOSK_COURSE_HEADER (KSCCSH)

File definition is not staged; the fields below are those referenced by the
program, with types inferred from usage.

| Field | Type (inferred) | Description |
|---|---|---|
| KSSCSE | char 8 | KIOSK course short name; SETLL key and forward-read order; used to look up the course master |
| KSSCS# | numeric 6 0 | Course number (copied to the display row; hidden field) |
| KSSSTS | char 1 | Record status; compared against the status filter (screen prompt says A = Active, I = Inactive) |

### COURSE_MASTER (SGMCCT)

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\SGMCCT.pf`), fields used or
relevant to this module:

| Field | Type | Description |
|---|---|---|
| SGCNUM | numeric 6 0 | Course number (primary key) |
| SGCDSC | char 40 | Course Description |
| SGCSNM | char 8 | Course Short Name |
| SGCSTS | char 1 | Record Status (A = Active, I = Inactive) |

### COURSE_MASTER_BY_SHORT_NAME (SGMCCTL1)

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\SGMCCTL1.lf`): logical file
over SGMCCT, UNIQUE, keyed on SGCSNM (course short name). This is the object
the program CHAINs for both the entered-code validation and the per-row
description lookup.

### SCREEN_CONTROL (MENUCTL)

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`); key 1 record
chained at start-up:

| Field | Type | Description |
|---|---|---|
| CTLNAM | char 40 | SYSTEM NAME |
| CTLCTR | char 40 | SYSTEM NAME CENTERED (shown on SCRN1 header) |
| CTLSHT | char 10 | SHORT NAME |
| CTLSCR | char 78 | SCREEN NAME (shown on SCRN3 header) |

### CURRENT_DATE (INVDAT)

System date file, read indirectly: KSC520 calls DAT508, which chains INVDAT
(key 1) and converts the date to 8-digit DDMMYYYY with century (DAT508 staged
in `01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg`; DAT508 itself calls DATCHG).

## 4. Relationship Descriptions

1. **KIOSK_COURSE_HEADER to COURSE_MASTER (many to at-most-one, via short
   name).** Each KIOSK course header record carries a course short name that
   should match a course master record. The program resolves it through the
   unique logical file SGMCCTL1; if no course master record exists, the row is
   still shown, with a blank description.
2. **COURSE_MASTER to COURSE_MASTER_BY_SHORT_NAME (one to one, logical view).**
   SGMCCTL1 is a unique logical view of SGMCCT keyed on the course short name;
   it is the access path used by all lookups in this module.
3. **SCREEN_CONTROL, CURRENT_DATE: independent.** Both are single-record
   reference files used for screen presentation; they have no data
   relationship to the KIOSK course data.

## 5. Key Design Notes

- The KIOSK course header file is the single source of the displayed list;
  the course master is a pure description-lookup source and is never used to
  filter the list.
- The search order of KSCCSH is by course short name (SETLL on the short
  name); the displayed list is therefore in course-short-name order.
- There is no physical relationship (key) between KSCCSH and SGMCCT in the
  staged definitions; the short-name match is an application-level convention.
- KSC520 performs no writes; the ERD is therefore fully read-side.

## 6. Known Gaps and Migration Notes

- **KSCCSH definition not staged.** Field names and the search key are known
  from program usage; the DDS (key definition, field lengths) is not in the
  staged source. The types shown are inferred.
- **DATCHG (callee of DAT508) is a transitive dependency**; its definition is
  not required for this module's data model.
- **No write side to model.** When this module is modernised as a read-only
  list page, the only modelling work is a view over KIOSK_COURSE_HEADER joined
  to COURSE_MASTER on short name, with status filtering and paging.
- The logical file SGMCCTL1 (unique on a non-key field) has no index
  definition in the staged source beyond the LF source.

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | Not rendered in this markdown build (mermaid block above is the source) |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial markdown ERD (Business View v2) from staged source KSC520.RPG / KSC520FM.DSPF |
