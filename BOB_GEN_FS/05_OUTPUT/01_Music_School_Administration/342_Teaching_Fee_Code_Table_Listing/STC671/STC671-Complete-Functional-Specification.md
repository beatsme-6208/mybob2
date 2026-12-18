# STC671 -- Teaching Fee Code Table Listing
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 of this document |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 of this document |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 of this document |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.3 of this document |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

The **Teaching Fee Code Table Listing** (S342) prints the teaching fee code table according to
user-selected filters: course code (single, multi-selected, or all), course type (Group /
Individual / all), records-created date (from a date, or all), and record status (Active /
Inactive / all). The user can run the listing immediately or schedule it for a later date and
time.

The controller (STC671CL) authenticates the user via the school-user authority program
(SGM580, group SCH, minimum level 1 -- checked under program name 'SPM610', a family quirk),
allocates a private member of the WRKDPT work file, and overrides the work file to that
member. The selection screen (STC671) validates the input and, on accept, writes the course
selection into the work-file member. The controller then submits job **TCH_FEE** calling
**STC538JQ** with the filters plus the member name, on the job queue from system option 9322.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| STC671CL.CLP | 91 | CL controller: auth, work-file member allocation, job submission |
| STC671.RPG | 372 | Selection screen: validation, course selection, work-file write |
| STC671FM.DSPF | 99 | Display file, record format SCRN1 |

