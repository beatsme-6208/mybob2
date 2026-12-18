# Teacher Leave Application (Hour)
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher Leave
Application (Hour) module (STC705CL/STC705) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make a
definitive claim.

Important scope note: this module is a MULTI-STEP workflow. The CL controller (STC705CL)
chains five programs: STC705 (stage 1, teacher and leave type selection), then STC706,
STC713, STC711, and STC712 (stages 2 to 5). Only the stage-1 program (STC705) and the
controller (STC705CL) have source available in the staged library. The behaviour of stages
2 to 5 is therefore described only to the extent the controller's parameter list allows, and
marked "Unable to determine from source code" where it does not.

**DDS screen references:** SCRN1 (teacher number + leave type entry) -- confirmed from local
read of STC705FM.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entity)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The Teacher Leave Application (Hour) module lets a school administrator apply, for one of
the school's teachers, a leave period measured in HOURS (for example part of a day). The
application goes through a multi-step on-screen workflow driven by the controller program
STC705CL:

| Stage | Program | Known Purpose (from controller parameters) |
|---|---|---|
| 1 | STC705 | Select the teacher and the leave type. The leave type must exist, be active, and be measured in HOURS. |
| 2 | STC706 | Accepts a class unit flag, leave start date, leave end date, fee time (hours), and remarks; returns a key code. |
| 3 | STC713 | Accepts the same working data plus a return key code. Purpose: Unable to determine from source code. |
| 4 | STC711 | Accepts the same working data, the entitlement year-month, and remarks, plus a return key code. Purpose: Unable to determine from source code. |
| 5 | STC712 | Accepts the same working data (no return key). Purpose: Unable to determine from source code; this is the final stage of the workflow. |

The controller creates two temporary work files (with their logical views) for the duration
of one application session, so that data entered at each stage can be passed between the
stages. The exact meaning of the records stored in those work files is
"Unable to determine from source code" (the work-file definitions are not staged).

Source program stamps show the module was created in January 2013 (TEECH) and amended
notably in November 2013 (block a new application while one is pending), July 2014 (add
leave entitlement record check), and June 2018 (restrict to hourly leave types only, read
the leave description from the Leave Type table).

| Property | Value |
|---|---|
| Module Name | Teacher Leave Application (Hour) |
| Primary Program | STC705 |
| Controller | STC705CL |
| Screen File | STC705FM |
| DDS Record Formats | SCRN1 (teacher number + leave type) |
| Primary Database Files | STCAPL (leave application header), STCREL (leave application detail) -- read-only in stage 1 |
| Reference Files | STCMST (teacher master), STCEMT (leave entitlement master), STCETL (leave entitlement), STCLVT (leave type), SCHUALL1 (user default school) |
| Business Area | Music School Administration -- Teacher Leave |

---

## 2. How to Access This Module

This module is accessed from the Teacher Leave area of the Music School Administration
menu. The exact menu option number is not present in the staged source. Access requires a
registered School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Teacher Leave menu area |
| 3 | Select "Teacher Leave Application (Hour)" |
| 4 | The system silently checks the School User registration and access level |
| 5 | If authorised, the teacher/leave-type selection screen (SCRN1) opens |

---

## 3. User Stories

The full stories are in `STC705-User-Stories.md`. Titles only:

1. US-001: Secure Access to Teacher Leave Application (Hour)
2. US-002: Pick the Teacher for the Leave Application
3. US-003: Pick a Valid Hourly Leave Type
4. US-004: Be Stopped When the Teacher Cannot Apply
5. US-005: Be Stopped When a Same-Type Leave Is Already Pending
6. US-006: Continue the Application Through the Later Stages
7. US-007: Cancel or Step Back Without Leaving Half-Used Temporary Data

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The controller (STC705CL) calls the shared authority gate SGM580 before any
screen is shown, passing the program name 'STC705'. If the gate does not return 'OK', the
controller ends immediately and no screen appears.

