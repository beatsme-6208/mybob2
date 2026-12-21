# Course SKU Discount Search
## Entity Relationship Diagram (Business View)

> **Module:** Course SKU Discount Search (SGM691)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC (SCSRC inferred for SGM691; sub-program staging for shared definitions)
> **Physical Files:** TBLCSD, INVMST, SGMCCT, MENUCTL; display file SGM691FM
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

The program reads one keyed discount table and three other files, and writes screen
records to one work-station display file. The course-SKU discount table (TBLCSD) is
the central entity: the program positions it on the (course number, SKU number)
pair, then reads it sequentially, and each record produces one row of the on-screen
list (discount percent, resolved SKU description, resolved course description, and
the record's date range converted to day-month-year-with-century form). The item
master (INVMST) and the course master (SGMCCT) are looked up per row to resolve the
two descriptions. The system control file (MENUCTL) is read once at start-up; its
record is not visibly used. The definitions of the item master, the discount table,
and the display file are not staged, so those entities are documented from the
program's usage only; the course master and system control definitions are staged.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Course-SKU Discount Table | TBLCSD | Not staged (SCSRC inferred) | Two-element set-position key: course number (first), SKU number (second) -- provable from the staged key list; full key definition: Unable to determine from source code | Central -- source of every listed row; supplies discount percent, SKU, course, and two dates |
| Item Master | INVMST | Not staged | Keyed; which element the SKU number matches: Unable to determine from source code | Per-row lookup -- supplies the item description for the row |
| Course Master | SGMCCT | Staged definition (sub-program inventory) | Unique on course number (6-digit) | Per-row lookup -- supplies the course description for the row |
| System Control | MENUCTL | Staged definition (sub-program inventory) | Chained on key value 1 (literal); no key clause in the staged definition | Read once at start-up; record not visibly used -- probable template residue |
| Course SKU Discount Search Screen | SGM691FM (display file) | -- | -- | Output -- SCRN1 control record, SCRN2 list rows (record-number addressed), SCRN3 footer/labels; display file definition not staged |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Discount Table, Item Master, Course Master, System Control, and Search Screen

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_SKU_DISCOUNT {
        numeric CourseNumber
        numeric SkuNumber
        numeric DiscountPercent
        numeric StartDateYMD
        numeric EndDateYMD
    }
    ITEM_MASTER {
        numeric SkuNumber
        string ItemDescription
    }
    COURSE_MASTER {
        numeric CourseNumber
        string CourseDescription
        string CourseShortName
    }
    SYSTEM_CONTROL {
        string SystemName
        string ScreenName
    }
    DISCOUNT_SEARCH_SCREEN {
        numeric CourseKeyEntry
        numeric SkuKeyEntry
        string CourseDescriptionDisplay
        string SkuDescriptionDisplay
        numeric DiscountPercentDisplay
        string StartDateDisplay
        string EndDateDisplay
    }
    ITEM_MASTER ||--o{ COURSE_SKU_DISCOUNT : "each discount SKU resolves to one item description"
    COURSE_MASTER ||--o{ COURSE_SKU_DISCOUNT : "each discount course resolves to one course description"
    COURSE_SKU_DISCOUNT ||--o{ DISCOUNT_SEARCH_SCREEN : "each record read loads one screen row"
    SYSTEM_CONTROL ||--|| DISCOUNT_SEARCH_SCREEN : "read at start-up, record not visibly used"
```

> **Rendering note:** all relationships are application-level reads inside SGM691;
> the item-master and course-master join keys are inferred from RPG usage because
> the item master and discount table definitions are not staged (the course master
> key is provable from its staged definition).

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 Course-SKU Discount Table (TBLCSD)

**Purpose:** Keyed table of course-SKU discount records. The program positions it
on the (course number, SKU number) pair -- course first, SKU second, per the staged
two-field set-position key list -- then reads records sequentially from that
position; each record produces one row of the on-screen list. At most 12 rows per
load (page size 12).

> **Gap:** the TBLCSD file source is not staged. Fields below are provable from
> SGM691.rpg usage only. Full record layout and key definition: Unable to determine
> from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Number | CSDCRS | Numeric 6,0 (inferred from the course master's 6-digit unique key) | Element 2 of the position key | Used to look up the course description in the course master per row |
| SKU Number | CSDSKU | Numeric (inferred) | Element 2 of the position key | Used to look up the item description in the item master per row |
| Discount Percent | CSDPER | Numeric (inferred) | -- | Copied unchanged to the row's discount display field |
| Start (Sale) Date | CSDSDT | Numeric 6,0 (YMD) | -- | The record's first date; converted to DDMMYYYY for display. The business label (start vs sale): Unable to determine from source code |
| End Date | CSDEDT | Numeric 6,0 (YMD) | -- | The record's second date; converted to DDMMYYYY for display |
| (other fields) | -- | -- | -- | Unable to determine from source code |

### 3.2 Item Master (INVMST)

**Purpose:** Item (product/SKU) master. Looked up once per listed row on the
record's SKU number; the item description is carried to the row when the lookup
succeeds, otherwise the row's description is blank.

> **Gap:** the INVMST file source is not staged. Fields below are provable from
> SGM691.rpg usage only. Full record layout and key definition: Unable to determine
> from source code (which key element the SKU number matches is not provable).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Item Description | IDESCR | Character (inferred) | -- | Moved to the row's SKU description display field on a successful lookup |
| (other fields, incl. the SKU key element) | -- | -- | -- | Unable to determine from source code |

### 3.3 Course Master (SGMCCT)

**Purpose:** Course master file (staged definition text: "Course Master File").
Looked up once per listed row on the record's course number; the course description
is carried to the row when the lookup succeeds, otherwise the row's description is
blank.

> **Staged definition (complete):** unique file, record RSGMCCT, key on course
> number (SGCNUM, numeric 6,0).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Number | SGCNUM | Numeric 6,0 | Yes (unique) | Matched by the discount record's course number |
| Course Base Number | SGBNUM | Numeric 3,0 | -- | Not used by this module |
| Sub-Base Number | SGBSBS | Numeric 3,0 | -- | Not used by this module |
| Category Number | SGBCAT | Numeric 3,0 | -- | Not used by this module |
| Sub-Category Number | SGBSCT | Numeric 3,0 | -- | Not used by this module |
| Course Description | SGCSDC | Character 40 | -- | Moved to the row's course description display field on a successful lookup |
| Course Short Name | SGCSNM | Character 8 | -- | Not used by this module |
| Course Payment Type | SGCPTY | Character 1 | -- | Not used by this module |
| Fee Term Code | SGCFTM | Numeric 2,0 | -- | Not used by this module |
| Course Maximum Level | SGCMLV | Numeric 2,0 | -- | Not used by this module |
| Course Type | SGCTYP | Character 2 | -- | Not used by this module |
| Crs MOE Registered Flag | SGCREG | Character 1 | -- | Not used by this module |
| Royalty Vendor Number | SGCROY | Numeric 6,0 | -- | Not used by this module |
| Record Status | SGCSTS | Character 1 | -- | Staged text comment: A=Active, I=Inactive; not used by this module |
| Course Master Create Date | SGCCDT | Numeric 8,0 | -- | Not used by this module |
| Course Master Create Time | SGCCTI | Numeric 6,0 | -- | Not used by this module |
| Course Master Created By | SGCCID | Numeric 5,0 | -- | Not used by this module |
| Course Master Last Update Date | SGCUDT | Numeric 8,0 | -- | Not used by this module |
| Course Master Update Time | SGCUTI | Numeric 6,0 | -- | Not used by this module |
| Course Master Updated By | SGCUID | Numeric 5,0 | -- | Not used by this module |

### 3.4 System Control (MENUCTL)

**Purpose:** Shared system control file. Opened, chained on key value 1, and closed
during initialisation. The not-found indicator is never tested and no field of the
record is moved by any visible operation. Sibling interactive programs use this
file for screen header/footer text; here the read appears to be template residue.

> **Staged definition (complete):** record RMENUCTL with fields system name
> (CTLNAM, 4,0), centered system name (CTLCTR, 4,0), short name (CTLSHT, 1,0),
> screen name (CTLSCR, 7,8), and five fastpath user fields (CTLUS1-CTLUS5, each
> 1,0). The staged definition carries no key clause: the chained key's structure:
> Unable to determine from source code.

### 3.5 Course SKU Discount Search Screen (SGM691FM, display file)

**Purpose:** The interactive output. The program writes three record types: the
control record (written on clear/new-search), the list rows (one per loaded
discount record, written with relative-record-number addressing for the on-screen
list), and a footer/labels record written before every screen display. The program
also maps two positions of the display-file information area to a subfile-location
work field and re-syncs the list start position from it after each display. The
display file member is not staged, so the record format layouts, field positions,
and command key definitions: Unable to determine from source code. Provable work
content per row: selection flag (always blank), course description, SKU
description, discount percent, start date (DDMMYYYY), end date (DDMMYYYY).

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Course-SKU Discount Table | Search Screen | TBLCSD -> SGM691FM | One-to-many control flow | Confirmed (usage) | Each discount record read produces one list row (discount percent, resolved descriptions, converted date range) between control-record writes. |
| R-002 | Item Master | Course-SKU Discount Table | INVMST <- TBLCSD | One-to-many application join | Confirmed (usage); join key element not provable | Each listed row's SKU number is looked up in the item master; a found record supplies the item description, a miss leaves the row's description blank. |
| R-003 | Course Master | Course-SKU Discount Table | SGMCCT <- TBLCSD | One-to-many application join | Confirmed (usage); key provable (unique on course number) | Each listed row's course number is looked up in the course master; a found record supplies the course description, a miss leaves the row's description blank. |
| R-004 | System Control | Search Screen | MENUCTL -> (none visible) | Read-only, no visible effect | Confirmed (usage) | Record chained at start-up on key 1; no field is moved; probable template residue. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Position-and-scroll search | Set-position on the two-field (course, SKU) key, then sequential reads of up to 12 records per load; position state (record position, saved position, start position) tracked across screens. |
| Read-only | No database file is written; the only output is screen records. |
| Per-row description resolution | Two keyed lookups per row (item master on SKU, course master on course number) with blank-on-miss display. |
| Date conversion | Each row's two 6-digit YMD dates are converted to 8-digit DDMMYYYY display form via two shared utilities (YMD-to-DMY conversion with century, then century append). |
| No batch submission | The search runs inside the job the menu starts; there is no SBMJOB, no job queue reference, no batch engine. |
| No authority check | No auth call exists in the staged source (no CLP on the entry path); access rests on menu and object authority. |
| Source anomalies | Start-up reads (control record, both date fetches, job name and user ID capture) with no visible effect; one description-list flag set per row but never tested; the control-file chain not-found indicator never tested. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Discount table definition not staged | TBLCSD layout and full key structure are absent; the two-element key order is provable from the staged key list. | Migration risk -- recover or rebuild from the live system |
| Item master definition not staged | INVMST layout and key structure are absent; the join key element matched by the SKU is not provable. | Migration mapping needs live confirmation |
| Display file not staged | SGM691FM member absent; screen layout and command keys undocumented. | Screen fidelity requires live comparison |
| System control key clause | MENUCTL's staged definition carries no key clause; the chained key's structure is not provable. | Low -- record is not visibly used |
| No database-level referential integrity | R-002 and R-003 are application-enforced. | Data integrity risk |
| No CL controller staged | The menu calls the RPG program directly; the calling menu is not staged. | Menu-level control: Unable to determine from source code |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Course-SKU Discount Table, Item Master, Course Master, System Control, Search Screen (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SGM691 (module S755) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SGM691 ERD -- Business View v2.0, module S755.*
