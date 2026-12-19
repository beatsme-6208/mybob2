# Subject Master Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Subject Master Enquiry (SGM593CL / SGM593)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (mirror), BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SGMSUB (definition not staged); view SGMSUBL1 (definition not staged); MENUCTL (definition not staged)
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
| Subject Master | SGMSUB | Subject number (as used by SETLL in SGM593) | The listed data: one line per subject record |
| Subject Short-Name View | SGMSUBL1 (logical over SGMSUB) | Subject short name (as used by SETLL in SGM593) | List positioning for the short-name search key |
| Menu Control | MENUCTL | Menu control key (as used by CHAIN in SGM593) | Menu title and screen control line shown on the screens |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attribute names are business terms; the physical
> file names appear only in the metadata block, the overview table, and the definition
> headings.

---

### Figure 4 -- Subject Master And Its Short-Name View

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SUBJECT_MASTER {
        numeric SubjectNumber "identity of the subject, search key 2"
        string SubjectShortName "search key 1 via the short-name view"
        string SubjectDescription "free text description on the list line"
        numeric TotalDurationHrs "total duration in hours, 2 decimals"
        numeric DurationPerSession "duration per subject session, 2 decimals"
    }
    MENU_CONTROL {
        string MenuTitle "menu name printed in the screen header"
        string ScreenControlLine "bottom command line text"
    }
```

> **Rendering note:** the short-name view (SGMSUBL1) is a logical file over the subject
> master -- it is the same data re-keyed on the subject short name -- so it is not
> drawn as a separate entity; it is listed in the overview table and the definition
> section instead. The Menu Control entity is shown for completeness of the module's
> file usage; it has no relationship to the subject data.

---

## 3. Entity Definitions

### 3.1 Subject Master (SGMSUB)

**Purpose:** The master record for each subject. SGM593 positions this file on the
subject number (search key 2) and reads it sequentially to build the list lines. The
program declares the file with update authority (UC) although no update, write, or
delete operation exists in the staged source.

> **Gap:** the SGMSUB DDS is not staged. The fields below are the ones the program
> reads; the full record layout is Unable to determine from source code.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Subject number | SGSNUM | Numeric (6,0) | Identity; returned to a maintenance caller in the design; zero-filled on the list |
| Subject short name | SGSSNM | Character (8) | Shown on the list; returned to a maintenance caller in the design |
| Subject description | SGSDSC | Character (35) | Shown on the list line (copied into the screen field WGSDSC) |
| Total duration (hours) | SGSTOT | Numeric (7,2) | Shown on the list line |
| Duration per subject session | SGSSES | Numeric (5,2) | Shown on the list line |

### 3.2 Subject Short-Name View (SGMSUBL1)

**Purpose:** Logical view of SGMSUB keyed by the subject short name (search key 1).
SGM593 declares a renamed copy of the subject record over this view (KRENAME SSUBL1)
so the same record variable serves both access paths. The file is declared with
update authority (UC) although no update exists in the staged source.

> **Gap:** the SGMSUBL1 definition is not staged; its key composition is inferred from
> the SETLL/READ usage in SGM593 (positioned on the subject short name).

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| (view fields) | Same as SGMSUB | -- | See Subject Master above |

### 3.3 Menu Control (MENUCTL)

**Purpose:** Shared menu/session control record. SGM593 opens, chains (error 99 not
acted on), and closes it purely to obtain the menu title and the screen control line
for the screen headers and command lines.

> **Gap:** the MENUCTL DDS is not staged; only the title and control-line field usage
> is confirmable.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Menu title | CTLCTR | Character | Printed in the top header line (SCRN1 and SCRN4) |
| Screen control line | CTLSCR | Character | Printed on the command line (SCRN3 and SCRN4) |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Subject Short-Name View | Subject Master | SGMSUBL1 over SGMSUB | One-to-one (same records, different key) | Confirmed as a logical file | The view re-keys the subject master on the short name so the list can be positioned on either search key; a KRENAME copy of the record is declared over it. |
| R-002 | Menu Control | (none) | MENUCTL | Independent | Confirmed | Read once at start-up for the header title and command-line text. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| View-per-search-key pattern | Two access paths (master keyed on subject number, logical view keyed on short name) with a KRENAME alias so one record variable serves both -- the same pattern as the sibling search modules in this batch. |
| Key indicators gate all file access | Both SETLL statements and the entire page-load loop are guarded by the search-key indicators (*IN41 short name, *IN42 number). Those indicators are initialised off and their only setter (the key-switch loop) is disabled in the staged source, so under a strict reading no list line is ever loaded. The live compiled behaviour is Unable to determine from source code. |
| Update authority without updates | Both subject files are declared UC although the program never updates; read-only behaviour is confirmed by the absence of any update/write/delete operation in the staged source. |
| Read-only module | No write, update, or delete operations exist in SGM593. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SGMSUB, SGMSUBL1, MENUCTL have no staged DDS. | Field details beyond program usage must be recovered from the live system before migration. |
| Disabled key-indicator loop | The only code that switches the search-key indicators on is marked disabled in the staged source. | Migration must verify the live behaviour and either restore or deliberately remove the block. |
| No database integrity | The two subject access paths are procedural; nothing in the module enforces data quality. | Standard master-data hygiene applies. |
| No authorisation | No SGM580 or user check anywhere in the module. | Migration should add the standard School User gate if the module stays user-facing. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Subject master and menu control (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SGM593 (Subject Master Enquiry, S574) |

---

*End of SGM593 ERD -- Business View v2.0*
*Confirmed from local staged sources: SGM593CL.CLP, SGM593.RPG, SGM593FM.DSPF*
*Document standard: Business View v2 | December 2026*