**Source:** STC705CL lines 36-39 (RTVUSRPRF + CALL SGM580 'SCH' ... GOTO END).

---

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1, hardcoded in the
controller.

**Source:** STC705CL line 7 (&MINLVL VALUE(1)).

---

### BR-003: The Application Is a Five-Stage Workflow With Roll-Back

**Rule:** A leave application is built in five sequential stages (STC705, STC706, STC713,
STC711, STC712). Each stage returns a key code to the controller. If a stage after stage 1
is cancelled, the controller returns to the PREVIOUS stage (not to the menu). Only stage 1
can end the whole module (return key 'KA' -> program end).

**Detail:** STC706 cancel -> back to STC705. STC713 cancel -> back to STC706. STC711
cancel -> back to STC713. STC712 is the final stage (no return key declared).

**Source:** STC705CL labels START1/START2/START3 and the three GOTO statements.

---

### BR-004: Temporary Work Files Are Created Per Session and Always Cleared

**Rule:** Before stage 2 starts, the controller creates session-specific members of two
temporary work files (plus three logical views) with unique member names, overrides the
files to those members, and removes all members both at the end of a successful application
and when the user cancels from stage 2.

**Detail:** Files: WRKTML (views WRKTMLL1) and WRKREG (views WRKREGL1 and WRKREGL5).
Member names come from the shared MBRGET utility. The business meaning of the records
stored in these files is Unable to determine from source code (file definitions not staged).

**Source:** STC705CL lines 47-65 (create) and lines 71-78 / 98-104 (cleanup at CLEARF).

---

### BR-005: Teacher Number Must Be Entered

**Rule:** The teacher number cannot be zero when the user attempts to accept stage 1.

**Business Impact:** Error "Teacher# cannot be BLANK." is shown on SCRN1.

**Source:** STC705 lines 165-168 (TCHR# IFEQ 0 -> ERR,03, *IN21).

---

### BR-006: Teacher Must Exist in the Teacher Master

**Rule:** The entered teacher number must match a record in the Teacher Master (STCMST).

**Business Impact:** Error "Teacher Record not exist, please check." is shown on SCRN1.

**Source:** STC705 lines 170-175 (CHAIN STCMST -> ERR,01).

---

### BR-007: Leave Type Must Be Entered

**Rule:** The leave type (2 characters) cannot be blank when the user attempts to accept
stage 1.

**Business Impact:** Error "Leave Type must not be BLANK." is shown on SCRN1.

**Source:** STC705 lines 190-193 (ETYPE IFEQ *BLANKS -> ERR,04, *IN22).

---

### BR-008: Leave Type Must Exist in the Leave Type Table

**Rule:** The leave type must be a defined code in the Leave Type table (STCLVT).

**Business Impact:** Error "Invalid Entitlement Type entered." is shown and the leave
description is cleared.

**Source:** STC705 lines 195-201 (CHAIN STCLVT not found -> ERR,05).

---

### BR-009: Leave Type Must Be Active

**Rule:** The leave type's status must be 'A' (active). An inactive leave type cannot be
used for a new application.

**Business Impact:** Error "Leave type is not active.Not allow to apply." is shown.

**Source:** STC705 lines 204-208 (SLVSTS IFNE 'A' -> ERR,10).

---

### BR-010: Leave Type Must Be Measured in Hours

**Rule:** This module accepts only leave types whose unit of measure is 'H' (hour). Leave
types measured in other units must be applied through another module (for example Teacher
Leave Application (Day), STC772).

**Business Impact:** Error "Leave type must be HOURLY." is shown.

**Source:** STC705 lines 209-213 (SLVUOM IFNE 'H' -> ERR,09); program header stamp 180618
"Only hourly allow to apply".

---

### BR-011: Teacher Must Have a Leave Entitlement Master Record

**Rule:** The teacher must have a setup record in the Teacher Leave Entitlement Master
(STCEMT). A teacher without entitlement master setup cannot apply for leave.

**Business Impact:** Error "Teacher Leave Entitlement Record not SETUP, please check." is
shown.

**Source:** STC705 lines 235-240 (CHAIN STCEMT -> ERR,06).

---

### BR-012: Teacher Must Have an Entitlement Record for the Chosen Leave Type

**Rule:** The teacher must have a Teacher Leave Entitlement (STCETL) record for the
combination of teacher number and leave type.

**Business Impact:** Error "Teacher Leave Entitlement Record not exist, please check." is
shown.

**Source:** STC705 lines 243-248 (CHAIN STCETL on teacher + leave type key -> ERR,08);
stamp 110714 "Add check on leave entitlement master".

---

### BR-013: No New Application While a Same-Type Leave Is Pending for the User's School

**Rule:** A new application is not allowed if the teacher already has a leave application
that contains detail records still in "Waiting" status (SCRSTS='W') for the SAME leave
type, at the default school of the signed-in user. Voided applications (status 'V') are
ignored.

**Detail:** The user's default school is resolved from the School User register (SCHUALL1,
key = user number + 'Y'). If the user has no default school, the pending check effectively
never matches (the stored school on the detail is compared against zero). The check was
added 28 Nov 2013 and narrowed to the same leave type and the user's default school in the
180618 amendment.

