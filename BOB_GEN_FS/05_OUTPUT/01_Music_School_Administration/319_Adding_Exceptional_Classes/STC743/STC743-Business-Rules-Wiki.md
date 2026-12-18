# Add Exceptional Class To Leave Application
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This Business Rules Wiki describes the business behaviour of the **Add
Exceptional Class To Leave Application** module (primary program **STC743**,
controller **STC743CL**) in the Yamaha Music (Asia) Music School Administration
System on the AS/400 (IBM i).

The module lets an administrator extend an existing teacher leave application
by adding one extra ("exceptional") class to it. The user picks the leave
application, sees the teacher, the leave type/period and the teacher's
entitlement balances, then enters the class number to add. The program
validates that the class is taught by the teacher on leave, is not already in
the application, and is actually affected by the leave period, then hands off
to the add stage (STC744).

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
- **Teacher Leave Application By Day** (STC772) -- leave measured in days.
- **Teacher No Pay Leave Entry** (STC746) -- unpaid leave.
- **Add Exceptional Class To Leave Batch** (STC743). This is the module
  documented here.
- **Void Teacher Leave Application** (STC741).

The module is a two-step chain: STC743 (identify application + validate the
class to add) -> STC744 (perform the add; source not staged). The controller
STC743CL only authenticates the user and sequences the two calls; unlike the
leave-entry modules it uses NO session working files.

STC743 itself performs no file writes. It reads the leave application
(STCAPL), the teacher master (STCMST, with SST508 name assembly), the school
user master (SCHUSR), the leave type master (STCLVT), the entitlement master
(STCETL), the class and schedule files (SGMCLS, SGMCLJ), the school calendar
(INVCAL), the system options (OPTIONS) and the menu control (MENUCTL). The
application detail file STCREL is read through its logical STCRELL5 to
prevent duplicate adds.

## 2. How to Access This Module

- The module is launched from the school menu under the module control record
  (MENUCTL). The controller STC743CL is invoked for the signed-on user's
  school.
- Access is restricted to users authorised for the "SCH" (school) user group
  at minimum level 1 via the shared authority program SGM580, passing program
  name "STC743". If the user is not authorised, the program ends without
  displaying any screen.
- The screen title is "Add Exceptional Class To Leave Batch".

## 3. User Stories

Full stories with acceptance criteria are in `STC743-User-Stories.md`.

| ID | Title |
|---|---|
| US-001 | Access the module as an authorised school user |
| US-002 | Identify the leave application to extend |
| US-003 | Review the teacher's leave entitlement balances on screen |
| US-004 | Add an exceptional class taught by the teacher on leave |
| US-005 | View the application detail before adding |
| US-006 | Accept and hand the add over to the next stage |

## 4. Business Rules

### BR-001: Access is restricted to authorised school users
The controller checks the signed-on user against the school user authority
table (group "SCH", minimum level 1) via SGM580, passing the program name
"STC743". If the returned cancellation code is not "OK", the program ends
immediately.
Source: STC743CL.CLP lines 31-34.