Staged path: `01_SOURCE_FILE\STC671_Teaching_Fee_Code_Table_Listing\`.

### 1.2 Scope

In scope: controller, selection screen, work-file population, job submission.

Out of scope: batch program STC538JQ (source not staged) -- report layout and the exact
application of the filters inside the job are "Unable to determine from source code."

## 2. Program Overview

### 2.1 STC671CL -- CL Controller (91 lines)

1. Declarations: command key, minimum level (1), school user number (5 0) and character
   variant, store number, special level, AS/400 user ID, program name (fixed 'SPM610'), user
   level, cancel code, run date/time (numeric and character), course code, created date
   (numeric 8 0 and character), course type, status, job-queue lookup variables, work-file
   member name.
2. RTVUSRPRF to obtain the AS/400 user ID.
3. CALL SGM580 PARM('SCH' user minimum-level school-user-number user-level 'SPM610'
   cancel-code store-number special-level). If cancel code <> 'OK': go to END (module ends).
4. CALL MBRGET (free member name), CALL ADDMBR ('WRKDPT' member), OVRDBF WRKDPT to that
   member.
5. CALL STC671 PARM(school-user-number course-code course-type created-date status run-date
   run-time command-key).
6. If command key = 'KA' (cancel): ZAPMBR ('WRKDPT' member), DLTOVR FILE(*ALL), end.
7. Otherwise: look up option 9322 via MENU16 -> job queue; convert created date and user
   number to character; submit job TCH_FEE (immediate, or with SCDDATE/SCDTIME) calling
   STC538JQ with (user number, course code, course type, created date, status, member name);
   CALL MSGJOBQ 'TCH_FEE'; DLTOVR FILE(*ALL); end.

### 2.2 STC671 -- Selection Screen RPG (372 lines)

File specifications:

| File | Type | Notes |
|---|---|---|
| STC671FM | CF WORKSTN | Workstation display file, record format SCRN1 |
| MENUCTL | IF K DISK, UC | System control read |
| SGMCCTL1 | IF K DISK | Course master view, keyed by course short name (SGCSNM) |
| WRKDPT | UF K DISK, A | Work file -- update, keyed, automatic record locking |

- ERR message array: 15 slots x 60 chars; messages 01-09 defined.
- DSC text array: 2 x 45: "(Blank = all)", "Multi-selected".
- Entry parameters: school user number (5 0), course code (8A), course type (1A), records
  created date (8 0), record status (1A), run date (6 0), run time (6 0), command key (2A).
- Subroutines: INIT (defined, never called), CHKCSE (single-course validation/description),
  WRTDTA (write selection to work file).

### 2.3 STC671FM -- Display File (99 lines)

Record format SCRN1, 24x80:

- Row 1: centered header (CTLCTR from MENUCTL, col 18); row 1 col 71 "Date:" + system date;
  row 2 col 2 program ID 'STC671'; row 2 col 18 title "Print Teacher FEE Code Listing";
  row 2 col 65 "Time:" + system time.
- Row 4: "Course Code........:" (col 10); course code field 8A (col 31) -- underlined when
  not in multi-select, protected when in multi-select; course description output 40A (col 40).
- Row 5: course number display 6-digit numeric (col 31) -- never assigned by the program
  (see Technical Observations).
- Row 7: "Course Type........:"; 1A field (col 31); hint "( G=Group, I=Individual, Blank for
  all )".
- Row 9: "Records CreatedDate:"; 8-digit date field (col 31); hint "( Blank=All Records )".
- Row 11: "Record Status......:"; 1A field (col 31); hint "( A=Active, I=Inactive, Blank for
  all )".
- Row 13: "Schedule Report Date/Time:"; row 15 "Date..." 8-digit date (col 31, DD/MM/YYYY);
  row 16 "Time..." 6-digit time (col 31, HH:MM:SS).
- Row 19: error message (60A, col 11, red).
- Row 21: screen name (CTLSCR from MENUCTL).
- Row 22: "Cmd 01 = Return" (col 2), "Cmd 02 = MultiCourseSelect" (col 25), "Cmd 05 = Accept
  Print" (col 59).
- Command keys CF01, CF02, CF05; ROLLUP(88)/ROLLDOWN(89) declared (no subfile present --
  leftover declarations).

## 3. Functional Specification

### 3.1 STC671CL -- Authentication and Work-File Allocation

- The school-user authority check (SGM580) gates the entire module; a non-OK result ends the
  program before any screen or file work.
- On success the returned school user number and store/special-level values are used: the
  user number is passed to the screen and on to the batch job.
- A fresh WRKDPT member is allocated and the file overridden before the screen opens, so all
  writes from the screen go to the private member.

### 3.2 STC671 -- Start-up and Defaults

1. Zero the user-number working field; turn off the (spare) indicator 35.
2. Open/chain/close MENUCTL (header fields are referenced directly by the display file).
3. Get the system date DDMMYYYY (DAT508 -> SCDATE display field) and the system date
   YYYYMMDD (DAT507 -> CURDTE).
4. Default schedule date display = system date (WWRUND = SCDATE); schedule time = 0; run-date
   return parameter = value of implicit field QDATE (unassigned -- effectively zero; see
   Technical Observations).
5. Blank a 28-character working text field; turn off the multi-select indicator 44.
6. Enter the EXFMT loop.

### 3.3 STC671 -- SCRN1 Command Key Routing

On every key entry: reset error indicators 21-28 and clear the error line.

- Cmd01 (KA): set command key 'KA', end program (controller deletes the work-file member).
- Cmd02 (KB): call SST640 (course multi-selection) with a returned Y/N flag:
  - 'Y' (courses selected): set multi-select indicator 44 (write-protect the course code
    field), show "Multi-selected" in the description area, re-enter the screen.
  - otherwise: clear indicator 44, show "(Blank = all)", flag = 'N'.
  - In both cases release the work-file lock after the call.
- Validation sequence (3.4), then:
- Cmd05 (KE): execute WRTDTA; if the schedule date display is zero, zero the run-date return
  parameter; set command key 'KG' (accept); end.
- Any other key: re-enter the screen.

### 3.4 STC671 -- Validation Sequence

1. Course type: must be G, I, or blank, else message 03.
2. Records created date (if nonzero): SGM525 calendar check -> message 06 text (reused);
   SST510 year-range check -> SST510-supplied message.
3. Convert the created date to YYYYMMDD (DAT507) into the "as at date" working field
   (zero when the field is blank -> no filter).
4. Record status: must be A, I, or blank, else message 02 (reused text -- see
   Technical Observations).
5. Schedule date/time (skipped when both zero):
   - Schedule date zero while time nonzero -> message 05.
   - Convert 8-digit schedule date to 6-digit date + century (DAT505 into the run-date return
     parameter and century working field); IDATE validity check on the 6-digit date ->
     message 05; DAT506 year-range check -> DAT506-supplied message.
   - Split into YYYYMMDD + century (DATCHG); "before current date" comparisons against
     XCENT/XDATE -- these variables are never initialised (INIT not called), so both
     comparisons never fail (dead code).
   - Time: zero -> message 07; out of range / minutes / seconds -> message 08; same-day
     future check against QTIME -- also dead for the same reason.
6. If not in multi-select mode: CHKCSE --
   - Non-blank course code: chain SGMCCTL1; not found -> message 09, highlight the code
     field; found -> show course description.
   - Blank course code -> show "(Blank = all)".

### 3.5 STC671 Subroutines

**INIT** (lines 266-293): DATGET -> 6-digit system date; DATCHG -> YYYYMMDD + century into
XDATE/XCENT; DATE10 -> 8-digit date with century; DAT507 -> YYYYMMDD into SYSDAT.
Defined but never executed from the mainline -- this is why XCENT/XDATE are zero at runtime.

**CHKCSE** (lines 297-313): single-course existence check and description population
(described in 3.4.6).

**WRTDTA** (lines 318-357): on accept, when not in multi-select mode:
- Single course code: chain SGMCCTL1 (course number); chain WRKDPT by course number; if
  absent, write one row: course number + zero department/sub-department/class/sub-class keys
  (the sub-class zero is written twice; the sequence key is left at its implicit value).
- Blank course code: SETLL *LOVAL on SGMCCTL1 and read every course; for each, chain WRKDPT
  by course number and write a row if absent.
- Multi-select mode: no writes (SST640 already populated the member).

## 4. Logical Application Structure

```
STC671CL (CL controller)
|-- CALL SGM580 ................ school user authority check (PRGNM 'SPM610')
|-- CALL MBRGET ................ free work-file member name
|-- CALL ADDMBR ................ add member to WRKDPT
|-- OVRDBF WRKDPT MBR(xxx) ..... private work file for the session
|-- CALL STC671 ................ selection screen (RPG)
|     |-- MENUCTL .............. screen header (read)
|     |-- SGMCCTL1 (SGMCCT) .... course master lookups (read)
|     |-- WRKDPT ............... course selection (update, auto-lock)
|     |-- SST640 ............... course multi-selection (Cmd02)
|     `-- SGM525, SST510, DAT508, DAT507, DAT505, IDATE, DAT506, DATCHG
|            (date validation/conversion utilities)
|-- CALL MENU16 ................ job queue lookup (option 9322)
|-- SBMJOB TCH_FEE ............. batch job
|     `-- STC538JQ ............. batch print program (source not staged)
|-- CALL MSGJOBQ ............... post job-submission message
`-- CALL ZAPMBR ................ delete member (cancel path only)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu invokes STC671CL. The controller obtains the user profile, checks school-user
authority (SGM580, group SCH, minimum level 1, under program name 'SPM610'); failure ends
the module. On success it allocates a private WRKDPT member and overrides the work file to
it, then opens the selection screen with today's date as the default schedule date.

On the screen the user may enter one course code (validated against the course master on
every key press), open the multi-selection screen (Cmd02, SST640 writes the selection into
the work file and write-protects the field), and set the course type, created-date, and
record-status filters. Each key press re-runs all validation; errors appear on row 19 with
the offending field highlighted.

On Cmd05 (Accept Print), the program writes the course selection into the work-file member
(single course -> one row; blank -> one row per course in the master; multi-select ->
already written), and returns the accept key. The controller looks up the job queue
(option 9322 via MENU16) and submits job TCH_FEE calling STC538JQ with user number, course
code, course type, created date, record status, and the member name -- immediately or
scheduled per the entered date/time. A submission message is posted via MSGJOBQ.

On Cmd01 (Return) the controller deletes the work-file member (ZAPMBR) and ends without
submitting.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Teaching Fee Code Table Listing from menu] --> B[STC671CL checks school user authority via SGM580]
    B -->|Not OK| Z[Module ends - no work]
    B -->|OK| C[Allocate private WRKDPT member and override work file]
    C --> D[STC671 selection screen opens with today's date as default schedule]
    D --> E{User action}
    E -->|Cmd02 MultiCourseSelect| F[SST640 course multi-selection writes chosen courses to work file]
    F --> D
    E -->|Cmd01 Return| G[Delete work file member - no job submitted]
    E -->|Cmd05 Accept Print| H[Validate filters and course code]
    H -->|Invalid| I[Show error - stay on screen]
    I --> D
    H -->|Valid| J[Write course selection into work file member]
    J --> K[Submit job TCH_FEE calling STC538JQ with filters and member name]
    K --> L[MSGJOBQ posts submission message]
```

