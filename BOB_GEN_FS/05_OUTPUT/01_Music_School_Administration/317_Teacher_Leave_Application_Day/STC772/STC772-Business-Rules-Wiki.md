# Teacher Leave Application By Day
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This Business Rules Wiki describes the business behaviour of the **Teacher
Leave Application By Day** module (primary program **STC772**, controller
**STC772CL**) in the Yamaha Music (Asia) Music School Administration System on
the AS/400 (IBM i).

The module is a self-contained, single-screen-flow program: the user enters the
teacher, the day-based leave type and the leave period; the system validates
the entry against the leave rules, displays the list of class days affected by
the leave, and -- on acceptance -- writes the leave application, its affected
class-day detail records, and the update to the teacher's leave entitlement.

This document is written in business language. Command-key references (Cmd 01,
Cmd 02, ...) refer to the function-key labels shown on the screen. Where a
behaviour cannot be proven from the staged source code, it is stated as
"Unable to determine from source code."

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

Teacher leave in the Music School Administration System is managed by a family
of modules:

- **Teacher Leave Application (Hourly)** (STC705) -- leave measured in hours.
- **Teacher Leave Application By Day** (STC772) -- leave measured in days. This
  is the module documented here.
- **Teacher No Pay Leave Entry** (STC746) -- unpaid leave.
- **Add Exceptional Class To Leave Batch** (STC743).
- **Void Teacher Leave Application** (STC741).

Unlike the hourly flow (which is a chain of five programs), STC772 performs the
whole entry, validation, class-impact calculation and acceptance in one RPG
program. The controller STC772CL only authorises the user and creates the
per-session working files.

On acceptance the module:

1. writes one leave application record (status approved),
2. writes one detail record per affected class day,
3. updates the teacher's leave entitlement (used up and balance reduced).

The affected class days are computed from the teacher's class schedule: every
scheduled class day that falls inside the leave period and on the teacher's
teaching day of the week becomes a detail row, subject to holiday and
student-enrolment rules (see Section 4).

## 2. How to Access This Module

- The module is launched from the school menu under the module control record
  (MENUCTL). The controller STC772CL is invoked for the signed-on user's school.
- Access is restricted to users authorised for the "SCH" (school) user group at
  minimum level 1 via the shared authority program SGM580. If the user is not
  authorised, the program ends without displaying any screen.
- The entry screen title is "Teacher Leave Application By Day".

## 3. User Stories

Full stories with acceptance criteria are in `STC772-User-Stories.md`.

| ID | Title |
|---|---|
| US-001 | Access the module as an authorised school user |
| US-002 | Enter the teacher, leave type and leave period |
| US-003 | Use the search aids for leave type, teacher, entitlement and leave history |
| US-004 | Be told immediately when the entry breaks a leave rule |
| US-005 | See the class days affected before accepting |
| US-006 | Inspect a selected class before deciding |
| US-007 | Accept the application and have the records written |
| US-008 | Apply another leave immediately after acceptance |

## 4. Business Rules

### BR-001: Access is restricted to authorised school users
The controller checks the signed-on user against the school user authority
table (group "SCH", minimum level 1) via SGM580, passing the program name
"STC772". If the returned cancellation code is not "OK", the program ends
immediately.
Source: STC772CL.CLP lines 17-20.

### BR-002: Only day-based leave types may be applied through this module
The selected leave type must be measured in days (unit of measure "D" in the
leave type master). A leave type measured in hours is rejected with "Leave type
must be by DAY." Hourly leave is entered through the separate hourly module.
Source: STC772.RPG lines 268-272 (SLVUOM check against 'D').

### BR-003: The leave type must be entered, exist, and be active
A blank leave type is rejected with "Leave type must be entered." A leave type
not found in the leave type master, or one whose status is not active, is
rejected with "Leave type is not valid."
Source: STC772.RPG lines 250-275.