**Business Impact:** Error "Teacher has Leave Pending for Approval in your school." is
shown; the user must wait for the pending application to be approved, voided, or otherwise
closed.

**Source:** STC705 lines 252-279 (STCAPLL1 scan + STCREL scan; YTRNUM ANDEQ SCCSTR); stamps
28 Nov 2013 and 180618.

---

### BR-014: Teacher Display Name Is Assembled From the Teacher Master

**Rule:** The teacher's display name is not entered; it is assembled from the three stored
name parts (family name, last name, other name) of the Teacher Master record by the shared
name-assembly program SST508 and shown read-only on SCRN1.

**Source:** STC705 subroutine RTRNAM (lines 298-306, CALL SST508).

---

### BR-015: System Date Is Fetched With Century and Converted to Year-Month-Day

**Rule:** The screen date comes from the shared utility DAT508 (system date with century)
and is converted to year-month-day order by DAT507 for all internal date work. Dates are
stored and compared in 8-digit numeric year-month-day form.

**Source:** STC705 lines 65-75 (CALL DAT508, CALL DAT507 DMY->YMD, Z-ADD OTDATE CURDTE).

---

### BR-006a: Teacher "No Longer Active" Check Is No Longer Enforced at This Stage

**Rule:** An older check that rejected teachers whose quit date had passed (error "Teacher
is no longer ACTIVE.") is commented out in stage 1. Whether the check now happens in a
later stage is Unable to determine from source code (stage-2+ programs not staged).

**Source:** STC705 lines 178-182 (commented block, ERR,02); STC746 header stamp 160714
"Remove check on quit date, move to next prog" (same family pattern).

---

## 5. Process Flow

1. User selects "Teacher Leave Application (Hour)" from the menu.
2. Controller STC705CL checks School User authority (SGM580, min level 1, program 'STC705').
   - Not authorised: program ends silently, user returns to the menu.
   - Authorised: stage 1 screen (SCRN1) opens.
3. On SCRN1 the user can:
   - Cmd01 (Return): end the whole module.
   - Cmd02 (Srch Teacher): open the common teacher search; selecting a teacher fills the
     Teacher Number and shows the teacher's name.
   - Cmd03 (Srch Leave Type): open the leave type search (level code '88'); selecting an
     entry fills the Leave Type and its description.
   - Enter: re-display the screen (the acceptance path runs the full validation; if
     validation passes but Cmd07 was not pressed the screen is shown again).
   - Cmd07 (Accept): run all validations; on success stage 1 completes and the controller
     moves to stage 2 (STC706).
4. Stage-1 validations (in order): teacher not blank -> teacher exists -> leave type not
   blank -> leave type exists -> leave type active -> leave type hourly -> entitlement
   master exists -> entitlement record exists -> no pending same-type leave at the user's
   default school.
5. Controller creates session work files (WRKTML, WRKTMLL1, WRKREG, WRKREGL1, WRKREGL5).
6. Stage 2 (STC706): leave period and hours entry (class unit, start date, end date, fee
   time, remarks, entitlement year-month are passed as working data).
   - Cancel: work files are cleaned up and the user returns to stage 1.
7. Stage 3 (STC713) -> cancel returns to stage 2.
8. Stage 4 (STC711) -> cancel returns to stage 3.
9. Stage 5 (STC712): final stage. Afterwards the controller removes all temporary work
   file members and ends.

Stages 2 to 5: "Unable to determine from source code" beyond the parameter interfaces above.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher Number (accept) | Must not be zero | "Teacher# cannot be BLANK." |
| V-002 | SCRN1 | Teacher Number (accept) | Must exist in Teacher Master | "Teacher Record not exist, please check." |
| V-003 | SCRN1 | Leave Type (accept) | Must not be blank | "Leave Type must not be BLANK." |
| V-004 | SCRN1 | Leave Type (accept) | Must exist in Leave Type table | "Invalid Entitlement Type entered." |
| V-005 | SCRN1 | Leave Type (accept) | Status must be active ('A') | "Leave type is not active.Not allow to apply." |
| V-006 | SCRN1 | Leave Type (accept) | Unit of measure must be Hour ('H') | "Leave type must be HOURLY." |
| V-007 | SCRN1 | Teacher (accept) | Entitlement master record must exist | "Teacher Leave Entitlement Record not SETUP, please check." |
| V-008 | SCRN1 | Teacher + Leave Type (accept) | Entitlement record must exist | "Teacher Leave Entitlement Record not exist, please check." |
| V-009 | SCRN1 | Teacher + Leave Type (accept) | No pending ('W') same-type leave at user's default school | "Teacher has Leave Pending for Approval in your school." |

---

## 7. Data Entities

### Teacher Leave Application Header (STCAPL)

**Purpose:** One record per teacher leave application. Stage 1 reads it read-only to
enforce the pending-leave rule. Created in a later workflow stage.

| Business Field Name | Description | Rule |
|---|---|---|
| Application Number | Unique number of the application | Referenced from detail records |
| Teacher Number | Teacher the application belongs to | Part of the logical key used in stage 1 |
| Leave Type | 2-character leave type code | Validated against Leave Type table |
| Start Date / End Date | Leave period (year-month-day numeric) | Shown on later screens |
| Status | Lifecycle status; 'V' = voided | Voided applications are ignored by the pending check |
| Remarks | Free text (up to 80 characters) | -- |

### Teacher Leave Application Detail (STCREL)

**Purpose:** Class/detail records attached to an application. Stage 1 reads it read-only:
a detail with status 'W' (waiting) makes the application "pending".

| Business Field Name | Description | Rule |
|---|---|---|
| Application Number | Links to the header | Scan key in stage 1 |
| Status | 'W' = waiting, 'V' = voided | Only 'W' triggers the pending block |
| School Number | School of the relieved class | Compared against the user's default school |

### Teacher Master (STCMST)

**Purpose:** Register of teachers. Used for the existence check and to assemble the
display name. (An older teacher file STCMSX exists in the system and is used by the
sibling no-pay module STC746, but not by STC705.)

### Teacher Leave Entitlement Master (STCEMT)

**Purpose:** One setup record per teacher, indicating that leave entitlement is set up for
the teacher. Its fields are Unable to determine from source code (file definition not
staged).

### Teacher Leave Entitlement (STCETL)

**Purpose:** Entitlement amounts per teacher, leave type, and period. Keyed on teacher
number + leave type (as chained by stage 1). Fields are Unable to determine from source
code (file definition not staged).

### Leave Type Table (STCLVT)

**Purpose:** Master of leave types. Stage 1 reads the description (SLVDSC), status
(SLVSTS) and unit of measure (SLVUOM).

| Business Field Name | Description |
|---|---|
| Leave Type | 2-character code (key) |
| Leave Description | Shown in blue next to the type on SCRN1 |
| Status | 'A' = active |
| Unit of Measure | 'H' = hour (only unit accepted by this module) |

### School User (SCHUALL1 logical)

**Purpose:** Resolves the signed-in user's default school number for the pending-leave
check (key = user number + 'Y').

### Session Work Files (WRKTML, WRKREG + logicals)

**Purpose:** Temporary per-session storage passed between workflow stages. Business
meaning: Unable to determine from source code (definitions not staged).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1, PRGNM='STC705') | Available |
| STC706 | Stage 2 -- leave period/hours entry | Not found (not in staged source) |
| STC713 | Stage 3 -- workflow step | Not found (not in staged source) |
| STC711 | Stage 4 -- workflow step | Not found (not in staged source) |
| STC712 | Stage 5 -- final workflow step | Not found (not in staged source) |
| MBRGET | Next available work-file member name | Available (CTLSRC) |
| ADDMBR | Add member to physical work file | Available (CTLSRC) |
| ADDLFMBR | Add member to logical work file | Available (CTLSRC) |
| ZAPMBR | Remove work-file member | Available (CTLSRC) |
| STC501 | Common teacher search (Cmd02) | Available |
| STC841 | Leave type search, level '88' (Cmd03) | Not found (not in staged source) |
| SST508 | Assemble teacher display name from three name parts | Available |
| DAT508 | System date with century | Available |
| DAT507 | Date format conversion (DMY<->YMD) | Available (CTLSRC) |

