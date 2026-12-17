# Student Leave Application Entry
## Complete Functional Specification

**Module:** Student Leave Application Entry
**Primary Program:** SST205
**Menu Area:** Music School Administration
**Document Version:** 1.0
**Generated:** December 2026

---

## Section 1: Document Purpose

This document provides the complete functional specification for the Student Leave Application Entry module (SST205). It is part of the Student Leave Application family (SST205-SST216), all created December 2025 to January 2026.

---

## Section 2: Module Overview

| Attribute | Value |
|---|---|
| Primary Program | SST205 (RPG OPM, direct call, no CLP) |
| Module Type | Data entry -- creates student medical leave application records |
| Authentication | None (no SGM580). User identity from MENUPRF |
| Created | 24/12/2025 by Janice Tay |
| Last Amended | 02/02/2026 by TAYLH |
| AS/400 Library | BIBASSRC / SCSRC |

---

## Section 3: Business Context

This module is part of a family of seven programs forming the complete student medical leave workflow, all created December 2025 to January 2026. SST205 handles the entry phase -- a staff member records a student's absence (typically a medical certificate) against a specific class and lesson date. The created record (status 'W') then flows through approval (SST208), relief update (SST212), school head authorisation (SST214), and finally merge to payroll adjustment batch (SST216).

---

## Section 4: System Architecture