## 6. Decision Logic

### 6.1 Authority Gate (CLP)

| Condition | Outcome |
|---|---|
| SGM580 returns OK | Continue (user number, store, special level captured) |
| SGM580 returns not OK | End program immediately |

### 6.2 Course Selection Mode

| Condition | Mode |
|---|---|
| Multi-select flag = Y (after Cmd02) | Multi-select: field protected; SST640's rows are the selection |
| Course code non-blank | Single course: existence-checked; one work-file row on accept |
| Course code blank | All courses: full course-master scan; one work-file row per course on accept |

### 6.3 Filter Validation

| Field | Condition | Outcome |
|---|---|---|
| Course type | Not G/I/blank | Message 03, stay |
| Created date | Nonzero and invalid (SGM525) | Message 06 text (reused), stay |
| Created date | Nonzero and year out of range (SST510) | SST510 message, stay |
| Record status | Not A/I/blank | Message 02 text (reused), stay |

### 6.4 Schedule Validation (only when date or time nonzero)

| Condition | Outcome |
|---|---|
| Date zero, time nonzero | Message 05 |
| Date invalid calendar (IDATE on 6-digit form) | Message 05 |
| Year out of range (DAT506) | DAT506 message |
| Before-today comparison | Dead code (XCENT/XDATE uninitialised) -- never fails |
| Time zero | Message 07 |
| Time out of range / min / sec | Message 08 |
| Same-day future comparison | Dead code -- never fails |

### 6.5 Controller Submission

| Condition | Outcome |
|---|---|
| Command key KA | ZAPMBR + DLTOVR + end |
| Command key KG, run date = 0 | SBMJOB immediate, JOB(TCH_FEE) |
| Command key KG, run date <> 0 | SBMJOB with SCDDATE/SCDTIME, JOB(TCH_FEE) |

## 7. State Transitions

Screen states are driven by display indicators:

| State | Indicators | Effect |
|---|---|---|
| Normal entry | 44 off | Course code editable (underlined); all filters editable |
| Multi-select | 44 on | Course code protected; description shows "Multi-selected" |
| Course error | 43 on | Course code highlighted; message 09 on row 19 |
| Course type error | 22 on | Course type highlighted; message 03 |
| Created-date error | 23 on | Created date highlighted; message 06 text or SST510 text |
| Status error | 24 on | Status highlighted; message 02 text |
| Schedule-date error | 25 on | Schedule date highlighted; message 05 or DAT506 text |
| Schedule-time error | 26 on | Schedule time highlighted; message 07/08 |

Transitions: any error state -> Normal on the next clean key entry; Normal -> Multi-select on
Cmd02 with selections; Multi-select -> Normal on Cmd02 with no selections; any state -> exit
on Cmd01 or Cmd05 (after validation). No record states: work-file rows are written only on
accept.

## 8. Business Rules

Full list (from the Business Rules Wiki).

### BR-001: School user authentication is required (program name 'SPM610' is checked)
The controller retrieves the current user profile and calls SGM580 with user group SCH,
minimum level 1, and program name 'SPM610'. A non-OK result ends the module. The program
name 'SPM610' (not 'STC671') is a known family quirk.
Source: STC671CL.CLP lines 10, 16, 44-47.

