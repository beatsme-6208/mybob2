# SST991 -- To Inform Teacher on Leave
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.22 and Section 9A |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

### 1.1 Source Files Analyzed

| File | Staged path | Lines | Role |
|---|---|---|---|
| SST991CL.CLP | 01_SOURCE_FILE\SST991CL_To_Inform_Teacher_on_Leave\SST991CL.CLP | 50 | CL controller: auth, work files, call chain |
| SST991.RPG | 01_SOURCE_FILE\SST991CL_To_Inform_Teacher_on_Leave\SST991.RPG | 1379 | Interactive program: entry, validation, subfile, batch staging |
| SST991FM.DSPF | 01_SOURCE_FILE\SST991CL_To_Inform_Teacher_on_Leave\SST991FM.DSPF | 247 | Display file: SCRN1, SCRN2 (SFLCTL), SCRN3 (SFL), SCRN4 (overlay) |

### 1.2 Scope

This document specifies the To Inform Teacher on Leave module (menu S609). The module
lets an authorised school user compose and submit an SMS to the students
(student/parent/guardian) of a class whose teacher is on leave, informing them that the
class is cancelled at a given date/time and when it resumes, with the leave type. The
controller (SST991CL) performs school user authentication (SGM580), creates per-run work
files (WRKLBL/WRKLBLL1/WRKFIL), calls SST991, and -- on success only -- calls the SMS
sending program SST895, then removes the work-file members. In scope: both screens, all
validations, recipient resolution, message assembly, and the controller chain. Out of
scope: the internal behaviour of programs that are not staged (SST895, SST862, STC841,
CHKMBL, DAT513) -- marked "Unable to determine from source code" throughout.

## 2. Program Overview

### 2.1 SST991CL.CLP -- Controller

CL program (50 lines). Sequence:

1. Declare variables: message source/type/reference (6/3/1 chars), school (decimal 3 0),
   two message text areas (256/203), minimum level = 1, numeric user (5), school number
   (3 0), special level, AS/400 user (10), program name = 'SST991', user level, cancel
   code, member name.
2. RTVUSRPRF RTNUSRPRF -- retrieve the signed-in IBM i user profile.
3. CALL SGM580 with ('SCH', user, min level 1, numeric user, user level, 'SST991',
   cancel code, school number, special level). SGM580 returns the school user ID (into
   the 5-digit numeric variable), the user access level, and 'OK'/'NO'.
4. If the cancel code is not 'OK' -- GOTO ENDALL (program ends silently; no message).
5. START: CALL MBRGET (roll member name); CALL ADDMBR for WRKLBL; CALL ADDMBR for WRKFIL;
   CALL ADDLFMBR for WRKLBLL1 (logical over WRKLBL); OVRDBF WRKLBL, WRKLBLL1, WRKFIL to
   the member with SHARE(*YES).
6. CALL SST991 with 9 parameters: numeric user (school user ID), school number
   (default school, initialized zero), message source, message type, reference source,
   school (returned), message text 1 (256, returned), message text 2 (203, returned),
   cancel code.
7. If the cancel code is 'OK' -- CALL SST895 with (message source, message type, school,
   reference source, message text 1, message text 2).
8. END: DLTOVR FILE(*ALL); CALL ZAPMBR for WRKLBLL1, WRKLBL, WRKFIL.
9. ENDALL: ENDPGM.

### 2.2 SST991.RPG -- Interactive program

Fixed-format OPM RPG (1379 lines). Header: written 18/10/2019 by Janice Tay; change
history: 25/11/22 (read household phone from *STHHY history), 18/12/24 (message text
change by EDU/MD; age < household limit routes to parent/guardian). Note: hard-coded
message template number 38.

Parameter list (9): user ID (50, the school user ID from the controller), default school
number (30), message source (6, set to '1 ' "By Class#"), message type (3, set to 'SCH'
"Frm School"), source type (1, set to 'C' "C=Student"), school returned (30), message
text 1 (256), message text 2 (203), cancel code (2, 'OK'/'NK').

File usage: display file SST991FM (control format, subfile file SCRN3); input files
MENUCTL, OPTIONE, OPTIONS, TBLSTR, INVCAL, SGMOPN, SGMOPD, STCLVT, SGMCLS, SGMCLJ,
SGMCLJL1 (logical), SGMCCU, SSTMSX, SSTMST, SSTMTML2, MKTSMT, MKTSTE, and the household
phone history logical SSTHHYL1; output work files WRKLBLL1 and WRKFIL. (A file spec for
*STHHD is commented out, change 25112.)

Subroutines (BEGSR): LDSFLE (load student subfile), GETPHN (single school SMS contact),
GETALP (numeric class to alpha for the error message), CHKOPN (cancel time within
operating hours), CHKNXT (resume time within operating hours), GETCDT (default cancel
date = next scheduled day), NXTLES (resume date = next scheduled occurrence), INTDTL
(initialize subfile row), GETHHY (household phone history), GETTYP (household member
type label: F/M/G).

Message table: 35 error messages (section 17) plus a 4-row contact-type table (Student /
Father / Mother / Guardian).

### 2.3 SST991FM.DSPF -- Display file

Four record formats:

- **SCRN1** -- main input: title "Send SMS To Inform Teacher On Leave", control centre
  and screen identifiers (MENUCTL), system date/time, error line (red), class number,
  class cancel date (DDMMYYYY) and time (HH:MM) with derived day-of-week display, leave
  type (2A) with description display, school contact number, "Name Appeared in SMS",
  class resume date/time with day-of-week display, 320-char assembled-message display
  (yellow, underlined), and the notice that all SMS are logged and the user is
  responsible for contents. Command keys: Cmd01 Return, Cmd02 Search Class #, Cmd03
  School Contact#, Cmd04 Leave Type, Cmd05 View Class Detail, Cmd07 Accept.
- **SCRN2** -- subfile control (SFLCTL over SCRN3, 8 rows / 7-row page, overlay,
  rollup): title "Send SMS Message", class information block (class number, school name,
  course unit number/description, actual commence/end dates, day, start/end times,
  teacher number/name), the assembled-message line, subfile header (Sel / # / Name /
  Start Date / End Date / Mobile Phone From), command keys Cmd01 Return, Cmd03 Class
  Details, Cmd07 Accept, "Roll Keys to Page".
