# Class Master Maintenance
## Business Rules Wiki

**Module:** Class Master Maintenance
**Primary Program:** SGM600CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This module is the central maintenance program for class records. A class is a scheduled instance of a course unit, taught by a specific teacher at a specific school on specific days and times. This is one of the largest and most complex programs in the system (3751 lines, created 11/06/2001, with over 23 years of amendments). It manages class headers, class schedule details (subjects), teacher assignments, student count management, postponement of classes to future months, and comprehensive audit logging.

| Program | Type | Purpose |
|---|---|---|
| SGM600CL | CL Controller | Auth; work file setup (WRKSST, WRKSCH); calls SGM600; submits batch jobs |
| SGM600 | RPG OPM | Main 3751-line maintenance program |
| SGM600FM | DDS DSPF | 614-line display file (multiple screens) |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | 7 | SGM600CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SGM600'). Work files WRKSST and WRKSCH are created with unique member names before the main program is called.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and Access Class Maintenance | P0 |
| US-002 | Search for and Select a Class | P0 |
| US-003 | Create a New Class Record | P0 |
| US-004 | Maintain an Existing Class Record | P0 |
| US-005 | Manage Class Schedule Details (Subjects) | P0 |
| US-006 | Assign or Change a Teacher | P0 |
| US-007 | Postpone a Class to a Future Month | P1 |
| US-008 | Delete a Class Record | P1 |
| US-009 | View Class Age and Capacity Limits | P2 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 (SCH, min level 1). Terminates if CANCOD != 'OK'.

### BR-002: Work File Isolation (MBRGET/ADDMBR)
Each session creates unique members for WRKSST and WRKSCH. Prevents concurrent user conflicts.

### BR-003: Class Status Controls Available Operations
*IN65 = ON: class is inactive (SCLSTS != 'A'). Inactive classes with enrolled students cannot be deleted.

### BR-004: Course Unit Fee Check
*IN64 = ON: course unit fee found. *IN74 = ON: course unit fee found (added 16/07/2008).

### BR-005: Teacher Payroll Date Must Be After Schedule Start
New class subject schedules must have a start year/month strictly after the teacher's payroll year/month. This prevents retroactive schedule creation that would affect payroll processing.

### BR-006: Maximum Class Size Validation
Maximum class size defaults from the course unit maximum. School heads and branch heads may override this to exceed the course unit maximum (amended 04/04/2006).

### BR-007: Postpone Is Only Available When Called from SGM600CL
*IN77 = ON: class was called by another program -- postpone function is disabled. *IN77 = OFF: direct call -- postpone is available. Additionally, postpone requires the class start date to be within the current year/month or later (amended 01/10/2002).

### BR-008: Class Schedule Changes Require Timing Clash Check
When changing a class subject schedule, the system checks for timing clashes with existing schedules (*IN71 = ON if clash detected).

### BR-009: Deleted Classes Are Logged
When a class is deleted, a log record is written (*IN83 = ON for deleted class log). Class schedule additions and changes are also logged.

### BR-010: Student Count Controls Record Accumulation
*IN66 = ON when accumulate student size > 0 OR class is inactive. This prevents certain changes when students are enrolled.

### BR-011: Operation Hours Validation
Added 29/10/2008: If an operation hours record is found (*IN86 = ON), additional validation applies to class day and schedule.

### BR-012: Schedule End Date Restriction
Added 03/09/2004: When *IN82 = ON, modification of the schedule end date is not permitted.

### BR-013: Schedule Day and Start Date Restriction
Added 16/07/2008: When *IN85 = ON, modification of the schedule day and start date is not permitted.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SGM600CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[Terminate]
    C -- Yes --> E[MBRGET - unique member]
    E --> F[ADDMBR WRKSST + WRKSCH + OVRDBFs]
    F --> G[Call SGM600 INNBR STRNUM CLNUM MTDFLG KEY1]
    G --> H{KEY1}
    H -- KA --> I[DLTOVR + ZAPMBR all work files + Terminate]
    H -- KG --> J[Allocate WRKMPY, WRKPAY, WRKDBT work files]
    J --> K[SBMJOB batch processing job via MENU16/job queue 9325]
    K --> L[ZAPMBR all work files]
    L --> E
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Indicator Reference

| Indicator | Meaning |
|---|---|
| *IN61 | Add new class master |
| *IN62 | Maintain class details |
| *IN63 | Maintain class master header |
| *IN64 | Course unit fee found |
| *IN65 | Inactive class (SCLSTS != 'A') |
| *IN66 | Accumulated student size > 0 OR inactive |
| *IN67 | Class subject file record added |
| *IN68 | Teacher teaching school record found |
| *IN69 | Teacher teaching course record found |
| *IN71 | Class subject timing clash |
| *IN75 | Class postponed to future month |
| *IN77 | Called by another program (postpone disabled) |
| *IN78 | Student record locked |
| *IN79 | Student class exists with new start date |
| *IN82 | Schedule end date modification blocked |
| *IN83 | Log for deleted class |
| *IN85 | Schedule day and start date modification blocked |
| *IN86 | Operation hour record found |

---

## Section 7: Data Entities

| Entity | File | Access |
|---|---|---|
| Class Master | SGMCLS | Full CRUD |
| Class Subject Schedule | SGMCCU | Read/Write |
| Course Unit | SGMCCT | Read |
| Course Unit Fee | SGMCUF | Read |
| Course Unit Additional Info | SGMCCA | Read |
| Teacher Master | STCMST | Read |
| Student Work File | WRKSST | Multi-member work file |
| Schedule Work File | WRKSCH | Multi-member work file |
| Screen Header Control | MENUCTL | Read |
| System Options | OPTIONS | Read |

---

## Section 8: External Interfaces

| Program / File | Availability |
|---|---|
| SGM580 | Not found in BIBASSRC |
| MENU16 | Available (CTLSRC) |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | Not confirmed in BIBASSRC |
| DATE10 / DAT507 / DAT508 | Not found in BIBASSRC |
| DEV500 | Available (CTLSRC) |
| SBMPGM | Available (CTLSRC) |

---

## Section 9: Modification History (selected)

| Date | Author | Change |
|---|---|---|
| 11/06/2001 | TAYLH | Program created |
| 05/09/2002 | TAYLH | Postpone disabled when called by other programs |
| 15/10/2002 | TAYLH | Teacher max teaching level check added |
| 04/04/2006 | TAYLH | Allow school/branch head to exceed course unit max size |
| 17/10/2006 | TAYLH | Cannot delete inactive class with students; log deleted class |
| 10/09/2007 | TAYLH | New subject schedule start YM must be > teacher payroll YM; log schedule changes |
| 29/10/2008 | TAYLH | Operation hour record check added |

---

## Section 10: Known Gaps

| Gap | Risk |
|---|---|
| SGM600 is 3751 lines | Full rule enumeration requires complete source analysis |
| Complex indicator logic (20+ indicators) | High risk of undocumented edge cases |
| Multiple work files | Orphan risk if job terminates abnormally |
| Batch job submission path not fully traced | Backend processing logic in separate CL not fully analysed |
