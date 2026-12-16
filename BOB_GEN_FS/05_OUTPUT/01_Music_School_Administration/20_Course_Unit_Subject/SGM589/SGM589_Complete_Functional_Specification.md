# SGM589 -- Course Unit Subject Details Maintenance
## Complete Functional Specification

**Module:** Course Unit Subject Details Maintenance
**Primary Program:** SGM589CL / SGM589
**CSV S No:** 20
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

**Menu Description:** Course Unit Subject Details

**Purpose:** This module maintains the Course Unit Subject file (SGMCUS). Each record links a course unit to a specific subject and assigns a subject type to that association. A course unit may be associated with multiple subjects; each combination of course unit number and subject number forms a unique record.

**Mode:** Full maintenance -- create, delete, update (subject type only). A copy mode is supported when &NGUNUM is non-zero on entry.

**Access Control:** Authenticated via SGM580. Minimum access level 1. The CLP passes &OGUNUM, &NGUNUM, and &INNBR to SGM589.

---

## 2. Business Context

The subject association defines the curriculum content of each course unit. Each course unit may have one or more subjects assigned to it, each with a subject type (e.g., theory, practical, combined). These associations are used in course scheduling, teacher assignment, and reporting. A copy mode allows subject associations to be replicated when a course unit is duplicated.

---

## 3. System Architecture

```
SGM589CL (Controller CLP)
  |-- SGM580 (School User Authentication)
  |-- SGM589 (Main Maintenance RPG)
        |-- SGM551 (Course Unit Search -- Cmd02)
        |-- SGM592 (Course Unit Subject Search -- Cmd03)
        |-- SGM593 (Subject Master Search -- Cmd04)
        |-- SGM594CL (Print Course Unit Subject -- Cmd05)
        |-- DATE10 (System date with century)
        |-- DEV500 (Record Lock Handler)
        |-- TBLF03 (Subject Type Popup -- '?' in type field)
        |-- TBLF04 (Subject Type Validation -- via TBLF04 call)
```

**Diagram 1 -- Process Flow:**

![Process Flow](diagrams/fig1_process_flow.jpg)

*Figure 1: Process flow -- SCRN1 unit/subject pair entry through SCRN2 confirmation/type edit.*

**Diagram 2 -- Component Graph:**

![Component Graph](diagrams/fig2_component_graph.jpg)

*Figure 2: Component dependency graph.*

**Diagram 3 -- Call Hierarchy:**

