# Void Student Leave Application
## Complete Functional Specification

**Module:** Void Student Leave Application
**Primary Program:** SST210
**Menu Area:** Music School Administration
**Document Version:** 1.0
**Generated:** December 2026

---

## Section 1: Document Purpose

Complete functional specification for the Void Student Leave Application module (SST210). Part of the Student Leave Application family (SST205-SST216).

---

## Section 2: Module Overview

| Attribute | Value |
|---|---|
| Primary Program | SST210 (RPG OPM, direct call, no CLP) |
| Module Type | Transactional -- voids leave applications |
| Authentication | None (no SGM580). User identity from MENUPRF. School authority via SGM527 |
| Created | 06/01/2026 by Janice Tay |
| AS/400 Library | BIBASSRC / SCSRC |

---

## Section 3: Business Context

SST210 provides the ability to void a leave application that was entered in error. Only records with status 'W' (Waiting -- not yet approved) can be voided. The actual void is performed by a separate program (SST211) called with the application number.

---

## Section 4: System Architecture

```mermaid
graph TD
    A[Menu or Caller] --> B[SST210 RPG direct]
    B --> C[MENUPRF User Profile]
    B --> D[SCHUALL1 School-User Allocation]
    B --> E[TBLSTR Store Reference]
    B --> F[SSTLVDL2 Student Leave Detail - Read]
    B --> G[SSTMSX Student Master Index]
    B --> H[SGM526 School Search]
    B --> I[SGM527 School Authority]
    B --> J[SST207 Leave Enquiry]
    B --> K[SST211 Void Execution]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 5: Program Components

| Program | Type | Role |
|---|---|---|
| SST210 | RPG OPM | Main void controller -- subfile display and option routing |
| SST207 | RPG | Leave detail enquiry (option 'I') |
| SST211 | RPG | Performs void status update on SSTLVD (option 'V') |
| SGM526 | RPG | School search popup (Cmd02) |
| SGM527 | RPG | School authority check |
| DATE10 | Utility | System date (Available, CTLSRC) |
| DAT507 | Utility | Date format conversion (Available, CTLSRC) |
| TBLF03 | Utility | Table popup (Available, MMSRC) |
| TBLF04 | Utility | Day code validation (Available, MMSRC) |

---

## Section 6: Parameters

No CLP -- called directly. No formal input parameters.

---

## Section 7: Process Flow

```mermaid
flowchart TD
    A[SST210 invoked directly] --> B[Resolve user# and school# MENUPRF SCHUALL1]
    B --> C[Get system date DATE10 and DAT507]
    C --> D[Set defaults: MC, current month dates]
    D --> E[Display SCR01 filter screen]
    E --> F{User action}
    F -- KA Exit --> G[End]
    F -- KB Search School SGM526 --> H[Check authority SGM527]
    H --> E
    F -- Enter filter --> I[Validate school, dates, day code]
    I --> J[Load subfile SSTLVDL2 status W]
    J --> K[Display subfile SCRN2]
    K --> L{User selects option}
    L -- I Enquiry --> M[Call SST207 app#]
    M --> K
    L -- V Void --> N[Call SST211 app#]
    N --> O[Reload subfile NEWOPT]
    O --> K
    L -- KA Exit --> G
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 8: Business Rules

For full narrative see [`SST210-Business-Rules-Wiki.md`](SST210-Business-Rules-Wiki.md).

| Rule ID | Summary |
|---|---|
| BR-001 | User identity from MENUPRF + SCHUALL1 |
| BR-002 | School authority check via SGM527 |
| BR-003 | Filter by school, date range, leave type, day code |
| BR-004 | Only status 'W' records displayed (SSTLVDL2 keyed status+school+date) |
| BR-005 | Option 'I' calls SST207 (enquiry, no changes) |
| BR-006 | Option 'V' calls SST211 (void action, sets status to 'V') |
| BR-007 | Date range mandatory and validated |
| BR-008 | Subfile display read-only; modifications via SST211 only |

---

## Section 9: User Stories

For full user story details see [`SST210-User-Stories.md`](SST210-User-Stories.md).

| Story ID | Title | Priority |
|---|---|---|
| US-001 | View and Void Waiting Leave Applications | P0 |
| US-002 | Filter Leave Applications | P1 |

---

## Section 10: Screen Descriptions

| Screen | Purpose |
|---|---|
| SCR01 | Filter screen: school, date from/to, leave type, day code |
| SCRN2 | Subfile of leave records with status 'W' |
| SCRN3 | Header for subfile |

---

## Section 11: Data Entities

| Entity | Source File | Access | Purpose |
|---|---|---|---|
| Student Leave Detail L2 | SSTLVDL2 | Read | Waiting records for subfile |
| Student Master Index | SSTMSX | Read | Student name |
| Store Reference | TBLSTR | Read | School name |
| School-User Allocation | SCHUALL1 | Read | User school |
| User Profile | MENUPRF | Read | User ID |
| Screen Control | MENUCTL | Read | Screen header |

---

## Section 12: Validation Rules

| Field | Rule |
|---|---|
| School Number | Required; must exist in TBLSTR; user must have authority |
| Date From | Required; DDMMYYYY format |
| Date To | Required; DDMMYYYY format; >= Date From |
| Day Code | Optional; validated against SZDAYC if entered |

---

## Section 13: Error Handling

| Error | Message |
|---|---|
| ERR 01 | Please enter school number. |
| ERR 02 | Please enter valid School number. |
| ERR 03 | You are not authorised to access this school. |
| ERR 04 | Please enter a valid day code. |
| ERR 05 | Date From must be entered. |
| ERR 06 | Date From must be in DDMMYYYY format. |
| ERR 07 | Date To must be entered. |
| ERR 08 | Date To must be in DDMMYYYY format. |
| ERR 09 | Date To must be >= Date From. |

---

## Section 14: Security

| Aspect | Detail |
|---|---|
| Authentication | None (no CLP, no SGM580) |
| User Identity | MENUPRF |
| School Authority | SGM527 |

---

## Section 15: External Dependencies

| Dependency | Program / File | Availability |
|---|---|---|
| SST207 | Leave detail enquiry | Available |
| SST211 | Void action | Available |
| SGM526 | School search | Available |
| SGM527 | School authority | Available |
| DATE10 / DAT507 | Date utilities | Available (CTLSRC) |
| TBLF03 / TBLF04 | Table lookup | Available (MMSRC) |
| SSTLVDL2 | Student Leave Detail L2 | Available |

---

## Section 16: Modification History

| Date | Author | Change |
|---|---|---|
| 06/01/2026 | Janice Tay | Program created |

---

## Section 17: Known Gaps

| Gap | Risk |
|---|---|
| SST211 not analysed | Exact fields updated in SSTLVD on void not documented |

---

## Section 18: Related Modules

| Module | Program | Relationship |
|---|---|---|
| Student Leave Application Entry | SST205 | Creates the records voided here |
| Approve Student Leave Application | SST208 | Alternative action on waiting records |

---

## Section 19: Assumptions

- SSTLVDL2 is keyed by status + school + leave date.
- Status 'V' (Voided) is set by SST211 on the SSTLVD record.

---

## Section 20: Appendix A -- Dependency Availability

| Program / File | Library | Availability |
|---|---|---|
| SST210 | BIBASSRC/SCSRC | Available |
| SST207 | BIBASSRC/SCSRC | Available |
| SST211 | BIBASSRC/SCSRC | Available |
| SGM526 | BIBASSRC/SCSRC | Available |
| SGM527 | BIBASSRC/SCSRC | Available |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) |
| SSTLVDL2 | BIBASSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