### BR-004: The teacher must exist and still be active
A blank teacher number is rejected ("Teacher# cannot be BLANK."), a teacher
number not in the teacher master is rejected ("Teacher Record not exist,
please check."), and a teacher whose quit date is on or before the current
date is rejected ("Teacher is no longer ACTIVE.").
Source: STC772.RPG lines 279-300.

### BR-005: The leave period dates must be complete and valid
The start date must not be blank, the end date must not be blank, both must be
valid dates (format and calendar), and the start date must be on or before the
end date. Violations raise "Start date must not be BLANK.", "End date must not
be BLANK.", "Date format is INVALD, please check." or "Leave Start Date must
be <= End Date."
Source: STC772.RPG lines 327-401 (SGM525 format check, DAT506 calendar check).

### BR-006: The leave cannot end later than the system's latest allowed date
The latest allowed leave end date is today plus the number of days held in the
system option "DayForward" (OPTIONS item 8306, control quantity). An end date
beyond this limit is rejected with "Latest until date must be <= dd/mm/yy."
where the date is filled in with the computed latest date. This rule was added
08 Aug 2006.
Source: STC772.RPG lines 127-182 (latest-date computation) and lines 404-415.

### BR-007: The leave type must be approved for this teacher by HR
The teacher and leave type must have an HR-approved monthly leave record
(STCMLH); if none exists, "Leave type for this teacher does not exist." is
shown (added 28 Jul 2025-era change 250728). The leave period must fall inside
an active ('A') approved monthly record; if no approved period covers the
leave, "Start/End Date not in leave Entitlement valid period." is shown.
Source: STC772.RPG lines 418-451.

### BR-008: The entitlement period must cover the leave and the balance must be positive
The teacher must have a leave entitlement record (STCETL) whose start and end
year/month cover the leave's start and end months. The available balance is
computed as balance plus adjustment minus pending. If no entitlement record
covers the period, "Start/End Date not in leave Entitlement valid period." is
shown; if the available balance is zero or less, "Teacher has no more BALANCE
leave to apply." is shown.
Source: STC772.RPG lines 453-479.

### BR-009: No overlapping existing leave application is allowed
The teacher must not already have a non-voided leave application whose period
overlaps the requested period. Overlap means the requested start or end falls
inside an existing period, or the requested period fully contains an existing
one (containment check added 01 Jan 2015). A violation is rejected with
"Leave Application record EXISTS, please check."
Source: STC772.RPG lines 483-507.

### BR-010: The number of days applied cannot exceed the available balance
The number of calendar days in the leave period (start to end, both inclusive)
is computed, and if it exceeds the available entitlement balance the entry is
rejected with "Total no. of days apply > leave balance." (added 04 Oct 2023-era
change 231004).
Source: STC772.RPG lines 551-567.

### BR-011: On acceptance the application is written as approved
The application number is the next number after the highest existing
application (with a retry if another job inserts the same number first). The
application record is written with status approved ('A'), the number of days
applied, the entitlement unit of measure, the creation stamp and the entering
user number; the approval and cancellation stamps are left empty for the later
approval process.
Source: STC772.RPG lines 627-660.

### BR-012: Affected class days are computed from the teacher's class schedule
For each class the teacher is scheduled to teach, the module takes the class's
teaching day of the week and lists every day of the leave period that falls on
that weekday (the leave-period calendar is built day by day from the school
calendar INVCAL). Classes that end before the leave starts, or that start after
the whole leave period, are ignored.
Source: STC772.RPG subroutine CRTTML lines 1409-1438 and subroutine LDSFLE
lines 746-962.

### BR-013: Public and school holidays are included only in defined cases
If an affected day is a public ('P') or school ('C') holiday in the holiday
master, it is included in the application only when (a) the day's deduct-from-pay
flag AND its pay-reliever flag are both 'Y' (per the flags resolved in BR-014),
or (b) the leave type is 'LA' (LOA/Annual leave), which always includes
holidays. Otherwise the holiday day is skipped. An older amendment that
forced relief pay to 'N' for such holiday rows is commented out (code tags
161117 / 08120); holiday rows are written with the flags as resolved.
Source: STC772.RPG lines 905-935 (holiday branch, code tags 08120, 161117, 23104).

### BR-014: Pay treatment per day comes from overrides, else the leave type, else defaults
For each affected day the deduct-from-teacher-pay flag and the pay-reliever
flag are taken from the day-specific override record (STCMLD, keyed on teacher
+ leave type + leave year-month) when one exists. When no override exists, the
program chains the leave type master (STCLVT) -- currently as an existence
check only -- and then sets BOTH flags to 'Y' (deduct yes, pay-reliever yes);
the leave type master's own flag fields are no longer used (amendment code tag
02120).
Source: STC772.RPG lines 885-904 (flags, code tag 02120).