### BR-002: A private work-file member is allocated for the session
MBRGET/ADDMBR/OVRDBF allocate a private WRKDPT member before the screen; ZAPMBR removes it
on cancel; on accept the member name is passed to the batch job.
Source: STC671CL.CLP lines 49-51, 89, 76-84.

### BR-003: The course code entry is optional; blank means all courses
The original mandatory/existence checks are commented out; blank now means all courses
(full course-master scan on accept).
Source: STC671.RPG lines 79-90 (commented), 338-354.

### BR-004: A single course code must exist in the course master
Chained against SGMCCTL1 (keyed by course short name); absence shows "Course code selected
does not exist."; presence shows the course description.
Source: STC671.RPG lines 297-313; ERR message 09.

### BR-005: Multi-course selection is made on a separate screen and write-protects the field
Cmd02 -> SST640; selections are stored in the work-file member; the field becomes protected
with "Multi-selected"; with no selections, "(Blank = all)" and the field is released; the
work-file lock is released after the call.
Source: STC671.RPG lines 63-77; STC671FM.DSPF lines 68-73.

### BR-006: Course type must be Group, Individual, or blank
Only G, I, or blank accepted; else message 03.
Source: STC671.RPG lines 92-98.

### BR-007: The records-created date is optional and must be a valid date within the year range
Blank = all records; otherwise SGM525 validity and SST510 year-range checks apply.
Source: STC671.RPG lines 100-120.

### BR-008: Record status must be Active, Inactive, or blank
Only A, I, or blank accepted; the message displayed is the reused course-code message
(message 04 is defined but unused).
Source: STC671.RPG lines 130-136.

### BR-009: Run date and time are optional; both zero means run immediately
Default display date is today; default time blank; both zero -> immediate job.
Source: STC671.RPG lines 47-48, 137-142; STC671CL.CLP line 72.

### BR-010: The schedule date must be a valid calendar date within the year range
Converted to 6 digits (DAT505), checked by IDATE and DAT506. The before-current-date check
is present but effectively disabled (comparison variables never initialised).
Source: STC671.RPG lines 146-205.

### BR-011: Schedule time must be a valid 24-hour time
Nonzero, 00:00:00-23:59:59, minutes and seconds <= 59; the same-day future check is
effectively disabled.
Source: STC671.RPG lines 209-244.

### BR-012: Accept writes the course selection into the work file
Single course -> one row keyed by course number (other keys zero); blank -> one row per
course in the master; multi-select -> nothing (SST640 already wrote). Dedup by chaining the
work file.
Source: STC671.RPG lines 318-357.

### BR-013: The batch job TCH_FEE carries all filters plus the work-file member name
STC538JQ is called with user number, course code, course type, created date, record status,
and member name; job queue from option 9322; SCDDATE/SCDTIME when scheduled; MSGJOBQ
'TCH_FEE'.
Source: STC671CL.CLP lines 63-87.

### BR-014: Cancel removes the work-file member and submits nothing
Cmd01 -> command key KA -> ZAPMBR + end.
Source: STC671.RPG lines 60-61; STC671CL.CLP lines 56-58, 89-91.

### BR-015: The work file is locked while the screen is open
WRKDPT F-spec carries automatic record locking.
Source: STC671.RPG line 10.

## 9. User Stories

Full list (from the User Stories document).

### US-001 | Access the Teaching Fee Code Table Listing with authority control
As a school administration user, I want the system to verify my school-user authority before
I can use this module, so that only authorised users can run fee-code listings.
Acceptance criteria:
- The controller retrieves the user profile and calls SGM580 (group SCH, minimum level 1).
- Non-OK ends the module immediately (no screen, no job).
- The school user number is carried through to the batch job.
- Observed: the check runs under program name 'SPM610', not 'STC671'.

### US-002 | Select courses for the listing
As a school administration user, I want to choose which courses' fee codes the listing
should cover -- one course, several courses, or all courses, so that the printed table
matches exactly what I need.
Acceptance criteria:
- Single course: 8-character code; must exist in the course master (else message 09);
  description displayed when valid.
- Multiple courses: Cmd02 opens SST640; on selection the field shows "Multi-selected" and
  is write-protected; the courses are stored for the listing.
- All courses: blank code.
- On accept the selection is stored in a session-private work file.

### US-003 | Set the listing filters (course type, created date, record status)
As a school administration user, I want to narrow the listing by course type, created date,
and record status, so that I can isolate exactly the fee-code records I am reviewing.
Acceptance criteria:
- Course type G/I/blank (else message 03).
- Created date DD/MM/YYYY or blank (invalid -> reused message 06 text; out-of-range year ->
  SST510 message).
- Record status A/I/blank (else reused message 02 text).
- On error the screen stays up, the field is highlighted, and the user can correct.

### US-004 | Schedule or immediately run the listing
As a school administration user, I want to either run the listing right away or schedule it
for a later date and time, so that the printout is produced when I need it.
Acceptance criteria:
- Both schedule fields zero -> immediate run.
- Date + time -> scheduled run (SCDDATE/SCDTIME).
- Invalid date -> message 05; out-of-range year -> DAT506 message.
- Time validation per BR-011 (messages 07/08).
- Observed: the before-today and same-day future checks are disabled (see Known Gaps).
- Job queue from system option 9322.

### US-005 | Cancel the request and clean up
As a school administration user, I want to return to the menu without running the listing,
so that I can correct my selection or change my mind.
Acceptance criteria:
- Cmd01 ends the module without submitting any job.
- The session's work-file member is removed.