### Database Files Used

| File | Library | Access Type | Notes |
|---|---|---|---|
| STCAPL | SCSRC | Read (logical STCAPLL1, pending check) | Leave application header |
| STCREL | SCSRC | Read (pending check) | Leave application detail |
| STCMST | SCSRC | Read | Teacher existence + name |
| STCEMT | SCSRC | Read | Entitlement master check |
| STCETL | SCSRC | Read | Entitlement record check |
| STCLVT | SCSRC | Read | Leave type existence / active / hourly / description |
| SCHUALL1 | SCSRC | Read | User default school |
| MENUCTL | CTLSRC | Read | Screen header |
| WRKTML / WRKTMLL1 | Unknown | Read/Write (via controller override) | Session work file; definition not staged |
| WRKREG / WRKREGL1 / WRKREGL5 | Unknown | Read/Write (via controller override) | Session work file; definition not staged |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from STC705CL with MINLVL=1 and PRGNM='STC705' |
| Access level | Hardcoded as 1 in STC705CL; requires a source change to modify |
| Record locking | No locks are taken in stage 1 (all file opens are read) |
| Delete/update protection | Stage 1 performs no updates; the pending-leave rule (BR-013) is the main gate against duplicate applications |
| School scope | The pending check is limited to the signed-in user's DEFAULT school; a user with a different default school could pass the same check for the same teacher/leave type |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements, 60 characters
each).

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Teacher Record not exist, please check." | Teacher number not found in Teacher Master | SCRN1 row 20 |
| ERR,2 | "Teacher is no longer ACTIVE." | Defined but NOT used by any active code (check commented out) | -- |
| ERR,3 | "Teacher# cannot be BLANK." | Teacher number is zero on accept | SCRN1 row 20 |
| ERR,4 | "Leave Type must not be BLANK." | Leave type is blank on accept | SCRN1 row 20 |
| ERR,5 | "Invalid Entitlement Type entered." | Leave type not in Leave Type table | SCRN1 row 20 |
| ERR,6 | "Teacher Leave Entitlement Record not SETUP, please check." | No entitlement master record for the teacher | SCRN1 row 20 |
| ERR,7 | "Teacher has Leave Pending for Approval in your school." | Pending same-type leave at user's default school | SCRN1 row 20 |
| ERR,8 | "Teacher Leave Entitlement Record not exist, please check." | No entitlement record for teacher + leave type | SCRN1 row 20 |
| ERR,9 | "Leave type must be HOURLY." | Leave type unit of measure is not 'H' | SCRN1 row 20 |
| ERR,10 | "Leave type is not active.Not allow to apply." | Leave type status is not 'A' | SCRN1 row 20 |