### BR-015: Days with no enrolled students are excluded
For each affected day the module counts the students whose enrolment period in
the class covers that date (an open-ended enrolment end is treated as far
future). If no student is enrolled on the day, the day is excluded from the
application and from the detail records.
Source: STC772.RPG subroutine RTRSTD lines 1158-1191; exclusions at lines 941-943
and 1060-1062.

### BR-016: One detail record is written per affected class day
Each detail record carries the application number and sequence, the teacher,
the class, the course, the branch, the lesson date, the weekday, the class
start/end times, the class hours (end minus start, in decimal hours), the
number of students, the deduct and relief-pay flags, and the lesson count for
the course (default 4, or the lesson count held on the course attribute record
when one exists). A detail day whose flags are both "no deduction and no
relief pay" is written with status 'P' (no update required); all others are
written with status 'A'. The deduction-transaction creation that previously ran
here is commented out (07 Oct 2004-era change 041007).
Source: STC772.RPG subroutine CRTREL lines 1026-1154.

### BR-017: Acceptance updates the teacher's leave entitlement
On acceptance, the entitlement record used for the check is updated: used-up
increases by the number of days applied, balance decreases by the same amount,
and the last-updated date, time and user number are stamped.
Source: STC772.RPG lines 662-676.

### BR-018: Search aids pre-fill the entry
Cmd 02 opens the common leave type search (option '88'). Cmd 03 opens the
common teacher search. Cmd 04 opens the common teacher entitlement search
(STC770) which, when a record is found, pre-fills both the teacher number and
the leave type. Cmd 05 opens the common teacher leave enquiry (STC730) for the
current user and teacher.
Source: STC772.RPG lines 210-247 (Cmd 02/03/04) and lines 304-310 (Cmd 05).

### BR-019: Selected class rows can be inspected
On the class listing screen, marking a row 'L' calls the class detail program
(SGM601) for that class, and marking it 'S' calls the class student listing
program (SST605); the mark is cleared after the call.
Source: STC772.RPG lines 594-623.

### BR-020: A private working file set is created for the session
The controller generates one unique member (MBRGET) and adds it to the working
calendar file WRKTML (with logical WRKTMLL1) and to the working class record
file WRKREG (with logicals WRKREGL1 and WRKREGL5), overriding all five files
to that member. The working data is deleted (ZAPMBR) and the overrides removed
(DLTOVR) when the program returns.
Source: STC772CL.CLP lines 26-48.

### BR-021: After acceptance the program re-initialises for a new application
Following a successful acceptance, control returns to the initialisation tag
which resets all working fields and returns to the entry screen, so a user can
apply another leave in the same session.
Source: STC772.RPG line 677 (GOTO INIT) and subroutine INTDAT lines 697-726.

