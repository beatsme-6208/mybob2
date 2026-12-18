# SXM603 -- Void Exam Schedule (SPECIAL)
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module S476.
---
## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately | Sections 9A and 12 |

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
9A. Embedded ERD (Business View)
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

Void Exam Schedule (SPECIAL) is the special-authority variant of the examination schedule void
function (module S476, program SXM603CL / SXM603 / SXM603FM). It voids a whole examination
schedule batch: every non-voided detail row, the candidate applications (unless the same
application is still scheduled in another batch), the related exam session rows, and finally
the batch header -- all stamped with date, time and user. Per the program header it (1) allows
access to users with special authority (for example EDU users) and (2) allows voiding even
when candidate records have already been updated to completed.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| 01_SOURCE_FILE\SXM603CL_Void_Exam_Schedule_SPECIAL\SXM603CL.CLP | 31 | Controller: SGM580 auth, then CALL SXM603 |
| 01_SOURCE_FILE\SXM603CL_Void_Exam_Schedule_SPECIAL\SXM603.RPG | 604 | Main program: screen loop, view, void |
| 01_SOURCE_FILE\SXM603CL_Void_Exam_Schedule_SPECIAL\SXM603FM.DSPF | 135 | Screen SXM603FM (record SCRN1) |

### 1.2 Scope

In scope: entry validation, school access checks, batch search/view, the void update chain
(details, applications, sessions, header) and its audit stamps. Out of scope: SXM542 view
internals (not staged), SXM558 search internals (staged, documented separately), physical
file layouts (not staged).

## 2. Program Overview

### 2.1 SXM603CL.CLP (controller)

Declares the standard parameter set (FLAG, INCNTR, MINLVL=1, NAME, INNBR, CMD, STRNUM,
SPELVL, ASUSR, PRGNM='SXM603', USRLVL, CANCOD). Retrieves the signed-on user profile
(RTVUSRPRF), calls SGM580 with ('SCH', user, MINLVL, INNBR, USRLVL, PRGNM, CANCOD, STRNUM,
SPELVL); unless CANCOD = 'OK' the CLP ends. Otherwise CALL SXM603 PARM(INNBR) -- the user
number is the program's only parameter.

### 2.2 SXM603.RPG (main program, OPM)

- *ENTRY PLIST receives the user number (INNUMB).
- Opens: SXM603FM (workstation), MENUCTL, STCMST, SXMTCH, GMEXM, SXMSDH (UF), SXMSDD (UF,
  renamed key SDDLOG), SXMSDDL1 (declared only), SCHUSR, TBLSTR, SXMENR, SXMEAP (UF),
  SXMESJ (UF), TBLFLD, SXMECA. Error record ERR (message subfile, 60-char text).
- Initialisation: CHAIN MENUCTL; CALL DATE10 (screen date with century); TIME (PTIME);
  CALL DAT507 (DMY to YMD) into CURYMD.
- Main loop at tag START: EXFMT SCRN1, clear the error line and indicators 21-27, then
  dispatch on the command keys (see section 3).
- Subroutine GETREC builds the display from SXMSDH and the master files.

### 2.3 SXM603FM.DSPF (screen)

Record SCRN1, 24x80, function keys CF01/CF02/CF03/CF07, KEEP. Title "SXM603" / "Void
Examination Schedule (Special)". Input field: ES# (Examination Batch#, 8 numeric, suppress
zeros). Display-only: centre, date, studio, examination code/description, start/end and break
times, batch status + description, three examiner lines (number / type / name), creation and
update audit block, system date/time. Help lines: Cmd 01 Return, Cmd 02 Srch Schedule Batch,
Cmd 03 View Detail, Cmd 07 Confirm Void. Error line: 60-char red field (ERROR).

## 3. Functional Specification

### 3.1 Screen entry and batch selection

The user types an Examination Schedule Batch# or presses Cmd 02 to search: the program resets
the batch number and calls SXM558 (Exam Schedule Batch Enquiry) which returns the chosen
batch number. Roll-up / roll-down keys (indicators 88 / 89) jump the batch number to the
first / last record of the schedule header file.

### 3.2 View Detail (Cmd 03)

The program calls SGM527 with the signed-on user number and the entered school number; a
result other than 'Y' raises error 05. A blank batch number raises error 01. The batch number
is checked against the schedule header: when the batch exists the program calls SXM542 in
display-only mode (option '2', parameters: batch #, room time, from date, to date, base #,
option, exam type) and returns; when it does not exist it raises error 02 "not exist".

### 3.3 Display build (subroutine GETREC)