### BR-002: The leave application must be identified and must exist
The user enters (or searches with Cmd 02 via STC720) the Leave Application
number. A blank number is rejected ("Leave Application# must not be BLANK.");
a number not found in the leave application file is rejected ("Leave
Application# is not exist, please check."). When the application is found, the
screen is populated with its teacher (name assembled via SST508 from the
teacher master), leave type and description (from the leave type master since
the 07098 amendment), leave period, remarks, and creation stamps (creator name
resolved from the school user master SCHUSR).
Source: STC743.RPG lines 165-168 (search), 173-255 and 348-421 (validation).

### BR-003: The application must not be voided or completed
An application with status 'V' (voided) is rejected ("Leave Application is
Voided, please check."). An application with status 'C' (completed) is
rejected ("ADD class is Not allowed for the LeaveApplication completed.") on
the first validation pass.
Source: STC743.RPG lines 240-249. Note: the 'C' check exists only on the
first pass; the second pass re-checks only 'V'. An older detail-status scan
(tied to STCREL statuses 'W'/'C'/'A') is commented out (12034).

### BR-004: The entitlement balance gate applies only to day-unit leave types
When the application's leave type is not 'LV' (no-pay) AND its day/hour flag
is 'D', the program looks up the teacher's entitlement record (STCETL) for the
entitlement period covering the derived leave year-month. If no period covers
it, the application is rejected ("Leave entitlement master for current period
not found."). The balance allowed to apply (balance + adjustment - pending)
must be at least 0.5 hours ("Teacher has less than 0.5 hrs.Not allow to
apply."). For 'LV' leave the balance check is skipped entirely (140714
amendment: "Skip check leave bal if leave type ='LV'").
Source: STC743.RPG lines 276-337.

### BR-005: The entitlement year-month is derived from the application end date
The entitlement period is located using a year-month derived from the
application's end date: if the end year is the current year, the current
year-month is used; otherwise, if the end month is July or later, the end
year-month is used; otherwise the end year combined with '07' is used (the
leave entitlement year runs July to June).
Source: STC743.RPG lines 278-293 (14074/07098).

### BR-006: The entitlement panel shows the teacher's leave position
The screen displays, for the covering entitlement period: Forward/Adj
(course-fee deduction + adjustment), Leave Entitled (entitlement amount),
Utilised (used up), Pending (pre-allocated), Leave Balance (Forward/Adj +
Entitled - Utilised) "As at" the period end year-month, and Bal Alw To Apply
(balance + adjustment - pending). These figures let the user know the hours
available to apply leave (140714 amendment).
Source: STC743.RPG lines 263-322; STC743FM.DSPF lines 85-126.

### BR-007: The application end date cannot pre-date the earliest backdate
The system option item 8303 ("DayBckWrd") defines how many days back the user
may backdate. If the application's end date is earlier than (today - DayBckWrd),
the entry is rejected with "Leave application date can not < dd/mm/yyyy." with
the earliest backdate date filled into the message.
Source: STC743.RPG lines 99-130 (option read + backdate computation),
423-436 (check, 14074).

### BR-008: The class to add must not already be in the application
The (application number + class number) pair is chained against the
application detail logical STCRELL5. If a detail row already exists, the add
is rejected ("Class already in the application batch, ADD not allowed.").
Source: STC743.RPG lines 469-474.

### BR-009: The class to add must be taught by the teacher on leave
The class must appear in the class schedule (SGMCLJ) with the teacher on
leave as the scheduled teacher (either the class master chain or a schedule
scan finds SCJTCH = the application's teacher). Otherwise the add is rejected
("Class specified is not taught by the TEACHER on leave.").
Source: STC743.RPG lines 476-497.

### BR-010: The class to add must be affected by the leave period
Subroutine CHKCLS counts affected class days: for each schedule row of the
class (rows with start = end date are skipped; rows entirely before or after
the leave are skipped), every day of the leave period that falls on the
schedule row's teaching day of the week (weekday from the school calendar
INVCAL) counts as one affected day. If the count is zero, the add is rejected
("ClassToAdd is not affected by TeacherLeaveApplication."). Note: unlike the
day-leave module, this check does NOT exclude holidays or days without
students.
Source: STC743.RPG lines 499-506, subroutine CHKCLS lines 519-558.

### BR-011: Cmd 07 hands the validated add to STC744
When all checks pass and Cmd 07 (Accept) is pressed, STC743 returns key 'KG'
to the controller, which calls STC744 with the user number, class number,
teacher number, application number, sequence number, year-month and a return
key. What STC744 writes is Unable to determine from source code (its source is
not staged). A follow-up call (*TC745, "To update total hours in STCAPL") and
the 'KA' return from STC744 are both commented out in the controller.
Source: STC743.RPG lines 508-513; STC743CL.CLP lines 40-51.

### BR-012: The legacy leave-type table lookup was removed
Since the 07098 amendment the leave description is read from the leave type
master (STCLVT, field SLVDSC); the older BLFLD table file and TBLF03/TBLF04
'TCLEVE' lookups are commented out.
Source: STC743.RPG lines 200-209, 379-387.

### BR-013: The module uses no session working files
Unlike the leave-entry modules, STC743CL creates no WRKTML/WRKREG members;
the controller authenticates, calls STC743, and on acceptance calls STC744,
then ends. All state travels in *PARMS buffers.
Source: STC743CL.CLP (whole file; no MBRGET/ADDMBR/OVRDBF statements).

### BR-014: Cmd 04 is declared but not handled
The display file defines CF04, but the program has no handler for it; pressing
it simply re-displays the screen. (There is no CF09 on this screen.)
Source: STC743FM.DSPF lines 15-19; STC743.RPG (no KD handler).

## 5. Process Flow

```mermaid
flowchart TD
    A[Menu: Add Exceptional Class To Leave Batch] --> B[STC743CL]
    B --> C{SGM580 auth OK}
    C -->|fail| Z[Exit silently]
    C -->|pass| D[STC743 screen SCRN1]
    D -->|Cmd01| Z
    D -->|Cmd02 search| D1[STC720 application search] --> D
    D -->|Cmd03 view detail| D2[STC742 detail view] --> D
    D -->|refresh| E{Validation chain}
    E -->|any failure| D
    E -->|pass, no Cmd07| D
    E -->|pass, Cmd07| F[KEY KG to controller]
    F --> G[STC744 add stage - not staged]
    G --> Z
```

Narrative: the controller authenticates the user; STC743 loads and validates
the leave application (existence, status, backdate limit, entitlement gate),
displays the application data and the entitlement panel, then validates the
class to add (not already present, taught by the teacher on leave, affected by
the leave period). Cmd 07 releases the add to STC744.

## 6. Validation Rules

| ID | Field or Condition | What is Checked | If it Fails |
|---|---|---|---|
| V-001 | Leave Application # | Not blank | ERR,01 highlight *IN21 |
| V-002 | Leave Application # | Exists in STCAPL | ERR,02 highlight *IN21 |
| V-003 | Application status | Not 'V' (voided) | ERR,04 highlight *IN21 |
| V-004 | Application status | Not 'C' (completed) -- first pass only | ERR,03 highlight *IN21 |
| V-005 | Application end date | >= today - OPTIONS 8303 DayBckWrd | ERR,12 with computed date, highlight *IN21 |
| V-006 | Entitlement (only when type <> 'LV' and flag 'D') | STCETL period covers derived year-month | ERR,10 highlight *IN21 |
| V-007 | Bal Alw To Apply (same condition) | >= 0.5 | ERR,11 highlight *IN21 |
| V-008 | Class # to add | Not blank | ERR,08 highlight *IN22 |
| V-009 | Class # to add | Not already a detail row (STCRELL5 on app# + class#) | ERR,07 highlight *IN22 |
| V-010 | Class # to add | Taught by the teacher on leave (SGMCLS/SGMCLJ) | ERR,06 highlight *IN22 |
| V-011 | Class # to add | At least one affected class day in the leave period (CHKCLS) | ERR,09 highlight *IN22 |

Checks run in this order on every refresh. Message 05 ("Pls check who is
accessing student before pressing Cmd 05.") is defined but never raised by the
staged code.

## 7. Data Entities

| Entity | Physical File | Access | Purpose |
|---|---|---|---|
| Leave application | STCAPL | Read (chain) | Application header: teacher, type, dates, status, remarks, stamps |
| Leave application detail | STCREL via STCRELL5 | Read (chain) | Duplicate-add prevention (app# + class#) |
| Leave entitlement | STCETL | Read (SETLL/READE) | Entitlement panel figures + balance gate |
| Teacher | STCMST | Read (chain) | Name parts for SST508 assembly |
| School user | SCHUSR | Read (chain) | Creator name from the application's creation stamp |
| Leave type | STCLVT | Read (chain) | Leave description |
| Class | SGMCLS | Read (chain) | Class existence |
| Class schedule | SGMCLJ | Read (SETLL/READE) | Teaching teacher, weekday, schedule window |
| School calendar | INVCAL | Read (chain) | Weekday of each leave-period day |
| System options | OPTIONS | Read (chain, item 8303) | DayBckWrd backdate limit |
| System control | MENUCTL | Read (chain) | Screen header text |
| BLFLD | (commented out) | -- | Legacy table file (07098) |

Definitions for STCAPL, STCREL/STCRELL5, STCETL are not staged; field usage
above is from program code only.

## 8. External Interfaces

| Program / File | Direction | Purpose | Availability |
|---|---|---|---|
| SGM580 | Called by controller | School User authentication | Available |
| STC720 | Called by STC743 (Cmd 02) | Search Teacher Leave Application Batch (fills MAPP#) | Not found |
| STC742 | Called by STC743 (Cmd 03) | View leave application detail (comment says "Teacher Medical Batch Detail") | Not found |
| STC744 | Called by controller after 'KG' | Performs the actual class add | Not found |
| *TC745 | Commented out in controller | "To update total hours in STCAPL" | Not called |
| SST508 | Called by STC743 | Name assembly from teacher name parts | Available (staged copy is a placeholder stub) |
| DAT505 / DAT507 / DAT508 / DATE05 / GETDAT | Called by STC743 | Date utilities (century, conversions, backdate computation) | Available (CTLSRC) |
| TBLF03 / TBLF04 | Commented out | Legacy 'TCLEVE' table lookup (removed 07098) | Not used |

## 9. Security and Authorization

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 in STC743CL, MINLVL=1, PRGNM='STC743' | Silent failure |
| Acting user | &INNBR from SGM580 passed to STC743 and STC744 | Downstream stamping Unable to determine from source code |
| Screen data | Only two editable fields: Leave Application # and Class To Add; everything else is output | Prevents tampering with application data at this stage |

## 10. Error Messages

The error table defines twelve messages (array ERR, 15 slots declared):

| ID | Message | Raised? |
|---|---|---|
| 01 | Leave Application# must not be BLANK. | Yes |
| 02 | Leave Application# is not exist, please check. | Yes |
| 03 | ADD class is Not allowed for the LeaveApplication completed. | Yes (first pass only) |
| 04 | Leave Application is Voided, please check. | Yes |
| 05 | Pls check who is accessing student before pressing Cmd 05. | No -- defined only |
| 06 | Class specified is not taught by the TEACHER on leave. | Yes |
| 07 | Class already in the application batch, ADD not allowed. | Yes |
| 08 | Class# cannot be BLANK. | Yes |
| 09 | ClassToAdd is not affected by TeacherLeaveApplication. | Yes |
| 10 | Leave entitlement master for current period not found. | Yes |
| 11 | Teacher has less than 0.5 hrs.Not allow to apply. | Yes |
| 12 | Leave application date can not < [dd/mm/yyyy]. | Yes (date slots filled with the earliest backdate) |

All messages display on screen row 20 in red (field ERROR). *IN21 highlights
the application number; *IN22 highlights the class-to-add field.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know |
|---|---|
| Add stage not staged | STC744 (the program that actually adds the class and writes detail rows) is not in the staged source. Everything after validation is Unable to determine from source code. |
| Search/detail popups not staged | STC720 (application search) and STC742 (detail view) are not staged; only their call signatures are known. |
| Status 'C' check asymmetric | The "completed" status check runs only on the first validation pass; the second pass re-checks only 'V'. Whether a 'C' application can slip through depends on control flow -- flagged for review. |
| Commented-out total-hours update | The controller's call to *TC745 ("To update total hours in STCAPL") and the STC744 'KA' return are commented out; the 140714 header note ("Add Seq#, for update only rec pending hrs") suggests pending-hours handling moved elsewhere. Unable to determine from source code. |
| No holiday/enrolment exclusions | The affected-day count (CHKCLS) does not exclude holidays or zero-student days, unlike the day-leave module (STC772). Business should confirm this is intended. |
| File definitions not staged | STCAPL, STCREL/STCRELL5, STCETL definitions are absent; layouts inferred from usage only. |
| MBRGET/ADDMBR/ZAPMBR discrepancy | Not applicable here (this module uses no working files), but the family-wide discrepancy between batch instructions section 6 ("Not found") and the staged `01_SOURCE_FILE\_SUBPROGRAMS\` copies (README marks them CTLSRC) is flagged for review in the sibling modules' documents. |

## 12. Considerations for Modernisation

1. **Source the missing stages** (STC744, STC720, STC742) before any
   re-implementation -- the add itself and both popups are outside the staged
   source.
2. **Unify the duplicated validation**: the application validation runs twice
   per refresh (first pass for display + status, second pass for the backdate
   check), with the 'C' status check present in only one copy.
3. **Apply consistent exclusion rules** to the affected-day count (holidays,
   student enrolment) or document why this module differs from STC772.
4. **Replace the July-June entitlement-year derivation** with an explicit
   period table lookup.
5. **Remove dead code**: the 12034 GOTTRX/STCRELL5 status scan and the
   commented BLFLD/TBLF03/TBLF04 lookups.
6. **Make the backdate limit visible on screen** (the DayBckWrd date is only
   shown inside an error message).

---

*End of STC743 Business Rules Wiki -- Business View v2.0*
*Source confirmed from local staged source: 01_SOURCE_FILE\STC743_Adding_Exceptional_Classes\ (STC743CL.CLP, STC743.RPG, STC743FM.DSPF)*