### BR-022: The screen always shows the current system date and time
On entry the screen date (century-inclusive DDMMYYYY) is obtained from DAT508
and the clock time from the system; both are displayed in the screen header.
Source: STC772.RPG lines 101-104; STC772FM.DSPF.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User opens module from school menu] --> B{SGM580 school authority OK}
    B -- Not authorised --> Z1[Program ends without a screen]
    B -- Authorised --> C[Create session working files WRKTML and WRKREG]
    C --> D[Entry screen: teacher, leave type, start and end date]
    D --> E{User command}
    E -- Cmd 01 Return --> Z2[Delete working files and end]
    E -- Cmd 02 Search leave type --> D
    E -- Cmd 03 Search teacher --> D
    E -- Cmd 04 Search entitlement --> D
    E -- Cmd 05 Leave enquiry --> D
    E -- Cmd 07 Accept --> F{Leave type by day and active, teacher active, dates valid}
    F -- No --> H[Show validation error] --> D
    F -- Yes --> G{HR approved period and entitlement cover the leave, balance positive}
    G -- No --> H
    G -- Yes --> I{Overlapping existing application, or days exceed balance}
    I -- Yes --> H
    I -- No --> J[Build leave-period calendar and affected class day list]
    J --> K[Class listing screen: affected class days]
    K --> L{User command}
    L -- Cmd 01 Return --> D
    L -- Mark row L or S --> M[Show class detail or class students] --> K
    L -- Cmd 07 Accept All --> N[Write application record as approved]
    N --> O[Write one detail record per affected class day]
    O --> P[Update entitlement: used up and balance]
    P --> Q[Re-initialise for a new application] --> D