- **SCRN3** -- subfile row: selection flag (CHECK(ER); attribute locked/red when not
  selectable), student number, name, enrolment start date, enrolment end date, mobile
  phone from (red when not the student's own valid number), contact type label; hidden
  field holding the student name for personalization.
- **SCRN4** -- overlay for screen 2: command keys and error line (row 22).

## 3. Functional Specification

### 3.1 Start-up and authorization (controller)

The controller authenticates the school user (SGM580, 'SCH', level 1, 'SST991') and ends
silently on failure. On success it creates the run's work-file members and overrides the
three work files, then enters SST991. The school user ID (numeric) becomes the program's
"user" and is later used for the per-school authority check; the controller's school
variable (the "default school" passed to the program) is initialized to zero and is not
modified by SGM580.

### 3.2 Screen 1 -- entry and validation (SCRN1)

On start-up the program: reads the control identifiers (MENUCTL), the SMS balance
(OPTIONE key '0183'), the household age limit (OPTIONS key '8220'), and the system date
(DATE10/DAT507); deletes any leftover records in the two work files; loads SMS template
38 for display.

The user enters: class number, leave type, class cancel date and time, class resume date
and time. Command keys: Cmd02 class number search (SGM602), Cmd03 school SMS contact
search (SST862), Cmd04 leave type search (STC841, initial '88'), Cmd05 class detail
popup (SGM601), Cmd07 Accept, Cmd01 Return (cancels the run).

On every Accept key press the program re-runs the full validation sequence (section 10):
class existence/status, school authority (SGM527), schedule defaults, leave type, cancel
date/time, resume date/time, contact, template status, message assembly, subfile build,
and the balance/recipient-count checks. Any failure shows the specific error line and
redraws the screen; the "Cancel day/time <> schedule" and "Resume day/time <> schedule"
checks are one-time prompts (acknowledgeable).

When everything passes, the assembled message is displayed and the program moves to
screen 2.

### 3.3 Screen 2 -- recipient selection (SCRN2/SCRN3)

The class information block is shown read-only. The subfile lists the class's current
enrolments (BR-014) with each student's resolved mobile number and contact type
(BR-015, BR-018). The user keys 'X' to select rows. Cmd07 Accept validates the selections
('X' or blank only), writes one recipient detail row and one personalized text row per
selected student into the run's work files, returns 'OK' with the school number and the
two message parts to the controller, and terminates. Cmd01 returns to screen 1 (the
subfile is rebuilt on the next pass); Cmd03 re-opens the class detail popup.

### 3.4 Dispatch and cleanup (controller)

With 'OK', the controller calls SST895 with the message variables; the run's work files
remain overridden and available to SST895. Whatever SST895 does with the batch (sending,
logging, failure handling) is Unable to determine from source code (not staged). The
controller then removes all overrides and deletes the three work-file members, so the run
leaves no persistent data.

## 4. Logical Application Structure

```
SST991CL (CL controller)
 |-- SGM580           School user authority check ('SCH', lvl 1, 'SST991')
 |-- MBRGET           Roll member name
 |-- ADDMBR           Add member to WRKLBL / WRKFIL
 |-- ADDLFMBR         Add member to WRKLBLL1
 |-- OVRDBF           Override WRKLBL, WRKLBLL1, WRKFIL
 |-- SST991           Interactive program (this module)
 |    |-- DATE10 / DAT507        System date, date conversions
 |    |-- SGM602 / SST862 / STC841 / SGM601   Search popups (Cmd02/03/04/05)
 |    |-- SGM527                 School access authority
 |    |-- SGM525 / DAT506 / DAT512   Date validation and calendar key
 |    |-- TBLF04 / GETALP        Day description / alpha conversion
 |    |-- SST509 / CHKMBL        Age / mobile validation
 |    +-- subroutines: LDSFLE, GETPHN, GETALP, CHKOPN, CHKNXT,
 |        GETCDT, NXTLES, INTDTL, GETHHY, GETTYP
 |-- SST895           SMS send/dispatch (only if SST991 = 'OK')
 |-- DLTOVR / ZAPMBR  Cleanup overrides and members
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The controller retrieves the IBM i user profile and calls SGM580 ('SCH', level 1,
   'SST991'). Failure ends the program silently.
2. The controller creates and overrides the run's work-file members and calls SST991.
3. SST991 initializes (control identifiers, SMS balance, age limit, system date, work
   file cleanup, template 38 load) and displays screen 1.
4. The user enters the class, leave type, cancel and resume date/time. Searches
   (Cmd02-05) fill fields. Each Cmd07 runs the full validation sequence; errors redraw
   screen 1.
5. Validations passing, the message is assembled, the current-student subfile is built
   with mobile resolution, the balance and recipient checks run, and screen 2 opens.
6. The user selects recipients ('X'). Cmd07 writes recipient detail and personalized
   text rows to the work files, returns 'OK' plus the message parts and school number,
   and ends.
7. The controller calls SST895 (dispatch/logging -- not staged), removes overrides, and
   deletes the work-file members.
8. A Cmd01 cancel at screen 1 returns 'NK'; the controller skips SST895 and only cleans
   up.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start: SST991CL controller] --> B[Retrieve IBM i user profile]
    B --> C[SGM580 school user authority check, group SCH, minimum level 1, program SST991]
    C --> D{Check passed}
    D -- no --> E[End silently, no message]
    D -- yes --> F[Create and override work file members WRKLBL, WRKLBLL1, WRKFIL]
    F --> G[Load SMS balance, age limit, control info, system date]
    G --> H[Delete any leftover work file records]
    H --> I[Load SMS template 38 text for display]
    I --> J[Screen 1: class, leave type, cancel date/time, resume date/time, contact]
    J --> K{Command key}
    K -- Cmd01 Return --> Z[Cancel: return NK, cleanup work files, end]
    K -- Cmd02 Search Class --> L[SGM602 class number search]
    K -- Cmd03 School Contact --> M[SST862 school SMS contact search]
    K -- Cmd04 Leave Type --> N[STC841 teacher leave type search]
    K -- Cmd05 View Class Detail --> O[SGM601 class detail popup]
    L --> J
    M --> J
    N --> J
    O --> J
    K -- Cmd07 Accept --> P{Class exists and active, school authority OK}
    P -- fail --> J
    P -- pass --> Q{Leave type, cancel, resume, contact validations pass}
    Q -- fail --> J
    Q -- pass --> R[Build SMS text from template 38 with class details]
    R --> S[Load current student subfile and resolve mobile numbers]
    S --> T{SMS balance sufficient and at least one recipient}
    T -- no --> J
    T -- yes --> U[Screen 2: mark recipients with X, Cmd07 Accept]
    U --> V[Write selected students and personalized text to WRKLBL and WRKFIL]
    V --> W[Return OK and message parts to controller]
    W --> X[SST895 processes the SMS batch]
    X --> Y[Remove file overrides, delete work file members, end]
```

## 6. Decision Logic

| # | Decision | Condition (business terms) | Yes action | No action |
|---|---|---|---|---|
| 1 | Auth gate (CLP) | SGM580 cancel code 'OK' | Continue to work-file setup | End silently |
| 2 | Template exists | Template 38 record found | Check status | Error 01, redraw |
| 3 | Template active | Status 'A' | Continue | Error 14, redraw |
| 4 | Class number entered | Not zero | Validate master | Error 02 |
| 5 | Class master found | Record exists | Check status | Error 03 (alpha-converted number in message) |
| 6 | Class active | Status 'A' | Authority check | Error 20 |
| 7 | Cross-school | Class school <> default school parameter (always true; parameter is zero) | SGM527 check | (skip) |
| 8 | School authority | SGM527 returns 'Y' | Continue | Error 01 |
| 9 | Schedule covers date | Schedule period start<=cancel date<=end | Use schedule day/times/teacher | Teacher from logical view only |
| 10 | Class changed | New class number differs | Reset cancel time and date defaults; reset schedule-match prompt | Keep values |
| 11 | Resume date untouched | Resume date zero | Default to next scheduled occurrence; resume time = scheduled start | Keep user value |
| 12 | Leave type blank | Field empty | Error 33 | Validate existence (34) and status (35) |
| 13 | Cancel date valid | All of BR-010 | Continue | Specific error 05/06/07/11/13 |
| 14 | Cancel time valid | All of BR-011 | Continue | Error 16/17/18/19 |
| 15 | Schedule match (cancel) | Day and time equal schedule | Continue | Error 19 once, then acknowledged |
| 16 | Resume date valid | All of BR-012 | Continue | Error 21/22/23/24/25/31 |
| 17 | Resume time valid | All of BR-012 | Continue | Error 26/27/28/29/30 |
| 18 | First-time contact | First validation for this school | Auto-fill if exactly one 'S' contact | Use existing/searched value |
| 19 | Contact complete | Phone and name present | Continue | Error 10 / 32 |
| 20 | Balance sufficient | Selectable count <= SMS balance | Continue | Error 08 |
| 21 | Recipients exist | Selectable count > 0 | Screen 2 | Error 09 |
| 22 | Subfile rows exist (screen 2) | At least one row | Validate selections | Error 04 |
| 23 | Selection value | 'X' or blank | Count/reset | Error 12 |
| 24 | Selected count > 0 | At least one 'X' | Write work files, return 'OK' | Error 09 |
| 25 | Student mobile usable | Starts +65 and passes mobile check | Selectable with own number | Household fallback (GETHHY) |
| 26 | Household number usable | First +65 number passing mobile check | Selectable, labeled F/M/G | Not selectable |
| 27 | Enrolment current | Has period, not finished, starts on/before cancel date | Include in subfile | Skip row |
| 28 | Dispatch (CLP) | SST991 returned 'OK' | Call SST895 then cleanup | Cleanup only |
| 29 | Age below household limit (BR-018) | Computed age < option 8220 age limit | Household (parent/guardian) path; own number skipped | Student own-number path |

## 7. State Transitions

The module is a two-screen transaction with a transient batch. States:

| State | Entered by | Exits to | By |
|---|---|---|---|
| AUTH | Program start | READY or END-SILENT | SGM580 result |
| WORKFILES-READY | AUTH passed | SCREEN1 | Work-file members created/overridden |
| SCREEN1 (input) | Start or return from screen 2 | SCREEN1 (retry), SCREEN2, END-CANCEL | Validations / Cmd07 / Cmd01 |
| SCREEN2 (selection) | All screen 1 checks pass | SCREEN1, SCREEN2 (retry), END-OK | Cmd01 / Cmd07 validation / Cmd07 success |
| END-CANCEL | Cmd01 at screen 1 | CLEANUP | Returns 'NK' |
| END-OK | Cmd07 accepted | CLEANUP | Returns 'OK' + message parts |
| CLEANUP | Any terminal state | END | DLTOVR + ZAPMBR; SST895 called first if END-OK |

There are no persistent status fields changed by this module; the "state" lives entirely
in screen variables and the transient work-file members.

## 8. Business Rules

Full business rules (identical to SST991-Business-Rules-Wiki.md section 4).

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account at access level 1 or higher
for this program can open the module.

**Detail:** The CL controller (SST991CL) retrieves the IBM i user profile
(RTVUSRPRF) and calls SGM580 with user group 'SCH', minimum level 1, and program name
'SST991'. SGM580 resolves the school user, checks the user's access level against the
program access level (or minimum level where no program record exists), and returns the
school user ID and access level. If the cancel code is not 'OK', the controller jumps to
ENDALL and ends the program silently -- no message is shown.

Source: SST991CL.CLP lines 25-29; SGM580.rpg (staged, _SUBPROGRAMS).

### BR-002: Per-Run Work File Members with Guaranteed Cleanup

**Rule:** Each run of the module works against dedicated work-file members that are
created at start and always removed at end.

**Detail:** The controller calls MBRGET to obtain a roll member name, then ADDMBR to add
that member to the WRKLBL and WRKFIL physical files and ADDLFMBR to add it to the WRKLBLL1
logical file. It overrides all three files to the new member with sharing allowed. On any
exit path (success, user cancel, or failure) the controller removes all file overrides
(DLTOVR FILE(*ALL)) and deletes the members with ZAPMBR for WRKLBLL1, WRKLBL, and WRKFIL.

Source: SST991CL.CLP lines 32-48.

### BR-003: SMS Dispatch Only on Successful Accept

**Rule:** The SMS batch is handed to the sending program only when the user completes the
module and returns success; a user cancel sends nothing.

**Detail:** After SST991 returns, the controller checks the cancel code. Only if it is
'OK' does the controller call SST895 with the message variables (message source '1 ',
message type 'SCH', school number, source type 'C', and the two SMS text parts). On 'NK'
(Cmd01 Return at screen 1) the controller skips SST895 and proceeds directly to cleanup.
The internal behaviour of SST895 is Unable to determine from source code (SST895 is not
staged).

Source: SST991CL.CLP lines 39-43; SST991.RPG lines 226-227 (Cmd01 sets 'NK'), 943 (accept
sets 'OK').

### BR-004: Fixed SMS Template Number 38

**Rule:** The message is always assembled from SMS template number 38; the template number
is hard-coded and is not user-selectable.

**Detail:** On start-up the program hard-codes template number 38, loads the template
text, and displays it on screen 1. At every validation pass the template is re-chained:
if the template record does not exist, the error line shows error 01 and the
"message not active" display flag is raised; if the template status is not 'A' (active),
error 14 "Template Message is not active, not allow to send." is shown and the screen
redraws. The program header comment records the change history note "Hard code message
template number 38" and a 18/12/2024 change "Chg msg text request by EDU/MD".

Source: SST991.RPG lines 200-217, 230-244, 732-746; header lines 14-15.

### BR-005: SMS Balance Controls the Send

**Rule:** The number of selectable recipients cannot exceed the available SMS balance, and
at least one recipient is required.

**Detail:** On start-up the program reads the SMS balance from the option record keyed
'0183' in the OPTIONE file (value taken from the CTLQNV field of that record); if the
option record is absent the balance is zero. After the student subfile is built, if the
count of selectable (valid-mobile) students exceeds the balance, error 08 "SMS bal qty is
not sufficient for this class to send message." is shown. If the count is zero, error 09
"There is no record selected for SMS to be sent." is shown. The same checks repeat on the
subfile screen for the finally selected rows.

Source: SST991.RPG lines 155-157, 797-808, 863-867, 891-895, 938-942.

### BR-006: Class Must Exist and Be Active

**Rule:** The entered class number must exist in the class master and the class must be
active before anything else is accepted.

**Detail:** A blank or zero class number produces error 02. If the class master record is
not found (the program also converts the numeric class number to its alphabetic form to
build a specific message), error 03 "Class # ... does not exist !" is shown. If the class
status is not 'A', error 20 "Class is not active, not allow to send message." is shown.

Source: SST991.RPG lines 280-305; error table lines 1346, 1347, 1364.

### BR-007: Cross-School Authority Check

**Rule:** Sending an SMS for a class whose school differs from the user's default school
requires the user to hold school access authority for that school.

**Detail:** When the class's school number differs from the default-school parameter
passed by the controller, the program calls SGM527 with the school user ID and the
class's school number. SGM527 returns 'Y' only if a school user access record exists for
that user and school pair; otherwise error 01 "You are not authorised to send sms for
this class." is shown. Note: the controller's default-school variable is initialized to
zero and is not set by SGM580 (which does not modify it), so in practice the comparison
"school of class <> default school" is true for every class and the SGM527 check is
applied for every class entered.

Source: SST991.RPG lines 306-319; SST991CL.CLP lines 14, 39; SGM527.rpg (staged,
_SUBPROGRAMS) lines 44-60.

### BR-008: Defaults Derived from the Class Schedule

**Rule:** The cancel and resume date/time fields are pre-filled from the class schedule
whenever the schedule provides them.

**Detail:** The program finds the class schedule period covering the entered cancel date
(start date on/before and end date on/after that date). When found: if the class number
was changed, the cancel time defaults to the scheduled start time and the cancel date
defaults (via the GETCDT routine, using the calendar) to the next occurrence on or after
today of the class's scheduled day of week. If the resume date is still zero (untouched),
the resume date is set to the next scheduled occurrence after the cancel date (NXTLES
routine: the second upcoming occurrence of the class day in the calendar) and the resume
time defaults to the scheduled start time. The scheduled day of week, start/end times,
and teacher (number from the schedule; name from the teacher master) are displayed on
both screens. If no schedule period covers the date, the teacher number is obtained from
the schedule logical file (SGMCLJL1) for the class instead.

Source: SST991.RPG lines 326-388, 1174-1209 (GETCDT), 1210-1262 (NXTLES).

### BR-009: Leave Type Must Be Entered, Valid, and Active

**Rule:** A teacher leave type is mandatory and must exist and be active in the leave type
master.

**Detail:** If the leave type field is blank, error 33 "Leave type must be entered." If
the type code is not found in the leave type master, error 34 "Leave type is not
valid." If the record status is not 'A', error 35 "Leave type is not active." The leave
type description is displayed beside the field and is embedded in the SMS. Cmd04 opens
the leave type search program STC841 (initial value '88').

Source: SST991.RPG lines 269-277, 396-417; error table lines 1377-1379.

### BR-010: Cancel Date Rules

**Rule:** The class cancel date must be a valid future-or-today date inside the class's
actual teaching period and must be a teaching day in the calendar.

**Detail:** The cancel date must not be blank (error 05), must be in DDMMYYYY format
(error 06, checked by SGM525), must be within the allowed year range (error from DAT506),
must be on or after the system date (error 07), must fall between the class's actual
start date and actual end date inclusive (error 11), and the date must be found in the
inventory calendar, from which the day of week is derived and displayed (error 13 if not
found).

Source: SST991.RPG lines 419-505; error table lines 1349-1351, 1355, 1357.

### BR-011: Cancel Time Rules

**Rule:** The class cancel time must be a valid time, in the future if the date is today,
inside the school's operating hours, and consistent with the scheduled class day and
time (the last check is a prompt the user can acknowledge).

**Detail:** The time must not be blank, must be between 0000 and 2359, and its minutes
portion must not exceed 59 (error 17 in all three cases). If the cancel date equals the
system date, the time must be after the system time (error 16). The time must fall inside
an operating period of the class's school for that day (CHKOPN routine: school operating
periods SGMOPN, day slots SGMOPD; error 18 if no covering period/slot is found). If the
cancel day or time differs from the class master schedule day/time, error 19 is shown the
first time; once acknowledged (indicator 69), the mismatch is not repeated.