### US-006 | Receive confirmation that the print job was submitted
As a school administration user, I want to be told that my listing job was submitted, so
that I know the report is running and where to look for it.
Acceptance criteria:
- A submission message referencing TCH_FEE is posted after submission.
- The job carries user number, course code, course type, created date, record status, and
  the work-file member name.
- Report contents are produced by STC538JQ (source not staged -- Unable to determine from
  source code).

## 10. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | Course code (single) | Must exist in the course master | Course code selected does not exist. |
| V2 | Course type | G, I, or blank only | Please key G=Group ,I=Individual or Blank for all ! |
| V3 | Records created date | Valid DD/MM/YYYY (SGM525), if entered | Run at Date cannot be before Current Date. (reused) |
| V4 | Records created date | Year within allowed range (SST510), if entered | Message supplied by SST510 |
| V5 | Record status | A, I, or blank only | Course Code not exits, please check ! (reused) |
| V6 | Schedule date | Valid calendar date (IDATE), if entered | Invalid Run at Date entered. |
| V7 | Schedule date | Year within allowed range (DAT506), if entered | Text supplied by DAT506 |
| V8 | Schedule date | Before-current-date check present but disabled | Run at Date cannot be before Current Date. (never triggered) |
| V9 | Schedule time | Nonzero when a date is present | Run at Time can only be 0 if the Run at Date is blank. |
| V10 | Schedule time | 00:00:00-23:59:59, min and sec <= 59 | Invalid Run at Time entered. |
| V11 | Schedule time | Same-day future check present but disabled | Invalid Run at Time entered. (never triggered) |

## 11. Business Objects

| Object | Persistence | Description |
|---|---|---|
| Listing Request | Work-file member (WRKDPT, session-private) | Course selection rows plus the scalar filters (user number, course code, course type, created date, status) carried as parameters |
| Job Submission | IBM i job queue entry | Job TCH_FEE (immediate or scheduled) calling STC538JQ with filters + member name |
| System Control Record | MENUCTL (persistent, read-only) | Screen header data |

## 12. Database Analysis

### 12.1 MENUCTL -- System Control File

Single-record system control; chained at start; CTLCTR and CTLSCR displayed via the display
file's REFFLD. Fields: CTLNAM 40A, CTLCTR 40A, CTLSHT 10A, CTLSCR 78A, CTLUS1-CTLUS5 10A.
No updates. Input-only, user-controlled (UC).

### 12.2 SGMCCT (via SGMCCTL1) -- Course Master

Physical file SGMCCT (unique), primary key SGCNUM; the LF SGMCCTL1 re-keys it by SGCSNM
(8A course short name). Relevant fields: SGCSNM 8A (course short name/code), SGCNUM 6 0
(course number), SGCDSC 40A (course description), SGCTYP 2A (course type), SGCFTM 2 0 (fee
term code). Used for: single-course existence check (chain by SGCSNM), description display,
and the all-courses SETLL/READ scan. Read-only in this module.

### 12.3 WRKDPT -- Work Course Selection (Multi-Member Work File, MMSRC)

Physical definition references INVMST (REF clause); unique; 6-part key
ASNUM/IDEPT/ISDEPT/ICLAS/ISCLAS/INUMBR (all R-typed from the referenced structure). This
module writes ASNUM = course number with all other key parts zero, deduplicated by CHAIN.
Session isolation: private member allocated by the controller (MBRGET/ADDMBR/OVRDBF),
removed on cancel (ZAPMBR), consumed by the batch job by member name. Automatic record
locking while open.

### 12.4 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_MASTER {
        numeric CourseNumber
        string CourseShortName
        string CourseDescription
        string CourseType
        numeric FeeTermCode
    }
    WORK_COURSE_SELECTION {
        numeric SelectedCourseNumber
        numeric DepartmentKey
        numeric SubDepartmentKey
        numeric ClassKey
        numeric SubClassKey
        numeric SequenceNumber
    }
    SYSTEM_CONTROL {
        string CenteredHeaderText
        string ScreenName
        string SystemName
        string ShortName
    }
    COURSE_MASTER ||--o| WORK_COURSE_SELECTION : "selection copies course number into"
    SYSTEM_CONTROL ||--|| WORK_COURSE_SELECTION : "headers the selection screen for"
```

(See the ERD document `STC671-ERD.md` for full entity definitions and design notes.)

## 13. Data Flow

```
Menu (Teaching Fee Code Table Listing)
   |  (program call)
   v
STC671CL
   |-- SGM580 <--> SCH user authority (in: group/user/minlevel/PRGNM; out: user number/store/level/cancel code)
   |-- MBRGET/ADDMBR/OVRDBF <--> WRKDPT member allocation
   |
   v
STC671 <--> STC671FM (screen I/O)
   ^    |
   |    +-- MENUCTL (read: header)
   |    +-- SGMCCTL1/SGMCCT (read: course checks and description; full scan on all-courses)
   |    +-- WRKDPT (write: selection rows on accept)
   |    +-- SST640 (Cmd02; writes selection rows itself, returns Y/N)
   |    +-- date utilities (SGM525, SST510, DAT508, DAT507, DAT505, IDATE, DAT506, DATCHG)
   v
STC671CL
   |-- MENU16 (option 9322 -> job queue)
   |-- SBMJOB TCH_FEE: (user number, course code, course type, created date, status, member name)
   |        |
   |        v
   |   STC538JQ (batch report; source not staged) <--> WRKDPT member
   |-- MSGJOBQ 'TCH_FEE'
   v