Chains SXMSDH on the batch number. On a miss all display fields are cleared and error 02 is
raised. On a hit: store number resolved to a centre name via TBLSTR; schedule date converted
from year-month-day to day-month-year via DAT507; studio number; examination code resolved
via GMEXM to exam name and description; start/end, tea-break-1, lunch and tea-break-2 times;
batch status with its description from TBLFLD; three examiner slots -- each keyed into SXMENR
to get the returned number and type, type '0' resolving the name via SXMTCH (examiner master)
and any other type via STCMST (teacher master), both through SST508 name concatenation;
creator and updater user numbers resolved to names via SCHUSR with dates converted via DAT507.

### 3.4 Void (Cmd 07 Confirm Void)

After the command dispatch the program (re-)runs the SGM527 school access check (error 05),
requires a batch number (error 01), runs GETREC, then:

1. Reads the exam category (SXMECA) for the batch's exam; when the category's "take all
   subjects" flag (SXEASF) is not 'Y' a difference flag is set (context for the completed
   records check below).
2. Scans the batch's detail rows for a completed ('C') status and sets a found flag -- but the
   rejection block that would raise error 03 is commented out (09 Mar 2009 change markers),
   which is the SPECIAL behaviour: completed candidate records do not block the void.
3. Rejects an already-voided batch: header status 'V' raises error 04. (Comment: "Void only
   allow for Uncompleted/Completed Schedule".)
4. Requires Cmd 07: if the Cmd 07 indicator (named KG) is not set the program redisplays
   without changes.
5. Void loop over the batch's detail rows (SETLL/READE SXMSDD): for each row whose status is
   not 'V', set status 'V', stamp void date/time/user, UPDATE.
6. Fundamental-exam protection: for the row's application number, scan the detail records
   (via SDDLOG); if the same application appears in status 'S' in a different batch, skip the
   application-level updates for this row and continue.
7. Otherwise chain SXMEAP on the application number: when its status is not already 'A', set
   'A' (absent), stamp date/time/user, UPDATE. Then read all SXMESJ session rows for the
   application: zero session start time, session start date and session end date; zero the
   session/batch tie numbers when they match the voided batch; stamp date/time/user; UPDATE.
8. After the loop, chain SXMSDH: set header status 'V', stamp date/time/user, UPDATE.
9. Redisplay the screen (GOTO START).

## 4. Logical Application Structure

- Controller CLP -> single RPG program with one screen and one display-build subroutine.
- Command-key dispatch (01/02/03/07) plus scroll keys (88/89); the void path runs inline in
  the main loop after the access/status checks.
- All file writes are direct UPDATEs to UF-opened files; no batch job, no print chain.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The CLP authenticates, then the RPG shows the batch detail screen in a loop. Cmd 02 selects a
batch via SXM558; scroll keys jump to the first/last batch; Cmd 03 validates school access and
opens a display-only view via SXM542. Cmd 07 re-validates school access, requires a batch,
builds the display, rejects already-voided batches, then voids every non-voided detail row,
marks unshared applications absent, clears their session rows, and voids the header -- each
write stamped with date, time and user. The screen then redisplays.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via SXM603CL] --> B{SGM580 school authority OK}
    B -- no --> Z[End]
    B -- yes --> C[Show batch detail screen]
    C --> D{Command key}
    D -- Cmd01 --> Z
    D -- Cmd02 --> E[Search batch via SXM558]
    E --> C
    D -- Cmd03 --> F{SGM527 school access OK}
    F -- no --> C
    F -- yes --> G{Batch header exists}
    G -- yes --> H[Display-only view via SXM542]
    G -- no --> I[Error 02 batch not exist]
    H --> C
    I --> C
    D -- Enter without Cmd07 --> J{Access and status checks}
    J -- already voided --> K[Error 04]
    K --> C
    J -- ok, no Cmd07 --> C
    D -- Cmd07 Confirm Void --> L{Access OK and status not V}
    L -- no --> C
    L -- yes --> M[Void each non-voided detail row with audit stamp]
    M --> N{Application also scheduled in another batch}
    N -- yes --> O[Leave application and sessions untouched]
    N -- no --> P[Mark application absent, clear session rows]
    O --> Q[Next detail row]
    P --> Q
    Q --> R[Void batch header with audit stamp]
    R --> C
