# SGM586 -- Course Unit Conversion Maintenance
## Complete Functional Specification

**Module:** Course Unit Conversion Master Maintenance
**Primary Program:** SGM586CL / SGM586
**CSV S No:** 19
**Version:** 1.0
**Date:** December 2026
**Status:** Draft

---

## Table of Contents

1. [Module Overview](#1-module-overview)
2. [Business Context](#2-business-context)
3. [System Architecture](#3-system-architecture)
4. [Source File Inventory](#4-source-file-inventory)
5. [Process Flow](#5-process-flow)
6. [Screen Layouts](#6-screen-layouts)
7. [Validation Rules](#7-validation-rules)
8. [Database Design](#8-database-design)
9. [External Dependencies](#9-external-dependencies)
10. [Business Rules Summary](#10-business-rules-summary)
11. [Error Messages](#11-error-messages)
12. [Modification History](#12-modification-history)
13. [Known Gaps and Limitations](#13-known-gaps-and-limitations)
14. [Appendix A - Dependency Availability](#appendix-a---dependency-availability)
15. [Appendix B - Source Member Summary](#appendix-b---source-member-summary)

---

## 1. Module Overview

**Menu Description:** Course Unit Conversion Master

**Purpose:** This module maintains the Course Unit Conversion file (SGMCCV). Each record maps a source course unit to the course unit a student should convert/progress to. This enables the student movement system to know the automatic 'next unit' when a student completes the current unit.

**Mode:** Full maintenance -- create, delete. No explicit update: the confirmation screen (SCRN2) either confirms a new record or allows deletion of an existing record. A copy mode is also supported when &NGUNUM is non-zero on entry.

**Access Control:** Authenticated via SGM580. Minimum access level 1. Passes &OGUNUM (original course unit), &NGUNUM (new course unit), and &INNBR (user number) to SGM586.

---

## 2. Business Context

When students complete a course unit, the system needs to know which unit to offer them next (the 'convert to' unit). This conversion table stores those mappings. Each source course unit may map to exactly one target course unit. The module also supports a copy mode: if a new course unit number is passed in, the existing conversions of the source unit are replicated to the new unit.

---

## 3. System Architecture

```
SGM586CL (Controller CLP)
  |-- SGM580 (School User Authentication)
  |-- SGM586 (Main Maintenance RPG)
        |-- SGM551 (Course Unit Search -- Cmd02)
        |-- SGM588 (Course Unit Convert-To Search -- Cmd03)
        |-- SBMPGM (Batch Job Submission -- Cmd05, calls SGM587)
        |-- DATE10 (System date with century)
        |-- DAT507 (Date Format Conversion)
        |-- DEV500 (Record Lock Handler)
```

**Diagram 1 -- Process Flow:**

![Process Flow](diagrams/fig1_process_flow.jpg)

*Figure 1: Process flow -- SCRN1 unit pair entry through SCRN2 confirmation.*

**Diagram 2 -- Component Graph:**

![Component Graph](diagrams/fig2_component_graph.jpg)

*Figure 2: Component dependency graph.*

**Diagram 3 -- Call Hierarchy:**

![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

*Figure 3: Call hierarchy from SGM586CL.*

**Diagram 4 -- ERD:**

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

*Figure 4: ERD -- Course Unit Conversion with related entities.*

---

## 4. Source File Inventory

**Downloaded from IBM i:** No new downloads required. All source files were already staged locally.

| Member | Type | Lines | Description |
|---|---|---|---|
| SGM586CL | CLP | 33 | Controller -- auth via SGM580, passes &OGUNUM, &NGUNUM, &INNBR |
| SGM586 | RPG OPM | 390 | Main maintenance -- SCRN1 pair entry, SCRN2 confirmation/delete |
| SGM586FM | DDS DSPF | 127 | SCRN1 (unit pair entry) + SCRN2 (confirmation/audit) |
| SGMCCV | DDS PF | ~15 | Course Unit Conversion file (key: SGUNUM 6,0 + SGUNCX 6,0) |
| SGMCCU | DDS PF | ~20 | Course Unit Master (name/description lookups) |
| SGMCCUL1 | DDS LF | ~5 | Course Unit Master logical keyed by short name |
| SCHUSR | DDS PF | 12 | School User Master (audit name resolution) |
| MENUCTL | DDS PF | 10 | Screen Header Control |

---

## 5. Process Flow

### 5.1 Startup and CLP Parameters

SGM586CL passes three parameters:
- &OGUNUM (6,0) -- original course unit number (0 = new entry)
- &NGUNUM (6,0) -- new course unit number (0 = no copy, non-zero = copy mode)
- &INNBR (5,0) -- user number

SGM586 initialises WGUNUM from &OGUNUM. If &NGUNUM is non-zero, indicator 52 (CpyRec) is set ON, and the program reads all existing conversion records for the original unit via READE SGMCCV. For each found, it jumps to GETREC to process the copy.

### 5.2 Screen 1 -- Unit Pair Entry (DDS record format: SCRN1)

(green-screen title: 'SGM586-1', screen title: 'Course Unit Conversion Maintenance')

The user enters: Course Unit Short Name (WGUSNM 8A), Unit Convert To (WGUNSX 8A).

- **Cmd 01 (Return):** Exits.
- **Cmd 02 (Search Course Unit):** Calls SGM551, populates WGUSNM and resolves WGUNUM/WGUDSC.
- **Cmd 03 (Search Convert To):** Calls SGM588, populates WGUNSX and resolves WGUNCX/WGUNCT.
- **Cmd 05 (Print):** Calls SBMPGM to submit SGM587.
- **Roll Up / Roll Down:** Navigates SGMCCV sequentially, resolving descriptions from SGMCCU.
- **Cmd 07 (Accept):** Validates both short names (WGUSNM and WGUNSX), chains SGMCCU/SGMCCUL1, then chains SGMCCV to check existence (sets *IN51 based on result). Jumps to GETREC.

### 5.3 Screen 2 -- Confirmation/Audit (DDS record format: SCRN2)

(green-screen title: 'SGM586-2', screen title: 'Course Unit Conversion Maintenance')

Displays the unit pair (output). For existing records (N51) shows Last Updated By/Date/Time.

- **Cmd 01 (Return):** If new record (*IN51 ON), deletes the tentative record and returns to SCRN1.
- **Cmd 07 (Confirm Create):** Available for new records (*IN51 ON). Unlocks and returns to SCRN1.
- **Cmd 24 (Delete):** Available for existing records (N51). Deletes the SGMCCV record and returns to SCRN1.

### 5.4 New Record Creation (Tentative Write)

When GETREC is reached and the record does not exist in SGMCCV:
1. The system writes a tentative SGMCCV record (SGUNUM, SGUNCX, audit fields).
2. SCRN2 opens showing the new pair.
3. If the user presses Cmd 07 (Confirm), the SGMCCV record is unlocked (committed).
4. If the user presses Cmd 01 (Cancel), the tentative record is deleted.

---

## 6. Screen Layouts

### SCRN1 -- Unit Pair Entry

| Row | Col | Content |
|---|---|---|
| 2 | 18 | 'Course Unit Conversion Maintenance' |
| 7 | 5 | 'Course Unit Short Name :' + WGUSNM (input) + WGUDSC (output) |
| 8 | 39 | WGUNUM (course unit number, output) |
| 9 | 5 | 'Unit Convert To........:' + WGUNSX (input) + WGUNCT (output) |
| 10 | 39 | WGUNCX (convert-to number, output) |
| 22 | 3 | 'Cmd 01 = Return', 'Cmd 03 = Srch Unit Convert To', 'Cmd 05 = Print File' |
| 23 | 3 | 'Cmd 02 = Srch Course Unit', 'Cmd 07 = Accept' |

### SCRN2 -- Confirmation

| Row | Col | Content |
|---|---|---|
| 7 | 8 | 'Course Unit......:' + WGUSNM + WGUDSC + WGUNUM |
| 9 | 8 | 'Unit Convert To..:' + WGUNSX + WGUNCT + WGUNCX |
| 13 | 8 | 'Last Updated By..:' + WGVUID + WGVUIT (N51 only) |
| 14 | 8 | 'Last Updated Date:' + VGVUDT + WGVUTI (N51 only) |
| 23 | 28 | 'Cmd 07 = Confirm Create Rec' (new records *IN51 ON) |
| 23 | 65 | 'Cmd 24 = Delete' (existing records N51) |

---

## 7. Validation Rules

| # | Field | Rule | Error |
|---|---|---|---|
| V-001 | Course Unit Short Name | Must not be blank | ERR,1: 'Course unit short name must be entered.' |
| V-002 | Course Unit Short Name | Must exist in SGMCCUL1 | ERR,2: 'Course unit short name is not valid.' |
| V-003 | Unit Convert To | Must not be blank | ERR,3: 'Course unit convert to must be entered.' |
| V-004 | Unit Convert To | Must exist in SGMCCUL1 | ERR,4: 'Course unit convert to is not valid.' |
| V-005 | Unit Convert To (new) | Must not be the same as the source unit | ERR,5: 'Course unit convert to must not be same as course unit.' |
| V-006 | Unit Convert To (new) | Must not be the same as the 'next unit' of the source | ERR,6: 'Unit convert to must not be same as next course unit.' |
| V-007 | Record Lock | Record locked by another user | ERR,7: 'Determine who is using subject no. before pressing Cmd 05' |

---

## 8. Database Design

### SGMCCV -- Course Unit Conversion File
| Field | Type | Description |
|---|---|---|
| SGUNUM | 6,0 | Source course unit number (part of composite key) |
| SGUNCX | 6,0 | Convert-to course unit number (part of composite key) |
| SGVCDT/SGVCTI/SGVCID | Audit | Created date/time/user |
| SGVUDT/SGVUTI/SGVUID | Audit | Updated date/time/user |

**Key:** SGUNUM + SGUNCX (composite)

### SGMCCU -- Course Unit Master
Provides short name (SGUSNM) and description (SGUDSC) for a given course unit number. SGMCCUL1 is a logical keyed by short name.

---

## 9. External Dependencies

| Program/File | Source | Availability |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SGM551 | BIBASSRC/SCSRC | Available |
| SGM588 | BIBASSRC/SCSRC | Available |
| SBMPGM | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DEV500 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |
| SCHUSR | BIBASSRC/SCSRC | Available |

---

## 10. Business Rules Summary

| BR | Rule |
|---|---|
| BR-001 | Each source course unit may map to exactly one target unit per combination (composite PK on SGMCCV) |
| BR-002 | The target unit cannot be the same as the source unit |
| BR-003 | The target unit cannot be the same as the 'next unit' of the source (prevents circular chains) |
| BR-004 | Copy mode: if &NGUNUM is non-zero on entry, all existing conversions from the original unit are replicated to the new unit |
| BR-005 | Tentative-write pattern: new records are reserved immediately and deleted on cancel |

---

## 11. Error Messages

| # | Message Text |
|---|---|
| ERR,1 | Course unit short name must be entered. |
| ERR,2 | Course unit short name is not valid. |
| ERR,3 | Course unit convert to must be entered. |
| ERR,4 | Course unit convert to is not valid. |
| ERR,5 | Course unit convert to must not be same as course unit. |
| ERR,6 | Unit convert to must not be same as next course unit. |
| ERR,7 | Determine who is using subject no. before pressing Cmd 05 |

---

## 12. Modification History

| Date | Author | Description |
|---|---|---|
| 29/12/2000 | TAYLH (Janice Tay) | Initial creation |
| 15/06/2006 | TAYLH | Added &NGUNUM parameter for copy mode |

---

## 13. Known Gaps and Limitations

- SGM588 (Course Unit Convert-To Search) source was not found in the staged folders; its availability should be confirmed before deployment.
- ERR,7 message text references 'subject no.' which is incorrect for this module (it relates to course unit numbers). This is likely a copy-paste error from SGM589.

---

## Appendix A -- Dependency Availability

| Program/File | Library | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SGM551 | BIBASSRC/SCSRC | Available |
| SGM588 | BIBASSRC/SCSRC | Not confirmed in staged files -- check availability |
| SBMPGM | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DEV500 | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## Appendix B -- Source Member Summary

All source members were pre-staged locally in `01_SOURCE_FILE\SGM586_Course_Unit_Conversion\`.
No live AS400 downloads were required for this module.
