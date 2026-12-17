# Approve Student Leave Application
## Complete Functional Specification

**Module:** Approve Student Leave Application
**Primary Program:** SST208
**Menu Area:** Music School Administration
**Document Version:** 1.0
**Generated:** December 2026

---

## Section 1: Document Purpose

Complete functional specification for the Approve Student Leave Application module (SST208). Part of the Student Leave Application family (SST205-SST216).

---

## Section 2: Module Overview

| Attribute | Value |
|---|---|
| Primary Program | SST208 (RPG OPM, direct call, no CLP) |
| Module Type | Transactional -- approves leave applications |
| Authentication | None (no SGM580). User identity from MENUPRF. School authority via SGM527 |
| Created | 06/01/2026 by Janice Tay |
| AS/400 Library | BIBASSRC / SCSRC |

---

## Section 3: Business Context

SST208 is the second step in the leave approval workflow. After a leave application is entered (SST205) with status 'W', a staff member reviews and approves it here. The approval action is delegated to SST209, which updates the SSTLVD record to status 'A' (Approved). Approved records then proceed to relief detail update (SST212).

---

## Section 4: System Architecture

```mermaid
graph TD
    A[Menu or Caller] --> B[SST208 RPG direct]
    B --> C[MENUPRF User Profile]
    B --> D[SCHUALL1 School-User Allocation]
    B --> E[TBLSTR Store Reference]
    B --> F[SSTLVDL2 Student Leave Detail - Read]
    B --> G[SSTMSX Student Master Index]
    B --> H[SGM526 School Search]
    B --> I[SGM527 School Authority]
    B --> J[SST207 Leave Enquiry]
    B --> K[SST209 Approval Execution]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 5: Program Components

| Program | Type | Role |
|---|---|---|
| SST208 | RPG OPM | Main approval list screen |
| SST207 | RPG | Leave detail enquiry (option 'I') |
| SST209 | RPG | Performs approval status update on SSTLVD (option 'A') |
| SGM526 | RPG | School search (Cmd02) |
| SGM527 | RPG | School authority check |
| DATE10 / DAT507 | Utility | Date retrieval and conversion (Available, CTLSRC) |
| TBLF03 / TBLF04 | Utility | Table lookup (Available, MMSRC) |

---

## Section 6: Parameters

No CLP -- called directly. No formal input parameters.

---

## Section 7: Process Flow

```mermaid
flowchart TD
    A[SST208 invoked directly] --> B[Resolve user# and school# MENUPRF SCHUALL1]
    B --> C[Get system date DATE10 and DAT507]
    C --> D[Set defaults, auto-populate Date From from first W record]
    D --> E[Display SCR01 filter screen]
    E --> F{User action}
    F -- KA Exit --> G[End]
    F -- KB Search School SGM526 --> H[Check authority SGM527]
    H --> E
    F -- Enter filter --> I[Validate school, dates, day code]
    I --> J[Load subfile SSTLVDL2 status W]
    J --> K[Display subfile SCRN2]
    K --> L{User selects}
    L -- I Enquiry --> M[Call SST207]
    M --> K
    L -- A Approve --> N[Call SST209]
    N --> O[Reload subfile]
    O --> K
    L -- KA Exit --> G
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 8: Business Rules

For full narrative see [`SST208-Business-Rules-Wiki.md`](SST208-Business-Rules-Wiki.md).

| Rule ID | Summary |
|---|---|
| BR-001 | User identity from MENUPRF + SCHUALL1 |
| BR-002 | School authority check via SGM527 |
| BR-003 | Filter by school, date range, leave type, day code |
| BR-004 | Only status 'W' records displayed (SSTLVDL2) |
| BR-005 | Option 'I' calls SST207 (enquiry) |
| BR-006 | Option 'A' calls SST209 (approval, sets status to 'A') |
| BR-007 | Date range mandatory and validated |
| BR-008 | Date From auto-populated from earliest 'W' record if zero |

---

## Section 9: User Stories

For full user story details see [`SST208-User-Stories.md`](SST208-User-Stories.md).

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Approve Waiting Leave Applications | P0 |
| US-002 | Review Leave Detail Before Approving | P1 |

---

## Section 10: Screen Descriptions

| Screen | Purpose |
|---|---|
| SCR01 | Filter screen: school, date range, leave type, day code |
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

Same as SST210: school (required, authority check), date from/to (required, DDMMYYYY), day code (optional, SZDAYC).

---

## Section 13: Error Handling

ERR 01-09: same set as SST210 (school, date, day code validations).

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
| SST209 | Approval execution | Available |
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
| SST209 source not analysed | Exact fields updated in SSTLVD on approval not documented |

---

## Section 18: Related Modules

| Module | Program | Relationship |
|---|---|---|
| Student Leave Application Entry | SST205 | Creates the records approved here |
| Void Student Leave Application | SST210 | Alternative -- void instead of approve |
| Update Student Relief Details | SST212 | Next step after approval |

---

## Section 19: Assumptions

- SSTLVDL2 is keyed by status + school + leave date.
- Status 'A' (Approved) is set by SST209 on the SSTLVD record.

---

## Section 20: Appendix A -- Dependency Availability

| Program / File | Library | Availability |
|---|---|---|
| SST208 | BIBASSRC/SCSRC | Available |
| SST207 | BIBASSRC/SCSRC | Available |
| SST209 | BIBASSRC/SCSRC | Available |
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
