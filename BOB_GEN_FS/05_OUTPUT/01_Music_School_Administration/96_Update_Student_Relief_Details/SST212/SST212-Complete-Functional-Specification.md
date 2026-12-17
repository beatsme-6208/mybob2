# Update Student Relief Details
## Complete Functional Specification

**Module:** Update Student Relief Details
**Primary Program:** SST212
**Menu Area:** Music School Administration
**Document Version:** 1.0
**Generated:** December 2026

---

## Section 1: Document Purpose

Complete functional specification for the Update Student Relief Details module (SST212). Part of the Student Leave Application family (SST205-SST216).

---

## Section 2: Module Overview

| Attribute | Value |
|---|---|
| Primary Program | SST212 (RPG OPM, direct call, no CLP) |
| Module Type | Transactional -- updates relief details on approved leave records |
| Authentication | None (no SGM580). User identity from MENUPRF. School authority via SGM527 |
| Created | 08/01/2026 by Janice Tay |
| AS/400 Library | BIBASSRC / SCSRC |

---

## Section 3: Business Context

SST212 is the third step in the leave workflow. After leave is approved (SST208/SST209, status 'A'), staff enter the relief teacher and payment details. The update sets status to 'U' (Updated). Updated records proceed to school head authorisation (SST214).

---

## Section 4: System Architecture

```mermaid
graph TD
    A[Menu or Caller] --> B[SST212 RPG direct]
    B --> C[MENUPRF User Profile]
    B --> D[SCHUALL1 School-User Allocation]
    B --> E[TBLSTR Store Reference]
    B --> F[SSTLVDL1 Student Leave Detail - Read]
    B --> G[SSTMSX Student Master Index]
    B --> H[SGM526 School Search]
    B --> I[SGM527 School Authority]
    B --> J[SST207 Leave Enquiry]
    B --> K[SST213 Relief Update Execution]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 5: Program Components

| Program | Type | Role |
|---|---|---|
| SST212 | RPG OPM | Main relief update list screen |
| SST207 | RPG | Leave detail enquiry (option 'I') |
| SST213 | RPG | Performs relief detail update on SSTLVD (option 'U') |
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
    A[SST212 invoked directly] --> B[Resolve user# and school# MENUPRF SCHUALL1]
    B --> C[Get system date DATE10 and DAT507]
    C --> D[Auto-populate Date From from first A or U record if zero]
    D --> E[Display SCR01 filter screen]
    E --> F{User action}
    F -- KA Exit --> G[End]
    F -- KB Search School SGM526 --> H[Check authority SGM527]
    H --> E
    F -- Enter filter --> I[Validate school, dates, day code]
    I --> J[Load subfile SSTLVDL1 status A and U]
    J --> K[Display subfile SCRN2]
    K --> L{User selects}
    L -- I Enquiry --> M[Call SST207]
    M --> K
    L -- U Update --> N[Call SST213 app#]
    N --> O[Reload subfile]
    O --> K
    L -- KA Exit --> G
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 8: Business Rules

For full narrative see [`SST212-Business-Rules-Wiki.md`](SST212-Business-Rules-Wiki.md).

| Rule ID | Summary |
|---|---|
| BR-001 | User identity from MENUPRF + SCHUALL1 |
| BR-002 | School authority check via SGM527 |
| BR-003 | Filter by school, date range, leave type, day code |
| BR-004 | Records with status 'A' (Approved) and 'U' (Updated) shown |
| BR-005 | Date From auto-populated from first 'A' or 'U' record if zero |
| BR-006 | Option 'I' calls SST207 (enquiry) |
| BR-007 | Option 'U' calls SST213 (relief update, sets status to 'U') |
| BR-008 | Date range mandatory and validated |

---

## Section 9: User Stories

For full user story details see [`SST212-User-Stories.md`](SST212-User-Stories.md).

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Update Relief Details on Approved Leave Applications | P0 |
| US-002 | Review Leave Record Before Updating | P1 |

---

## Section 10: Screen Descriptions

| Screen | Purpose |
|---|---|
| SCR01 | Filter screen: school, date range, leave type, day code |
| SCRN2 | Subfile of leave records with status 'A' and 'U' |
| SCRN3 | Header for subfile |

---

## Section 11: Data Entities

| Entity | Source File | Access | Purpose |
|---|---|---|---|
| Student Leave Detail L1 | SSTLVDL1 | Read | Approved/Updated records |
| Student Master Index | SSTMSX | Read | Student name |
| Store Reference | TBLSTR | Read | School name |
| School-User Allocation | SCHUALL1 | Read | User school |
| User Profile | MENUPRF | Read | User ID |
| Screen Control | MENUCTL | Read | Screen header |

---

## Section 12: Validation Rules

Same as SST208/SST210 (school, date range, day code, ERR 01-09).

---

## Section 13: Error Handling

ERR 01-09: same set as SST208/SST210.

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
| SST213 | Relief detail update | Available |
| SGM526 | School search | Available |
| SGM527 | School authority | Available |
| DATE10 / DAT507 | Date utilities | Available (CTLSRC) |
| TBLF03 / TBLF04 | Table lookup | Available (MMSRC) |
| SSTLVDL1 | Student Leave Detail L1 | Available |

---

## Section 16: Modification History

| Date | Author | Change |
|---|---|---|
| 08/01/2026 | Janice Tay | Program created |

---

## Section 17: Known Gaps

| Gap | Risk |
|---|---|
| SST213 source not analysed | Exact fields updated in SSTLVD not documented |

---

## Section 18: Related Modules

| Module | Program | Relationship |
|---|---|---|
| Approve Student Leave Application | SST208 | Previous step (creates Approved records) |
| SH Authorise Payment Req/Confirm | SST214 | Next step (school head authorises Updated records) |

---

## Section 19: Assumptions

- SSTLVDL1 is keyed by school number and leave date.
- Status 'U' (Updated) is set by SST213 on the SSTLVD record.

---

## Section 20: Appendix A -- Dependency Availability

| Program / File | Library | Availability |
|---|---|---|
| SST212 | BIBASSRC/SCSRC | Available |
| SST207 | BIBASSRC/SCSRC | Available |
| SST213 | BIBASSRC/SCSRC | Available |
| SGM526 | BIBASSRC/SCSRC | Available |
| SGM527 | BIBASSRC/SCSRC | Available |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) |
| SSTLVDL1 | BIBASSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