> **Note:** ERR,2 through ERR,10 use "not SETUP"/"not exist" wording; ERR,10 contains no
> space after the period ("active.Not"). Both are preserved verbatim as in source.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Stages 2 to 5 are not in the staged source | STC706, STC713, STC711, STC712 could not be read. Their exact screens, validations, and the database records they create are "Unable to determine from source code". Any migration must retrieve these members before the module can be fully re-implemented. | BR-003 |
| Session work file definitions missing | WRKTML and WRKREG (and their logicals) are not staged. Their record layouts are unknown, so the data flowing between stages cannot be fully documented. | BR-004 |
| Leave type search program missing | STC841 (Cmd03 popup) is not staged; its search options are undocumented. | BR-007/BR-008 |
| Pending check is school-scoped | The duplicate-leave block only considers details at the signed-in user's DEFAULT school. A pending application at another school (or a user with no default school) will not be blocked. | BR-013 |
| Teacher quit-date check removed from stage 1 | The "no longer ACTIVE" check is commented out in STC705; whether a later stage re-applies it is unknown. A quit teacher may be able to start an application. | BR-006a |
| ERR,2 defined but unused | The "Teacher is no longer ACTIVE." message exists only as a dead array entry. | -- |
| Cmd08 / Cmd09 are dead command handlers | The CF08/CF09 handlers in STC705 contain only commented-out calls (old SFC750 void-class and SFC738 add-class logic). The keys do nothing. | -- |
| Entitlement balance not checked in stage 1 | Stage 1 checks that entitlement records EXIST but not that there is sufficient balance; the balance check (if any) would live in stages 2-5, which are not staged. | BR-011/BR-012 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in STC705CL. | BR-002 |