```mermaid
graph TD
    A[Menu or Caller] --> B[SST205 RPG direct]
    B --> C[MENUPRF User Profile]
    B --> D[SCHUALL1 School-User Allocation]
    B --> E[SSTMST Student Master]
    B --> F[SSTMTML4 Student Enrollment]
    B --> G[INVCAL Calendar]
    B --> H[SGMCLJ Class Schedule]
    B --> I[SSTLVD Student Leave Detail - Write]
    B --> J[SSTLVDL1 SSTLVDL4 Leave Read]
    B --> K[OPTIONS Back-date limit]
    B --> L[SST501 Student Search]
    B --> M[SGM601 Class Info]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 5: Program Components

| Program | Type | Role |
|---|---|---|
| SST205 | RPG OPM | Main leave application entry program |
| SST501 | RPG | Student search popup (Cmd02) |
| SGM601 | RPG | Class information display (option 'L' on subfile) |
| SGM525 | Utility | Date format validation |
| DAT506 | Utility | Date year range validation (Available, CTLSRC) |
| DAT507 | Utility | Date format conversion (Available, CTLSRC) |
| DAT508 | Utility | Date with century (Available, CTLSRC) |
| DATE05 | Utility | Date arithmetic for back-date window (Available, CTLSRC) |
| DAT512 | Utility | Date century conversion (Available, CTLSRC) |
| DATCHG | Utility | Date format change (Available, CTLSRC) |
| DATE02 | Utility | Date subtraction (Available, CTLSRC) |
| TBLF04 | Utility | Table lookup (Available, MMSRC) |

---

## Section 6: Parameters

No CLP -- called directly. No formal input parameters. User identity resolved internally from MENUPRF.

---

## Section 7: Process Flow

```mermaid
flowchart TD
    A[SST205 invoked directly] --> B[Resolve user# from MENUPRF, school# from SCHUALL1]
    B --> C[Get system date DAT508 and DAT507]
    C --> D[Get back-date limit from OPTIONS key 8318]
    D --> E[Set leave type default to MC from STCLVT]
    E --> F[Display SCR01]
    F --> G{User action}
    G -- KA Exit --> Z[End]
    G -- KB Search Student SST501 --> F
    G -- Enter student# and leave date --> H[Validate student SSTMST]
    H --> I[Validate leave date format SGM525 DAT506]
    I --> J[Convert date DAT507 to YYYYMMDD]
    J --> K[Determine lesson day from INVCAL, validate TBLF04 SZDAYC]
    K --> L[Check back-date duplicate SSTLVDL4]
    L --> M[Check active enrollment SSTMTML4]
    M --> N[Check leave date not in future]
    N --> O[Display class list subfile SCR02]
    O --> P{User selection}
    P -- L view class --> Q[SGM601 class details]
    P -- X select class --> R[Check no prior leave SSTLVDL1]
    R --> S[WRTLVD write leave record status W to SSTLVD]
    S --> Z
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 8: Business Rules

For full narrative see [`SST205-Business-Rules-Wiki.md`](SST205-Business-Rules-Wiki.md).

| Rule ID | Summary |
|---|---|
| BR-001 | User identity from MENUPRF + SCHUALL1 |
| BR-002 | Leave type defaults to 'MC' |
| BR-003 | Back-date limit from OPTIONS key 8318 (added 02/02/2026) |
| BR-004 | Student must exist in SSTMST and be active in SSTMTML4 |
| BR-005 | Leave date in DDMMYYYY format, valid year, not future |
| BR-006 | Leave date must match lesson day (added 30/01/2026) |
| BR-007 | No duplicate leave within back-date window (added 02/02/2026) |
| BR-008 | Student must have active enrollment on leave date |
| BR-009 | Class schedule matched to leave date day |
| BR-010 | New leave written with status 'W', auto-incremented application number |
| BR-011 | SGM601 called for class information display |
| BR-012 | Class hours computed by CMPHR subroutine |

---

## Section 9: User Stories

For full user story details see [`SST205-User-Stories.md`](SST205-User-Stories.md).

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Enter a Student Medical Leave Application | P0 |
| US-002 | Search for a Student | P1 |
| US-003 | Select the Class for the Leave Application | P2 |
| US-004 | Back-Date Limit Enforcement | P3 |

---

## Section 10: Screen Descriptions

| Screen | Purpose |
|---|---|
| SCR01 | Student and leave date input screen |
| SCR02 | Subfile of active class enrollments for the student; options L (view) and X (select) |
| SCR03 | Subfile record (class row) in SCR02 |
| SCR04 | Header for subfile SCRN3 |

---

## Section 11: Data Entities

| Entity | Source File | Access | Purpose |
|---|---|---|---|
| Student Leave Detail | SSTLVD | Write | New leave application record |
| Student Leave L1 | SSTLVDL1 | Read | Duplicate check per class/date |
| Student Leave L4 | SSTLVDL4 | Read | Duplicate check within back-date window |
| Student Enrollment L4 | SSTMTML4 | Read | Active enrollment validation |
| Student Master | SSTMST | Read | Student validation |
| Student Master Index | SSTMSX | Read | Student name lookup |
| Class Master | SGMCLS | Read | Class detail resolution |
| Class Schedule | SGMCLJ | Read | Lesson day and time matching |
| Course Unit | SGMCCU / SGMCCA | Read | Course description and lesson count |
| Calendar | INVCAL | Read | Leave date to day code mapping |
| Leave Type | STCLVT | Read | Leave type description |
| Options | OPTIONS | Read | Back-date limit (key 8318) |
| Screen Control | MENUCTL | Read | Screen header |
| User Profile | MENUPRF | Read | User ID |
| School-User Allocation | SCHUALL1 | Read | User school number |

---

## Section 12: Validation Rules

| Field | Rule |
|---|---|
| Student Number | Required; must exist in Student Master |
| Leave Date | Required; DDMMYYYY format; valid year; not greater than system date |
| Leave Date vs Lesson Day | Must match a lesson day for the class (from INVCAL and SGMCLJ) |
| Duplicate Leave | No existing active leave within back-date window |
| Enrollment | Student must be active in class on leave date |
| Class Selection | No prior non-voided leave record for student/date/class |

---

## Section 13: Error Handling

| Error | Message |
|---|---|
| ERR 01 | Please enter student number. |
| ERR 02 | Student number is not valid. |
| ERR 03 | Leave Application Date must be entered. |
| ERR 04 | Date format is INVALID, please check. |
| ERR 05 | Leave application date must be >= 1/1/2026. (commented out in source) |
| ERR 06 | Leave application date cannot > system date. |
| ERR 07 | Leave application record for the student exist. |
| ERR 08 | Student not active in leave application date. |
| ERR 09 | Student not allow to applied new leave for this date. |

---

## Section 14: Security

| Aspect | Detail |
|---|---|
| Authentication Program | None (no CLP, no SGM580) |
| User Identity | Resolved from MENUPRF (system job user) |
| School Number | Resolved from SCHUALL1 via user number |

---

## Section 15: External Dependencies

| Dependency | Program / File | Availability | Notes |
|---|---|---|---|
| Student Search | SST501 | Available | Called by Cmd02 |
| Class Information | SGM601 | Available | Called by option L |
| Date Utilities | DAT506/DAT507/DAT508/DATE05/DAT512/DATCHG/DATE02 | Available (CTLSRC) | Date validation and conversion |
| Date Format Check | SGM525 | Available | DDMMYYYY validation |
| Table Lookup | TBLF04 | Available (MMSRC) | Day code validation |
| Student Leave Detail | SSTLVD | Available | Written on completion |
| Calendar | INVCAL | Available | Leave date to lesson day mapping |
| Options | OPTIONS | Available | Back-date limit configuration |

---

## Section 16: Modification History

| Date | Author | Change |
|---|---|---|
| 24/12/2025 | Janice Tay | Program created |
| 30/01/2026 | TAYLH | Check leave application day same as lesson day |
| 02/02/2026 | TAYLH | Check number of days allowed for new MC (back-date limit) |

---

## Section 17: Known Gaps

| Gap | Risk |
|---|---|
| Full RPG source not fully analysed beyond line 650 | Some detail subroutines may have additional logic |

---

## Section 18: Related Modules (Student Leave Application Family)

| Module | Program | Relationship |
|---|---|---|
| Student Leave Application Enquiry | SST206 | View leave records by date range |
| Void Student Leave Application | SST210 | Void a leave record (status W) |
| Approve Student Leave Application | SST208 | Approve leave records (status W -> A) |
| Update Student Relief Details | SST212 | Update relief teacher and payment details |
| SH Authorise Payment Req/Confirm | SST214 | School head authorises payment request |
| Merge Student Relief Pay To AdjPay | SST216 | Merge approved relief to payroll adjustment batch |

---

## Section 19: Assumptions

- SCHUALL1 is keyed by user number and default school flag 'Y'.
- SSTLVD application numbers are sequential; READP from *HIVAL retrieves the last record.
- Status values: 'W' = Waiting, 'A' = Approved, 'U' = Updated, 'S' = SH Authorised, 'P' = Processed, 'V' = Voided.

---

## Section 20: Appendix A -- Dependency Availability

| Program / File | Library | Availability |
|---|---|---|
| SST205 | BIBASSRC/SCSRC | Available |
| SST501 | BIBASSRC/SCSRC | Available |
| SGM601 | BIBASSRC/SCSRC | Available |
| SGM525 | BIBASSRC/SCSRC | Available |
| DAT506 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DATE05 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT512 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DATCHG | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DATE02 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) |
| SSTLVD | BIBASSRC | Available |
| INVCAL | BIBASSRC | Available |
| OPTIONS | BIBASSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