```

## 6. Validation Rules

All validations run on every refresh of the entry screen; the first failing
rule is displayed in the red error line.

| # | Condition | Message shown |
|---|---|---|
| 1 | Leave type blank | Leave type must be entered. |
| 2 | Leave type not in master, or not active | Leave type is not valid. |
| 3 | Leave type unit of measure not days | Leave type must be by DAY. |
| 4 | Teacher number blank | Teacher# cannot be BLANK. |
| 5 | Teacher not in teacher master | Teacher Record not exist, please check. |
| 6 | Teacher quit date on or before today | Teacher is no longer ACTIVE. |
| 7 | Start date blank | Start date must not be BLANK. |
| 8 | Date not a valid date (format or calendar) | Date format is INVALD, please check. |
| 9 | End date blank | End date must not be BLANK. |
| 10 | Start date after end date | Leave Start Date must be <= End Date. |
| 11 | End date later than latest allowed date | Latest until date must be <= dd/mm/yy. |
| 12 | No HR-approved leave type for the teacher | Leave type for this teacher does not exist. |
| 13 | No approved/entitlement period covering the leave | Start/End Date not in leave Entitlement valid period. |
| 14 | No balance left | Teacher has no more BALANCE leave to apply. |
| 15 | Overlapping non-void application exists | Leave Application record EXISTS, please check. |
| 16 | Days applied exceed available balance | Total no. of days apply > leave balance. |

## 7. Data Entities

Business names; the AS/400 physical file is shown in parentheses.

| Business entity | Physical file | Used in this module for |
|---|---|---|
| Teacher Master | STCMST | Verify teacher exists and has not quit; name |
| Leave Type Master | STCLVT | Verify type exists/active/day-unit; description; pay flags |
| Monthly Leave Approval | STCMLH | HR-approved monthly periods per teacher and type |
| Teacher Leave Entitlement | STCETL | Entitlement period, balance check, acceptance update |
| Leave Date Pay Flag | STCMLD | Per-day deduct / relief-pay overrides |
| Leave Application | STCAPL | Next application number; write the application; overlap check |
| Leave Application Index | STCAPLL1 | Scan the teacher's existing applications |
| Leave Application Detail | STCREL | Write one row per affected class day |
| Class Master | SGMCLS | Class existence, class dates, class end date, lesson peak |
| Class Schedule | SGMCLJ (logicals SGMCLJL1/L2) | Teacher's scheduled classes, weekday, times |
| Course Unit | SGMCCU | Course name, branch, class dates |
| Course Attribute | SGMCCA | Lesson count per course (default 4) |
| Class Holiday | SGMCLD (logical SGMCLDL1) | Public / school holiday dates |
| Student Enrolment Period | SSTMTML2 | Count students enrolled on a date |
| School Calendar | INVCAL | Weekday of each day in the leave period |
| System Option | OPTIONS | "DayForward" latest-allowed-date offset (item 8306) |
| User Preference | MENUPRF | Numeric user number for the leave enquiry |
| Menu Control | MENUCTL | Module control record |
| Working Leave Calendar | WRKTML (+ WRKTMLL1) | Session calendar of the leave period |
| Working Class Record | WRKREG (+ WRKREGL1/L5) | Session list of affected class days |

Note: the physical DDS for STCMLH, STCMLD, STCETL, STCAPL, STCREL and the
working files is not staged for this module; fields are described from program
usage. SGMCLS, SGMCLJ, SGMCCU, SGMCCA, SGMCLD, SSTMTML2, INVCAL, OPTIONS,
MENUPRF, MENUCTL and STCLVT have staged DDS.

## 8. External Interfaces

### Programs Called by This Module

| Program | Called from | Purpose |
|---|---|---|
| SGM580 | STC772CL | School user authority check (group SCH, level 1) |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | STC772CL | Working-file member management |
| DAT508 | STC772 | Century-inclusive system date |
| DAT507 | STC772 | Date format conversion |
| DAT506 | STC772 | Calendar-date validity check |
| DAT505 | STC772 | Date conversion with century |
| DAT512 | STC772 | Century-inclusive date build |
| DATCHG | STC772 | Date format change |
| DATE02 | STC772 | Day-difference computation |
| GETDAT | STC772 | Current date without century |
| STC841 | STC772 (Cmd 02) | Common leave type search (option '88') |
| STC501 | STC772 (Cmd 03) | Common teacher search |
| STC770 | STC772 (Cmd 04) | Common teacher entitlement search |
| STC730 | STC772 (Cmd 05) | Common teacher leave enquiry |
| SST508 | STC772 (RTRNAM) | Teacher full name |
| SGM525 | STC772 | Date format check (DDMMYYYY) |
| SGM601 | STC772 (subfile 'L') | Class detail |
| SST605 | STC772 (subfile 'S') | Class student listing |

### Database Files Used

| File | Access in this module |
|---|---|
| MENUCTL | Read (chain) |
| MENUPRF | Read (chain) |
| OPTIONS | Read (chain, item 8306) |
| STCMST | Read (chain) |
| STCLVT | Read (chain) |
| STCMLH | Read (chain/setll/read) |
| STCETL | Read (setll/read); **updated on acceptance** |
| STCMLD | Read (chain) |
| STCAPL | Read (setgt/readp for next number, chain); **written on acceptance** |
| STCAPLL1 | Read (setll/read) |
| STCREL | **Written on acceptance** |
| SGMCLS | Read (chain) |
| SGMCLJL2 / SGMCLJL1 | Read (setll/read; chain) |
| SGMCCU | Read (chain) |
| SGMCCA | Read (chain) |
| SGMCLDL1 (over SGMCLD) | Read (setgt/readp) |
| SSTMTML2 | Read (setll/read) |
| INVCAL | Read (chain) |
| WRKTML / WRKTMLL1 | Session member: written (calendar), read |
| WRKREG / WRKREGL1 / WRKREGL5 | Session member: written (class days), read |

## 9. Security and Authorization

- Authorisation program: **SGM580**, called from STC772CL before any screen is
  displayed.
- Parameters: user group 'SCH', signed-on user, minimum level 1, school number
  (returned), user level (returned), program name 'STC772' (as declared in the
  CLP), cancellation code (returned), branch number (returned), special level
  (returned).
- If the returned cancellation code is not 'OK', the CLP jumps to END and the
  program terminates silently.
- The entering user's numeric number (from the user preference file, zero when
  the user has no preference record) is stored on the application and
  entitlement update as the acting user.
- No additional checks exist in the RPG; IBM i object authority applies.

## 10. Error Messages

The error message table declares 20 messages; 18 are defined.

| # | Message | Triggered by |
|---|---|---|
| 01 | Teacher Record not exist, please check. | Teacher not in teacher master |
| 02 | Teacher is no longer ACTIVE. | Teacher quit date on or before today |
| 03 | Teacher# cannot be BLANK. | Teacher number blank |
| 04 | Teacher Leave Entitlement Record not exist, please check. | Defined but not used |
| 05 | Start date must not be BLANK. | Start date blank |
| 06 | Date format is INVALD, please check. | Invalid date format or calendar date |
| 07 | End date must not be BLANK. | End date blank |
| 08 | Leave entitlement set up file not found/not in valid period. | Defined but not used |
| 09 | Start/End Date not in leave Entitlement valid period. | No approved monthly or entitlement period covers the leave |
| 10 | Leave Application record EXISTS, please check. | Overlapping non-void application |
| 11 | Teacher has no more BALANCE leave to apply. | Available balance zero or less |
| 12 | Leave type for this teacher does not exist. | No HR-approved record for teacher + type |
| 13 | Total no. of days apply > leave balance. | Days applied exceed available balance |
| 14 | Latest until date must be <= dd/mm/yy. | End date beyond latest allowed date |
| 15 | Leave Start Date must be <= End Date. | Start after end |
| 16 | Leave type must be entered. | Leave type blank |
| 17 | Leave type is not valid. | Leave type missing or not active |
| 18 | Leave type must be by DAY. | Leave type unit of measure not 'D' |

## 11. Known Gaps and Business Risks

- **Downstream behaviour of the approval process is not documented here.**
  Applications are written with status approved ('A'); the separate approval /
  cancellation workflow (stamps SAPADT/SAPASM/SAPCCM/SAPCCD/SAPCCT left empty)
  is owned by other modules whose source is not staged in this batch.
- **STC841 and SST605 are Not found in staging.** The leave type search and the
  class student listing are external programs whose internal behaviour cannot
  be documented from source; only their call interface is known.
- **SST508 staged copy is a placeholder stub.** Its behaviour (returns the
  teacher's full name in the fourth parameter) is inferred from identical calls
  in other staged programs.
- **STC770 and STC730 are staged in sibling module folders** and were treated
  only as interfaces here (entitlement search and leave enquiry).
- **Deduction transaction creation removed.** The subroutine that created
  deduction transactions (STCREX) and the commission lookup (GETFEE) is fully
  commented out (041007/231004), along with the related file specifications
  (*TCREL output, *TCREX, *GMCUF, *TCTFE, *TCCOM). Whether deduction is now
  performed by another module is unable to determine from source code.
- **Messages 04 and 08** are defined but never raised by the current code.
- **Entitlement used-up vs balance update.** Acceptance increases used-up and
  decreases balance directly (pending is only read, for the available-balance
  computation). The interaction with the pending field maintained by the
  hourly/no-pay flows is not visible from this module's source.
- **Physical DDS not staged** for STCMLH, STCMLD, STCETL, STCAPL, STCREL,
  WRKTML, WRKREG and their logicals; field lists are from program usage.

## 12. Considerations for Modernisation

- The single 1,487-line fixed-format RPG program is a strong candidate for
  splitting into a validation service, an impact-calculation service and a
  persistence service (or a modern ILE program with clear subroutines and no
  GOTO-based dispatch).
- The day-by-day holiday/flag loop (calendar x schedule x holiday x enrolment)
  would translate to a set-based SQL query, improving performance and
  maintainability.
- The member-based working files (MBRGET/ADDMBR/OVRDBF/ZAPMBR) could be
  replaced by temporary tables.
- The application-number allocation via SETGT *HIVAL + READP + RETRY is a
  concurrency pattern that a database sequence would replace.
- The O-spec error message table and the many commented-out legacy blocks
  (CRTREX/GETFEE, old command numbers, old 'ML' holiday rule) should be cleaned
  up during any rewrite.
