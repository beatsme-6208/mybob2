# Course Unit Conversion Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Course Unit Conversion Enquiry (SGM588CL / SGM588)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (mirror), BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SGMCCU, SGMCCV (definitions not staged); view SGMCCUL1 (definition not staged); MENUCTL (definition not staged)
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

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Course Unit Master | SGMCCU | Unit number (as chained in SGM588) | Both sides of each conversion line; drives the list scan |
| Course Unit Short-Name View | SGMCCUL1 (logical over SGMCCU) | Unit short name (as used by SETLL in SGM588) | Positions and scans the list |
| Course Unit Conversion | SGMCCV | Original unit number (as used by SETLL in SGM588) | One subfile line per record -- the core data of the module |
| Menu Control | MENUCTL | Menu control key (as used by CHAIN in SGM588) | Menu title shown in the screen header |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attribute names are business terms; the physical file
> names appear only in the metadata block, the overview table, and the definition
> headings.

---

### Figure 4 -- Course Units And Their Conversion Links

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_UNIT_MASTER {
        numeric UnitNumber "identity of the course unit"
        string UnitShortName "used to position the list"
        string UnitDescription "shown for both sides of a line"
    }
    COURSE_UNIT_CONVERSION {
        numeric OriginalUnitNumber "the unit being converted"
        numeric ConvertedUnitNumber "the unit it converts to"
    }
    MENU_CONTROL {
        string MenuTitle "menu name printed in the screen header"
    }
    COURSE_UNIT_MASTER ||--o{ COURSE_UNIT_CONVERSION : "is the original unit in"
    COURSE_UNIT_MASTER ||--o{ COURSE_UNIT_CONVERSION : "is the conversion target of"
```

> **Rendering note:** the conversion record is a link between two course units: the
> original unit number is its key (SETLL SGMCCV per unit in the scan), and the
> converted unit number is looked up back in the course unit master to display the
> target's short name and description. Both relationship lines point at the same
> Course Unit Master entity because the record references a unit on both sides. The
> Menu Control entity is shown for completeness of the module's file usage; it has no
> relationship to the conversion data.

---

## 3. Entity Definitions

### 3.1 Course Unit Master (SGMCCU)

**Purpose:** The master record for each course unit. SGM588 scans it (through its
short-name view) to drive the list, and chains it twice per conversion line -- once for
the original unit and once for the conversion target -- to fetch each side's short name
and description. The header lookup (when a unit is passed in) also chains it.

> **Gap:** the SGMCCU DDS is not staged. Only the three fields SGM588 uses are
> confirmable; the full record layout is Unable to determine from source code.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Unit number | SGUNUM | Numeric (6,0) | Identity of the course unit |
| Unit short name | SGUSNM | Character (8) | Used to position the list; shown on each line |
| Unit description | SGUDSC | Character | Shown for both sides of each line and in the header |

### 3.2 Course Unit Short-Name View (SGMCCUL1)

**Purpose:** Logical view of SGMCCU keyed by unit short name. SGM588 declares a renamed
copy of the SGMCCU record over it (KRENAME) and uses it for the SETLL positioning and
the sequential scan that drives the list.

> **Gap:** the SGMCCUL1 definition is not staged; its key composition is inferred from
> the SETLL/READ usage in SGM588 (positioned on the unit short name).

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| (view fields) | Same as SGMCCU | -- | See Course Unit Master above |

### 3.3 Course Unit Conversion (SGMCCV)

**Purpose:** The core data of this module. Each record links an original course unit to
the unit it converts to. The scan positions this file on each scanned unit number and
writes one subfile line per record found.

> **Gap:** the SGMCCV DDS is not staged. Only the two unit-number fields SGM588 uses
> are confirmable; any additional fields (effective dates, reasons, status) are Unable
> to determine from source code.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Original unit number | SGUNUM | Numeric (6,0) | Key -- the unit being converted |
| Converted unit number | SGUNCX | Numeric (6,0) | The unit the original converts to |

### 3.4 Menu Control (MENUCTL)

**Purpose:** Shared menu/session control record. SGM588 opens, chains, and closes it
purely to obtain the menu title for the screen header.

> **Gap:** the MENUCTL DDS is not staged; only the menu-title field usage is
> confirmable.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Menu title | CTLCTR | Character | Printed in the top header line |
| Screen control line | CTLSCR | Character | Printed in the bottom command line |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Course Unit Master (original) | Course Unit Conversion | SGMCCU <- SGMCCV | One unit to many conversions | Confirmed | The scan SETLLs SGMCCV on each unit number; a unit with no conversions contributes no line. |
| R-002 | Course Unit Master (target) | Course Unit Conversion | SGMCCU <- SGMCCV | One unit to many conversions (as a target) | Confirmed as an application join | Each conversion line chains SGMCCU on the converted unit number to show the target's short name and description. |
| R-003 | Menu Control | (none) | MENUCTL | Independent | Confirmed | Read once at start-up for the header title. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Conversion as a link entity | SGMCCV is a pure link between two course unit master records; both ends are resolved to display names at list-build time. |
| One-pass load | All matching conversion records are copied into the 15-line subfile in one pass; there is no paging in the current source. |
| View for positioning | The unit short-name view (SGMCCUL1) is used to position and scan, even though the conversion file is keyed on the unit number; the header lookup on a passed-in unit number is converted to a short name first. |
| Read-only module | No write, update, or delete operations exist in SGM588. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Conversion layout unknown | The SGMCCV definition is not staged; beyond the two unit numbers, the record may carry fields (dates, reasons, status) that are Unknown from source. | The full conversion business meaning cannot be modelled from staging alone. |
| Truncation risk | The one-pass load into a 15-line subfile silently truncates long lists. | Users may miss conversions beyond line 15 in the current behaviour. |
| No database integrity | Both unit references are procedural; a missing target unit blanks its short name and description. | Data-quality risk if units are deleted or renumbered. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Course units and their conversion links (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SGM588 (Course Unit Conversion Enquiry, S573) |

---

*End of SGM588 ERD -- Business View v2.0*
*Confirmed from local staged sources: SGM588CL.CLP, SGM588.RPG, SGM588FM.DSPF*
*Document standard: Business View v2 | December 2026*
