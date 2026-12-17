# Class Enquiry By End Month
## Complete Functional Specification

**Module:** Class Enquiry By End Month
**Primary Program:** SGM688CL
**Menu Area:** Music School Administration
**Document Version:** 1.0
**Generated:** December 2026

---

## Section 1: Document Purpose

This document provides the complete functional specification for the Class Enquiry By End Month module (SGM688CL). It describes authentication, the end-month-based class filter, and the read-only subfile display.

---

## Section 2: Module Overview

| Attribute | Value |
|---|---|
| Primary Program | SGM688CL (CL controller) + SGM688 (RPG OPM) |
| Module Type | Read-only enquiry |
| Authentication | SGM580 (SCH, min level 1, PRGNM='SGM688') |
| Created | 22/12/2015 |
| Source Lines | CLP: ~30 lines; RPG: not fully analysed |
| AS/400 Library | BIBASSRC / SCSRC |

**Note:** This module is a read-only enquiry. No data is created, updated, or deleted.

---

## Section 3: Business Context

This module allows school staff to identify classes approaching or at the end of their scheduled term by filtering the class master by end month. It was created on 22/12/2015 and complements SGM611 (Active Class End Date Enquiry).

---

## Section 4: System Architecture

```mermaid
graph TD
    A[Menu / Caller] --> B[SGM688CL]
    B --> C[SGM580 Authentication]
    C --> D[SGM688 RPG]
    D --> E[SGMCLSL3 End Month Index]
    D --> F[SGMCLS Class Master]
    D --> G[SGMCLJ Class Schedule]
    D --> H[STCMST Teacher Master]
    D --> I[SGMCCU Course Unit]
    D --> J[TBLSTR Store Reference]
    D --> K[MENUCTL Screen Control]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 5: Program Components

| Program | Type | Role |
|---|---|---|
| SGM688CL | CL | Controller. Calls SGM580 for auth. Passes INNBR and STRNUM to SGM688. |
| SGM688 | RPG OPM | Main enquiry program. Loads and displays subfile filtered by end month. |
| SGM580 | RPG OPM | Authentication service (Available) |

---

## Section 6: Parameters

| Parameter | Direction | Type | Description |
|---|---|---|---|
| INNBR | In | Numeric | User's school number |
| STRNUM | In | Numeric | Store number |
| MTDFLG | Declared | Character | Declared as 'Y' in CLP but NOT passed to SGM688 |

---

## Section 7: Process Flow

```mermaid
flowchart TD
    A[SGM688CL invoked] --> B[SGM580 auth SCH min level 1]
    B --> C{CANCOD}
    C -- not OK --> D[Terminate]
    C -- OK --> E[Call SGM688 with INNBR and STRNUM]
    E --> F[Display filter screen]
    F --> G{User action}
    G -- Cmd01 Exit --> D
    G -- Enter filter criteria --> H[Read SGMCLSL3 by end month range]
    H --> I[Resolve teacher, course, store for each class]
    I --> J[Load subfile]
    J --> K[Display subfile page]
    K --> L{Roll or Cmd}
    L -- Roll --> K
    L -- Exit --> D
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 8: Business Rules

For full narrative of each rule see [`SGM688CL-Business-Rules-Wiki.md`](SGM688CL-Business-Rules-Wiki.md).

| Rule ID | Summary |
|---|---|
| BR-001 | SGM580 authentication required (SCH, min level 1) |
| BR-002 | Class records loaded from SGMCLSL3 (end month index) |
| BR-003 | Filter by school and end month range |
| BR-004 | Subfile page size from SGM688FM display file |
| BR-005 | Read-only enquiry -- no data modification |

---

## Section 9: User Stories

For full user story details see [`SGM688CL-User-Stories.md`](SGM688CL-User-Stories.md).

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Access Class Enquiry By End Month | P0 |
| US-002 | Filter Classes by School and End Month Range | P1 |
| US-003 | Navigate and Exit Enquiry | P2 |

---

## Section 10: Screen Descriptions

| Screen | Purpose |
|---|---|
| SGM688FM Filter Screen | User enters school and end month range filter criteria |
| SGM688FM Subfile | Displays matching classes with class number, teacher, course, and end date |

---

## Section 11: Data Entities

| Entity | Source File | Access | Purpose |
|---|---|---|---|
| Class Master (End Month Index) | SGMCLSL3 | Read | Primary data source, keyed by end month |
| Class Master | SGMCLS | Read | Full class record details |
| Class Schedule | SGMCLJ | Read | Day and time details per class |
| Teacher Master | STCMST | Read | Teacher name resolution |
| Course Unit | SGMCCU / SGMCCUL2 / SGMCCTL1 | Read | Course description resolution |
| Store Reference | TBLSTR | Read | School/store name resolution |
| Screen Control | MENUCTL | Read | Screen header (system/company name) |

---

## Section 12: Validation Rules

No field-level input validation identified (read-only enquiry). Filter criteria accepted as entered.

---

## Section 13: Error Handling

Error messages from ERR array (15 elements x 60 chars). Full list requires complete source analysis.

---

## Section 14: Security

| Aspect | Detail |
|---|---|
| Authentication Program | SGM580 |
| User Group | SCH (School) |
| Minimum Level | 1 |
| Program Reference | SGM688 |
| Action on Failure | Terminate immediately |

---

## Section 15: External Dependencies

| Dependency | Program / File | Availability | Notes |
|---|---|---|---|
| Authentication | SGM580 | Available | Called by CLP |
| Class Master Logical | SGMCLSL3 | Available | End month keyed index on SGMCLS |
| Class Schedule | SGMCLJ | Available | Joined to class master |
| Teacher Master | STCMST | Available | Read for teacher name |
| Course Unit | SGMCCU / SGMCCUL2 / SGMCCTL1 | Available | Multi-keyed course resolution |
| Store Reference | TBLSTR | Available | School/store name |
| Screen Control | MENUCTL | Available (CTLSRC) | Screen header |

---

## Section 16: Modification History

| Date | Author | Change |
|---|---|---|
| 22/12/2015 | (not recorded) | Program created |

---

## Section 17: Known Gaps

| Gap | Risk |
|---|---|
| Full RPG source not fully analysed | Complete filter, display, and error logic undocumented |
| MTDFLG declared but not passed | CLP declares MTDFLG='Y' but only INNBR and STRNUM are passed to SGM688 -- possible dead variable |

---

## Section 18: Related Modules

| Module | Program | Relationship |
|---|---|---|
| Active Class End Date Enquiry | SGM611CL | Companion enquiry (renamed when SGM688 was created) |
| Class Master Enquiry | SGM602CL | Broader class master view |

---

## Section 19: Assumptions

- SGMCLSL3 is a logical file over SGMCLS keyed on the class end month field.
- MTDFLG='Y' in the CLP is a residual declaration with no effect on runtime behaviour of SGM688.

---

## Section 20: Appendix A -- Dependency Availability

| Program / File | Library | Availability |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SGM688 | BIBASSRC/SCSRC | Available |
| SGMCLSL3 | BIBASSRC | Available |
| SGMCLS | BIBASSRC | Available |
| SGMCLJ | BIBASSRC | Available |
| STCMST | BIBASSRC | Available |
| SGMCCU | BIBASSRC | Available |
| SGMCCUL2 | BIBASSRC | Available |
| SGMCCTL1 | BIBASSRC | Available |
| TBLSTR | BIBASSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
