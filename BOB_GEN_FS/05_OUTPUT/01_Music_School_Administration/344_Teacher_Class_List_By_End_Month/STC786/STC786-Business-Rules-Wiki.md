# Teacher Class List By End Month
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki documents the business rules governing the **Teacher Class List By
End Month** module (module S344, program STC786 / controller STC786CL, written 28 Dec 2015
by Janice Tay). The module lets a school user select a class end month (YYYYMM), a school
(single, multi-selected, or all) and a course (single, multi-selected, or all), plus an
optional course level, and then print the teacher class list for that month -- either
immediately or scheduled. The school and course selections are written to private members
of two work files (WRKDLC and WRKDPT) that the background batch job (program STC787JQ)
later reads.

All statements are traceable to the staged source files:

- `STC786CL.CLP` -- CL controller (77 lines)
- `STC786.RPG` -- selection screen program (461 lines)
- `STC786FM.DSPF` -- display file, record format SCRN1 (102 lines)

Where the source cannot prove a behaviour, this document states "Unable to determine from
source code."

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

The Teacher Class List By End Month prints the class (teaching) list for a chosen class
end month. The user controls:

- Class end month: YYYYMM format; required.
- School: a single school code, a multi-selection of schools (via SST632), or blank for
  all schools.
- Course: a single course code, a multi-selection of courses (via SST640), or blank for
  all courses.
- Course level: an optional 2-digit level value carried to the batch job (no validation).

The interactive program (STC786) validates the input -- including a per-school user
authorisation check -- and on accept writes the school selection to WRKDLC and the course
selection to WRKDPT (private members of both files, one shared member name). The
controller (STC786CL) submits a background job **STC787JQ** with the selection flags,
course level, report month, and member name; the job can run immediately or at a scheduled
date and time. The job queue is taken from system option 9322 (looked up via MENU16).

## 2. How to Access This Module

- Menu name: **Teacher Class List By End Month** (S No 344; menu item 11 of the teacher
  reporting group).
- The menu calls the controller program **STC786CL**.
- The controller performs **no school-user authority gate** (no SGM580/GETUSR call):
  anyone who can reach the menu item opens the screen. School-level authorisation IS
  enforced on every key press inside the screen program (BR-004). See Known Gaps.

## 3. User Stories

Full acceptance criteria are in `STC786-User-Stories.md`.

- US-001: Access the Teacher Class List By End Month
- US-002: Set the class end month (required)
- US-003: Select schools for the listing
- US-004: Select courses for the listing
- US-005: Optionally set a course level
- US-006: Schedule or immediately run the listing
- US-007: Cancel the request and clean up
- US-008: Receive confirmation that the print job was submitted

## 4. Business Rules

### BR-001: No controller-level authority gate

STC786CL contains no call to SGM580 or any other user-authority program. The controller
only allocates the work-file members, calls the screen, and submits the job. Access
control relies on the menu hierarchy and on the in-screen school authorisation (BR-004).

Source: STC786CL.CLP (no authority call).

### BR-002: Private members are allocated for both work files

The controller obtains a free member name (MBRGET), adds it as a member of BOTH WRKDLC
(school selection) and WRKDPT (course selection) (ADDMBR x2), and overrides both files to
that member (OVRDBF x2). One member name serves both selections. On cancel, both members
are removed (ZAPMBR x2). On accept, the member name is passed to the batch job.

Source: STC786CL.CLP lines 33-37, 74-75.

### BR-003: Every school is checked against the user's authorised stores on each key press

On every key entry that does not exit the screen, the program blanks a flag and calls the
school-authority program (SGM527) with the current user number and the entered school
number. If SGM527 does not return 'Y', the error "You are not authorised to select this
school." is shown and the school field is highlighted. In multi-school mode the entered
school number is zero when SGM527 is called.

Source: STC786.RPG lines 100-110; ERR message 12.

### BR-004: The school must also be a valid, flagged school in the extended school table

After the authorisation check, the entered school number is chained against the extended
school table (TBLSTX). If the school is not found there, or its eligible flag (STBSCI) is
not 'Y', the error "This is not valid school code." is shown.

Source: STC786.RPG lines 112-119; ERR message 13.

### BR-005: Single school codes must exist in the school table

In single-school mode, the entered school number is chained against the school table
(TBLSTR). Found: the school name is displayed beside the field. Not found: "School
entered does not exist." is shown.

Source: STC786.RPG CHKSTR subroutine lines 367-382; ERR message 01.

### BR-006: Course codes must exist in the course master

In single-course mode, the entered course short name is chained against the course master
view (SGMCCTL1). Found: the course description is displayed. Not found: "Course code
selected does not exist." is shown. Blank course means all courses.

Source: STC786.RPG CHKCSE subroutine lines 386-402; ERR message 02.