User message queue (submission notification)
```

## 14. User Interface Analysis

### 14.1 SCRN1 -- Print Teacher FEE Code Listing (STC671FM)

| Row | Item | Business meaning |
|---|---|---|
| 1-2 | Program ID, centered header, title "Print Teacher FEE Code Listing", Date/Time | Standard screen furniture; header from system control |
| 4 | "Course Code........:" + 8A field + 40A description output | Course code (blank = all; validated against course master); description or "(Blank = all)" / "Multi-selected" shown at right |
| 5 | Course number display (6-digit) | Never populated by the program (always zero) -- see Technical Observations |
| 7 | "Course Type........:" + 1A field + hint | G = Group, I = Individual, blank = all |
| 9 | "Records CreatedDate:" + 8-digit date + hint | Filter: records created on/after this date; blank = all records |
| 11 | "Record Status......:" + 1A field + hint | A = Active, I = Inactive, blank = all |
| 13-16 | "Schedule Report Date/Time:" + Date (DD/MM/YYYY) + Time (HH:MM:SS) | Optional schedule; default date = today; both zero = immediate |
| 19 | Error message line (60 chars, red) | All validation errors appear here |
| 21 | Screen name | From system control |
| 22 | Cmd 01 = Return / Cmd 02 = MultiCourseSelect / Cmd 05 = Accept Print | Command key labels |

Command keys: CF01 Return, CF02 MultiCourseSelect, CF05 Accept Print.

## 15. Reports

| Item | Detail |
|---|---|
| Report | Teaching Fee Code Table Listing |
| Delivery | Background batch job TCH_FEE, immediate or scheduled |
| Program | STC538JQ, parameters: user number (5A), course code (8A), course type (1A), records-created date (8A), record status (1A), WRKDPT member name (8A) |
| Job queue | System option 9322 (looked up via MENU16) |
| Report contents, layout | Unable to determine from source code (STC538JQ not staged) |

No printer file is referenced by the staged sources of this module (any printer file would
belong to STC538JQ).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Called program | Purpose | Availability |
|---|---|---|---|
| STC671CL | SGM580 | School user authority check (SCH, min level 1, PRGNM 'SPM610') | Available |
| STC671CL | MBRGET | Free work-file member name | Not found (per batch instructions) |
| STC671CL | ADDMBR | Add member to WRKDPT | Not found (per batch instructions) |
| STC671CL | STC671 | Selection screen | Available |
| STC671CL | ZAPMBR | Remove member on cancel | Not found (per batch instructions) |
| STC671CL | MENU16 | Job queue lookup (option 9322) | Available (CTLSRC) |
| STC671CL | STC538JQ | Batch print (via SBMJOB, job TCH_FEE) | Not found |
| STC671CL | MSGJOBQ | Job submission message | Available (CTLSRC) |
| STC671 | SST640 | Course multi-selection; writes WRKDPT | Available |
| STC671 | SGM525 | DDMMYYYY validity check | Available |
| STC671 | SST510 | Year-range check with supplied message | Available |
| STC671 | DAT508 | System date DDMMYYYY | Available |
| STC671 | DAT507 | Date format conversion (2x) | Available (CTLSRC) |
| STC671 | DAT505 | 8-digit to 6-digit date + century | Available (CTLSRC) |
| STC671 | IDATE | 6-digit date validity | Available |
| STC671 | DAT506 | Year range; supplied message | Available |
| STC671 | DATCHG | Century/date split | Available (CTLSRC) |
| STC671 | DATGET | System date (only in never-called INIT) | Available (CTLSRC) |
| STC671 | DATE10 | System date with century (only in never-called INIT) | Available (CTLSRC) |

### 16.2 Display Files

| Display file | Record format | Role | Availability |
|---|---|---|---|
| STC671FM | SCRN1 | Selection screen | Available |
| SST640FM | (its own) | Multi-selection screen (belonging to SST640) | Available |

## 17. Error Handling

- All screen errors show on row 19; the program returns to the screen (GOTO START) -- it
  never aborts on validation errors.
- Error indicators 22-26 and 43 highlight the offending field; indicator 44 switches the
  course field between editable and protected.
- The error array declares 15 messages; 9 are defined; messages 01 and 04 are defined but
  never used; messages 02 and 06 are reused for unrelated fields (Technical Observations).
- Two validations rely on callees (SST510, DAT506) to supply the error text.
- Controller: auth failure -> clean end; cancel -> member deleted; accept -> unconditional
  job submission (no error path on the SBMJOB itself).

## 18. Security

- School-user authority enforced by SGM580 (group SCH, minimum level 1) -- but under program
  name 'SPM610', so the effective configuration is SPM610's (family quirk, flagged).
- The authenticated school user number is carried into the batch call for attribution.
- Session isolation: private WRKDPT member; the batch job reads only the member named in its
  parameters.
- No per-school data restriction on the course selection in the staged sources: any
  authorised user can select any courses in the master.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu - Teaching Fee Code Table Listing] --> CLP[STC671CL]
    CLP --> AUTH[SGM580 authority check]
    CLP --> M1[MBRGET]
    CLP --> M2[ADDMBR]
    CLP --> RPG[STC671 selection screen]
    CLP --> Z[ZAPMBR on cancel]
    CLP --> MENU16[MENU16 job queue lookup]
    CLP --> MSGJOBQ[MSGJOBQ job message]
    CLP -->|SBMJOB batch| JQ[TCH_FEE job]
    JQ --> B[STC538JQ batch print - source not staged]
    RPG --> SST640[SST640 multi-select]
    SST640 --> WF[WRKDPT work file]
    RPG --> WF
    RPG --> VAL[Date validation set: SGM525 SST510 DAT508 DAT507 DAT505 IDATE DAT506 DATCHG]
```