---

## 12. Considerations for Modernisation

1. **Retrieve the missing stage programs.** STC706, STC713, STC711, STC712 (and the
   STC841 search) must be sourced before re-implementation; the application cannot be
   rebuilt from stage 1 alone.

2. **Replace the work-file session bag with a proper session context.** Five temporary
   file members are created, overridden, and torn down per application in the CLP. A
   modern implementation should pass a structured application object (or use temporary
   database objects with automatic cleanup) instead of CLP-managed work-file members.

3. **Widen the pending-leave guard.** The current guard is scoped to the user's default
   school and to exact leave-type match. A modern system should block on all pending
   overlaps for the teacher, regardless of which user or school is initiating.

4. **Make the "hourly only" rule data-driven.** The unit-of-measure test ('H') is coded
   per module. A single leave application screen that branches on the leave type's unit
   would remove the duplication between the hourly and daily modules.

5. **Re-introduce or confirm the teacher-active check.** The quit-date check was removed
   from stage 1 and moved (per a sibling module's amendment note) "to next prog". Confirm
   where it now runs and centralise the active-teacher validation.

6. **Make the access level configurable.** MINLVL=1 is hardcoded in the controller.

7. **Use built-in date functions.** DAT508 and DAT507 are shared external utilities;
   modern IBM i RPG IV handles these conversions natively.

---

*End of STC705 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC705_Teacher_Leave_Application_Hour\STC705FM.DSPF*
*Business rules traced to local source: STC705.RPG, STC705CL.CLP*
*Document standard: Business View v2 | December 2026*