### BR-007: Multi-selections write-protect their fields

- Cmd02 (Multi School): SST632 stores the chosen schools in the WRKDLC member. On
  selection the school field shows "Multi-selected" and is write-protected; on no
  selection the field is released ("(Blank = all)").
- Cmd03 (Multi Course): SST640 stores the chosen courses in the WRKDPT member. On
  selection the course field shows "Multi-selected" and is write-protected; on no
  selection it is released. The WRKDPT lock is released after the call.

Source: STC786.RPG lines 64-97; DSC messages; STC786FM.DSPF indicator-driven
ND/PR/UL on both fields.

### BR-008: The class end month is required and must be a valid YYYYMM

A blank month is rejected ("Report month must not be blank !"). The month is expanded to
the first day of the month (YYYYMMDD with day 01), converted from YMD to DMY, and
validated for calendar validity (SGM525 -> "Report month must be in YYYYMM format." on
failure) and year range (DAT506, which supplies its own error text). Note: the message
"Report month must be <= system month." (message 09) is defined but never used -- months
in the future are NOT actually blocked (see Known Gaps).

Source: STC786.RPG lines 124-163; ERR messages 07, 08, 09.

### BR-009: Run date and time are optional; both zero means run immediately

If both the run-at date and run-at time are zero, the job is submitted immediately. The
system date is displayed in the screen header.

Source: STC786.RPG lines 165-172; STC786CL.CLP lines 58-72.

### BR-010: The run-at date must be valid and not before the current date

When a run-at date is present: zero date with a non-zero time -> "Invalid Run at Date
entered."; the date is converted to 6-digit form (DAT505) and checked for calendar
validity (IDATE -> same message); its year is checked for range (DAT506, which supplies
the error text); and -- unlike some sibling modules -- the "cannot be before the current
date" check IS live here (the INIT subroutine is called at start-up, so the system
century/date comparison variables are populated): earlier century, or same century with an
earlier date -> "Run at Date cannot be before Current Date."

Source: STC786.RPG lines 176-234, INIT subroutine lines 406-441 (called at line 47); ERR
messages 03, 04.

### BR-011: The run-at time must be a valid 24-hour time

Zero time with a date -> "Run at Time can only be 0 if the Run at Date is blank."; time
outside 00:00:00-23:59:59, minutes or seconds over 59, or (same day as today) a time
earlier than the current system time -> "Invalid Run at Time entered." (this same-day
future check is live, as in BR-010).

Source: STC786.RPG lines 236-273; ERR messages 05, 06.

### BR-012: Accept writes both selections into the work files

On Cmd07 (Accept):
- Schools (unless multi-selected): single school -> one WRKDLC row (store key = school);
  blank school -> every school in TBLSTR that is flagged eligible in TBLSTX
  (STBSCI='Y') AND not closed before the month start (STBCDT = 0 or >= the report month's
  first day) gets one WRKDLC row (deduplicated by chaining the work file).
- Courses (unless multi-selected): single course -> one WRKDPT row keyed by course number
  (other key parts zero); blank course -> one row per course in the course master
  (deduplicated).
- Selection flags (MTRNUM / MCRSCD) are set to 'Y' whenever a selection was made or
  scanned; they travel to the batch job so the job knows whether to read the work files.
- The course level (WLVL) and report month (REPYM) are passed as parameters.

Source: STC786.RPG WRTDTA subroutine lines 291-363.

### BR-013: The batch job carries flags, level, month, and member name

After accept, the controller converts the month and level to character form and submits
job **STC787JQ** (note: batch program number differs from the module number -- family
quirk) calling program STC787JQ with (school-selection flag, course-selection flag, course
level, report month, member name), on the job queue from option 9322, immediately or with
SCDDATE/SCDTIME. MSGJOBQ posts a submission message with the padded job name 'STC787JQ  '.

Source: STC786CL.CLP lines 50-72.

### BR-014: Cancel removes both work-file members and submits nothing

Cmd01 (Return) sets the cancel code 'NK'; the controller removes both members (ZAPMBR for
WRKDPT and WRKDLC) and ends without submitting any job.

Source: STC786.RPG lines 59-62; STC786CL.CLP lines 42-44, 74-77.

### BR-015: Both work files are locked while the screen is open

WRKDLC and WRKDPT are both opened with automatic record locking.

