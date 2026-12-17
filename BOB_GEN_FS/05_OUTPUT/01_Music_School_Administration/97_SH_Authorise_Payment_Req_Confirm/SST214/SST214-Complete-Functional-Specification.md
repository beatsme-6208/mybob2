# SH Authorise Payment Req/Confirm
## Complete Functional Specification

**Module:** SH Authorise Payment Req/Confirm
**Primary Program:** SST214
**Menu Area:** Music School Administration
**Document Version:** 1.0
**Generated:** December 2026

---

## Section 1: Document Purpose

Complete functional specification for the SH Authorise Payment Req/Confirm module (SST214). Part of the Student Leave Application family (SST205-SST216).

---

## Section 2: Module Overview

| Attribute | Value |
|---|---|
| Primary Program | SST214 (RPG OPM, direct call, no CLP) |
| Module Type | Transactional -- school head authorises relief payment requests |
| Authentication | None (no SGM580). User identity from MENUPRF. School authority via SGM527 |
| Created | 12/01/2026 by Janice Tay |
| Last Amended | 15/09/2026 by TAYLH (changed status label; added relief pay='N' -> status 'P' logic) |
| AS/400 Library | BIBASSRC / SCSRC |

---

## Section 3: Business Context

SST214 is the fourth step in the leave workflow. After relief details are updated (SST212/SST213, status 'U'), the School Head reviews and authorises each record. If the relief pay flag is 'Y', the record is set to 'S' (SH Authorised) and can proceed to payroll merge (SST216). If the relief pay flag is 'N', the record is set to 'P' (Processed, no payment) and exits the payment flow.

---

## Section 4: System Architecture

```mermaid
graph TD
    A[Menu or Caller] --> B[SST214 RPG direct]
    B --> C[MENUPRF User Profile]
    B --> D[SCHUALL1 School-User Allocation]
    B --> E[TBLSTR Store Reference]
    B --> F[SSTLVDL2 Student Leave Detail - Read]
    B --> G[SSTMSX Student Master Index]
    B --> H[SGM526 School Search]
    B --> I[SGM527 School Authority]
    B --> J[SST207 Leave Enquiry]
    B --> K[SST215 Authorisation Execution]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 5: Program Components

| Program | Type | Role |
|---|---|---|
| SST214 | RPG OPM | Main SH authorisation list screen |
| SST207 | RPG | Leave detail enquiry (option 'I') |
| SST215 | RPG | Performs SH authorisation on SSTLVD (option 'S') |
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
    A[SST214 invoked directly] --> B[Resolve user# and school# MENUPRF SCHUALL1]
    B --> C[Get system date DATE10 and DAT507]
    C --> D[Auto-populate Date From from first U record if zero]
    D --> E[Display SCR01 filter screen]
    E --> F{User action}
    F -- KA Exit --> G[End]
    F -- KB Search School SGM526 --> H[Check authority SGM527]
    H --> E
    F -- Enter filter --> I[Validate school, dates, day code]
    I --> J[Load subfile SSTLVDL2 status U]
    J --> K[Display subfile SCRN2]
    K --> L{User selects}
    L -- I Enquiry --> M[Call SST207]
    M --> K
    L -- S Authorise --> N[Call SST215 app# - sets status S or P]
    N --> O[Reload subfile]
    O --> K
    L -- KA Exit --> G
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 8: Business Rules

For full narrative see [`SST214-Business-Rules-Wiki.md`](SST214-Business-Rules-Wiki.md).

| Rule ID | Summary |
|---|---|
| BR-001 | User identity from MENUPRF + SCHUALL1 |
| BR-002 | School authority check via SGM527 |
| BR-003 | Filter by school, date range, leave type, day code |
| BR-004 | Only status 'U' records displayed (SSTLVDL2) |
| BR-005 | Date From auto-populated from first 'U' record if zero |
| BR-006 | Option 'I' calls SST207 (enquiry) |
| BR-007 | Option 'S' calls SST215 (authorise) |
| BR-008 | Amendment 15/09/2026: relief pay='N' -> status 'P'; otherwise -> status 'S' |
| BR-009 | Date range mandatory and validated |

---

## Section 9: User Stories

For full user story details see [`SST214-User-Stories.md`](SST214-User-Stories.md).

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Authorise Relief Payment Request | P0 |
| US-002 | Review Leave Record Before Authorising | P1 |

---

## Section 10: Screen Descriptions

| Screen | Purpose |
|---|---|
| SCR01 | Filter screen: school, date range, leave type, day code |
| SCRN2 | Subfile of leave records with status 'U' |
| SCRN3 | Header for subfile |

---

## Section 11: Data Entities

| Entity | Source File | Access | Purpose |
|---|---|---|---|
| Student Leave Detail L2 | SSTLVDL2 | Read | Updated records for authorisation |
| Student Master Index | SSTMSX | Read | Student name |
| Store Reference | TBLSTR | Read | School name |
| School-User Allocation | SCHUALL1 | Read | User school |
| User Profile | MENUPRF | Read | User ID |
| Screen Control | MENUCTL | Read | Screen header |

---

## Section 12: Validation Rules

Same as other family members (ERR 01-09).

---

## Section 13: Error Handling

ERR 01-09: same set as SST208/SST210/SST212.

---

## Section 14: Security

| Aspect | Detail |
|---|---|
| Authentication | None (no CLP, no SGM580) |
| User Identity | MENUPRF |
| School Authority | SGM527 |
| Role | Intended for School Head; no programmatic role check in SST214 |

---

## Section 15: External Dependencies

| Dependency | Program / File | Availability |
|---|---|---|
| SST207 | Leave detail enquiry | Available |
| SST215 | SH authorisation execution | Available |
| SGM526 | School search | Available |
| SGM527 | School authority | Available |
| DATE10 / DAT507 | Date utilities | Available (CTLSRC) |
| TBLF03 / TBLF04 | Table lookup | Available (MMSRC) |
| SSTLVDL2 | Student Leave Detail L2 | Available |

---

## Section 16: Modification History

| Date | Author | Change |
|---|---|---|
| 12/01/2026 | Janice Tay | Program created |
| 15/09/2026 | TAYLH | Changed status to 'SH Authorise For Payment Req/Confirm'; if relief pay='N', change status to 'P' |

---

## Section 17: Known Gaps

| Gap | Risk |
|---|---|
| SST215 source not analysed | Exact fields updated in SSTLVD on authorisation not documented |

---

## Section 18: Related Modules

| Module | Program | Relationship |
|---|---|---|
| Update Student Relief Details | SST212 | Previous step (Updated records) |
| Merge Student Relief Pay To AdjPay | SST216 | Next step (Authorised records merged to payroll) |

---

## Section 19: Assumptions

- SSTLVDL2 is keyed by status + school + leave date.
- Status 'S' (SH Authorised) or 'P' (Processed, no payment) is set by SST215.
- Status 'P' records exit the payment workflow; 'S' records proceed to SST216.

---

## Section 20: Appendix A -- Dependency Availability

| Program / File | Library | Availability |
|---|---|---|
| SST214 | BIBASSRC/SCSRC | Available |
| SST207 | BIBASSRC/SCSRC | Available |
| SST215 | BIBASSRC/SCSRC | Available |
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