```

## 6. Decision Logic

| Decision | Test | Outcome |
|---|---|---|
| CLP auth | CANCOD = 'OK' | else end without opening the screen |
| School access (view + void) | SGM527 returns 'Y' | else error 05 |
| Batch number | not zero | else error 01 |
| Header resolves (GETREC) | SXMSDH record exists | else clear display, error 02 |
| Completed-record scan | any detail status 'C' | found flag set; rejection block commented out (no effect) |
| Already voided | header status = 'V' | error 04 |
| Cmd 07 pressed | indicator KG set | else redisplay, no changes |
| Cross-batch application | same application # in status 'S' in another batch | skip application/session updates for that detail |
| Application status | not already 'A' | set 'A' + stamp |
| Session tie | batch tie = voided batch # | zero session/batch tie numbers |
| Header void | chain hit | set 'V' + stamp |

## 7. State Transitions

| Object | From | To | Trigger |
|---|---|---|---|
| Exam schedule detail (SXMSDD) | any status other than 'V' | 'V' (voided) + date/time/user | Cmd 07 void |
| Exam application (SXMEAP) | any status other than 'A', and not scheduled ('S') in another batch | 'A' (absent) + date/time/user | Cmd 07 void |
| Exam session (SXMESJ) | scheduled session times | zeroed times + date/time/user | Cmd 07 void |
| Exam schedule batch (SXMSDH) | status other than 'V' | 'V' (voided) + date/time/user | after all details processed |

## 8. Business Rules

### BR-001: Entry is guarded by a school-user authority check
The controller (SXM603CL) obtains the signed-on user profile, calls SGM580 with the 'SCH'
check, minimum level 1 and program name 'SXM603', and ends unless the cancel code is 'OK'.
Source: SXM603CL.CLP lines 20-23.

### BR-002: Every action re-checks school access for the signed-on user
Before both the View Detail command and the Void command the program calls SGM527 with the
signed-on user number and the entered school number; unless SGM527 returns 'Y', error 05
"You are not authorised to access this school." is raised. The 09 Mar 2012 amendment note
records that this check covers the sales team/staff file for user access stores.
Source: SXM603.RPG lines 107-118 (View), 216-233 (Void); ERR line 604.

### BR-003: A schedule batch number is mandatory and must resolve
The batch number cannot be blank (error 01). When the batch cannot be read from the schedule
header file the display fields are cleared and error 02 "Examination Schedule Batch# not
exist, please check!" is raised.
Source: SXM603.RPG lines 175-179, 543-593; ERR lines 600-601.

### BR-004: An already-voided batch cannot be voided again
If the schedule batch header status is 'V' (voided), error 04 "Schedule had been Voided, Void
not allowed!" is raised. The source comment states void is only allowed for Uncompleted /
Completed schedules -- unlike the standard void program this SPECIAL variant does not restrict
voiding to uncompleted ('S') batches only.
Source: SXM603.RPG lines 235-241; ERR line 603.

### BR-005: Completed candidate records do not block the void (the SPECIAL rule)
The program scans the batch's detail rows for a completed ('C') status and sets a found flag,
but the rejection block that would raise error 03 "Schedule had been updated, Void is not
allowed !" is commented out (09 Mar 2009 change markers in source). This is the core
difference from the standard void: candidate records already updated to completed do not
prevent the void. Error 03 therefore exists in the message table but is unreachable.
Source: SXM603.RPG lines 194-214 (commented block); ERR line 602.

### BR-006: Cmd 07 is required to void; Enter alone only redisplays
After the access and status checks the program tests the Cmd 07 indicator ("Confirm Void");
if Cmd 07 was not pressed it returns to the main screen without changing any record.
Source: SXM603.RPG line 243 (named indicator KG = Cmd 07, same pattern as sibling void
program SXM563 whose source labels the following block "Cmd 07 - Accept Records");
SXM603FM.DSPF line 52.

### BR-007: All non-voided detail rows are voided with an audit stamp
For every schedule detail row of the batch whose status is not already 'V', the program sets
the status to 'V' and stamps the void date, time and user number, then updates the row.
Source: SXM603.RPG lines 245-256.

### BR-008: Fundamental-exam cross-batch protection
For each voided detail row the program checks whether the same candidate application number
appears in another schedule batch still in scheduled status ('S'). If so, that application's
status and its session rows are left untouched (the candidate is still booked elsewhere), and
the program moves to the next detail row.
Source: SXM603.RPG lines 257-277.

### BR-009: Unshared applications are marked absent
When the application is not scheduled in any other batch, the exam application record is
updated to status 'A' (absent) with the current date, time and user number, provided it is
not already 'A'.
Source: SXM603.RPG lines 279-287.

### BR-010: Related exam session rows are cleared
For each affected application, every exam session row is updated: session start time, session
start date and session end date are zeroed, the session/batch tie numbers are zeroed when
they match the batch being voided, and the row is stamped with the void date, time and user.
Source: SXM603.RPG lines 288-310.

### BR-011: The batch header is voided last, with an audit stamp
After all detail rows are processed, the schedule header itself is set to status 'V' with the
current date, time and user number and updated.
Source: SXM603.RPG lines 320-327.

### BR-012: Batch search and view-only detail display
Cmd 02 resets the batch number and calls SXM558 (Exam Schedule Batch Enquiry) to pick a
batch. Cmd 03 performs the school access check and, when the batch header is not found, calls
SXM542 in display-only mode (option '2'); when the header is found the program shows error
02. The 08 Oct 2008 amendment added the call parameter indicating 'P' = Practical, 'W' =
Written, blank = same as Practical.
Source: SXM603.RPG lines 93-149.

### BR-013: First/last batch scrolling
The roll-up and roll-down keys jump the batch number to the first (indicator 88) or last
(indicator 89) record of the schedule header file.
Source: SXM603.RPG lines 151-171; SXM603FM.DSPF lines 9-10.

### BR-014: The detail screen is resolved from master files
The display is built from the batch header: centre name from the store table, exam name and
description from the examination master, status description from the field table, and up to
three examiner lines -- examiner type '0' resolves against the examiner master, any other
type against the teacher master, with names joined by SST508; creator/updater names resolve
against the school-user file. All dates are converted for display.
Source: SXM603.RPG subroutine GETREC lines 334-541.

## 9. User Stories

### US-001 | Void a whole examination schedule batch

**As a** school examination administrator
**I want to** void an entire examination schedule batch with a single confirmation
**So that** the batch and all of its candidate bookings are cancelled together

Acceptance Criteria:
- With a valid batch number entered, pressing Cmd 07 (Confirm Void) voids every non-voided
  detail row of the batch (status set to 'V' with the current date, time and user number).
- After the detail rows are processed the batch header itself is set to status 'V' with the
  same audit stamp.
- The screen redisplays after the void so the updated status is visible.
- Pressing Enter without Cmd 07 changes nothing.

Source: SXM603.RPG lines 243-328.

### US-002 | Void a schedule even when candidate records are already completed

**As a** specially authorised education user
**I want to** void a schedule batch whose candidate records were already updated to completed
**So that** a wrong or obsolete batch can still be cancelled without a separate un-completion
step

Acceptance Criteria:
- A batch whose detail rows include completed ('C') candidate records can still be voided;
  the rejection message "Schedule had been updated, Void is not allowed !" is not raised
  (the check is commented out in source).
- Only an already-voided batch ('V' header status) is rejected, with error 04 "Schedule had
  been Voided, Void not allowed!".
- Applications not shared with other batches are marked absent ('A'); their exam session rows
  are cleared (session times zeroed) with audit stamps.

Source: SXM603.RPG lines 194-214 (commented rejection), 235-241, 279-310.

### US-003 | Be protected from breaking fundamental exams shared across batches

**As a** examination administrator voiding a fundamental exam batch
**I want** candidate applications that are also scheduled in another batch to be left intact
**So that** candidates who still have a future sitting are not wrongly marked absent

Acceptance Criteria:
- For each voided detail row, the program scans the detail records for the same application
  number; if another record shows the application still in scheduled status ('S') in a
  different batch, that application's status and session rows are not updated.
- Only applications with no other scheduled sitting are marked absent and have their session
  rows cleared.

Source: SXM603.RPG lines 257-310.

### US-004 | Search, scroll and view a batch before voiding it

**As a** school examination administrator
**I want to** search for a batch, jump to the first or last batch, and view its detail before
confirming a void
**So that** I void exactly the right batch

Acceptance Criteria:
- Cmd 02 opens the schedule-batch search (SXM558) and returns the chosen batch number.
- The roll-up / roll-down keys jump the batch number to the first / last header record.
- Cmd 03 checks school access and then opens the schedule detail in display-only mode via
  SXM542 (option '2'); the detail screen shows centre, date, studio, examination, times,
  breaks, status, three examiner lines and the creation/update audit block.
- Examiner lines resolve type '0' against the examiner master and any other type against the
  teacher master, with names joined by SST508.

Source: SXM603.RPG lines 93-171, 334-541.

### US-005 | Be limited by school access authority

**As a** system security officer
**I want** the void function to require both the school-user authority check and the
user-plus-school access check
**So that** only authorised users can void schedules for a given school

Acceptance Criteria:
- SXM603CL ends without opening the screen unless SGM580 returns cancel code 'OK'
  ('SCH' check, MINLVL 1, PRGNM 'SXM603').
- Before View Detail (Cmd 03) and before the Void (Cmd 07 path), SGM527 is called with the
  signed-on user number and the entered school number; a result other than 'Y' raises error
  05 "You are not authorised to access this school."
- The 09 Mar 2012 amendment extends the access check to the sales team/staff file for user
  access stores.

Source: SXM603CL.CLP lines 20-23; SXM603.RPG lines 107-118, 216-233; ERR line 604.

## 9A. Embedded ERD (Business View)

> **Module:** Void Exam Schedule (SPECIAL) (SXM603CL / SXM603) -- S476
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SXMSDH, SXMSDD (renamed SDDLOG), SXMEAP, SXMESJ, GMEXM, SXMECA, SXMENR, SXMTCH, STCMST, SCHUSR, TBLSTR, TBLFLD, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Schedule Batch | SXMSDH | Batch # | Read for display; updated to voided status at end of void |
| Exam Schedule Detail | SXMSDD (access path SDDLOG) | Batch # + Application # | Read + updated to voided; SDDLOG used for cross-batch scan |
| Exam Application | SXMEAP | Application # | Updated to absent status when not shared with another batch |
| Exam Session | SXMESJ | Application # + Session tie | Session times zeroed and audit-stamped for affected applications |
| Examination Master | GMEXM | Exam # | Read for exam name and description display |
| Exam Category | SXMECA | Exam # | Read for the "take all subjects" flag during checks |
| Examiner Assignment | SXMENR | Examiner entry # | Read to resolve examiner number and type for the three display lines |
| Examiner Master | SXMTCH | Examiner # | Read (type '0') to resolve examiner name |
| Teacher Master | STCMST | Teacher # | Read (other types) to resolve examiner name |
| School User | SCHUSR | User # | Read to resolve creator / updater names |
| Store Table | TBLSTR | Store # | Read for centre name |
| Field Table | TBLFLD | Field code + value | Read for schedule status description |
| Menu Control | MENUCTL | -- | Read at start (menu control) |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE_BATCH ||--o{ EXAM_SCHEDULE_DETAIL : "contains"
    EXAM_SCHEDULE_DETAIL }o--|| EXAM_APPLICATION : "books"
    EXAM_APPLICATION ||--o{ EXAM_SESSION : "has"
    EXAM_SCHEDULE_DETAIL }o--o{ EXAM_SCHEDULE_DETAIL : "cross-batch scan"
    EXAM_APPLICATION }o--|| EXAMINATION_MASTER : "for exam"
    EXAM_SCHEDULE_BATCH }o--|| EXAMINATION_MASTER : "schedules"
    EXAMINATION_MASTER ||--|| EXAM_CATEGORY : "classified by"
    EXAM_SCHEDULE_BATCH ||--o{ EXAMINER_ASSIGNMENT : "assigns"
    EXAMINER_ASSIGNMENT }o--o| EXAMINER_MASTER : "type 0"
    EXAMINER_ASSIGNMENT }o--o| TEACHER_MASTER : "other type"
    EXAM_SCHEDULE_BATCH }o--|| STORE_TABLE : "held at"
    EXAM_SCHEDULE_BATCH }o--|| SCHOOL_USER : "created by"
    EXAM_SCHEDULE_BATCH }o--|| SCHOOL_USER : "updated by"
    EXAM_SCHEDULE_BATCH }o--|| FIELD_TABLE : "status described by"

    EXAM_SCHEDULE_BATCH {
        string BatchNumber
        string StoreNumber
        date ScheduleDate
        string StudioNumber
        string ExamNumber
        string Status
        time StartTime
        time EndTime
        string CreatedByUser
        string UpdatedByUser
    }
    EXAM_SCHEDULE_DETAIL {
        string BatchNumber
        string ApplicationNumber
        string Status
        string UpdatedByUser
    }
    EXAM_APPLICATION {
        string ApplicationNumber
        string Status
        string UpdatedByUser
    }
    EXAM_SESSION {
        string ApplicationNumber
        string BatchTie
        string SessionTie
        date SessionStartDate
        time SessionStartTime
        date SessionEndDate
        string UpdatedByUser
    }
    EXAMINER_ASSIGNMENT {
        string ExaminerEntryNumber
        string ReturnedNumber
        string ExaminerType
    }
    EXAMINATION_MASTER {
        string ExamNumber
        string ExamName
        string ExamDescription
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Exam Schedule Batch (SXMSDH)

| Field | Type | Business meaning |
|---|---|---|
| SXSBCH | numeric(8) | Examination Schedule Batch # (the module's key input) |
| SXSSTR | numeric(3) | Store / centre number |
| SXSDTE | date | Schedule date |
| SXSSTD | numeric(3) | Examination studio number |
| SXEXMN | numeric(6) | Examination code |
| SXSSTS | char(1) | Batch status ('V' = voided; the module sets this at end of void) |
| SXSSTI / SXSETI | numeric(4) | Schedule start / end time |
| SXEB1S / SXEB1E | numeric(4) | Tea break 1 start / end time |
| SXELCS / SXELCE | numeric(4) | Lunch start / end time |
| SXEB2S / SXEB2E | numeric(4) | Tea break 2 start / end time |
| SXHCID / SXHCTI / SXHCDT | mixed | Created-by user #, time, date |
| SXHUID / SXHUTI / SXHUDT | mixed | Updated-by user #, time, date (set to void user on void) |

#### 9A.3.2 Exam Schedule Detail (SXMSDD, access path SDDLOG)

| Field | Type | Business meaning |
|---|---|---|
| SXSBCH | numeric(8) | Batch # the detail belongs to |
| SXDAP# | numeric | Candidate application # |
| SXDSTS | char(1) | Detail status ('V' set by this module; 'C' = completed, 'S' = scheduled) |
| SXDUDT / SXDUTI / SXDUID | mixed | Void date / time / user stamp |

SDDLOG is a renamed key access path over SXMSDD used to scan for the same application number
in other batches.

#### 9A.3.3 Exam Application (SXMEAP)

| Field | Type | Business meaning |
|---|---|---|
| (application #) | numeric | Candidate application # (key from the detail row) |
| SXESTS | char(1) | Application status; set to 'A' (absent) by this module |
| SXEUDT / SXEUTI / SXEUID | mixed | Absent-mark date / time / user stamp |

#### 9A.3.4 Exam Session (SXMESJ)

| Field | Type | Business meaning |
|---|---|---|
| SXSBT# | numeric | Batch tie # (zeroed when it matches the voided batch) |
| SXSTD# | numeric | Session tie # (zeroed with the batch tie) |
| SXSSDT | date | Session start date (zeroed) |
| SXSSSD | time | Session start time (zeroed) |
| SXSSED | date | Session end date (zeroed) |
| SXSUDT / SXSUTI / SXSUID | mixed | Clear date / time / user stamp |

#### 9A.3.5 Examiner Assignment (SXMENR)

| Field | Type | Business meaning |
|---|---|---|
| (entry # EN1/EN2/EN3) | numeric(8) | Examiner entry number keyed from the batch's examiner slots |
| SXRTNU | numeric(5) | Returned examiner / teacher number |
| SXETTY | char(1) | Examiner type ('0' = examiner master, otherwise teacher master) |

#### 9A.3.6 Supporting entities

- **Examination Master (GMEXM):** exam name (SXMSNM) and description (SXMNAM) for display.
- **Exam Category (SXMECA):** "take all subjects" flag (SXEASF) read during checks.
- **Examiner Master (SXMTCH) / Teacher Master (STCMST):** name components joined by SST508.
- **School User (SCHUSR):** SCHNAM resolved for creator / updater names.
- **Store Table (TBLSTR):** STSHRT resolved for the centre name.
- **Field Table (TBLFLD):** TBLDSC resolved for the status description (key = 'SXSSTS' + status).

### 9A.4 Relationship Descriptions

- An **Exam Schedule Batch** contains many **Exam Schedule Details** (one per candidate).
- Each **Exam Schedule Detail** books one **Exam Application**; the module voids the detail and
  may mark the application absent.
- An **Exam Application** has zero or more **Exam Session** rows; the module clears the
  session times of affected applications.
- A detail's application number is scanned across **Exam Schedule Detail** (via SDDLOG) to
  detect another batch still scheduling the same application (fundamental-exam protection).
- The batch references an **Examination Master** (exam), which is classified by an **Exam
  Category**; the batch also holds up to three **Examiner Assignment** slots resolving to an
  **Examiner Master** (type '0') or a **Teacher Master** (other types).
- The batch is held at a **Store** and carries creator / updater **School User** stamps; its
  status is described by a **Field Table** entry.

### 9A.5 Key Design Notes

- SXMSDD is opened update-capable (UF) and is written once per non-voided detail row; the
  renamed access path SDDLOG supports the cross-batch application scan without a second
  physical file.
- SXMEAP and SXMESJ are also opened UF; the module writes them only for applications not
  shared with another still-scheduled batch.
- SXMSDH is written last, after all details are processed, so the header void reflects a fully
  processed batch.
- All writes carry the current system date (from DAT507) and time plus the signed-on user
  number (the CLP parameter).

## 10. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Signed-on user | SGM580 'SCH' check must return OK (CLP) | silent end |
| User + school | SGM527 must return 'Y' before view or void | 05 |
| Examination Schedule Batch# | Mandatory | 01 |
| Schedule header | Must resolve for the display build | 02 |
| Batch header status | Must not be 'V' (already voided) | 04 |
| Candidate record completion | NOT a blocker in this SPECIAL variant (check commented out) | 03 unreachable |
| Cmd 07 | Required to confirm the void | n/a (silent redisplay) |

## 11. Business Objects

- Examination schedule batch (header + details)
- Candidate exam application and its exam sessions
- Examination, exam category, examiner assignments
- Store, school user, field table (reference data)

## 12. Database Analysis

### 12.1 SXMSDH -- Exam Schedule Header (UF, key)
Chained by batch # for display and for the final header void; first/last record reads drive
the scroll keys. Written once per void (status 'V' + audit stamp).

### 12.2 SXMSDD -- Exam Schedule Detail (UF, key; renamed path SDDLOG)
Read sequentially per batch (SETLL/READE); each non-voided row updated to 'V' + audit stamp.
SDDLOG re-reads the same file by application # for the cross-batch scan.

### 12.3 SXMEAP -- Exam Application (UF, key)
Chained by application #; status set to 'A' + audit stamp when the application is not
scheduled ('S') in another batch.

### 12.4 SXMESJ -- Exam Session (UF, key)
Read per affected application; session start/end values zeroed, batch/session ties zeroed on
match, audit stamp written.

### 12.5 Read-only files
GMEXM (exam name/description), SXMECA (category flag), SXMENR (examiner slots), SXMTCH
(examiner master), STCMST (teacher master), SCHUSR (user names), TBLSTR (centre name),
TBLFLD (status description), MENUCTL (menu control).

### 12.6 SXMSDDL1
Declared in the file table; no logic reference found in the staged source.

### 12.7 Field semantics
Physical layouts are not staged; field meanings are inferred from usage. Full layouts:
"Unable to determine from source code."

### 12.8 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See section 9A.2 for the mermaid source.

## 13. Data Flow

Input: batch # (typed or via SXM558), signed-on user # (CLP parameter). Processing: access
checks (SGM580, SGM527), display build (GETREC), void chain (SXMSDD -> SXMEAP/SXMESJ ->
SXMSDH). Output: updated records with audit stamps; redisplayed screen; error line messages.
No reports are printed by this module.

## 14. User Interface Analysis

### 14.1 Screen SXM603FM / SCRN1

| Field (business term) | Behaviour |
|---|---|
| Examination Batch# | The only input field; 8 numeric, suppress zeros; highlighted with indicator 21 on errors |
| Centre / Date | Display: store number + centre name, schedule date |
| Examination Studio / Code | Display: studio number; examination code + name + description |
| Schedule Start/End, Tea Break 1/2, Lunch | Display times |
| Schedule Batch Status | Display status code + description |
| Examiner #/Type/Name (x3) | Display examiner lines resolved from the masters |
| Creation / Updated By block | Display user names, dates, times |
| Error line | 60-char red message line (ERR record) |
| Function keys | Cmd 01 Return, Cmd 02 Srch Schedule Batch, Cmd 03 View Detail, Cmd 07 Confirm Void |

## 15. Reports

None. This module is an interactive void function; no printer files are opened.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Parameters | Purpose | Availability |
|---|---|---|---|
| SGM580 (CLP) | 'SCH', user, MINLVL, user#, level, 'SXM603', cancel code, store#, special level | School user authority check | Available |
| DATE10 | screen date | System date with century | Available (CTLSRC) |
| DAT507 | date, in/out formats | Date conversion (DMY/YMD) | Available (CTLSRC) |
| SXM558 | batch # in/out | Cmd 02 schedule batch search | Available (staged) |
| SXM542 | batch #, room time, from/to date, base #, option '2', exam type | Cmd 03 display-only schedule view | Not found |
| SGM527 | user #, school #, OK flag | School access authority check | Available (_SUBPROGRAMS) |
| SST508 | name components in, 40-char name out | Examiner/teacher name join | Available (_SUBPROGRAMS) |

### 16.2 Display Files

| File | Records | Use |
|---|---|---|
| SXM603FM | SCRN1 | Main batch/void screen |

## 17. Error Handling

Errors are written to the 60-char ERROR line (record ERR, message subfile with indicators
1/15/60 on the E-spec); indicator 21 highlights the batch# field. Error 05 (access), 01
(blank batch), 02 (batch not found), 04 (already voided). Error 03 is defined but unreachable
(see section 23.4). There is no rollback: updates are committed per row as the void loop
progresses.

## 18. Security

- CLP gate: SGM580 'SCH', MINLVL 1, PRGNM 'SXM603' (program header: allows users with
  special authority, eg EDU users).
- Runtime gate: SGM527 user+school check before view and before void (error 05).
- The module's SPECIAL behaviour (voiding completed batches) makes the authority gates the
  primary control; see Known Gaps.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Examination menu] --> CLP[SXM603CL controller]
    CLP --> AUTH[SGM580 school authority check]
    CLP --> RPG[SXM603 main program]
    RPG --> D10[DATE10]
    RPG --> D507[DAT507]
    RPG --> S558[SXM558 batch search]
    RPG --> S542[SXM542 display-only view]
    RPG --> G527[SGM527 school access check]
    RPG --> T508[SST508 name join]
```

