# Student Leave Application Enquiry
## Complete Functional Specification

**Module:** Student Leave Application Enquiry
**Primary Program:** SST206
**Menu Area:** Music School Administration
**Document Version:** 1.0
**Generated:** December 2026

---

## Section 1: Document Purpose

This document provides the complete functional specification for the Student Leave Application Enquiry module (SST206). It is part of the Student Leave Application family (SST205-SST216).

---

## Section 2: Module Overview

| Attribute | Value |
|---|---|
| Primary Program | SST206 (RPG OPM, direct call, no CLP) |
| Module Type | Read-only enquiry |
| Authentication | None (no SGM580). User identity from MENUPRF |
| Created | 05/01/2026 by Janice Tay |
| AS/400 Library | BIBASSRC / SCSRC |

---

## Section 3: Business Context

SST206 is a read-only enquiry companion to SST205 (entry) and the approval chain (SST208-SST216). It allows school staff or management to review submitted leave applications by date range, optionally filtered by leave type and day code.

---

## Section 4: System Architecture

```mermaid
graph TD
    A[Menu or Caller] --> B[SST206 RPG direct]
    B --> C[MENUPRF User Profile]
    B --> D[SCHUALL1 School-User Allocation]
    B --> E[TBLSTR Store Reference]
    B --> F[SSTLVDL1 Student Leave Detail - Read]
    B --> G[SSTMSX Student Master Index]
    B --> H[SGM526 School Search]
    B --> I[SGM527 School Authority]
    B --> J[DATE10 DAT507 Date Utilities]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 5: Program Components

| Program | Type | Role |
|---|---|---|
| SST206 | RPG OPM | Main leave enquiry program |
| SGM526 | RPG | School search popup (Cmd02) |
| SGM527 | RPG | School authority check |
| DATE10 | Utility | System date (Available, CTLSRC) |
| DAT507 | Utility | Date format conversion (Available, CTLSRC) |
| TBLF04 | Utility | Day code validation (Available, MMSRC) |
| TBLF03 | Utility | Table popup for leave type / day code selection (Available, MMSRC) |

---

## Section 6: Parameters

No CLP -- called directly. No formal input parameters.

---

## Section 7: Process Flow

```mermaid
flowchart TD
    A[SST206 invoked directly] --> B[Resolve user# from MENUPRF, school# from SCHUALL1]
    B --> C[Get system date DATE10 and DAT507]
    C --> D[Set defaults: leave type MC, dates current month]
    D --> E[Display SCR01 filter screen]
    E --> F{User action}
    F -- KA Exit --> G[End]
    F -- KB Search School SGM526 --> H[Verify authority SGM527]
    H --> E
    F -- Enter filter and Enter --> I[Validate school, dates SGM525, day code TBLF04]
    I --> J[Load subfile SSTLVDL1 by school and date range]
    J --> K[Display subfile]
    K --> L{Roll or KA}
    L -- Roll --> K
    L -- KA --> G
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 8: Business Rules

For full narrative see [`SST206-Business-Rules-Wiki.md`](SST206-Business-Rules-Wiki.md).

| Rule ID | Summary |
|---|---|
| BR-001 | User identity from MENUPRF + SCHUALL1 |
| BR-002 | School 150 = all-schools view |
| BR-003 | School search via SGM526 (Cmd02) |
| BR-004 | School authority check via SGM527 |
| BR-005 | Leave type defaults to MC |
| BR-006 | Date defaults to current month |
| BR-007 | Subfile from SSTLVDL1, filtered by school, date, day, leave type |
| BR-008 | Day code validated via TBLF04 SZDAYC table |
| BR-009 | Date range validation (format, sequence) |
| BR-010 | Read-only enquiry |

---

## Section 9: User Stories

For full user story details see [`SST206-User-Stories.md`](SST206-User-Stories.md).

| Story ID | Title | Priority |
|---|---|---|
| US-001 | View Student Leave Applications by Date Range | P0 |
| US-002 | Filter by Leave Type and Day Code | P1 |
| US-003 | Change School Selection | P2 |

---

## Section 10: Screen Descriptions

| Screen | Purpose |
|---|---|
| SCR01 | Filter screen: school, date from/to, leave type, day code |
| SCR02 | Subfile of leave applications matching filter criteria |
| SCR03 | Header write for subfile |

---

## Section 11: Data Entities

| Entity | Source File | Access | Purpose |
|---|---|---|---|
| Student Leave Detail L1 | SSTLVDL1 | Read | Filtered leave records |
| Student Master Index | SSTMSX | Read | Student name lookup |
| Store Reference | TBLSTR | Read | School name |
| School-User Allocation | SCHUALL1 | Read | User school |
| User Profile | MENUPRF | Read | User ID |
| Screen Control | MENUCTL | Read | Screen header |

---

## Section 12: Validation Rules

| Field | Rule |
|---|---|
| School Number | Required; must exist in TBLSTR; user must have authority (SGM527) |
| Date From | Required; DDMMYYYY format |
| Date To | Required; DDMMYYYY format; >= Date From |
| Day Code | Optional; validated against SZDAYC table if entered |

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
| Authentication Program | None (no CLP, no SGM580) |
| User Identity | MENUPRF (system job user) |
| School Authority | SGM527 |

---

## Section 15: External Dependencies

| Dependency | Program / File | Availability | Notes |
|---|---|---|---|
| School Search | SGM526 | Available | Cmd02 |
| School Authority | SGM527 | Available | Post-school-entry check |
| Date Utilities | DATE10 / DAT507 | Available (CTLSRC) | Date retrieval and conversion |
| Day Code Check | TBLF04 | Available (MMSRC) | SZDAYC table validation |
| Table Popup | TBLF03 | Available (MMSRC) | Leave type / day code selection |
| Student Leave Detail | SSTLVDL1 | Available | Primary data source |

---

## Section 16: Modification History

| Date | Author | Change |
|---|---|---|
| 05/01/2026 | Janice Tay | Program created |

---

## Section 17: Known Gaps

| Gap | Risk |
|---|---|
| Full RPG source not fully analysed | Display column details not fully documented |

---

## Section 18: Related Modules (Student Leave Application Family)

| Module | Program | Relationship |
|---|---|---|
| Student Leave Application Entry | SST205 | Creates the leave records viewed here |
| Approve Student Leave Application | SST208 | Approves records (status W) |
| Void Student Leave Application | SST210 | Voids records (status W) |
| Update Student Relief Details | SST212 | Updates relief details (status A) |
| SH Authorise Payment Req/Confirm | SST214 | School head authorises (status U) |
| Merge Student Relief Pay To AdjPay | SST216 | Merges to payroll batch (status S) |

---

## Section 19: Assumptions

- SSTLVDL1 is a logical file over SSTLVD keyed by school number and leave date.
- All leave statuses are displayed (enquiry shows all, not filtered by status).

---

## Section 20: Appendix A -- Dependency Availability

| Program / File | Library | Availability |
|---|---|---|
| SST206 | BIBASSRC/SCSRC | Available |
| SGM526 | BIBASSRC/SCSRC | Available |
| SGM527 | BIBASSRC/SCSRC | Available |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) |
| SSTLVDL1 | BIBASSRC | Available |
| SSTMSX | BIBASSRC | Available |
| TBLSTR | BIBASSRC | Available |
| SCHUALL1 | BIBASSRC | Available |
| MENUPRF | BIBASSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