![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

*Figure 3: Call hierarchy from SGM589CL.*

**Diagram 4 -- ERD:**

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

*Figure 4: ERD -- Course Unit Subject with Course Unit Master, Subject Master, and type reference.*

---

## 4. Source File Inventory

**Downloaded from IBM i:** No new downloads required. All source files were already staged locally.

| Member | Type | Lines | Description |
|---|---|---|---|
| SGM589CL | CLP | 28 | Controller -- auth via SGM580, passes &OGUNUM, &NGUNUM, &INNBR |
| SGM589 | RPG OPM | 436 | Main maintenance -- SCRN1 pair entry, SCRN2 type entry/confirmation |
| SGM589FM | DDS DSPF | 129 | SCRN1 (unit/subject pair) + SCRN2 (type entry/audit) |
| SGMCUS | DDS PF | ~15 | Course Unit Subject file (key: SGUNUM 6,0 + SGSNUM 6,0) |
| SGMCCU | DDS PF | ~20 | Course Unit Master (name/description) |
| SGMCCUL1 | DDS LF | ~5 | Course Unit Master logical keyed by short name |
| SGMSUB | DDS PF | ~15 | Subject Master (name/description) |
| SGMSUBL1 | DDS LF | ~5 | Subject Master logical keyed by short name |
| MENUCTL | DDS PF | 10 | Screen Header Control |

---

## 5. Process Flow

### 5.1 Startup and CLP Parameters

SGM589CL passes:
- &OGUNUM (6,0) -- original course unit number (0 = new entry mode)
- &NGUNUM (6,0) -- new course unit number (non-zero = copy mode)
- &INNBR (5,0) -- user number

SGM589 initialises WGUNUM from &OGUNUM. If &NGUNUM is non-zero, indicator 52 (CpyRec) is set ON, and all existing subject records for the original unit are replicated to the new unit via READE SGMCUS.

Optionally, if WGUNUM is non-zero from the start, the program pre-loads the course unit description from SGMCCU.

### 5.2 Screen 1 -- Unit/Subject Pair Entry (DDS record format: SCRN1)

(green-screen title: 'SGM589-1', screen title: 'Course Unit Subject Maintenance')

The user enters: Course Unit Short Name (WGUSNM 8A), Subject Short Name (WGSSNM 8A).

- **Cmd 01 (Return):** Exits.
- **Cmd 02 (Search Course Unit):** Calls SGM551, populates WGUSNM/WGUNUM/WGUDSC.
- **Cmd 03 (Search Unit Subject):** Calls SGM592 (subject search within a unit), populates WGSSNM/WGSNUM/WGSDSC. Also populates WGUNUM from the search result.
- **Cmd 04 (Search Subject Master):** Calls SGM593 (subject master search, mode 'M'). Populates WGSSNM/WGSNUM/WGSDSC.
- **Cmd 05 (Print):** Calls SGM594CL.
- **Roll Up / Roll Down:** Navigates SGMCUS sequentially.
- **Cmd 07 (Accept):** Validates WGUSNM and WGSSNM, chains SGMCCU and SGMSUB. Chains SGMCUS to check existence. Jumps to GETREC.

### 5.3 Screen 2 -- Type Entry/Confirmation (DDS record format: SCRN2)

(green-screen title: 'SGM589-2', screen title: 'Course Unit Subject Maintenance')

Shows the unit pair (output). Input field: Subject Type (WGSTYP 1A with '?' popup via TBLF03, partition SZTYPC).

- **Cmd 01 (Return):** Unlocks SGMCUS and returns to SCRN1.
- **Cmd 07 (Accept):** Validates WGSTYP; on success: for new record (*IN51 ON) writes SGMCUS; for existing record updates SGMCUS (UPDATR with WGSTYP -> SGSTYP).
- **Cmd 24 (Delete):** Available for existing records (N51). Deletes SGMCUS and returns to SCRN1.

---

## 6. Screen Layouts

### SCRN1 -- Unit/Subject Pair Entry

| Row | Col | Content |
|---|---|---|
| 2 | 18 | 'Course Unit Subject Maintenance' |
| 7 | 5 | 'Course Unit Short Name:' + WGUSNM (input) + WGUDSC (output) |
| 9 | 5 | 'Subject Short Name....:' + WGSSNM (input) + WGSDSC (output) |
| 10 | 39 | WGSNUM (subject number, output) |
| 22 | 3 | 'Cmd 01 = Return', 'Cmd 02 = Srch Course Unit', 'Cmd 04 = Search Subject', 'Cmd 05 = Print File' |
| 23 | 3 | 'Cmd 03 = Srch Unit Subject', 'Cmd 07 = Accept' |

### SCRN2 -- Type Entry

| Row | Col | Content |
|---|---|---|
| 7 | 4 | 'Course Unit Short Name :' + WGUSNM + WGUDSC + WGUNUM |
| 10 | 4 | 'Subject Short Name.....:'+ WGSSNM + WGSDSC + WGSNUM |
| 13 | 4 | 'Subject Type...........:'+ WGSTYP (input) + '?' + WGSTYT (description) |
| 23 | 28 | 'Cmd 07 = Accept' |
| 23 | 65 | 'Cmd 24 = Delete' (N51 only) |

---

## 7. Validation Rules

| # | Field | Rule | Error |
|---|---|---|---|
| V-001 | Course Unit Short Name | Must not be blank | ERR,1: 'Course unit short name must be entered.' |
| V-002 | Course Unit Short Name | Must exist in SGMCCUL1 | ERR,2: 'Course unit short name is not valid.' |
| V-003 | Subject Short Name | Must not be blank | ERR,3: 'Subject short name must be entered.' |
| V-004 | Subject Short Name | Must exist in SGMSUBL1 | ERR,4: 'Subject short name is not valid.' |
| V-005 | Subject Type | Must not be blank | ERR,5: 'Subject type must be entered.' |
| V-006 | Subject Type | Must be a valid TBLFILE code (SZTYPC) | ERR,6: 'Subject type is not valid.' |
| V-007 | Record Lock | Record locked by another user | ERR,7: 'Determine who is using subject no. before pressing Cmd 05' |
| V-008 | Course Unit | Course unit record must exist | ERR,8: 'Course unit record does not exist.' |

---

## 8. Database Design

### SGMCUS -- Course Unit Subject File
| Field | Type | Description |
|---|---|---|
| SGUNUM | 6,0 | Course unit number (part of composite key) |
| SGSNUM | 6,0 | Subject number (part of composite key) |
| SGSTYP | 1A | Subject type (from reference table SZTYPC) |

**Key:** SGUNUM + SGSNUM (composite)

### SGMSUB -- Subject Master
Provides subject short name (SGSSNM) and description (SGSDSC) for a given subject number. SGMSUBL1 is a logical keyed by short name.

### SGMCCU -- Course Unit Master (and SGMCCUL1)
Provides course unit short name and description. SGMCCUL1 keyed by short name.

---

## 9. External Dependencies

| Program/File | Source | Availability |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SGM551 | BIBASSRC/SCSRC | Available |
| SGM592 | BIBASSRC/SCSRC | Available |
| SGM593 | BIBASSRC/SCSRC | Available |
| SGM594CL | BIBASSRC/SCSRC | Available |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DEV500 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## 10. Business Rules Summary

| BR | Rule |
|---|---|
| BR-001 | Each course unit / subject combination is unique (composite PK on SGMCUS) |
| BR-002 | Subject type must be a valid code from the reference table (partition SZTYPC) |
| BR-003 | Copy mode: when a course unit is copied, all subject associations are replicated to the new unit |
| BR-004 | The subject type is editable on existing records (UPDATR with WGSTYP -> SGSTYP) |

---

## 11. Error Messages

| # | Message Text |
|---|---|
| ERR,1 | Course unit short name must be entered. |
| ERR,2 | Course unit short name is not valid. |
| ERR,3 | Subject short name must be entered. |
| ERR,4 | Subject short name is not valid. |
| ERR,5 | Subject type must be entered. |
| ERR,6 | Subject type is not valid. |
| ERR,7 | Determine who is using subject no. before pressing Cmd 05 |
| ERR,8 | Course unit record does not exist. |

---

## 12. Modification History

| Date | Author | Description |
|---|---|---|
| 14/12/2000 | TAYLH (Janice Tay) | Initial creation |
| 02/01/2001 | TAYLH | Modifications |
| 11/02/2003 | TAYLH | Changed description from 'Subject number' to 'Subject Short Name' |
| 14/06/2006 | TAYLH | Added &NGUNUM parameter for copy mode |
| 25/10/2013 | TAYLH | Added parameter to call Subject Enquiry (SGM593 with mode 'M') |

---

## 13. Known Gaps and Limitations

- SGM593 is called with an additional parameter 'M' (mode) added in 2013. The source shows this as a modification stamp `25103`. This mode flag controls whether SGM593 opens in maintenance or enquiry mode.
- DEV500 is called for record locking but SGM589 uses CHAIN with the 9-8 indicator pattern (N98 to trigger DEV500). If DEV500 is unavailable, the program will loop or fail.
- SGM592 and SGM593 source was confirmed available in SCSRC from prior session staging.

---

## Appendix A -- Dependency Availability

| Program/File | Library | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SGM551 | BIBASSRC/SCSRC | Available |
| SGM592 | BIBASSRC/SCSRC | Available |
| SGM593 | BIBASSRC/SCSRC | Available |
| SGM594CL | BIBASSRC/SCSRC | Available |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DEV500 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| TBLF03/TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) |

---

## Appendix B -- Source Member Summary

All source members were pre-staged locally in `01_SOURCE_FILE\SGM589_Course_Unit_Subject\`.
No live AS400 downloads were required for this module.
