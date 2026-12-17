# Student Leave Application Entry
## Business Rules Wiki

**Module:** Student Leave Application Entry
**Primary Program:** SST205
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This module allows school staff to enter a new student medical leave (MC) application. It is part of the Student Leave Application family (SST205-SST216), all created December 2025 to January 2026. No CLP wrapper -- called directly. The program displays the student's active class list in a subfile, allows selection of the class for which leave is being applied, validates the leave date, and writes a new leave application record (status 'W' = Waiting) to the Student Leave Detail file.

**Note:** This is part of a family of 7 related programs: SST205, SST206, SST208, SST210, SST212, SST214, SST216. All created Dec 2025 -- Jan 2026 by TAYLH (Janice Tay). No CLPs -- direct RPG calls.

| Program | Type | Purpose |
|---|---|---|
| SST205 | RPG OPM | Main leave application entry program |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST205 (direct call, no CLP) |

No SGM580 authentication. User identity resolved from MENUPRF. User school number resolved from MENUPRF -> SCHUALL1.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Enter Student Leave Application | P0 |
| US-002 | Search and Select Student | P1 |
| US-003 | Select Class for Leave Application | P2 |

---

## Section 4: Business Rules

### BR-001: User Identity from MENUPRF
User ID from system job data. User school number resolved by chaining MENUPRF then SCHUALL1.

### BR-002: Leave Type Defaults to MC
Leave type (WLLVTY) defaults to 'MC' (Medical Certificate) on startup.

### BR-003: Back-Date Limit from OPTIONS (option 8318)
Maximum number of days allowed to back-date a new leave application is read from OPTIONS (key 8318, field CTLQNV). Added amendment 02/02/2026.

### BR-004: Student Must Be Valid and Active
Student number validated against SSTMST. If not found, error. Student must be active in an enrolled class (SSTMTML4) on the leave date. Error if not active.

### BR-005: Leave Date Must Be Valid
- Leave application date must be entered.
- Date must be in valid DDMMYYYY format (checked by SGM525).
- Date must be in valid year range (checked by DAT506).
- Date must not be greater than system date.

### BR-006: Leave Application Date Must Match Lesson Day
Amendment 30/01/2026 (TAYLH): leave application day must be the same as a lesson day. The lesson day is derived from INVCAL (calendar file) for the leave date. The day code is then validated against TBLF04 table 'SZDAYC'.

### BR-007: No Duplicate Leave Applications
Amendment 02/02/2026 (TAYLH): checks SSTLVDL4 for existing non-voided leave records within the back-date window. If a leave record already exists for the student within the allowed period, error 09.

### BR-008: Student Must Be Active in Enrolled Class
SSTMTML4 (student class movement logical L4) is scanned. The leave date must fall within an active class enrollment period. Error 08 if no active enrollment found.

### BR-009: Class Schedule Matching
Class schedule (SGMCLJ) is scanned to find a schedule record where the class day matches the leave day. If found, teacher number, class hours, and time are populated into the new leave record.

### BR-010: New Leave Record Written with Status 'W'
WRTLVD subroutine: application number auto-incremented from last SSTLVD record. All leave detail fields written including leave type, student, school, class, course unit, lesson day, leave date, teacher, start/end time, computed hours, and remarks. Status set to 'W' (Waiting). Approver and reviewer fields initialised to zero.

### BR-011: SGM601 Called for Class Information Display
If user selects option 'L' on a class row, SGM601 is called to display class details.

### BR-012: Class Hours Computed by CMPHR
CMPHR subroutine computes class hours from start/end time (in HHMM format) as (end - start) / 60.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST205 called directly] --> B[Resolve user# from MENUPRF and SCHUALL1]
    B --> C[Get system date DAT508 and DAT507]
    C --> D[Get back-date limit from OPTIONS key 8318]
    D --> E[Display SCR01 student input screen]
    E --> F{User action}
    F -- KA Exit --> G[End]
    F -- KB Search Student --> H[Call SST501]
    F -- Enter student# --> I[Validate student in SSTMST]
    I --> J[Validate leave date format and range]
    J --> K[Chk lesson day from INVCAL, validate TBLF04]
    K --> L[Chk duplicate leave SSTLVDL4]
    L --> M[Check active enrollment SSTMTML4]
    M --> N[Display class schedule subfile SCR02]
    N --> O{User selects X on class row}
    O -- L view class --> P[Call SGM601 class info]
    O -- X select class --> Q[Validate no prior leave SSTLVDL1]
    Q --> R[WRTLVD write leave record status W]
    R --> G
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

| Field | Rule |
|---|---|
| Student Number | Must be entered; must exist in Student Master |
| Leave Date | Required; DDMMYYYY format; valid year; not greater than system date |
| Leave Date vs Lesson Day | Must match a lesson day (amendment 30/01/2026) |
| Duplicate Check | No existing non-voided leave within back-date window (amendment 02/02/2026) |
| Active Enrollment | Student must be enrolled and active on the leave date |
| Class Selection | Option X -- must have no prior non-voided leave record (error 07) |

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | Direct call; user identity from MENUPRF |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Student Leave Detail | SSTLVD | Write (new record) | Application number |
| Student Leave Detail L1 | SSTLVDL1 | Read | Student + leave date + class key |
| Student Leave Detail L4 | SSTLVDL4 | Read | Student (dup check) |
| Student Class Movement L4 | SSTMTML4 | Read | Student (enrollment check) |
| Student Master | SSTMST | Read | Student number |
| Student Master Index | SSTMSX | Read | Student number |
| Class Master | SGMCLS | Read | Class number |
| Class Schedule | SGMCLJ | Read | Class number |
| Course Unit | SGMCCU | Read | Course unit number |
| Course Unit Additional | SGMCCA | Read | Course unit number |
| Calendar | INVCAL | Read | Date (century + YMD) |
| Leave Type Table | STCLVT | Read | Leave type code |
| Options | OPTIONS | Read | Option 8318 (back-date limit) |
| Screen Control | MENUCTL | Read | Record 1 |
| User Profile | MENUPRF | Read | User ID |
| School-User Allocation | SCHUALL1 | Read | User number |

---

## Section 9: Error Messages

| Error | Message |
|---|---|
| ERR 01 | Please enter student number. |
| ERR 02 | Student number is not valid. |
| ERR 03 | Leave Application Date must be entered. |
| ERR 04 | Date format is INVALID, please check. |
| ERR 05 | Leave application date must be >= 1/1/2026. (commented out) |
| ERR 06 | Leave application date cannot > system date. |
| ERR 07 | Leave application record for the student exist. |
| ERR 08 | Student not active in leave application date. |
| ERR 09 | Student not allow to applied new leave for this date. |

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SST501 | Student search popup | Available |
| SGM525 | Date format validation | Available |
| DAT506 | Date year range validation | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| DAT508 | Date with century | Available (CTLSRC) |
| DATE05 | Date arithmetic (back-date calc) | Available (CTLSRC) |
| DAT512 | Date century conversion | Available (CTLSRC) |
| DATCHG | Date format change | Available (CTLSRC) |
| DATE02 | Date subtraction | Available (CTLSRC) |
| TBLF04 | Table lookup by code | Available (MMSRC) |
| SGM601 | Class information enquiry | Available |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| Full RPG source not fully analysed | Some validation sub-routines may have additional logic |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
