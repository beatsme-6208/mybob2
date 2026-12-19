# Age Group Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Age Group Enquiry (SGM583CL / SGM583)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (mirror), BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SGMAGE (definition not staged); MENUCTL (definition not staged)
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
| Age Group Master | SGMAGE | Age group code (as used by SETLL in SGM583) | The listed data: one line per age group record |
| Menu Control | MENUCTL | Menu control key (as used by CHAIN in SGM583) | Menu title and screen control line shown on the screens |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attribute names are business terms; the physical
> file names appear only in the metadata block, the overview table, and the definition
> headings.

---

### Figure 4 -- Age Group Master And Menu Control

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    AGE_GROUP_MASTER {
        numeric AgeGroupCode "identity of the age group, list start key"
        string AgeGroupDescription "free text description on the list line"
        string AgeGroupShortName "short name shown on the list line"
        numeric MinimumAge "lower age limit, 2 decimals"
        numeric MaximumAge "upper age limit, 2 decimals"
    }
    MENU_CONTROL {
        string MenuTitle "menu name printed in the screen header"
        string ScreenControlLine "bottom command line text"
    }
```

> **Rendering note:** the Menu Control entity has no relationship to the age group
> data; it is shown for completeness of the module's file usage.

---

## 3. Entity Definitions

### 3.1 Age Group Master (SGMAGE)

**Purpose:** The master record for each age group. SGM583 positions this file on the
age group code (the "Start at Age Group Code" value) and reads it sequentially in
pages of 15 to build the list lines. The selected line's code is copied into the
program's return parameter when the user marks the line with X.

> **Gap:** the SGMAGE DDS is not staged. The fields below are the ones the program
> reads; the full record layout is Unable to determine from source code.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Age group code | SMAGCD | Numeric (3,0) | Identity; list start key; returned to the caller when a line is selected; zero-filled on the list |
| Age group description | SMADSC | Character (40) | Shown on the list line |
| Age group short name | SMASNM | Character (8) | Shown on the list line |
| Minimum age | SMAMIN | Numeric (5,2) | Lower age limit; shown on the list line |
| Maximum age | SMAMAX | Numeric (5,2) | Upper age limit; shown on the list line |

### 3.2 Menu Control (MENUCTL)

**Purpose:** Shared menu/session control record. SGM583 opens, chains (error 99 not
acted on), and closes it purely to obtain the menu title and the screen control line
for the screen header and command line.

> **Gap:** the MENUCTL DDS is not staged; only the title and control-line field usage
> is confirmable.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Menu title | CTLCTR | Character | Printed in the top header line (SCRN1) |
| Screen control line | CTLSCR | Character | Printed on the command line (SCRN3) |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Age Group Master | (none) | SGMAGE | Independent | Confirmed | Single-file module: the age group master is the only data the list reads. |
| R-002 | Menu Control | (none) | MENUCTL | Independent | Confirmed | Read once at start-up for the header title and command-line text. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Single access path | Unlike the sibling search modules in this batch (which pair a master with a per-key logical view), SGM583 has one access path: SETLL on the age group code plus sequential READ. |
| Caller-driven start position | The single parameter is the list start code; the menu controller passes the 999 sentinel, which (in the staged source) always becomes the start code and positions past the last age group code, so the initial page is empty. |
| Read-only module | No write, update, or delete operations exist in the staged source. |
| Subfile position bookkeeping | The program keeps relative-record-number counters (RRN, SAVRRN, SFSTRT) to restore the subfile record number across page loads; one pair of counter-reset lines (110-111) is associated with indicator 50, and the staged SETLL carries no error indicator, so whether those resets run is Unable to determine from source code. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SGMAGE and MENUCTL have no staged DDS. | Field details beyond program usage must be recovered from the live system before migration. |
| Partially disabled 2012 change | The "if 999" branch of the 12/06/12 change is marked disabled; see the Business Rules Wiki (BR-002, BR-003). | Migration must verify the live behaviour and either restore or deliberately remove the branch. |
| No database integrity | The single access path is procedural; nothing in the module enforces data quality. | Standard master-data hygiene applies. |
| No authorisation | No SGM580 or user check anywhere in the module. | Migration should add the standard School User gate if the module stays user-facing. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Age group master and menu control (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SGM583 (Age Group Enquiry, S575) |

---

*End of SGM583 ERD -- Business View v2.0*
*Confirmed from local staged sources: SGM583CL.CLP, SGM583.RPG, SGM583FM.DSPF*
*Document standard: Business View v2 | December 2026*