| Level | Program | Called by |
|---|---|---|
| 0 | Menu | -- |
| 1 | STC671CL | Menu |
| 2 | SGM580, MBRGET, ADDMBR, STC671, ZAPMBR, MENU16, MSGJOBQ, TCH_FEE (SBMJOB) | STC671CL |
| 3 | STC538JQ | TCH_FEE |
| 3 | SST640, SGM525, SST510, DAT508, DAT507, DAT505, IDATE, DAT506, DATCHG, (DATGET, DATE10 in dead INIT) | STC671 |
| 4 | WRKDPT, SGMCCTL1, MENUCTL (data) | STC671 / SST640 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[STC671CL controller] --> AUTHC[Authority component: SGM580]
    CLP --> MEMC[Member management: MBRGET ADDMBR ZAPMBR]
    CLP --> R[STC671 screen program]
    R --> DF[STC671FM display file]
    R --> CM[COURSE_MASTER SGMCCT via SGMCCTL1]
    R --> WF[WORK_COURSE_SELECTION WRKDPT]
    R --> SS[SST640 multi-select component]
    SS --> WF
    R --> DTU[Shared date utility set]
    CLP --> MQ[Job queue utilities: MENU16 MSGJOBQ]
    CLP --> BJ[Batch component: TCH_FEE - STC538JQ, source not staged]
    BJ --> WF