Source: SST991.RPG lines 506-552, 1111-1139 (CHKOPN); error table lines 1359-1363.

### BR-012: Resume Date and Time Rules

**Rule:** The class resume date and time follow the same validation pattern as the cancel
date and time, with the additional rule that the resume date must be strictly after the
cancel date.

**Detail:** Resume date: not blank (error 21), DDMMYYYY format (error 22, SGM525), valid
year range (DAT506), on or after the system date (error 23), not earlier than or equal
to the cancel date (error 31 "Resume Date cannot be earlier/same as Cancel Date, please
check."), and within the class actual start/end dates (error 24). Resume day must be
found in the inventory calendar (error 25). Resume time: not blank (error 26), between
0000 and 2359 with minutes not exceeding 59 (error 27), after the system time if the
date is today (error 28), inside the school operating hours for that day (CHKNXT
routine; error 29), and a day/time mismatch with the schedule prompts error 30 once,
acknowledgeable like BR-011.

Source: SST991.RPG lines 556-698, 1140-1172 (CHKNXT); error table lines 1365-1375.

### BR-013: School SMS Contact Is Mandatory

**Rule:** A school SMS contact number and the name to appear in the SMS are both required
before the send can proceed.

**Detail:** On the first validation pass (and whenever a different class/school is
loaded), the GETPHN routine scans the school contact file for contacts of type 'S' (SMS);
if the school has exactly one such contact, its phone number and name are filled in
automatically. Otherwise the user can open the school SMS contact search (Cmd03, program
SST862), which returns a phone number and contact name. If no contact phone is
available, error 10 "Contact phone number not found.Pls check SMS school contact file."
If a phone exists but the name is blank, error 32 "Store Name is blank, check School
Contac# !". The contact name ("Name Appeared in SMS") and phone are embedded in the
message.

Source: SST991.RPG lines 257-266, 320-324, 700-728, 1078-1099 (GETPHN); error table
lines 1354, 1376.

### BR-014: Recipient Population Is Current Class Enrolments Only

**Rule:** The student list contains only students whose enrolment for this class is
current as of the cancel date.

**Detail:** The subfile is populated from the student-class enrolment file keyed by the
class number. A row is skipped when the enrolment start equals the enrolment end (no
period), or when the enrolment end is non-zero and earlier than the system date
(finished), or when the enrolment start is later than the cancel date (the student joins
after the cancelled lesson -- added by the change code 25085). The enrolment start and
end dates are displayed per row (DDMMYYYY).

Source: SST991.RPG lines 963-974, 976-987.

### BR-015: Mobile Number Resolution -- Student First, Then Household

**Rule:** Each student is sent to the best available valid mobile number: the student's
own number if present and valid, otherwise the first valid number on the student's
household history, labeled by household member type.

**Detail:** If the student's own mobile number is blank, the student is not selectable.
A usable number must begin with '+' and then '+65' (Singapore format); in that case the
leading '+65' is stripped before validation. Numbers with any other prefix make the
student not selectable. The (stripped) number is validated by the mobile check program
CHKMBL; a failure makes the student not selectable (displayed phone shown for reference,
selection column locked). If the student's own number is unusable, or the student's
computed age is below the household age limit (BR-018), the program falls through to
the GETHHY routine: it reads the household phone history (SSTHHYL1) for the student's
household in order, taking the first number that starts with +65 and passes CHKMBL;
the contact type label is set from the household member type (F = Father, M = Mother,
G = Guardian, per the source's SRC table; students default to Student). A student with
no usable number anywhere is not selectable and cannot be included in the send: when
the household lookup resolves no number, the row is de-selected and flagged not
selectable.

Source: SST991.RPG lines 999-1010, 1011-1063, 1277-1321 (GETHHY), 1322-1337 (GETTYP);
SRC table lines 1339-1343. CHKMBL is not staged -- its exact validation rules are
Unable to determine from source code.

### BR-016: Selection Model on the Subfile

**Rule:** Recipients are chosen row by row by keying 'X'; at least one recipient is
required to accept.

**Detail:** On screen 2 the Sel column accepts 'X' (select) or blank. Any other value
raises error 12 "Pls use 'X' to select student." Selections are validated on each key,
then cleared before acceptance so the user can re-select. If the subfile has no rows,
error 04 "There is no record in the browse list. Please check." If no selectable rows
exist or none are selected, error 09 is shown. Cmd01 on screen 2 returns to screen 1
(with the student list rebuilt); Cmd03 re-opens the class detail popup.

Source: SST991.RPG lines 846-905, 869-895; error table lines 1348, 1353, 1356.

### BR-017: SMS Content Assembly and Personalization

**Rule:** The SMS text is built from the four main parts of template 38 with the teacher
name, leave type description, cancel date/day/time, and resume date/day/time filled in,
plus a closing part carrying the contact name and phone; each recipient's copy is
personalized with the student's name.

**Detail:** Template 38 text is split into four parts (positions 1-49, 51-106, 108-148,
149-254 of the template) and a fifth part (up to 204 characters). Filled values: teacher
name into part 2 (characters 6-49); leave type description into part 3 (characters 7-41);
cancel date as DD/MM/YYYY plus day abbreviation plus HH:MM into part 4 (characters 1-48);
resume date as DD/MM/YYYY plus day abbreviation plus HH:MM into part 4 (characters 73-92);
contact name ("Name Appeared in SMS") into part 5 (characters 43-50) and contact phone
into part 5 (characters 52-59). Part 1 (up to 256 characters) and part 2 (up to 203
characters) are returned to the controller. For each accepted student, the student's name
is placed in the teacher-name position of the personal copy, and the two parts are written
to the SMS text work file keyed by student number; the recipient detail work file records
the student number/name, recipient phone, class number, school, teacher name, and the
scheduled start/end times.

Source: SST991.RPG lines 738-793 (assembly), 900-942 (per-recipient writes); subfield
definitions lines 83-127.

### BR-018: Age-Below-Limit Students Route to the Parent/Guardian Number

**Rule:** When a student's computed age is below the configured household age limit, the
message is sent to a household (parent/guardian) number instead of the student's own
number.

**Detail:** On start-up the program reads the "age limit" value from the OPTIONS file
record keyed '8220' (CTLQNV field; code comment "AgeLimit"); when the record is absent
the limit holds zero. The 18/12/2024 header change note says "If age < household limit
will send to Parent or guardian". Inside the student loop, if the student's date of
birth is non-zero, the age is calculated by program SST509 (birth date, system date);
otherwise the age holds zero. The comparison "age < age limit" is active in the staged
source: when true, the program forces the household path (skipping the student's
own-number processing) and the recipient number is then taken from the household phone
history (GETHHY, BR-015), labeled by household member type (F/M/G). Because the age
test sits outside the birth-date check, a student with no birth date (age zero) also
enters the household path whenever the configured limit is greater than zero; when the
limit is zero (option absent) no student is age-routed.

Source: SST991.RPG lines 159-161 (limit load), 997-1010 (age branch), 1045-1058
(household entry); 18-12 (header note).

### BR-019: All SMS Are Logged; User Is Accountable

**Rule:** The system records that every SMS sent from this module is logged, and the user
is responsible for the message content.

**Detail:** Screen 1 displays the notice "Please be reminded that all SMS sent will be
logged. You are responsible for the message contents sent." The program tags the message
with source '1 ' (comment "By Class#"), type 'SCH' (comment "Frm School"), and source
type 'C' (comment "C=Student"), and returns the school number and both text parts to the
controller for the logging/send chain (the logging itself is performed downstream, by
SST895, whose source is not staged).

Source: SST991FM.DSPF lines 41-46; SST991.RPG lines 147-149, 813-816, 943.

### BR-020: Work Files Are Cleared of Leftover Records at Start

**Rule:** Any records left in the run's work files from a previous session are deleted
before the student list is built.

**Detail:** On start-up the program sequentially scans both the WRKLBLL1 and WRKFIL work
files and deletes every record found, so a crashed or abandoned previous run cannot leak
recipients into the current batch.

Source: SST991.RPG lines 179-192.

## 9. User Stories

Full user stories (identical to SST991-User-Stories.md).

### US-001 | Secure access via school user authority

**As a** system administrator,
**I want** only registered school users with sufficient access level to open this module,
**So that** SMS to students' households can be sent only by authorised staff.

**Acceptance criteria:**

- Given a signed-in user whose IBM i profile resolves to a school user, when the module
  is selected, then the program runs and screen 1 opens.
- Given a user whose school user access level is below level 1 (or below the program
  access level for 'SST991' where set), when the module is selected, then the program
  ends silently without opening any screen.
- Given an unresolvable IBM i profile (no user preference record), when the module is
  selected, then the program ends without processing.
- The school user ID returned by the authority check is used for the per-school
  authority check later in the run.

**Priority:** P0 -- Must Have | **Confidence:** High

### US-002 | Identify and validate the class

**As a** school administration user,
**I want** to enter or search the class number and have the system validate it,
**So that** the SMS can target the right class only when it is real and active.

**Acceptance criteria:**

- When I leave the class number blank or zero, then I see "Please enter a valid class
  number." and no further processing happens.
- When the class number does not exist in the class master, then I see "Class # ... does
  not exist !" with the number shown.
- When the class is not active, then I see "Class is not active, not allow to send
  message."
- When the class belongs to a school for which I hold no school access authority, then I
  see "You are not authorised to send sms for this class." (in the staged source this
  check is effectively applied to every class entered, because the default-school
  parameter arrives as zero).
- I can press Cmd02 to open the class number search (program SGM602) and the chosen
  class fills the Class # field; searching to a blank/zero result leaves the field
  unchanged.
- Cmd05 opens the class detail popup (program SGM601) for the entered class.

**Priority:** P0 -- Must Have | **Confidence:** High (SGM602/SGM601 staged; internal
search behaviour Unable to determine from source code beyond the interface)

### US-003 | View class details

**As a** school administration user,
**I want** to see the class details (school, course unit, actual dates, day, times,
teacher) without leaving the module,
**So that** I confirm I am informing the right class before sending.

**Acceptance criteria:**

- Screen 2 shows class number, school name, course unit number and description, actual
  commence date, actual end date, scheduled day, scheduled start/end times, and teacher
  number and name.
- Cmd03 on screen 2 re-opens the class detail popup for the current class.
- The teacher name shown is the one that will appear in the SMS.

**Priority:** P1 -- Should Have | **Confidence:** High

### US-004 | Select the teacher leave type

**As a** school administration user,
**I want** to select the teacher leave type for this absence,
**So that** the students are told the reason in standard terms.

**Acceptance criteria:**

- When I leave the leave type blank, then I see "Leave type must be entered."
- When I enter a type code that does not exist, then I see "Leave type is not valid."
- When the type exists but is not active, then I see "Leave type is not active."
- The leave type description displays beside the field and is included in the SMS text.
- Cmd04 opens the leave type search (program STC841); the source initializes the search
  with value '88'.

**Priority:** P0 -- Must Have | **Confidence:** High for validation; STC841 search
behaviour Unable to determine from source code (not staged)

### US-005 | Receive automatic defaults from the class schedule

**As a** school administration user,
**I want** the cancel and resume date/time fields to pre-fill from the class schedule,
**So that** I only correct them when the actual arrangement differs.

**Acceptance criteria:**

- When I enter a class and a cancel date covered by a class schedule period, then the
  scheduled day, start time, end time, and teacher are displayed.
- When I change to a different class number, then the cancel time defaults to the
  scheduled start time and the cancel date defaults to the next occurrence of the class
  day of week on or after today.
- When the resume date is still zero after defaults, then it is set to the next scheduled
  occurrence after the cancel date and the resume time to the scheduled start time.
- When no schedule period covers the entered date, then the teacher is still shown (from
  the schedule logical view) and no date/time defaults are forced.

**Priority:** P1 -- Should Have | **Confidence:** High

### US-006 | Plan the cancel date and time with full validation

**As a** school administration user,
**I want** the system to reject an invalid class cancel date or time,
**So that** students are never told about a cancellation that is impossible or already
past.

**Acceptance criteria:**

- Blank cancel date: "Cancel Date must not be blank !".
- Not DDMMYYYY: "Cancel Date must be in DDMMYYYY format."; outside the allowed year
  range: the year-range program's message.
- Cancel date before the system date: "Class Cancel Date must be >= System Date."
- Cancel date outside the class actual start/end dates: "Class Cancel Date must be
  between actual start and actual end Date."
- Cancel date not present in the inventory calendar: "Class cancel date not found in
  inventory calendar."
- Cancel time blank, outside 0000-2359, or with minutes above 59: "Invalid replacement
  time entered."
- Cancel date equals today with a time not after the system time: "Time must be > system
  time, if is replacement date is today." (Note: in the staged source the system time is
  only computed later in the accept step, so this comparison effectively uses zero at
  entry -- see section 23.)
- Cancel time outside the school's operating hours for that day: "Replacement lesson time
  not within operation hour."
- Cancel day/time different from the class master schedule day/time: "Cancel day/time <>
  Class master schedule day/Time." shown once; the user may continue once acknowledged
  (a prompt, not a hard block).

**Priority:** P0 -- Must Have | **Confidence:** High (same-day time caveat noted)

### US-007 | Plan the resume date and time after the cancel

**As a** school administration user,
**I want** the system to validate the class resume date and time,
**So that** the announcement tells students a real future resumption.

**Acceptance criteria:**

- Blank resume date: "Class Resume Date must not be blank !"; format and year-range
  errors 22 and the year-range message apply as for the cancel date.
- Resume date before the system date: "Class Resume Date must be >= System Date."
- Resume date earlier than or equal to the cancel date: "Resume Date cannot be
  earlier/same as Cancel Date, please check."
- Resume date outside the class actual start/end dates: "Class Resume Date must be
  between actual start and actual end Date."
- Resume date not in the inventory calendar: "Class Resume date not found in inventory
  calendar."
- Resume time blank or outside 0000-2359/minutes above 59: "Class Resume Time must not
  be blank !" / "Invalid Class Resume time entered."
- Resume date equals today with a time not after the system time: "Time must be > system
  time, if is Class Resume date is today."
- Resume time outside operating hours for that day: "Class Resume lesson time not within
  operation hour."
- Resume day/time different from the schedule: "Class Resume day/time <> Class master
  schedule day/Time." shown once, acknowledgeable.

**Priority:** P0 -- Must Have | **Confidence:** High (same-day time caveat noted)

### US-008 | Choose the school SMS contact

**As a** school administration user,
**I want** the school SMS contact number and the name that will appear in the SMS to be
filled or searched,
**So that** the message is signed correctly and verifiably.

**Acceptance criteria:**

- When the school has exactly one SMS contact (type 'S' in the school contact file), then
  the contact number and name are filled in automatically on first validation.
- Cmd03 opens the school SMS contact search (program SST862); the returned number and
  name fill the School Contact# and Name Appeared in SMS fields.
- If no contact number is available: "Contact phone number not found.Pls check SMS school
  contact file."
- If a number exists but the name is blank: "Store Name is blank, check School Contac# !"
- The contact name and phone are embedded in the outgoing SMS.

**Priority:** P0 -- Must Have | **Confidence:** High for logic; SST862 search behaviour
Unable to determine from source code (not staged)

### US-009 | Review the assembled SMS message

**As a** school administration user,
**I want** to see the full SMS text before accepting,
**So that** I am responsible for accurate content (all SMS are logged).

**Acceptance criteria:**

- The screen shows the assembled message built from template 38 with the teacher name,
  leave type description, cancel date (DD/MM/YYYY + day) and time (HH:MM), and resume
  date (DD/MM/YYYY + day) and time filled in.
- The contact name and phone appear in the closing part of the message.
- The screen notice states that all SMS sent will be logged and the user is responsible
  for the message contents.
- If template 38 is missing or not active, the send is blocked (error 01 / 14).

**Priority:** P0 -- Must Have | **Confidence:** High

### US-010 | Select students with resolvable mobile numbers

**As a** school administration user,
**I want** a list of the class's current students with each one's best valid mobile
number,
**So that** the SMS reaches each household.

**Acceptance criteria:**

- The list shows only current enrolments: enrolments with no period, finished before
  today, or starting after the cancel date are excluded.
- Each row shows student number, name, enrolment start and end dates, the resolved mobile
  number, and the contact type (Student, or Father/Mother/Guardian when a household
  number is used).
- A student with a valid own mobile number (leading '+65' stripped and validated by the
  mobile check) is selectable ('X').
- A student whose own number is missing or unusable falls back to the first valid
  household history number; the label reflects the household member type (F/M/G).
- A student whose computed age is below the household age limit (option 8220) is routed
  to the household number path even if the own number would otherwise be usable
  (BR-018).
- A student with no usable number anywhere is not selectable.
- Only 'X' or blank is accepted in the Sel column; anything else shows "Pls use 'X' to
  select student."
- If the list is empty: "There is no record in the browse list. Please check."
- If the number of selectable students exceeds the SMS balance: "SMS bal qty is not
  sufficient for this class to send message."
- If no student can be selected: "There is no record selected for SMS to be sent."

**Priority:** P0 -- Must Have | **Confidence:** High (mobile check rules Unable to
determine from source code -- CHKMBL not staged)

### US-011 | Accept, write the SMS batch, and dispatch via the controller

**As a** school administration user,
**I want** to accept the selection and have the batch prepared for sending,
**So that** the SMS goes out through the standard, logged channel.

**Acceptance criteria:**

- Cmd07 on screen 2 with at least one 'X' row writes, for each selected student: a
  recipient detail record (student number and name, recipient phone, class number,
  school, teacher name, scheduled start/end times) and a personalized text record
  (student's name inserted into the message, text split into two parts), into the
  run's work files.
- The program returns success ('OK') together with the school number and the two message
  text parts to the controller.
- The controller then calls the SMS sending program SST895 with the message variables
  and the work files in effect. (What SST895 does with the batch -- sending, logging,
  retries -- is Unable to determine from source code; SST895 is not staged.)
- On any exit (success or Cmd01 cancel), the controller removes the file overrides and
  deletes the run's work-file members, so no recipient data persists between runs.
- Cmd01 on screen 2 returns to screen 1 (the student list is rebuilt); Cmd01 on screen 1
  cancels the run and nothing is sent.
- If zero selected rows remain at accept, "There is no record selected for SMS to be
  sent." is shown and nothing is written.

**Priority:** P0 -- Must Have | **Confidence:** Medium (dispatch behaviour depends on
non-staged SST895)

## 9A. Embedded ERD (Business View)

Full ERD content (identical to SST991-ERD.md).

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Class Master | SGMCLS | Class number | Class existence, status, school, course unit, actual dates |
| Class Schedule | SGMCLJ | Class number + schedule period | Scheduled day, times, teacher; source of defaults |
| Schedule Teacher View | SGMCLJL1 | Class number (logical) | Teacher fallback when no schedule period covers the date |
| Teacher Leave Type | STCLVT | Leave type code | Leave type code, description, status |
| Teacher Master | STCMSX | Teacher number | Teacher name for display and SMS |
| Course Unit | SGMCCU | Course unit number | Course unit name/description display |
| School | TBLSTR | School number | School name display |
| School Operating Hours | SGMOPN | School + period | Operating period date range for the school |
| Operating Day Slot | SGMOPD | School + day | Start/end time slot per day for operating-hours validation |
| Student Master | SSTMSX | Student number | Student name |
| Student Extended Master | SSTMST | Student number | Birth date, own mobile number, household number |
| Student Class Enrolment | SSTMTML2 | Student number + class number | Builds the recipient subfile |
| Household Phone History | SSTHHYL1 | Household number (sequential) | Fallback recipient numbers, member type |
| SMS Template | MKTSMT | Template number | Template 38 text and status |
| School Contact | MKTSTE | School number (sequential) | School SMS contacts (type 'S') and name |
| Inventory Calendar | INVCAL | Century + YYMMDD | Day-of-week lookup for entered dates |
| Menu Control | MENUCTL | Control record | Control centre / screen identifiers displayed |
| School Option | OPTIONE | Option number (0183) | SMS balance quantity |
| System Option | OPTIONS | Option number (8220) | Household age limit (BR-018 age routing) |
| SMS Recipient Detail | WRKLBL / WRKLBLL1 | Run member (per-recipient rows) | Per-recipient data written on accept |
| SMS Text Work | WRKFIL | Student number (run member) | Per-recipient personalized SMS text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CLASS_MASTER ||--o{ CLASS_SCHEDULE : "has schedule periods"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "taught by"
    CLASS_MASTER }o--|| SCHOOL : "run at"
    CLASS_MASTER }o--|| COURSE_UNIT : "offers"
    CLASS_MASTER ||--o{ STUDENT_ENROLLMENT : "enrolls"
    STUDENT_ENROLLMENT }o--|| STUDENT_MASTER : "student is"
    STUDENT_MASTER ||--o| STUDENT_EXT_MASTER : "has extended profile"
    STUDENT_EXT_MASTER }o--o{ HOUSEHOLD_PHONE_HISTORY : "household contacts"
    SCHOOL ||--o{ OPENING_HOURS : "operates"
    OPENING_HOURS ||--o{ OPERATING_DAY_SLOT : "day slots"
    SCHOOL ||--o{ SCHOOL_CONTACT : "has SMS contacts"
    CLASS_MASTER ||--o{ SMS_RECIPIENT_DETAIL : "generates batch"
    SMS_RECIPIENT_DETAIL ||--|| SMS_TEXT_WORK : "text for"

    CLASS_MASTER {
        string ClassNumber PK
        string SchoolNumber
        string ClassStatus
        string CourseUnitNumber
        date ActualStartDate
        date ActualEndDate
    }
    CLASS_SCHEDULE {
        string ClassNumber FK
        date ScheduleStartDate
        date ScheduleEndDate
        string DayOfWeek
        time StartTime
        time EndTime
        string TeacherNumber FK
    }
    TEACHER_MASTER {
        string TeacherNumber PK
        string TeacherName
    }
    LEAVE_TYPE {
        string LeaveTypeCode PK
        string LeaveDescription
        string LeaveStatus
    }
    SCHOOL {
        string SchoolNumber PK
        string SchoolName
    }
    OPENING_HOURS {
        string SchoolNumber FK
        date PeriodStartDate
        date PeriodEndDate
    }
    OPERATING_DAY_SLOT {
        string SchoolNumber FK
        string DayOfWeek
        time SlotStart
        time SlotEnd
    }
    STUDENT_MASTER {
        string StudentNumber PK
        string StudentName
    }
    STUDENT_EXT_MASTER {
        string StudentNumber PK
        date BirthDate
        string OwnMobileNumber
        string HouseholdNumber
    }
    STUDENT_ENROLLMENT {
        string StudentNumber FK
        string ClassNumber FK
        date EnrolmentStartDate
        date EnrolmentEndDate
    }
    HOUSEHOLD_PHONE_HISTORY {
        string HouseholdNumber FK
        string PhoneNumber
        string MemberType
    }
    SMS_TEMPLATE {
        string TemplateNumber PK
        string TemplateText
        string TemplateStatus
    }
    SCHOOL_CONTACT {
        string SchoolNumber FK
        string ContactType
        string ContactPhone
        string ContactName
    }
    INVENTORY_CALENDAR {
        string Century
        string YearMonthDay
        string DayCode
    }
    SMS_RECIPIENT_DETAIL {
        string StudentNumber
        string RecipientPhone
        string ClassNumber
        string SchoolNumber
        string TeacherName
    }
    SMS_TEXT_WORK {
        string RecipientKey PK
        string MessagePart1
        string MessagePart2
    }
```

LEAVE_TYPE, SMS_TEMPLATE, INVENTORY_CALENDAR, MENU_CONTROL, SCHOOL_OPTION, and
SYSTEM_OPTION are standalone lookups with no structural relationship to the entities
above.

### 9A.3 Entity Definitions

### 9A.3.1 Class Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric (8) | Key; the class being informed |
| School number | Numeric | School the class runs at (drives authority check, contact, operating hours) |
| Class status | Alpha (1) | 'A' = active; anything else blocks the send |
| Course unit number | Numeric | Links to the course unit taught |
| Actual start date | Date (YYYYMMDD) | Class actual commence date (validation window and display) |
| Actual end date | Date (YYYYMMDD) | Class actual end date (validation window and display) |

### 9A.3.2 Class Schedule (SGMCLJ)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Key part 1 |
| Schedule start date | Date (YYYYMMDD) | Period start of this schedule row |
| Schedule end date | Date (YYYYMMDD) | Period end (equal to start = no period) |
| Day of week | Alpha/code | Scheduled day (translated via day table) |
| Start time | Numeric (HHMMSS) | Scheduled lesson start (default cancel/resume time) |
| End time | Numeric (HHMMSS) | Scheduled lesson end (displayed) |
| Teacher number | Numeric | Teacher of the scheduled lesson |

### 9A.3.3 Schedule Teacher View (SGMCLJL1)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Key (logical over the class schedule) |
| Teacher number | Numeric | Used when no schedule period covers the cancel date |

### 9A.3.4 Teacher Leave Type (STCLVT)

| Field | Type | Business meaning |
|---|---|---|
| Leave type code | Alpha (2) | Key; entered or searched (Cmd04, STC841, initial '88') |
| Leave description | Alpha (35) | Shown on screen and embedded in the SMS |
| Leave status | Alpha (1) | 'A' = active required |

### 9A.3.5 Teacher Master (STCMSX)

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric | Key |
| Teacher name | Alpha (40) | Displayed and used in the SMS (teacher position of template) |

### 9A.3.6 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| Course unit number | Numeric | Key (from the class master) |
| Course unit name | Alpha (8) | Displayed on screen 2 |
| Course unit description | Alpha (40) | Displayed on screen 2 |

### 9A.3.7 School (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | Key |
| School name | Alpha (30) | Displayed on screen 2 |

### 9A.3.8 School Operating Hours (SGMOPN)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | Key part 1 |
| Period start date | Date | Start of the operating period (0 treated as open-ended) |
| Period end date | Date | End of the period (0 = no end; treated as 99999999) |

### 9A.3.9 Operating Day Slot (SGMOPD)

| Field | Type | Business meaning |
|---|---|---|
| School code | Numeric | Key part 1 (school) |
| Day of week | Code | Key part 2 |
| Slot start time | Numeric (HHMM) | Operating start for the day |
| Slot end time | Numeric (HHMM) | Operating end for the day (time must be >= start and < end) |

### 9A.3.10 Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Key |
| Student name | Alpha (25) | Displayed in the subfile; a missing record blanks the name |

### 9A.3.11 Student Extended Master (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Key |
| Birth date | Date | Used to compute age (SST509); zero = not set |
| Own mobile number | Alpha (20) | Must start with +65 to be usable; stripped before validation |
| Household number | Numeric | Key for the household phone history fallback |

Note: the source chains both the student master and this file by student number; the
fields above are used inside the block that executes when this file's record is found, so
they are attributed to it. The file's full layout is Unable to determine from source code
(file definition not staged).

### 9A.3.12 Student Class Enrolment (SSTMTML2)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Key part 1 |
| Class number | Numeric | Key part 2 (subfile built by class) |
| Enrolment start date | Date (YYYYMMDD) | Displayed; row skipped if after the cancel date |
| Enrolment end date | Date (YYYYMMDD) | Displayed; row skipped if no period or finished before today |

### 9A.3.13 Household Phone History (SSTHHYL1)

| Field | Type | Business meaning |
|---|---|---|
| Household number | Numeric | Key (sequential scan per household) |
| Phone number | Alpha | Candidate recipient number (must start +65, pass mobile check) |
| Member type | Alpha (1) | F = Father, M = Mother, G = Guardian (label in subfile) |

### 9A.3.14 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| Template number | Numeric | Key; fixed at 38 by this module |
| Template text | Alpha (256) | Split into four parts by fixed character positions |
| Template status | Alpha (1) | 'A' = active required |

### 9A.3.15 School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | Key part 1 (sequential scan per school) |
| Contact type | Alpha (1) | 'S' = SMS contact (others ignored) |
| Contact phone | Alpha (20) | School SMS contact number |
| Contact name | Alpha (8) | Name shown as "Name Appeared in SMS" |

### 9A.3.16 Inventory Calendar (INVCAL)

| Field | Type | Business meaning |
|---|---|---|
| Century | Numeric (10) | Key part 1 |
| Year-month-day | Numeric (60, YYMMDD) | Key part 2 |
| Day code | Alpha (1) | Weekday code (translated via the day table) |

### 9A.3.17 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control centre identifier | Alpha | Displayed top-left of screen 1 |
| Control screen identifier | Alpha (78) | Displayed on screen 1 |

### 9A.3.18 School Option (OPTIONE)

| Field | Type | Business meaning |
|---|---|---|
| Option number | Key (chained with key '0183') | Option record identifier in source |
| Option value (CTLQNV) | Numeric | Read into the SMS balance quantity; zero when the record is absent |

### 9A.3.19 System Option (OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option number | Key (chained with key '8220') | Option record identifier in source (comment "AgeLimit") |
| Option value (CTLQNV) | Numeric | Read into the household age limit; a student computed as younger than this value is routed to the parent/guardian number (BR-018). Zero when the record is absent, in which case no student is age-routed |

### 9A.3.20 SMS Recipient Detail (WRKLBL / WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Recipient student |
| Student name | Alpha | Recipient name |
| Recipient phone | Alpha (10) | Resolved mobile number (student or household) |
| Class number | Numeric | Class being informed |
| School number | Numeric | School of the class |
| Teacher name | Alpha (40) | Teacher of the class |
| Class start time | Numeric (HHMMSS) | Scheduled start of the lesson |
| Class end time | Numeric (HHMMSS) | Scheduled end of the lesson |

Layout inferred from program usage; physical file definition not staged.

### 9A.3.21 SMS Text Work (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| Recipient key | Alpha (10) | Student number of the personalized copy |
| Message part 1 | Alpha (256) | Personalized SMS text part 1 (student name inserted) |
| Message part 2 | Alpha (203) | SMS text part 2 (closing with contact name/phone) |

Layout inferred from program usage; physical file definition not staged.

### 9A.4 Relationship Descriptions

1. **Class Master -- Class Schedule (1:n).** The module picks the period whose start/end
   dates cover the entered cancel date.
2. **Class Schedule -- Teacher Master (n:1).** Each schedule row names its teacher.
3. **Class Master -- School (n:1).** Drives the authority check, the operating-hours
   check, and the school SMS contact lookup.
4. **Class Master -- Course Unit (n:1).** Displayed on screen 2.
5. **Class Master -- Student Class Enrolment (1:n).** Enrolments build the recipient
   subfile with the current-ness filter.
6. **Student Class Enrolment -- Student Master (n:1)** and **Student Master -- Student
   Extended Master (1:0..1).**
7. **Student Extended Master -- Household Phone History (n:0..n).** First valid number
   wins; member type labels the contact.
8. **School -- School Operating Hours (1:n)** and **School Operating Hours -- Operating
   Day Slot (1:n).**
9. **School -- School Contact (1:n).** Type 'S' = SMS contact.
10. **Class Master -- SMS Recipient Detail (1:n, transient)** and **SMS Recipient Detail
    -- SMS Text Work (1:1, transient).**
11. **Independent lookups:** Teacher Leave Type, SMS Template (38), Inventory Calendar,
    Menu Control, School Option (0183), System Option (8220).

### 9A.5 Key Design Notes

1. **Transient batch pattern.** No permanent recipient records; per-run work-file members
   are created and destroyed by the controller and handed to the downstream sender
   (SST895). A managed outbox table is the modern equivalent.
2. **Two-part message storage.** The SMS is stored as 256 + 203 character parts and
   reconstructed in order by the downstream channel.
3. **Template-driven wording.** All wording lives in SMS template 38; the module fills
   fixed positions. The template number is hard-coded.
4. **Recency filter is date-driven.** The same class yields different recipient sets
   depending on the cancellation date (enrolments starting after it are excluded).
5. **Household fallback is first-valid-wins.** No priority among Father/Mother/Guardian
   beyond record order.
6. **Options keyed by numeric option numbers.** Business meaning carried by the key and
   code comments only.

## 10. Validation Rules

Same table as the Business Rules Wiki section 6 (reproduced for completeness):

| Field / Check | Rule | Error (message table no.) |
|---|---|---|
| Class number | Not blank / not zero | 02 |
| Class master | Record must exist | 03 |
| Class status | Must be active ('A') | 20 |
| School authority | SGM527 must return 'Y' for user + class school | 01 |
| SMS template | Template 38 must exist and be active | 01 (missing) / 14 (inactive) |
| Leave type | Entered | 33 |
| Leave type | Must exist in leave type master | 34 |
| Leave type | Must be active | 35 |
| Cancel date | Not blank | 05 |
| Cancel date | DDMMYYYY format (SGM525) | 06 |
| Cancel date | Allowed year range (DAT506) | (DAT506 message) |
| Cancel date | On/after system date | 07 |
| Cancel date | Between class actual start and end dates | 11 |
| Cancel date | Found in inventory calendar (day of week) | 13 |
| Cancel time | Not blank, 0000-2359, minutes <= 59 | 17 |
| Cancel time | After system time when date is today | 16 |
| Cancel time | Within school operating hours for that day | 18 |
| Cancel day/time | Matches class schedule day/time (one-time prompt) | 19 |
| Resume date | Not blank | 21 |
| Resume date | DDMMYYYY format (SGM525) | 22 |
| Resume date | Allowed year range (DAT506) | (DAT506 message) |
| Resume date | On/after system date | 23 |
| Resume date | Strictly after cancel date | 31 |
| Resume date | Between class actual start and end dates | 24 |
| Resume date | Found in inventory calendar | 25 |
| Resume time | Not blank, 0000-2359, minutes <= 59 | 26 / 27 |
| Resume time | After system time when date is today | 28 |
| Resume time | Within school operating hours for that day | 29 |
| Resume day/time | Matches class schedule day/time (one-time prompt) | 30 |
| Contact phone | Must exist (school contact or search) | 10 |
| Contact name | Must exist | 32 |
| Recipients | At least one student in list | 04 / 09 |
| Recipients | Selection must be 'X' or blank | 12 |
| Recipients | Count must not exceed SMS balance | 08 |

## 11. Business Objects

| Business object | Origin | Lifecycle in this module |
|---|---|---|
| School user (session) | SGM580 | Resolved at entry; used for per-school authority |
| Class context | SGMCLS + SGMCLJ | Loaded on class entry; drives defaults and display |
| Leave selection | STCLVT | User input + search; validated per pass |
| Cancel/resume plan | User input + schedule defaults | Validated per pass; embedded in the message |
| School SMS contact | MKTSTE / SST862 | Auto-filled or searched; embedded in the message |
| SMS message (assembled) | MKTSMT template 38 + context | Built each pass; displayed; split into two parts |
| Recipient candidate | SSTMTML2 + SSTMSX + SSTMST (+ SSTHHYL1) | Built into the subfile each pass |
| SMS batch (transient) | WRKLBL/WRKFIL run member | Written on accept; consumed by SST895; deleted on exit |

## 12. Database Analysis

One subsection per physical file used by the module. Field lists are the fields
referenced by the staged source; full file layouts are out of scope.

### 12.1 SGMCLS -- Class Master
Chained by class number after the "entered" check. Fields used: class number, school
number, status, course unit number, actual start date, actual end date.

### 12.2 SGMCLJ -- Class Schedule
Set/read by class number; the record whose start/end dates cover the cancel date is
selected. Fields used: class number, schedule start/end dates, day of week, start time,
end time, teacher number.

### 12.3 SGMCLJL1 -- Class Schedule Logical (teacher view)
Chained by class number only when no schedule period covers the date. Field used: teacher
number.

### 12.4 STCLVT -- Teacher Leave Type
Chained by leave type code. Fields used: code, description, status.

### 12.5 STCMSX -- Teacher Master
Chained by teacher number. Field used: teacher name.

### 12.6 SGMCCU -- Course Unit
Chained by course unit number (from the class). Fields used: name, description.

### 12.7 TBLSTR -- School
Chained by school number. Field used: school name.

### 12.8 SGMOPN -- School Operating Hours
Set/read by school number; period date range with a zero end date treated as open-ended.
Fields used: school, period start, period end.

### 12.9 SGMOPD -- Operating Day Slot
Set/read by school code + day of week. Fields used: slot start time, slot end time.

### 12.10 SSTMSX -- Student Master
Chained by student number. Field used: student name.

### 12.11 SSTMST -- Student Extended Master
Chained by student number. Fields used: birth date, own mobile number, household number
(attributed from chain usage; see 9A.3.11 note).

### 12.12 SSTMTML2 -- Student Class Enrolment
Set/read by class number. Fields used: student number, enrolment start date, enrolment
end date.

### 12.13 SSTHHYL1 -- Household Phone History (logical)
Set/read by household number. Fields used: phone number, member type.

### 12.14 MKTSMT -- SMS Template
Chained by template number (fixed 38). Fields used: text, status.

### 12.15 MKTSTE -- School Contact
Set/read by school number; only type 'S' rows count. Fields used: contact type, phone,
name.

### 12.16 INVCAL -- Inventory Calendar
Chained by century + YYMMDD. Field used: day code.

### 12.17 MENUCTL -- Menu Control
Chained (control record). Fields used: control centre identifier, control screen
identifier.

### 12.18 OPTIONE -- School Option
Chained with key '0183'. Field used: CTLQNV (SMS balance quantity).

### 12.19 OPTIONS -- System Option
Chained with key '8220'. Field used: CTLQNV (household age limit; used by BR-018 age routing).

### 12.20 WRKLBL / WRKLBLL1 -- SMS Recipient Detail Work File
Output (write). One row per accepted student. Fields used: see 9A.3.20. Physical/logical
definitions not staged.

### 12.21 WRKFIL -- SMS Text Work File
Output (write). One row per accepted student. Fields used: see 9A.3.21. Definition not
staged.

### 12.22 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CLASS_MASTER ||--o{ CLASS_SCHEDULE : "has schedule periods"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "taught by"
    CLASS_MASTER }o--|| SCHOOL : "run at"
    CLASS_MASTER }o--|| COURSE_UNIT : "offers"
    CLASS_MASTER ||--o{ STUDENT_ENROLLMENT : "enrolls"
    STUDENT_ENROLLMENT }o--|| STUDENT_MASTER : "student is"
    STUDENT_MASTER ||--o| STUDENT_EXT_MASTER : "has extended profile"
    STUDENT_EXT_MASTER }o--o{ HOUSEHOLD_PHONE_HISTORY : "household contacts"
    SCHOOL ||--o{ OPENING_HOURS : "operates"
    OPENING_HOURS ||--o{ OPERATING_DAY_SLOT : "day slots"
    SCHOOL ||--o{ SCHOOL_CONTACT : "has SMS contacts"
    CLASS_MASTER ||--o{ SMS_RECIPIENT_DETAIL : "generates batch"
    SMS_RECIPIENT_DETAIL ||--|| SMS_TEXT_WORK : "text for"
```

(Full entity attribute definitions: section 9A.2 and SST991-ERD.md.)

## 13. Data Flow

1. **Entry:** IBM i user profile -> SGM580 -> school user ID, access level, cancel code
   -> controller; school user ID and (zero) default school -> SST991.
2. **Initialization:** MENUCTL -> screen identifiers; OPTIONE (0183) -> SMS balance;
   OPTIONS (8220) -> age limit; DATE10/DAT507 -> system date (DDMMYYYY and YYYYMMDD);
   MKTSMT (38) -> template text for display.
3. **Screen 1 inputs:** class number (user/SGM602), leave type (user/STC841), cancel and
   resume date/time (user + defaults), contact (GETPHN/SST862).
4. **Screen 1 lookups per pass:** SGMCLS (validate) -> school, course unit, actual
   dates; SGM527 (authority); SGMCLJ/SGMCLJL1 (schedule/teacher); STCMSX (teacher name);
   TBLSTR (school name); SGMCCU (course unit); STCLVT (leave); SGM525/DAT506/DAT512/
   INVCAL/TBLF04 (date validation, day of week); SGMOPN/SGMOPD (operating hours);
   MKTSMT (status + text); MKTSTE (contact).
5. **Subfile build (LDSFLE):** SSTMTML2 (enrolments) -> per student: SSTMSX (name),
   SSTMST (birth date -> SST509 age; mobile; household number), CHKMBL (mobile
   validation), SSTHHYL1 (household fallback), GETTYP (label).
6. **Accept:** selected rows -> WRKLBL (recipient detail) and WRKFIL (personalized text)
   run member; 'OK' + school number + text parts (256/203) -> controller.
7. **Dispatch:** controller variables + overridden work files -> SST895 (behaviour
   Unable to determine from source code).
8. **Cleanup:** DLTOVR + ZAPMBR remove all run artifacts.

## 14. User Interface Analysis

### 14.1 Screen 1 -- SCRN1 ("Send SMS To Inform Teacher On Leave")

| Field (business) | Entry | Business meaning / behaviour |
|---|---|---|
| Control centre / screen ID | Display | From MENUCTL |
| Date / Time | Display | System date (DDMMYYYY) and time |
| Error line | Display (red) | Current validation error (message table) |
| Class # | Numeric (8) | Class to inform; Cmd02 search (SGM602) |
| Leave Type | Alpha (2) | Cmd04 search (STC841, initial '88'); description shown |
| School Contact# | Alpha (20) | Cmd03 search (SST862); auto-filled when one 'S' contact |
| Name Appeared in SMS | Alpha (8) | Contact name embedded in the message |
| Class Cancel Date | Date DDMMYYYY | When the class is cancelled; day of week displayed |
| Class Cancel Time | Time HH:MM | Cancel time; schedule mismatch prompt |
| Class Resume Date | Date DDMMYYYY | When the class resumes; day of week displayed |
| Class Resume Time | Time HH:MM | Resume time; schedule mismatch prompt |
| Message (320 chars) | Display (yellow) | Assembled SMS text from template 38 |
| Notice | Display (pink) | "all SMS sent will be logged... responsible for the message contents" |
| Cmd keys | 01 Return, 02 Search Class #, 03 School Contact#, 04 Leave Type, 05 View Class Detail, 07 Accept | See section 3.2 |

### 14.2 Screen 2 -- SCRN2/SCRN3 ("Send SMS Message")

Class information block (display): class number, school name, course unit number and
description, actual commence date, actual end date, day, start/end times, teacher
number/name. Assembled message line (display).

Subfile row (SCRN3):

| Column | Entry | Business meaning |
|---|---|---|
| Sel | 'X' / blank | Recipient selection; locked/red when the student has no usable number |
| # | Display | Student number |
| Name | Display | Student name |
| Start Date | Display | Enrolment start (DDMMYYYY) |
| End Date | Display | Enrolment end (DDMMYYYY) |
| Mobile Phone From | Display (red when not own valid number) | Resolved recipient number |
| (contact type) | Display | Student / Father / Mother / Guardian |

Cmd keys: Cmd01 Return (to screen 1), Cmd03 Class Details (SGM601), Cmd07 Accept,
"Roll Keys to Page".

## 15. Reports

This module produces no printed or electronic report. Its output is a batch of
personalized SMS messages staged in work files and handed to the sending program
SST895. Confirmation of the send (if any) is produced downstream -- Unable to determine
from source code (SST895 not staged).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Target | Called from | Parameters (business) | Availability |
|---|---|---|---|
| SGM580 | SST991CL | 'SCH', AS/400 user, min level 1, (returns school user ID), (returns user level), 'SST991', (cancel code), (default school), (special level) | Available (staged) |
| MBRGET | SST991CL | (returns roll member name) | Available (CTLSRC, staged) |
| ADDMBR | SST991CL | 'WRKLBL' / 'WRKFIL', member name | Available (CTLSRC, staged) |
| ADDLFMBR | SST991CL | 'WRKLBLL1', 'WRKLBL', member name | Available (CTLSRC, staged) |
| SST991 | SST991CL | school user ID, default school (0), msg source/type/reference, (returns school), (returns text 1/2), (cancel code) | this module |
| SST895 | SST991CL | msg source, msg type, school, source type, text 1, text 2 | Not found |
| ZAPMBR | SST991CL | file name, member name (x3) | Available (CTLSRC, staged) |
| DATE10 | SST991 | (returns DDMMYYYY system date) | Available (CTLSRC, staged) |
| DAT507 | SST991 | date, 'DMY'/'YMD' formats | Available (CTLSRC, staged) |
| SGM602 | SST991 | default school, (returns class number) | Available (staged) |
| SST862 | SST991 | school number, blank phone, (returns phone + name) | Not found |
| STC841 | SST991 | '88' initial, (returns leave type) | Not found |
| SGM527 | SST991 | school user ID, class school, (returns Y/blank) | Available (staged) |
| GETALP | SST991 | numeric class, (returns alpha), 'L' | Available (MMSRC, staged) |
| TBLF04 | SST991 | table 'SZDAYC', day code, (returns description), (Y/N) | Available (MMSRC, staged) |
| SGM601 | SST991 | class number | Available (staged) |
| SGM525 | SST991 | date (DDMMYYYY), (returns Y=error) | Available (staged) |
| DAT506 | SST991 | date (DDMMYYYY), (returns Y=error + message) | Available (CTLSRC, staged) |
| DAT512 | SST991 | (returns century, YYMMDD), date (YYYYMMDD) | Available (CTLSRC, staged) |
| SST509 | SST991 | birth date, system date, (returns age) | Available (staged) |
| CHKMBL | SST991 | phone number, (returns Y=error) | Not found |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SST991FM | SCRN1, SCRN2 (SFLCTL), SCRN3 (SFL), SCRN4 | SST991 |

## 17. Error Handling

All in-module errors are user-level: the message table (35 entries) is displayed in the
red error line on the active screen and the screen redraws for correction; none of them
aborts the program. The full table (number, text, trigger) is reproduced in the Business
Rules Wiki section 10 and in BR-xxx references throughout this document.

Structural error handling:

- **Auth failure (SGM580 not 'OK'):** silent program end (no message) -- by design in the
  CLP.
- **Work-file creation:** ADDMBR/ADDLFMBR are retry-logic utilities (staged); a failure
  path inside them is Unable to determine from source code beyond their staged sources.
- **Subfile keying errors:** invalid Sel values are corrected in place (error 12) and the
  row is re-written with the selection cleared.
- **No fatal/abend handling is present** in SST991 itself; unexpected conditions (e.g. a
  program call failure) follow standard OPM behaviour -- Unable to determine from source
  code any specific recovery.
- **Cleanup is unconditional** in the CLP (END label reached from both success and user
  cancel paths).

## 18. Security

- **Entry:** SGM580 school user check ('SCH', minimum level 1, program 'SST991'); silent
  denial. SGM580 internals (staged): resolves the school user from the user preference
  file (MENUPRF) and school user file (SCHUSR), reads the user access level (SCHUAL),
  reads the program access level (SCHPAL, else minimum level), and compares levels.
- **Per-school:** SGM527 (staged) returns 'Y' only when a school user access record
  exists for the user + class school pair (SCHUAL); otherwise error 01 blocks the send.
  Because the default-school parameter is zero (see 23.2), this runs for every class.
- **Data exposure:** the subfile exposes student names, enrolment dates, and resolved
  mobile numbers (student or household) to any school user who passes the above checks;
  no finer-grained restriction is visible in the staged source.
- **Accountability:** SMS source tags ('1 '/'SCH'/'C') identify the module in downstream
  logging; the screen notice assigns content responsibility to the user. Actual logging
  is downstream (SST895, not staged).
- **Data protection:** per-run work-file members with mandatory cleanup prevent
  cross-run data leakage.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S609 To Inform Teacher on Leave] --> C[SST991CL controller]
    C --> A[SGM580 authority check]
    C --> B1[MBRGET]
    C --> B2[ADDMBR x2]
    C --> B3[ADDLFMBR]
    C --> P[SST991 interactive program]
    P --> P1[DATE10, DAT507]
    P --> P2[SGM602 class search Cmd02]
    P --> P3[SST862 contact search Cmd03]
    P --> P4[STC841 leave type search Cmd04]
    P --> P5[SGM601 class detail Cmd05]
    P --> P6[SGM527 school authority]
    P --> P7[SGM525, DAT506, DAT512 date utilities]
    P --> P8[TBLF04, GETALP]
    P --> P9[SST509 age, CHKMBL mobile check]
    C --> S[SST895 send and log, only if OK]
    C --> Z[DLTOVR and ZAPMBR x3 cleanup]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu (S609) | Entry point |
| 1 | SST991CL | Controller |
| 2 | SGM580, MBRGET, ADDMBR, ADDLFMBR, SST991, SST895, ZAPMBR | Auth, work files, main program, dispatch, cleanup |
| 3 | DATE10, DAT507, SGM602, SST862, STC841, SGM527, GETALP, TBLF04, SGM601, SGM525, DAT506, DAT512, SST509, CHKMBL | Helpers called by SST991 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SST991CL controller] --> AUTH[SGM580 authority]
    CLP --> WF[Work file utilities MBRGET ADDMBR ADDLFMBR ZAPMBR]
    CLP --> MAIN[SST991 main program]
    CLP --> SEND[SST895 dispatch, not staged]
    MAIN --> UI[SST991FM screens SCRN1-4]
    MAIN --> SEARCH[Search popups SGM602 SST862 STC841 SGM601]
    MAIN --> AUTH2[SGM527 school authority]
    MAIN --> DATEU[Date utilities DATE10 DAT507 SGM525 DAT506 DAT512]
    MAIN --> TBLU[Table utilities TBLF04 GETALP]
    MAIN --> VALID[Validators SST509 CHKMBL]
    MAIN --> FILES[Data files SGMCLS SGMCLJ STCLVT SSTMTML2 MKTSMT MKTSTE and others]
    MAIN --> WORK[Work files WRKLBL WRKLBLL1 WRKFIL]
    SEND --> WORK
```

## 21. Logical Architecture

- **Presentation:** OPM display file with two user screens (input + subfile) and an
  overlay; all validation errors surface in a single error line; command keys drive
  searches and actions.
- **Application:** one interactive program (SST991) with ten subroutines handling
  subfile loading, contact lookup, authority, operating-hours checks, date defaults, and
  household phone resolution; a CL controller (SST991CL) handling authentication,
  per-run work-file lifecycle, dispatch, and cleanup.
- **Data:** read-only access to 19 lookup/master files plus two transient per-run work
  files; no permanent records are created or updated by this module.
- **Integration boundary:** the SMS channel (SST895) is the only outbound integration
  point; it consumes the work-file batch and the message variables.

## 22. Diagram Index

| # | Diagram | Section | File (to be rendered) |
|---|---|---|---|
| 1 | Process Flow | 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency | 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | 12.22 / 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- SST991.RPG is 1379 lines with a single mainline EXFMT loop re-running a ~500-line
  validation sequence on every Accept key press; ten BEGSR subroutines; roughly 35
  distinct error messages and a dozen+ indicators driving display states. The control
  flow is heavy (nested DOW loops, GOTO-tag structure) and would be high-risk to modify
  without the indicator map.
- The controller is small (50 lines) but critical: it owns the work-file lifecycle and
  the dispatch decision.

### 23.2 Notable Patterns

- **Silent auth denial:** SGM580 failure ends the program with no message (family-wide
  CLP pattern).
- **Roll-member work files:** MBRGET/ADDMBR/ADDLFMBR/OVRDBF/ZAPMBR per-run isolation
  (family-wide batch pattern).
- **Default-school parameter passed as zero:** SGM580's INOUT school parameter is never
  populated, so the "if different school" branch always executes and SGM602 receives a
  zero school. Documented as a quirk, not corrected (matches other family CLPs; see
  BR-007).
- **System time computed late:** the current HHMM (WTIME) is computed only in the
  screen-2 accept step, yet the "time must be after system time when the date is today"
  validations (errors 16/28) run earlier in the screen-1 loop where the field is still
  zero. As staged, past times on the day are not reliably rejected at entry.
- **Acknowledgeable mismatch prompts:** indicators 69 ("schedule match confirmed") make
  errors 19/30 one-time prompts rather than hard blocks.
- **Two-part SMS storage** (256 + 203 chars) matching the downstream channel's split.

### 23.3 Missing Documentation

- No staged sources for SST895 (dispatch/logging), SST862 (contact search), STC841
  (leave type search), CHKMBL (mobile validation), DAT513 (next-day calendar helper --
  called by the date-default routines). All are marked Not found in Appendix A; related
  behaviour is documented as "Unable to determine from source code."
- No staged physical file definitions for WRKLBL/WRKLBLL1/WRKFIL; layouts inferred from
  program usage.
- The option records (OPTIONE key 0183, OPTIONS key 8220) have no staged definitions;
  meaning inferred from keys and code comments.

### 23.4 Commented-out / removed code

All changes are dated in-line with 3-5 digit change codes (DDMMYY style). A line is
commented out only when column 7 holds '-' or '*'; characters in columns 1-5 are
change markers, not comments.

- **F-spec `*STHHD` commented out (25112, line 33):** the old household master file spec
  was retired when the household phone source moved to the SSTHHYL1 history logical.
- **`Z-ADDSCJSTI RETIME` and `EXSR NXTLES` lines (lines 359, 367, legacy):** superseded
  by the 27/01/2011 (TEE) logic that applies the next-lesson default only when the
  resume date is zero.
- **`MOVELSSPAGR PHONE` (line 1019, legacy):** the full +65-prefixed number is now
  validated directly (HPHONE/APHONE subfields) before stripping.
- **Old `*STHHD` chain (25112, lines 1053-1055):** replaced by `EXSR GETHHY`.
- **NXTLES early-exit (`GOTO DONE` when DATBAK < ZCANC6, line 1230, legacy) and the
  `DATBAK IFGE` check (line 1233):** commented out; the loop now scans forward for the
  second matching day.
- **GETTYP `C*` line (line 1326):** a genuine empty comment; the `C ENDIF` at line 1336
  is active code (column 7 blank; change marker in columns 1-5) closing the Guardian
  branch.
- **Message 15 ("Replacement time must not be blank."):** present in the table but not
  referenced by active code (resume blank-time uses message 26).

The following lines were previously misread as commented out; byte verification shows
column 7 is blank and the columns 1-5 text is a change marker, so they are ACTIVE:
lines 999-1010 (age-limit branch; now BR-018) and lines 1060-1063 (blank household
number de-select; covered by BR-015).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SGMCLS | Class master | Available (file referenced; definition not staged) |
| SGMCLJ | Class schedule | Available (referenced) |
| SGMCLJL1 | Schedule logical | Available (referenced) |
| STCLVT | Leave type master | Available (referenced) |
| STCMSX | Teacher master | Available (referenced) |
| SGMCCU | Course unit | Available (referenced) |
| TBLSTR | School master | Available (TBLSTR.pf staged) |
| SGMOPN / SGMOPD | Operating hours | Available (referenced) |
| SSTMSX / SSTMST | Student master / extended | Available (referenced) |
| SSTMTML2 | Student class enrolment | Available (referenced) |
| SSTHHYL1 | Household phone history | Available (referenced) |
| MKTSMT | SMS template | Available (referenced) |
| MKTSTE | School contact | Available (referenced) |
| INVCAL | Inventory calendar | Available (referenced) |
| MENUCTL | Menu control | Available (CTLSRC family, referenced) |
| OPTIONE / OPTIONS | Option records 0183 / 8220 | Available (referenced; definitions not staged) |
| WRKLBL / WRKLBLL1 / WRKFIL | Run work files | Not found (definitions not staged; usage proven) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority | Available (staged) |
| SGM527 | School access authority | Available (staged) |
| MBRGET | Roll member name | Available (CTLSRC, staged) |
| ADDMBR | Add member | Available (CTLSRC, staged) |
| ADDLFMBR | Add logical member | Available (CTLSRC, staged) |
| ZAPMBR | Delete member | Available (CTLSRC, staged) |
| DATE10 | System date | Available (CTLSRC, staged) |
| DAT507 | Date conversion | Available (CTLSRC, staged) |
| DAT506 | Year range check | Available (CTLSRC, staged) |
| DAT512 | Century/YYMMDD split | Available (CTLSRC, staged) |
| DAT513 | Next-day calendar helper | Not found |
| SGM525 | DDMMYYYY format check | Available (staged) |
| SGM601 | Class detail popup | Available (staged) |
| SGM602 | Class number search | Available (staged) |
| SST509 | Age calculation | Available (staged) |
| GETALP | Alpha conversion | Available (MMSRC, staged) |
| TBLF04 | Table lookup | Available (MMSRC, staged) |
| SST862 | School SMS contact search | Not found |
| STC841 | Teacher leave type search | Not found |
| CHKMBL | Mobile number validation | Not found |
| SST895 | SMS send/dispatch and logging | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST991FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

21 dependencies: 16 Available (incl. CTLSRC/MMSRC utilities), 5 Not found (SST895,
SST862, STC841, CHKMBL, DAT513). Work file definitions additionally Not found (counted
under A.1).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST991CL.CLP | 50 | 01_SOURCE_FILE\SST991CL_To_Inform_Teacher_on_Leave\SST991CL.CLP |
| SST991.RPG | 1379 | 01_SOURCE_FILE\SST991CL_To_Inform_Teacher_on_Leave\SST991.RPG |
| SST991FM.DSPF | 247 | 01_SOURCE_FILE\SST991CL_To_Inform_Teacher_on_Leave\SST991FM.DSPF |

Full text of each file is in the staged source folder (not reproduced here).

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md); S601-S765 batch spec (S601_S765_DOC_BUILD_INSTRUCTIONS.md) with S401-S450 shared standard sections 1-8 |

## Appendix D: Program Call Matrix

### D.1 SST991CL.CLP

| Target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority ('SCH', 1, 'SST991') | 01_SOURCE_FILE\_SUBPROGRAMS |
| MBRGET | Roll member name | 01_SOURCE_FILE\_SUBPROGRAMS |
| ADDMBR | Add WRKLBL / WRKFIL member | 01_SOURCE_FILE\_SUBPROGRAMS |
| ADDLFMBR | Add WRKLBLL1 member | 01_SOURCE_FILE\_SUBPROGRAMS |
| SST991 | Main program | this module folder |
| SST895 | Dispatch/logging (on 'OK') | Not staged |
| ZAPMBR | Delete members (x3) | 01_SOURCE_FILE\_SUBPROGRAMS |

### D.2 SST991.RPG

| Target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date DDMMYYYY | 01_SOURCE_FILE\_SUBPROGRAMS |
| DAT507 | Date conversions (many calls) | 01_SOURCE_FILE\_SUBPROGRAMS |
| SGM602 | Class number search (Cmd02) | 01_SOURCE_FILE (staged) |
| SST862 | School SMS contact search (Cmd03; called twice) | Not staged |
| STC841 | Leave type search (Cmd04) | Not staged |
| SGM527 | School authority (user + class school) | 01_SOURCE_FILE\_SUBPROGRAMS |
| GETALP | Class number to alpha (error 03 message) | 01_SOURCE_FILE\_SUBPROGRAMS |
| TBLF04 | Day-of-week description ('SZDAYC'; 4 calls) | 01_SOURCE_FILE\_SUBPROGRAMS |
| SGM601 | Class detail popup (Cmd05; screen 2 Cmd03) | 01_SOURCE_FILE (staged) |
| SGM525 | DDMMYYYY validation (cancel and resume) | 01_SOURCE_FILE (staged) |
| DAT506 | Year-range validation (cancel and resume) | 01_SOURCE_FILE\_SUBPROGRAMS |
| DAT512 | Century + YYMMDD for calendar keys (3 calls) | 01_SOURCE_FILE\_SUBPROGRAMS |
| SST509 | Student age (birth date, system date) | 01_SOURCE_FILE (staged) |
| CHKMBL | Mobile validation (student and household numbers) | Not staged |

---

End of document.