| Level | Program | Role |
|---|---|---|
| 0 | SXM603CL | Controller (auth + call) |
| 1 | SXM603 | Screen + void logic |
| 2 | SGM580, DATE10, DAT507, SXM558, SXM542, SGM527, SST508 | Utilities and callees |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM603CL] --> RPG[SXM603]
    RPG --> DSPF[SXM603FM screen]
    RPG --> F1[SXMSDH header UF]
    RPG --> F2[SXMSDD detail UF + SDDLOG]
    RPG --> F3[SXMEAP application UF]
    RPG --> F4[SXMESJ session UF]
    RPG --> F5[GMEXM SXMECA SXMENR SXMTCH STCMST SCHUSR TBLSTR TBLFLD MENUCTL read-only]
    RPG --> C1[SXM558 staged]
    RPG --> C2[SXM542 not staged]
    RPG --> C3[SGM527 SST508 DATE10 DAT507]
```

## 21. Logical Architecture

Single-threaded interactive OPM RPG program behind a CLP controller. One workstation file,
four update-capable database files, nine read-only files. No job queue, no spooled output,
no subprograms of its own.

## 22. Diagram Index

| Figure | Type | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 (also BR wiki section 5) |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.8 |

## 23. Technical Observations

### 23.1 Code Complexity
The void path is a single inline block (no subroutines beyond GETREC); the cross-batch
fundamental-exam scan is a nested read loop per detail row.

### 23.2 Notable Patterns
- Named indicator KG = Cmd 07 (same family pattern as SXM563, whose source labels the
  following block "Cmd 07 - Accept Records").
- Indicator convention: after CHAIN / SETLL+READE the FOUND path is the N-indicator branch
  (N91 / N87 / N99) and the plain-indicator branch is the not-found path -- consistent
  across this program family (the same convention underlies the validated SXM554 / 439
  document set). Business behaviour is documented in normal terms accordingly.
- KRENAMESDDLOG gives SXMSDD a second key path for the application-number scan.
- Error line pattern: MOVELERR,n ERROR + SETON 21 + GOTO START.

### 23.3 Missing Documentation
- SXM542: not staged, no README entry -- behaviour beyond call parameters is "Unable to
  determine from source code."
- Physical file definitions for all SX*/GM* files not staged; layouts inferred from usage.

### 23.4 Commented-out / removed code
- Lines 210-214: the FOUND-based rejection block raising error 03 "Schedule had been updated,
  Void is not allowed !" is commented out -- this is the SPECIAL behaviour (void completed
  batches); message 03 is now unreachable.
- Lines 107-108 and 221-222 (09032C markers): the SCHUAL chain access checks are commented
  out and replaced by direct SGM527 calls; the SCHUAL file spec (line 51, 09032F marker) is
  also commented out.
- SXMSDDL1 (line 43) is declared but never referenced in the staged logic.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Availability |
|---|---|
| SXMSDH, SXMSDD (+SDDLOG), SXMEAP, SXMESJ | Physical definitions not staged; used per F-specs (UF where noted) |
| GMEXM, SXMECA, SXMENR, SXMTCH, STCMST, SCHUSR, TBLSTR, TBLFLD, MENUCTL | Read-only; definitions not staged |
| SXMSDDL1 | Declared only, unused |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (_SUBPROGRAMS) |
| DATE10, DAT507 | Available (CTLSRC) |
| SXM558 | Available (staged: 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry) |
| SGM527, SST508 | Available (_SUBPROGRAMS) |
| SXM542 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM603FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

7 callee programs, 14 database files declared (4 written, 9 read-only, 1 unused), 1 display
file. One dependency (SXM542) is Not found and is listed under Known Gaps.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SXM603CL.CLP | 31 | 01_SOURCE_FILE\SXM603CL_Void_Exam_Schedule_SPECIAL\SXM603CL.CLP |
| SXM603.RPG | 604 | 01_SOURCE_FILE\SXM603CL_Void_Exam_Schedule_SPECIAL\SXM603.RPG |
| SXM603FM.DSPF | 135 | 01_SOURCE_FILE\SXM603CL_Void_Exam_Schedule_SPECIAL\SXM603FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View functional specification from staged sources (S476, batch S476-S480) |

## Appendix D: Program Call Matrix

### SXM603CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority check | _SUBPROGRAMS |
| SXM603 | Start the void program | Own folder |

### SXM603.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 / DAT507 | Dates | CTLSRC (available) |
| SXM558 | Cmd 02 batch search | 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry |
| SXM542 | Cmd 03 display-only view | Not found |
| SGM527 | School access check | _SUBPROGRAMS |
| SST508 | Name joins | _SUBPROGRAMS |

---
## Provenance

Module S476 documentation generated fresh from the staged sources in
01_SOURCE_FILE\SXM603CL_Void_Exam_Schedule_SPECIAL\ (batch S476-S480, agent log
05_OUTPUT\_BUILDLOG_S476_S480.md).