```

## 21. Logical Architecture

1. **Presentation**: STC671FM/SCRN1 selection screen; SST640FM multi-select screen (external
   component).
2. **Application (interactive)**: STC671 -- validation, course selection, work-file
   population.
3. **Controller / coordination**: STC671CL -- authentication, member lifecycle, job queue
   resolution, job submission, user notification.
4. **Batch**: TCH_FEE / STC538JQ -- the actual listing (outside staged sources).
5. **Shared services**: SGM580 (authority), MBRGET/ADDMBR/ZAPMBR (member management), date
   utilities, MENU16/MSGJOBQ (job services), MENUCTL (screen control).

Coupling: positional call parameters plus the work-file member name as the data hand-off to
the batch component.

## 22. Diagram Index

| Figure | Title | In this document | Also in |
|---|---|---|---|
| fig1 | Process Flow | Section 5.2 | BR Wiki Section 5 |
| fig2 | Component Dependency | Section 20 | -- |
| fig3 | Call Hierarchy | Section 19 | -- |
| fig4 | ERD | Section 12.4 | ERD document |

## 23. Technical Observations

### 23.1 Code Complexity

- Moderate: 372-line RPG with three subroutines; the all-courses SETLL/READ scan in WRTDTA
  is the only loop. 91-line CL controller with a clear auth -> allocate -> screen -> submit
  structure.
- The same schedule-date/time validation block as STC598 is copy-pasted here (family
  pattern); here it is affected by the missing INIT call.

### 23.2 Notable Patterns

- Multi-member work file as the session/data hand-off to the batch job (MBRGET -> ADDMBR ->
  OVRDBF -> member name in the batch call -> ZAPMBR on cancel).
- Two mutually exclusive course-input modes (manual code vs multi-select) coordinated by a
  single indicator that also drives display write-protection.
- Dead code: the INIT subroutine is defined but never executed, disabling two validations;
  the commented-out course checks (lines 79-90) show an earlier, stricter design.

### 23.3 Missing Documentation

- STC538JQ (batch print) has no staged source; report layout, source files read, and filter
  application inside the job are undocumented.
- MBRGET/ADDMBR/ZAPMBR are marked "Not found" per the batch instructions although the local
  staging mirror lists them as saved (discrepancy recorded).
- No modification history in the RPG/CLP headers beyond the creation date.
- The DSPF declares ROLLUP(88)/ROLLDOWN(89) although no subfile exists (leftover).

### 23.4 Commented-out / removed code

- STC671.RPG lines 79-90: commented-out block enforcing a non-blank course code (message 01)
  and its existence in the course master (message 2). Removal changed the business rule to
  "blank = all courses".
- Message 01 ("Course Code cannot be blanks...") and message 04 ("Record Status must be
  'A','I' or Blank !") are defined but never referenced; the status check shows message 02
  (course-code text) instead, and the created-date validity check shows message 06
  (run-date text).
- INIT subroutine (lines 266-293) never called: XCENT/XDATE remain zero, so the
  "Run at Date cannot be before Current Date" comparison (lines 194-205) and the same-day
  future-time comparison (lines 237-244) can never trigger.
- Line 49 copies an implicit, unassigned field (QDATE) into the run-date parameter -- the
  field's only assignment is inside the never-called INIT, so the initial parameter is
  effectively zero.
- The course number display field (CRSNUM, row 5) is never assigned; it always shows zero.
- WRTDTA writes the sub-class key zero twice (lines 332-333) -- the sequence key is never
  explicitly initialised (implicit value).
- STC671CL.CLP line 16: program name constant 'SPM610' passed to SGM580 (family quirk -- the
  authority is evaluated under SPM610's configuration).
- Schedule-date hand-off: the 6-digit DDMMYY value produced by DAT505 is converted to text
  and passed to SCDDATE without an explicit format (default CYYMMDD); the two digit layouts
  do not generally match (see BR Wiki Known Gaps item 4).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| MENUCTL | Read (chain, UC) | Available (CTLSRC) |
| SGMCCT (via SGMCCTL1) | Read (chain/setll/read) | Available |
| WRKDPT | Update (auto-locked; private member) | Available (MMSRC) |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| SGM580 | Authority check | Available |
| MBRGET | Member name allocation | Not found |
| ADDMBR | Add work-file member | Not found |
| ZAPMBR | Remove work-file member | Not found |
| STC671 | Selection screen | Available |
| SST640 | Course multi-selection | Available |
| STC538JQ | Batch print (job TCH_FEE) | Not found |
| MENU16 | Job queue lookup | Available (CTLSRC) |
| MSGJOBQ | Job submission message | Available (CTLSRC) |
| SGM525 | DDMMYYYY validity | Available |
| SST510 | Year range with message | Available |
| DAT505 | 8- to 6-digit date conversion | Available (CTLSRC) |
| DAT506 | Year range; message | Available |
| DAT507 | Format conversion | Available (CTLSRC) |
| DAT508 | System date DDMMYYYY | Available |
| DATCHG | Century/date conversion | Available (CTLSRC) |
| DATGET | System date (dead INIT only) | Available (CTLSRC) |
| DATE10 | System date with century (dead INIT only) | Available (CTLSRC) |
| IDATE | 6-digit date validity | Available |

### A.3 Display Files

| Display file | Availability |
|---|---|
| STC671FM | Available |
| SST640FM (owned by SST640) | Available |

### A.4 Printer Files

None referenced by the staged sources of this module (any printer file belongs to
STC538JQ, which is not staged).

### A.5 Summary

- Database files: 3 (2 read, 1 update)
- Programs called: 19 distinct (4 not found: MBRGET, ADDMBR, ZAPMBR, STC538JQ)
- Display files: 1 (plus SST640FM owned by the callee)
- Printer files: 0

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| STC671CL.CLP | 91 | 01_SOURCE_FILE\STC671_Teaching_Fee_Code_Table_Listing\STC671CL.CLP |
| STC671.RPG | 372 | 01_SOURCE_FILE\STC671_Teaching_Fee_Code_Table_Listing\STC671.RPG |
| STC671FM.DSPF | 99 | 01_SOURCE_FILE\STC671_Teaching_Fee_Code_Table_Listing\STC671FM.DSPF |

Full text is in the staged source folder; no changes were made to the sources.

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 functional specification generated from staged sources per S301-S350 batch build instructions |

## Appendix D: Program Call Matrix

### D.1 STC671CL (8 called programs)

| Call target | Purpose | Where staged |
|---|---|---|
| SGM580 | Authority check (PRGNM 'SPM610') | 01_SOURCE_FILE\_SUBPROGRAMS\SGM580.rpg |
| MBRGET | Free member name | Not found (per batch instructions; mirror file _SUBPROGRAMS\MBRGET.rpg exists) |
| ADDMBR | Add WRKDPT member | Not found (per batch instructions; mirror file _SUBPROGRAMS\ADDMBR.clp exists) |
| STC671 | Selection screen | 01_SOURCE_FILE\STC671_Teaching_Fee_Code_Table_Listing\ |
| ZAPMBR | Remove member on cancel | Not found (per batch instructions; mirror file _SUBPROGRAMS\ZAPMBR.clp exists) |
| MENU16 | Job queue lookup (option 9322) | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\MENU16.rpg (CTLSRC utility) |
| STC538JQ | Batch print (via SBMJOB TCH_FEE) | Not found |
| MSGJOBQ | Job submission message | 01_SOURCE_FILE\_SUBPROGRAMS\MSGJOBQ\MSGJOBQ.CLP (CTLSRC) |

### D.2 STC671 (10 external calls, some repeated; 2 in dead code)

| Call target | Purpose | Where staged |
|---|---|---|
| SST640 | Course multi-selection (Cmd02) | 01_SOURCE_FILE\_SUBPROGRAMS\SST640.rpg |
| SGM525 | Created-date validity | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |
| SST510 | Created-date year range | 01_SOURCE_FILE\_SUBPROGRAMS\SST510.rpg (placeholder note) |
| DAT508 | System date | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |
| DAT507 | Format conversion (2x) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg |
| DAT505 | 8- to 6-digit conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DAT505.rpg |
| IDATE | Schedule-date validity | 01_SOURCE_FILE\_SUBPROGRAMS\IDATE.rpg |
| DAT506 | Schedule-date year range | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg |
| DATCHG | Century/date split | 01_SOURCE_FILE\_SUBPROGRAMS\DATCHG.rpg (CTLSRC, placeholder note) |
| DATGET, DATE10 | System date (inside never-called INIT) | 01_SOURCE_FILE\_SUBPROGRAMS\DATGET.clp, DATE10.rpg |

### D.3 Summary Statistics

- Total distinct external programs: 19
- Total call sites: 20 (CLP: 8, including SBMJOB; RPG: 12 call sites, 10 distinct, of which
  2 live only in the never-called INIT)
- Not found: 4 (MBRGET, ADDMBR, ZAPMBR, STC538JQ)