Source: STC786.RPG F-specs lines 15-16 (both ... A).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Teacher Class List By End Month from menu] --> B[STC786CL allocates private members of WRKDLC and WRKDPT]
    B --> C[STC786 selection screen opens]
    C --> D{User action}
    D -->|Cmd02 Multi School| E[SST632 writes chosen schools to WRKDLC member]
    E --> C
    D -->|Cmd03 Multi Course| F[SST640 writes chosen courses to WRKDPT member]
    F --> C
    D -->|Cmd01 Return| G[Delete both work file members - no job submitted]
    D -->|Cmd07 Accept| H[SGM527 school authority check and validations]
    H -->|Invalid| I[Show error - stay on screen]
    I --> C
    H -->|Valid| J[Write school and course selections into work file members]
    J --> K[Submit job STC787JQ with flags, level, month and member name]
    K --> L[MSGJOBQ posts submission message]
```

## 6. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | School (any mode) | SGM527 must return 'Y' for the user + school | You are not authorised to select this school. |
| V2 | School (any mode) | Must exist in TBLSTX with flag STBSCI='Y' | This is not valid school code. |
| V3 | School (single) | Must exist in the school table | School entered does not exist. |
| V4 | Course (single) | Must exist in the course master | Course code selected does not exist. |
| V5 | Class end month | Required | Report month must not be blank ! |
| V6 | Class end month | Valid YYYYMM (calendar, via first-of-month expansion) | Report month must be in YYYYMM format. |
| V7 | Class end month | Year within allowed range (DAT506) | Text supplied by DAT506 |
| V8 | Class end month | "Must be <= system month" defined but NOT enforced | (message 09 never shown -- see Known Gaps) |
| V9 | Course level | No validation at all -- passed through | none |
| V10 | Run-at date | Nonzero when time present; valid calendar date; year in range | Invalid Run at Date entered. / DAT506 text |
| V11 | Run-at date | Not before current date (live check) | Run at Date cannot be before Current Date. |
| V12 | Run-at time | Nonzero with a date; 00:00:00-23:59:59; min/sec <= 59 | Run at Time can only be 0... / Invalid Run at Time entered. |
| V13 | Run-at time | Not earlier than current time on the same day (live check) | Invalid Run at Time entered. |

Errors are shown on row 20 of the screen; the offending field is highlighted; the user
corrects and re-submits.

## 7. Data Entities

### School Table (TBLSTR)

The list of schools. Provides the school name for display and enumerates all schools for
the all-schools case. Read-only.

### Extended School Table (TBLSTX)

A school extension table keyed by school number. Carries the eligible flag (STBSCI -- must
be 'Y' for the school to be selectable/listable) and a close/end date (STBCDT -- 0 or on/
after the report month start for the school to be included in the all-schools scan).
Read-only. (Physical definition not staged -- field semantics described from usage.)

### Course Master (SGMCCT, via SGMCCTL1)

The master list of courses; keyed view SGMCCTL1 by course short name. Course existence
check, description display, and the all-courses scan. Read-only.

### Work Delivery Selection (WRKDLC, multi-member work file)

Session-private holding of the selected school codes (key WSTORE; department key zero).

### Work Course Selection (WRKDPT, multi-member work file)

Session-private holding of the selected course numbers (6-part key ASNUM/IDEPT/ISDEPT/
ICLAS/ISCLAS/INUMBR; this module writes ASNUM only, others zero).

### System Control (MENUCTL) and Menu Prerequisite (MENUPRF)

Read-only: screen header (MENUCTL); the user's menu profile record looked up by the signed-
on user ID, from which the school user number (MENUSR) is taken (MENUPRF).

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| MBRGET | Obtain a free work-file member name | Not found (per batch instructions; staged mirror lists it as saved -- see Known Gaps) |
| ADDMBR | Add the member to WRKDLC and WRKDPT | Not found (per batch instructions; staged mirror lists it as saved -- see Known Gaps) |
| ZAPMBR | Remove the work-file members on cancel | Not found (per batch instructions; staged mirror lists it as saved -- see Known Gaps) |
| STC787JQ | Batch print program for the class list (job STC787JQ) | Not found |
| SST632 | School multi-selection; writes WRKDLC | Available |
| SST640 | Course multi-selection; writes WRKDPT | Available |
| SGM527 | Per-school user authority check | Available |
| MENU16 | Look up system option 9322 to obtain the job queue name | Available (CTLSRC) |
| MSGJOBQ | Post the job-submission message | Available (CTLSRC) |
| SGM525 | DDMMYYYY calendar validity check | Available |
| DAT507 | Date format conversion (YMD <-> DMY) | Available (CTLSRC) |
| DAT505 | 8-digit to 6-digit date conversion | Available (CTLSRC) |
| IDATE | 6-digit date validity | Available |
| DAT506 | Year-range validation; supplies error text | Available |
| DATCHG | Century/date split conversion | Available (CTLSRC) |
| DATGET | Current system date (6-digit) | Available (CTLSRC) |
| DAT508 | Current system date DDMMYYYY | Available |

### Database Files Used

| File | Role | Availability |
|---|---|---|
| TBLSTR | School table -- read only | Available |
| TBLSTX | Extended school table (flag + close date) -- read only | Available (physical definition not staged) |
| SGMCCTL1 (view over SGMCCT) | Course master -- read only | Available |
| MENUCTL | Screen header -- read only | Available (CTLSRC) |
| MENUPRF | Menu/user profile -- read only | Available (CTLSRC) |
| WRKDLC | School selection -- update, auto-locked | Available (MMSRC) |
| WRKDPT | Course selection -- update, auto-locked | Available (MMSRC) |

## 9. Security and Authorization

- No controller-level gate: STC786CL does not call SGM580/GETUSR.
- In-screen school authorisation IS enforced: SGM527 is called on every key press (with
  the school user number from MENUPRF and the entered school number); a non-'Y' result
  blocks the entry with "You are not authorised to select this school."
- TBLSTX eligibility (STBSCI='Y') adds a second school filter on every key press and on
  the all-schools scan.
- Session isolation: one shared private member name for both work files, passed to the
  batch job by name.

## 10. Error Messages

All messages are shown on row 20 of the screen (ERROR 60A, red).

| # | Message | Triggered when |
|---|---|---|
| 01 | School entered does not exist. | Single school not found in TBLSTR |
| 02 | Course code selected does not exist. | Single course not found in course master |
| 03 | Invalid Run at Date entered. | Schedule date zero (with time) or invalid calendar date |
| 04 | Run at Date cannot be before Current Date. | Schedule date earlier than today (live check) |
| 05 | Run at Time can only be 0 if the Run at Date is blank. | Schedule time zero with a date |
| 06 | Invalid Run at Time entered. | Time out of range / min or sec over 59 / same-day past time |
| 07 | Report month must not be blank ! | Class end month zero |
| 08 | Report month must be in YYYYMM format. | Month fails calendar validity (SGM525) |
| 09 | Report month must be <= system month. | DEFINED BUT NEVER USED (see Known Gaps) |
| 10 | Company entered does not exist. | Defined only -- never referenced |
| 11 | Please key in 1,2 or 3 only ! | Defined only -- never referenced (no level validation exists) |
| 12 | You are not authorised to select this school. | SGM527 did not return 'Y' |
| 13 | This is not valid school code. | School not found in TBLSTX or STBSCI not 'Y' |

## 11. Known Gaps and Business Risks

1. **No controller-level authority gate.** STC786CL never calls SGM580; access depends on
   menu reachability plus the in-screen SGM527 school check.
2. **Future months are not blocked.** Message 09 ("Report month must be <= system month")
   is defined but never referenced; the system month (WSYSYM) is computed at start-up but
   never compared with the entered month. The user can request a future month.
3. **Unused messages hint at removed rules.** Message 10 (company) and message 11
   ("Please key in 1,2 or 3 only !" -- evidently a course-level restriction) are defined
   but unused; the course level field (WLVL) is passed to the batch job with NO validation
   at all.
4. **Batch program name mismatch.** The module is STC786 but the job calls STC787JQ; the
   job name equals the program name (family quirk, consistent between both submission
   paths). STC787JQ source is not staged -- report layout and scope application are
   "Unable to determine from source code."
5. **Schedule-date hand-off format.** The 6-digit run date produced by DAT505 (DDMMYY)
   is copied to a 6-character variable and passed as SCDDATE without an explicit format
   (default CYYMMDD); digit layouts only coincide for some dates. Unable to determine from
   source code how the system in fact behaved for real dates.
6. **Dead command keys.** The display file declares CF04, CF05, and CF06 (N27); the RPG
   handles only Cmd01/02/03/07 (KA/KB/KC/KG). CF06 requires indicator 27, which is never
   set. These are leftover declarations.
7. **TBLSTX definition not staged.** The eligible-flag (STBSCI) and close-date (STBCDT)
   semantics are described from usage only.
8. **Member-management utilities not staged.** MBRGET/ADDMBR/ZAPMBR are marked "Not
   found" per the batch instructions (the local staging mirror lists them as saved --
   discrepancy noted; behaviour is described from the CLP call sites only).
9. **Commented-out `/* GOTO INTERACT */`** in the controller (line 46) -- a leftover from
   an earlier interactive-run design, same family quirk as STC598CL.

## 12. Considerations for Modernisation

- Add the standard school-user authority check (SGM580) at the controller, consistent with
  the reporting family.
- Decide whether future class end months should be blocked (message 09 suggests they were
  meant to be) and enforce or remove it.
- Validate the course level (message 11 suggests a 1/2/3 restriction once existed) or
  document the field as free-form.
- Fix the 6-digit schedule-date hand-off (native date types end to end).
- Remove dead command-key declarations and unused messages (09, 10, 11).
- Recover or re-document STC787JQ so the end-to-end class listing is auditable.
