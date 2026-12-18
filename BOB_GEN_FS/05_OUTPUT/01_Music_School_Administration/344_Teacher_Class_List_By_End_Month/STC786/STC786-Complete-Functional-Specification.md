# STC786 -- Teacher Class List By End Month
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.4 of this document |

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

The **Teacher Class List By End Month** (S344, written 28 Dec 2015 by Janice Tay) prints
the teacher class list for a chosen class end month (YYYYMM). The user selects a school
(single, multi-selected, or all), a course (single, multi-selected, or all), and an
optional course level, and runs the listing immediately or schedules it.

The controller (STC786CL) performs no user-authority gate; it allocates one private member
name shared by BOTH work files (WRKDLC for schools, WRKDPT for courses), overrides both
files to it, and after the screen submits job **STC787JQ** with the selection flags,
course level, report month, and member name (job queue from system option 9322).

The selection screen (STC786) enforces per-school user authority on every key press
(SGM527), plus an eligibility filter (TBLSTX: STBSCI='Y'), and validates the month and
schedule date/time. On accept it writes the school and course selections into the work
files.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| STC786CL.CLP | 77 | CL controller: work-file member allocation, job submission |
| STC786.RPG | 461 | Selection screen: validation, school/course selection, work-file writes |
| STC786FM.DSPF | 102 | Display file, record format SCRN1 |

Staged path: `01_SOURCE_FILE\STC786_Teacher_Class_List_By_End_Month\`.

### 1.2 Scope

In scope: controller, selection screen, work-file population, job submission.

Out of scope: batch program STC787JQ (source not staged) -- report layout and the exact
application of the month/level/flags inside the job are "Unable to determine from source
code."

## 2. Program Overview

### 2.1 STC786CL -- CL Controller (77 lines)

1. Declarations: cancel code (2), member name (8), run date/time (numeric 6 0 and
   character 6), school-selection flag (1), course-selection flag (1), course level
   (2 0 numeric and character), report month (6 0 numeric and character), job-queue lookup
   variables (option 9322 shape: 4 0 / 60 / 1 / 10 3 / 1 / 10), job queue (8).
2. CALL MBRGET (free member name); CALL ADDMBR ('WRKDLC' member); CALL ADDMBR
   ('WRKDPT' member); OVRDBF both files to the member.
3. CALL STC786 PARM(school-flag course-flag level report-month run-date run-time
   cancel-code).
4. If cancel code = 'NK': go to END1 -- ZAPMBR 'WRKDPT  ' member, ZAPMBR 'WRKDLC  '
   member (falls through to END).
5. Option 9322 via MENU16 -> job queue; report month and level converted to character.
6. Run date = 0 -> SCREEN1: SBMJOB CALL STC787JQ PARM(flags, level, month, member)
   JOB(STC787JQ) JOBQ(queue); CALL MSGJOBQ 'STC787JQ  '.
   Run date <> 0 -> same SBMJOB with SCDDATE/SCDTIME.
7. END: DLTOVR FILE(*ALL); ENDPGM.
8. Line 46 carries a commented-out `/* GOTO INTERACT */` (family leftover).

### 2.2 STC786 -- Selection Screen RPG (461 lines)

File specifications:

| File | Type | Notes |
|---|---|---|
| STC786FM | CF WORKSTN | Workstation display file, record format SCRN1 |
| MENUCTL | IF K DISK, UC | System control read |
| TBLSTR | IF K DISK | School table, read |
| TBLSTX | IF K DISK | Extended school table (eligibility flag + close date), read |
| MENUPRF | IF K DISK | Menu/user profile -- supplies school user number |
| SGMCCTL1 | IF K DISK | Course master view, keyed by course short name |
| WRKDLC | UF K DISK, A | School selection work file -- update, auto-locked |
| WRKDPT | UF K DISK, A | Course selection work file -- update, auto-locked |

- TTL text: "Class List By End Month". DSC text array: 2 x 45 -- "(Blank = all)",
  "Multi-selected". ERR array: 14 slots x 60; messages 01-13 defined.
- Entry parameters: school-selection flag (1A), course-selection flag (1A), course level
  (2 0), report month (6 0), run date (6 0), run time (6 0), cancel code (2A).
- Subroutines: INIT (called at start-up), CHKSTR (school check), CHKCSE (course check),
  WRTDTA (write selections on accept).
- Change marker: line 55 carries a '25039' prefix (SETOF 4143 -- clears indicators 41/43
  on each key entry).

### 2.3 STC786FM -- Display File (102 lines)

Record format SCRN1, 24x80, KEEP, BLINK, MSGLOC(24), PRINT, CHGINPDFT(CS):

- Row 1: 'STC786' (col 3); centered header CTLCTR (col 20); "Date:" + system date SCDATE
  (col 71, highlighted/underlined yellow).
- Row 2: TITLE (col 20, initialised to the TTL text); "Time:" + system TIME (col 71).
- Row 6: "School.........:" (col 10); school number WTRNUM 3Y 0 (col 27); school name
  output WTRNAM (REFFLD STRNAM TBLSTR, col 37). Indicator 24 = non-display + protected
  (multi-select); N24 = underlined; indicator 23 = reverse-image highlight (school error).
- Row 8: "Course Code....:" (col 10); course code WGCSNM 8A (col 27); course description
  output WGCDSC 40A (col 37). Indicator 44 = non-display + protected (multi-select);
  N44 = underlined; indicator 43 = highlight (course error).
- Row 10: "Course Level...:" (col 10); level WLVL 2Y 0 (col 27, underlined, edit code 4).
- Row 12: "Class End Month:" (col 10); month WREPYM 6Y 0 (col 27, edit code 4) + hint
  "( YYYYMM )" (col 34). Indicator 26 = highlight (month error).
- Row 15: "Report Run At Date...:" (col 10); WWRUND 8Y 0 (col 33, edit word
  "  /  /    ") + hint "(DD/MM/YYYY)" (col 44). Indicator 31 = highlight.
- Row 16: "Report Run At Time...:" (col 10); WRUNTM 6Y 0 (col 33, edit word
  "  :  :  ") + hint "(HH:MM:SS)" (col 44). Indicator 32 = highlight.
- Row 20: error message ERROR 60A (col 10, red, highlighted). Row 21: CTLSCR.
- Row 22: "Cmd 01 = Return" (col 2); "Cmd 03 = Multi Course" (col 32).
- Row 23: "Cmd 02 = Multi School" (col 2); "Cmd 07 = Accept" (col 32).
- Command keys declared: CF01, CF02, CF03, CF06 (N27), CF07, CF04, CF05. Only CF01/02/03/
  07 are handled by the program (see Technical Observations -- CF04/05/06 are dead).

## 3. Functional Specification

### 3.1 STC786CL -- Work-File Allocation and Submission

- One member name is added to BOTH WRKDLC and WRKDPT and both files are overridden to it
  before the screen opens.
- No authentication/authority step in the controller.
- On accept: option 9322 -> job queue; submit job STC787JQ with (school flag, course flag,
  level, month, member name), immediate or scheduled; MSGJOBQ 'STC787JQ  '.

### 3.2 STC786 -- Start-up and Defaults

1. Chain MENUCTL (header fields are referenced directly by the display file).
2. Chain MENUPRF by the signed-on user ID (SDS bytes 254-263): if found, the school user
   number (MENUSR) is taken from the record; otherwise the school user number is 0.
3. EXSR INIT: clear school number/name; set selection flags to 'N'; TITLE = TTL text;
   "(Blank = all)" into the school and course description areas; retrieve the system date
   (DATGET -> DATCHG -> XCENT/XDATE; DAT508 -> SCDATE header field; DAT507 -> SYSDAT
   YYYYMMDD and WSYSYM system YYMM -- WSYSYM is computed but never used, see Technical
   Observations).
4. Turn off indicators 22, 24, 27, 44 and enter the EXFMT loop.

### 3.3 STC786 -- SCRN1 Command Key Routing

On every key entry: clear the error line; SETOF 21, 23, 25; SETOF 41, 43 (25039 change);
SETOF 26; clear indicators 28-34 (MOVEA '0000000' *IN,28).

- Cmd01 (KA): cancel code 'NK', end program (controller deletes both members).
- Cmd02 (KB): CALL SST632 (school multi-selection) with the school flag returned:
  - 'Y': clear school number/name, SETON 24 (write-protect), show "Multi-selected".
  - otherwise: SETOF 24, show "(Blank = all)", flag = 'N'.
- Cmd03 (KC): CALL SST640 (course multi-selection) with the course flag returned:
  - 'Y': SETON 44 (write-protect), show "Multi-selected".
  - otherwise: SETOF 44, show "(Blank = all)", flag = 'N'; then UNLCK WRKDPT.
- On every other key press (Enter/Cmd07), in sequence:
  1. SGM527 authority check (lines 100-110): blank flag; CALL SGM527 with (school user
     number, school number, flag). Flag <> 'Y' -> message 12, SETON 23, redisplay.
  2. TBLSTX eligibility (lines 112-119): chain TBLSTX by school number; not found OR
     STBSCI <> 'Y' -> message 13, SETON 23, redisplay.
  3. CHKSTR (unless multi-school, N24) and CHKCSE (unless multi-course, N44).
  4. Report-month validation (3.4).
  5. Schedule date/time validation (3.5).
- Cmd07 (KG): EXSR WRTDTA; cancel code 'OK'; end.
- Any other key: redisplay.

### 3.4 STC786 -- Report-Month Validation (lines 124-163)

1. Month zero -> message 07 ("Report month must not be blank !"), SETON 26.
2. Expand to first day: TEMMM = month, TEMDD = 01 -> WRPYMD (YYYYMMDD); DAT507 converts
   YMD -> DMY into the DDMMYYYY working field.
3. SGM525 calendar validity -> failure shows message 08 ("Report month must be in YYYYMM
   format."), SETON 26.
4. DAT506 year-range check -> failure shows the DAT506-supplied message into the error
   line, SETON 26.
5. (The "month <= system month" rule, message 09, is defined but never referenced.)

### 3.5 STC786 -- Schedule Date/Time Validation (lines 165-273)

Skipped when run date = 0 AND run time = 0 (immediate run). Otherwise:

1. Run date zero -> message 03, SETON 31.
2. DAT505 converts the 8-digit date to 6-digit (WRUNDT) + century (WRUNCN); IDATE checks
   calendar validity -> message 03.
3. DAT506 checks the year range -> DAT506-supplied message, SETON 31.
4. DATCHG splits the 6-digit date into SCHDAT (YYYYMMDD) + SCHCEN (century).
5. SCHCEN < XCENT -> message 04 ("Run at Date cannot be before Current Date."); same
   century and SCHDAT < XDATE -> message 04. (LIVE: INIT is called at start-up, so
   XCENT/XDATE hold the real system date.)
6. Run time zero -> message 05, SETON 32.
7. Time < 0 or > 235959 -> message 06; minutes (= time/100) > 59 -> message 06; seconds >
   59 -> message 06.
8. TIME -> QTIME; same day (SCHCEN = XCENT and SCHDAT = XDATE) and time < QTIME ->
   message 06. (LIVE.)

### 3.6 STC786 Subroutines

**INIT** (lines 406-441): initialisation described in 3.2.3; called from the mainline.

**CHKSTR** (lines 367-382): single school: chain TBLSTR; found -> school name displayed,
SETOF 23; not found -> message 01 ("School entered does not exist."), SETON 23, redisplay.
Blank school -> "(Blank = all)" in the name area, SETOF 24.

**CHKCSE** (lines 386-402): single course: chain SGMCCTL1; found -> description displayed,
SETOF 43; not found -> message 02 ("Course code selected does not exist."), SETON 43,
redisplay. Blank course -> "(Blank = all)".

**WRTDTA** (lines 291-363): on accept --
- Schools (only when indicator 24 is off):
  - Single school (non-zero): school flag 'Y'; WSTORE = school; chain WRKDLC; if absent,
    WRITER.
  - Blank school: school flag 'Y'; SETLL TBLSTR *LOVAL; READ loop: for each school, chain
    TBLSTX -- if found AND STBSCI='Y' AND (STBCDT=0 OR STBCDT >= WRPYMD [report month's
    first day]) AND absent from WRKDLC: WSTORE = school, WRITER.
- Courses (only when indicator 44 is off):
  - Single course (non-blank): chain SGMCCTL1; if found, course flag 'Y'; chain WRKDPT by
    course number; if absent, write ASNUM = course number with IDEPT/ISDEPT/ICLAS/ISCLAS
    zero (ISCLAS zero written twice; INUMBR left implicit) and WRITER.
  - Blank course: SETLL SGMCCTL1 *LOVAL; READ loop writing one row per course (same zero
    key pattern, deduplicated by chain).
- Multi-select modes: no writes (SST632/SST640 already populated the members).

## 4. Logical Application Structure

```
STC786CL (CL controller)
|-- CALL MBRGET ................ free work-file member name
|-- CALL ADDMBR ................ add member to WRKDLC and WRKDPT
|-- OVRDBF WRKDLC/WRKDPT ....... private work files for the session
|-- CALL STC786 ................ selection screen (RPG)
|     |-- MENUCTL .............. screen header (read)
|     |-- MENUPRF .............. user profile (read; school user number)
|     |-- TBLSTR ............... school table (read; full scan for all-schools)
|     |-- TBLSTX ............... extended school table (read; eligibility filter)
|     |-- SGMCCTL1 (SGMCCT) .... course master (read; check + full scan)
|     |-- WRKDLC ............... school selection (update, auto-lock)
|     |-- WRKDPT ............... course selection (update, auto-lock)
|     |-- SST632 ............... school multi-selection (Cmd02)
|     |-- SST640 ............... course multi-selection (Cmd03)
|     |-- SGM527 ............... per-school user authority (every key press)
|     `-- SGM525, DAT507, DAT505, IDATE, DAT506, DATCHG, DATGET, DAT508
|            (month + schedule validation/conversion utilities)
|-- CALL MENU16 ................ job queue lookup (option 9322)
|-- SBMJOB STC787JQ ............ batch job
|     `-- STC787JQ ............. batch print program (source not staged)
|-- CALL MSGJOBQ ............... post job-submission message
`-- CALL ZAPMBR ................ delete both members (cancel path only)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu invokes STC786CL. The controller allocates one private member shared by both
work files, overrides WRKDLC and WRKDPT to it, and opens the selection screen. (There is
no controller-level authority check.)

On the screen the user enters the class end month (required), a school (single code or
blank for all; Cmd02 multi-selection via SST632 write-protects the field), a course
(single code or blank for all; Cmd03 multi-selection via SST640 write-protects the field),
and an optional course level. Every key press re-runs the SGM527 school-authority check
and the TBLSTX eligibility check plus all field validations; errors appear on row 20 with
the offending field highlighted.

On Cmd07 (Accept), the program writes the school selection into the WRKDLC member
(single -> one row; blank -> one row per eligible, non-closed school) and the course
selection into the WRKDPT member (single -> one row; blank -> one row per course), sets the
selection flags, and returns the OK code. The controller resolves the job queue (option
9322 via MENU16) and submits job STC787JQ with (school flag, course flag, level, month,
member name) -- immediately or scheduled. MSGJOBQ posts the submission message.

On Cmd01 (Return) the controller deletes both members (ZAPMBR x2) and ends without
submitting.

### 5.2 Process Flow Diagram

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

## 6. Decision Logic

### 6.1 School Selection Mode

| Condition | Mode |
|---|---|
| Indicator 24 on (after Cmd02) | Multi-school: field protected; SST632's rows are the selection |
| School number non-zero | Single school: authority + eligibility + existence checked; one row on accept |
| School number zero | All eligible schools: TBLSTR scan with TBLSTX STBSCI='Y' and STBCDT test |

### 6.2 Course Selection Mode

| Condition | Mode |
|---|---|
| Indicator 44 on (after Cmd03) | Multi-course: field protected; SST640's rows are the selection |
| Course code non-blank | Single course: existence-checked; one row on accept |
| Course code blank | All courses: full course-master scan; one row per course on accept |

### 6.3 Per-Key-Press Gates (every non-exit key)

| Gate | Condition | Outcome |
|---|---|---|
| SGM527 authority | Flag <> 'Y' for user + school | Message 12, school field highlighted, stay |
| TBLSTX eligibility | Not found or STBSCI <> 'Y' | Message 13, school field highlighted, stay |

### 6.4 Field Validation

| Field | Condition | Outcome |
|---|---|---|
| School (single) | Not found in TBLSTR | Message 01, stay |
| Course (single) | Not found in SGMCCTL1 | Message 02, stay |
| Report month | Zero | Message 07, stay |
| Report month | Invalid calendar (SGM525) | Message 08, stay |
| Report month | Year out of range (DAT506) | DAT506 message, stay |
| Course level | None -- passed through | no error possible |

### 6.5 Schedule Validation (only when date or time nonzero)

| Condition | Outcome |
|---|---|
| Date zero, time nonzero | Message 03 |
| Date invalid calendar (IDATE on 6-digit form) | Message 03 |
| Year out of range (DAT506) | DAT506 message |
| Earlier century, or same century + earlier date | Message 04 (live check) |
| Time zero | Message 05 |
| Time out of range / min / sec | Message 06 |
| Same-day time earlier than now | Message 06 (live check) |

### 6.6 Controller Submission

| Condition | Outcome |
|---|---|
| Cancel code 'NK' | ZAPMBR x2 + DLTOVR + end |
| Cancel code 'OK', run date = 0 | SBMJOB immediate, JOB(STC787JQ) |
| Cancel code 'OK', run date <> 0 | SBMJOB with SCDDATE/SCDTIME, JOB(STC787JQ) |

## 7. State Transitions

Screen states are driven by display indicators:

| State | Indicators | Effect |
|---|---|---|
| Normal entry | 23, 24 off (school); 43, 44 off (course) | School/course fields underlined and editable |
| Multi-school | 24 on | School field non-display + protected; name area shows "Multi-selected" |
| Multi-course | 44 on | Course field non-display + protected; description shows "Multi-selected" |
| School error | 23 on | School field reverse-highlighted; messages 01/12/13 |
| Course error | 43 on | Course field reverse-highlighted; message 02 |
| Month error | 26 on | Month field highlighted; messages 07/08 or DAT506 text |
| Schedule-date error | 31 on | Date field highlighted; messages 03/04 or DAT506 text |
| Schedule-time error | 32 on | Time field highlighted; messages 05/06 |

Transitions: any error state -> Normal on the next clean key entry; Normal -> Multi-school
on Cmd02 with selections; Multi-school -> Normal on Cmd02 with no selections; any state ->
exit on Cmd01 or Cmd07 (after validation). Work-file rows are written only on accept.

## 8. Business Rules

Full list (from the Business Rules Wiki).

### BR-001: No controller-level authority gate
STC786CL contains no call to SGM580 or any other user-authority program; access relies on
the menu hierarchy plus the in-screen school authority check (BR-003).
Source: STC786CL.CLP (no authority call).

### BR-002: Private members are allocated for both work files
One member name (MBRGET) is added to BOTH WRKDLC and WRKDPT (ADDMBR x2) and both files
are overridden to it (OVRDBF x2); on cancel both members are removed (ZAPMBR x2); the
member name is passed to the batch job.
Source: STC786CL.CLP lines 33-37, 74-75.

### BR-003: Every school is checked against the user's authorised stores on each key press
SGM527 is called with the school user number (from MENUPRF) and the entered school number;
a non-'Y' result shows "You are not authorised to select this school." and blocks the
entry. In multi-school mode the school number is zero at the call.
Source: STC786.RPG lines 100-110; ERR message 12.

### BR-004: The school must be a valid, flagged school in the extended school table
TBLSTX must contain the school with STBSCI='Y'; otherwise "This is not valid school
code."
Source: STC786.RPG lines 112-119; ERR message 13.

### BR-005: Single school codes must exist in the school table
CHKSTR chains TBLSTR; found -> name displayed; not found -> "School entered does not
exist."
Source: STC786.RPG lines 367-382; ERR message 01.

### BR-006: Course codes must exist in the course master
CHKCSE chains SGMCCTL1; found -> description displayed; not found -> "Course code
selected does not exist."; blank = all courses.
Source: STC786.RPG lines 386-402; ERR message 02.

### BR-007: Multi-selections write-protect their fields
Cmd02 -> SST632 (schools), Cmd03 -> SST640 (courses); on selection the field shows
"Multi-selected" and is protected; on none, "(Blank = all)" and released; WRKDPT lock
released after Cmd03.
Source: STC786.RPG lines 64-97; STC786FM.DSPF indicator-driven protect/underline.

### BR-008: The class end month is required and must be a valid YYYYMM
Zero -> message 07; calendar invalid (SGM525 via first-of-month expansion) -> message 08;
year out of range -> DAT506 message. Message 09 ("<=" system month) is defined but never
enforced.
Source: STC786.RPG lines 124-163.

### BR-009: Run date and time are optional; both zero means run immediately
Both zero -> skip validation, immediate job.
Source: STC786.RPG lines 165-172; STC786CL.CLP lines 58-72.

### BR-010: The run-at date must be valid and not before the current date
Zero-with-time or invalid calendar -> message 03; year out of range -> DAT506 message;
earlier century or earlier same-century date -> message 04 (live: INIT is called).
Source: STC786.RPG lines 176-234; INIT lines 406-441 called at line 47.

### BR-011: The run-at time must be a valid 24-hour time
Zero with a date -> message 05; range/min/sec -> message 06; same-day earlier-than-now ->
message 06 (live).
Source: STC786.RPG lines 236-273.

### BR-012: Accept writes both selections into the work files
Schools: single -> one row; blank -> one row per TBLSTR school that passes TBLSTX
(STBSCI='Y') and the close-date test (STBCDT=0 or >= month start); courses: single -> one
row; blank -> one row per course; flags MTRNUM/MCRSCD set 'Y'; dedup by chain.
Source: STC786.RPG lines 291-363.

### BR-013: The batch job carries flags, level, month, and member name
Job STC787JQ (program number differs from module -- family quirk) with (school flag,
course flag, level, month, member name); job queue from option 9322; MSGJOBQ 'STC787JQ  '.
Source: STC786CL.CLP lines 50-72.

### BR-014: Cancel removes both work-file members and submits nothing
Cmd01 -> cancel code 'NK' -> ZAPMBR x2 + DLTOVR + end.
Source: STC786.RPG lines 59-62; STC786CL.CLP lines 42-44, 74-77.

### BR-015: Both work files are locked while the screen is open
WRKDLC and WRKDPT F-specs carry automatic record locking.
Source: STC786.RPG lines 15-16.

## 9. User Stories

Full list (from the User Stories document).

### US-001 | Access the Teacher Class List By End Month
As a school administration user, I want to open the Teacher Class List By End Month from
the menu, so that I can produce the class list for a month.
Acceptance criteria:
- The menu item opens the screen with session-private members of both work files.
- Observed: no controller authority gate; the in-screen SGM527 check runs per key press.

### US-002 | Set the class end month (required)
As a school administration user, I want to choose the class end month (YYYYMM) whose
teacher class list I need, so that the report covers exactly that month.
Acceptance criteria:
- Blank -> "Report month must not be blank !".
- Invalid -> "Report month must be in YYYYMM format.".
- Out-of-range year -> DAT506 message.
- Observed: future months are not blocked (message 09 unused).

### US-003 | Select schools for the listing
As a school administration user, I want to choose which schools' classes appear in the
list -- one school, several schools, or all schools, so that the report matches the scope
I need.
Acceptance criteria:
- Single school: SGM527 authority + TBLSTX eligibility (STBSCI='Y') + TBLSTR existence;
  name displayed when valid.
- Multiple schools: Cmd02 -> SST632; field shows "Multi-selected" and is protected.
- All schools: blank; eligible, non-closed schools (STBCDT=0 or >= month start) included.
- On accept the selection is stored in the session-private WRKDLC member.

### US-004 | Select courses for the listing
As a school administration user, I want to choose which courses' classes appear in the
list -- one course, several courses, or all courses, so that the report matches the scope
I need.
Acceptance criteria:
- Single course: must exist in the course master (else message 02); description displayed.
- Multiple courses: Cmd03 -> SST640; field shows "Multi-selected" and is protected.
- All courses: blank code.
- On accept the selection is stored in the session-private WRKDPT member.

### US-005 | Optionally set a course level
As a school administration user, I want to optionally restrict the listing by course
level, so that I can focus on one level's classes.
Acceptance criteria:
- The 2-digit level is carried to the batch job.
- Observed: no validation at all; message 11 ("Please key in 1,2 or 3 only !") unused;
  batch interpretation Unable to determine from source code.

### US-006 | Schedule or immediately run the listing
As a school administration user, I want to either run the list right away or schedule it
for a later date and time, so that the printout is produced when I need it.
Acceptance criteria:
- Both schedule fields zero -> immediate run.
- Date + time -> scheduled run (SCDDATE/SCDTIME).
- Validation per BR-010/BR-011 (past-date and same-day-past-time checks are live).
- Job queue from system option 9322.

### US-007 | Cancel the request and clean up
As a school administration user, I want to return to the menu without running the listing,
so that I can correct my selection or change my mind.
Acceptance criteria:
- Cmd01 ends the module without submitting any job.
- Both session work-file members are removed.

### US-008 | Receive confirmation that the print job was submitted
As a school administration user, I want to be told that my class list job was submitted,
so that I know the report is running and where to look for it.
Acceptance criteria:
- A submission message referencing STC787JQ is posted after submission.
- The job carries school flag, course flag, level, month, and member name.
- Report contents are produced by STC787JQ (source not staged -- Unable to determine from
  source code).

## 10. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | School (any mode) | SGM527 must return 'Y' | You are not authorised to select this school. |
| V2 | School (any mode) | TBLSTX entry with STBSCI='Y' | This is not valid school code. |
| V3 | School (single) | Must exist in TBLSTR | School entered does not exist. |
| V4 | Course (single) | Must exist in course master | Course code selected does not exist. |
| V5 | Class end month | Required | Report month must not be blank ! |
| V6 | Class end month | Valid YYYYMM (SGM525) | Report month must be in YYYYMM format. |
| V7 | Class end month | Year within range (DAT506) | Text supplied by DAT506 |
| V8 | Class end month | "<= system month" defined, NOT enforced | (message 09 never shown) |
| V9 | Course level | No validation | none |
| V10 | Run-at date | Nonzero with time; valid calendar; year in range | Messages 03 / DAT506 text |
| V11 | Run-at date | Not before current date (live) | Run at Date cannot be before Current Date. |
| V12 | Run-at time | Nonzero with date; 00:00:00-23:59:59; min/sec <= 59 | Messages 05 / 06 |
| V13 | Run-at time | Same-day: not earlier than now (live) | Invalid Run at Time entered. |

## 11. Business Objects

| Object | Persistence | Description |
|---|---|---|
| Class Listing Request | Two work-file members (WRKDLC + WRKDPT, one shared member name) + scalar parameters | School rows, course rows, selection flags, course level, report month |
| Job Submission | IBM i job queue entry | Job STC787JQ (immediate or scheduled) calling STC787JQ |
| System Control Record | MENUCTL (persistent, read-only) | Screen header data |
| User Profile Link | MENUPRF (persistent, read-only) | School user number for the authority check |

## 12. Database Analysis

### 12.1 MENUCTL / MENUPRF -- Control Files

MENUCTL: single-record control; chained at start; CTLCTR/CTLSCR displayed via REFFLD.
MENUPRF: chained by the signed-on user ID (SDS 254-263); MENUSR supplies the school user
number for SGM527. Both read-only.

### 12.2 TBLSTR / TBLSTX -- School Tables

TBLSTR: the school list (STRNUM number, STRNAM name). Chained for single-school existence
and name display; READ-enumerated for the all-schools scan.
TBLSTX: extended school table keyed by school number (definition not staged). Fields used:
STBSCI (eligibility flag, must be 'Y'), STBCDT (close date; included when 0 or >= report
month first day). Both read-only.

### 12.3 SGMCCT (via SGMCCTL1) -- Course Master

Unique physical file; LF re-keys by SGCSNM (8A course short name). Fields: SGCSNM, SGCNUM
6 0, SGCDSC 40A. Single-course chain, description display, all-courses SETLL/READ scan.
Read-only.

### 12.4 WRKDLC / WRKDPT -- Selection Work Files (MMSRC)

WRKDLC: keyed WSTORE 3 0 + WDEPT 3 0; this module writes WSTORE = school, department zero.
WRKDPT: references INVMST; 6-part key ASNUM/IDEPT/ISDEPT/ICLAS/ISCLAS/INUMBR; this module
writes ASNUM = course number, others zero. One shared private member per session
(MBRGET/ADDMBR x2/OVRDBF x2), removed on cancel (ZAPMBR x2), consumed by the batch job by
member name. Automatic record locking on both.

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL {
        numeric SchoolNumber
        string SchoolName
    }
    SCHOOL_EXTENSION {
        numeric SchoolNumber
        string EligibleFlag
        numeric CloseDate
    }
    COURSE_MASTER {
        numeric CourseNumber
        string CourseShortName
        string CourseDescription
    }
    WORK_DELIVERY_SELECTION {
        numeric StoreKey
        numeric DepartmentKey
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
    }
    MENU_PREREQUISITE {
        string MenuPrefix
        numeric SchoolUserNumber
    }
    SCHOOL ||--|| SCHOOL_EXTENSION : "extended by flags and close date"
    SCHOOL ||--o| WORK_DELIVERY_SELECTION : "selection copies school code into"
    COURSE_MASTER ||--o| WORK_COURSE_SELECTION : "selection copies course number into"
    MENU_PREREQUISITE ||--o| WORK_DELIVERY_SELECTION : "user authority scopes the selection for"
    SYSTEM_CONTROL ||--|| WORK_DELIVERY_SELECTION : "headers the selection screen for"
```

(See the ERD document `STC786-ERD.md` for full entity definitions and design notes.)

## 13. Data Flow

```
Menu (Teacher Class List By End Month)
   |  (program call)
   v
STC786CL
   |-- MBRGET/ADDMBR x2/OVRDBF x2 <--> shared private member (WRKDLC + WRKDPT)
   |
   v
STC786 <--> STC786FM (screen I/O)
   ^    |
   |    +-- MENUCTL (read: header)
   |    +-- MENUPRF (read: school user number from user ID)
   |    +-- TBLSTR (read: school check; full scan for all-schools)
   |    +-- TBLSTX (read: eligibility flag + close date filter)
   |    +-- SGMCCTL1/SGMCCT (read: course check; full scan for all-courses)
   |    +-- WRKDLC (write: school selection rows on accept)
   |    +-- WRKDPT (write: course selection rows on accept)
   |    +-- SST632 (Cmd02; writes WRKDLC rows itself, returns flag)
   |    +-- SST640 (Cmd03; writes WRKDPT rows itself, returns flag)
   |    +-- SGM527 (per-key-press school authority check)
   |    +-- month/schedule utilities (SGM525, DAT507, DAT505, IDATE, DAT506,
   |         DATCHG, DATGET, DAT508)
   v
STC786CL
   |-- MENU16 (option 9322 -> job queue)
   |-- SBMJOB STC787JQ: (school flag, course flag, level, month, member name)
   |        |
   |        v
   |   STC787JQ (batch report; source not staged) <--> WRKDLC + WRKDPT member
   |-- MSGJOBQ 'STC787JQ  '
   v
User message queue (submission notification)
```

## 14. User Interface Analysis

### 14.1 SCRN1 -- Class List By End Month (STC786FM)

| Row | Item | Business meaning |
|---|---|---|
| 1-2 | 'STC786', centered header, TITLE ("Class List By End Month"), Date/Time | Standard furniture; date from DAT508, time from system |
| 6 | "School.........:" + 3-digit number + name output | School selection (validated per key press); "Multi-selected" when protected |
| 8 | "Course Code....:" + 8A code + 40A description output | Course selection; "Multi-selected" when protected |
| 10 | "Course Level...:" + 2-digit level | Optional scope; NO validation |
| 12 | "Class End Month:" + 6-digit month + hint "( YYYYMM )" | Required scope; edit code 4 (YYYYMM display) |
| 15-16 | "Report Run At Date...:" (DD/MM/YYYY) / "Report Run At Time...:" (HH:MM:SS) | Optional schedule; both zero = immediate |
| 20 | Error message line (60 chars, red) | All validation errors |
| 21 | Screen name | From system control |
| 22-23 | Cmd 01 = Return / Cmd 02 = Multi School / Cmd 03 = Multi Course / Cmd 07 = Accept | Command key labels |

Command keys handled: CF01 Return, CF02 Multi School, CF03 Multi Course, CF07 Accept.
Declared but unhandled: CF04, CF05, CF06 (N27 -- indicator 27 never set).

## 15. Reports

| Item | Detail |
|---|---|
| Report | Teacher class list by end month |
| Delivery | Background batch job STC787JQ, immediate or scheduled |
| Program | STC787JQ, parameters: school-selection flag (1A), course-selection flag (1A), course level (2A char), report month (6A char), work-file member name (8A) |
| Job name | STC787JQ (both paths); MSGJOBQ string 'STC787JQ  ' |
| Job queue | System option 9322 (looked up via MENU16) |
| Report contents, layout | Unable to determine from source code (STC787JQ not staged) |

No printer file is referenced by the staged sources of this module (any printer file
would belong to STC787JQ).

## 16. External Interfaces

### 16.1 Program Calls

| Caller | Called program | Purpose | Availability |
|---|---|---|---|
| STC786CL | MBRGET | Free work-file member name | Not found (per batch instructions) |
| STC786CL | ADDMBR | Add member to WRKDLC and WRKDPT (2x) | Not found (per batch instructions) |
| STC786CL | STC786 | Selection screen | Available |
| STC786CL | ZAPMBR | Remove both members on cancel (2x) | Not found (per batch instructions) |
| STC786CL | MENU16 | Job queue lookup (option 9322) | Available (CTLSRC) |
| STC786CL | STC787JQ | Batch print (via SBMJOB) | Not found |
| STC786CL | MSGJOBQ | Job submission message | Available (CTLSRC) |
| STC786 | SST632 | School multi-selection (Cmd02) | Available |
| STC786 | SST640 | Course multi-selection (Cmd03) | Available |
| STC786 | SGM527 | Per-school user authority (every key press) | Available |
| STC786 | SGM525 | Report-month calendar validity | Available |
| STC786 | DAT507 | YMD->DMY conversion | Available (CTLSRC) |
| STC786 | DAT505 | 8- to 6-digit date conversion | Available (CTLSRC) |
| STC786 | IDATE | 6-digit date validity | Available |
| STC786 | DAT506 | Year range; supplied message (2 call sites) | Available |
| STC786 | DATCHG | Century/date split (2x: schedule + INIT) | Available (CTLSRC) |
| STC786 | DATGET | System date (INIT) | Available (CTLSRC) |
| STC786 | DAT508 | System date DDMMYYYY (INIT) | Available |

Note: there is no SGM580 call anywhere in this module.

### 16.2 Display Files

| Display file | Record format | Role | Availability |
|---|---|---|---|
| STC786FM | SCRN1 | Selection screen | Available |
| SST632FM | (its own) | School multi-selection (belonging to SST632) | Available |
| SST640FM | (its own) | Course multi-selection (belonging to SST640) | Available |

## 17. Error Handling

- All screen errors show on row 20; the program returns to the screen -- it never aborts
  on validation errors.
- Error indicators 23 (school), 26 (month), 31 (date), 32 (time), 43 (course) highlight
  the offending field; 24/44 switch the fields between editable and protected.
- The error array declares 14 messages; 13 are defined; messages 09, 10, 11 are defined
  but never referenced (Technical Observations).
- Two validations rely on callees (SGM527 flag semantics, DAT506 message text).
- Controller: cancel -> members deleted; accept -> unconditional job submission (no error
  path on the SBMJOB itself).

## 18. Security

- No controller-level gate: STC786CL does not call SGM580/GETUSR; access is limited by
  menu reachability (gap vs S342).
- In-screen authority IS enforced: SGM527 per-school check on every key press, using the
  school user number from the MENUPRF record keyed by the signed-on user ID.
- TBLSTX eligibility (STBSCI='Y') adds a second school gate, applied on key presses and on
  the all-schools scan (with the close-date test).
- Session isolation: one shared private member for both work files, passed to the batch
  job by name.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu - Teacher Class List By End Month] --> CLP[STC786CL]
    CLP --> M1[MBRGET]
    CLP --> M2[ADDMBR x2]
    CLP --> RPG[STC786 selection screen]
    CLP --> Z[ZAPMBR x2 on cancel]
    CLP --> MENU16[MENU16 job queue lookup]
    CLP --> MSGJOBQ[MSGJOBQ job message]
    CLP -->|SBMJOB batch| JQ[STC787JQ job]
    JQ --> B[STC787JQ batch print - source not staged]
    RPG --> SST632[SST632 multi-school select]
    SST632 --> WFL[WRKDLC work file]
    RPG --> WFL
    RPG --> SST640[SST640 multi-course select]
    SST640 --> WFP[WRKDPT work file]
    RPG --> WFP
    RPG --> AUTH[SGM527 school authority]
    RPG --> VAL[Validation set: SGM525 DAT507 DAT505 IDATE DAT506 DATCHG DATGET DAT508]
```

| Level | Program | Called by |
|---|---|---|
| 0 | Menu | -- |
| 1 | STC786CL | Menu |
| 2 | MBRGET, ADDMBR, STC786, ZAPMBR, MENU16, MSGJOBQ, STC787JQ (SBMJOB) | STC786CL |
| 3 | STC787JQ | STC787JQ job |
| 3 | SST632, SST640, SGM527, SGM525, DAT507, DAT505, IDATE, DAT506, DATCHG, DATGET, DAT508 | STC786 |
| 4 | WRKDLC, WRKDPT, TBLSTR, TBLSTX, SGMCCTL1, MENUCTL, MENUPRF (data) | STC786 / SST632 / SST640 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[STC786CL controller] --> MEMC[Member management: MBRGET ADDMBR ZAPMBR]
    CLP --> R[STC786 screen program]
    R --> DF[STC786FM display file]
    R --> SCHC[SCHOOL TBLSTR]
    R --> SCHE[SCHOOL_EXTENSION TBLSTX]
    R --> CM[COURSE_MASTER SGMCCT via SGMCCTL1]
    R --> WFL[WORK_DELIVERY_SELECTION WRKDLC]
    R --> WFP[WORK_COURSE_SELECTION WRKDPT]
    R --> SS[SST632 multi-school component]
    SS --> WFL
    R --> SC[SST640 multi-course component]
    SC --> WFP
    R --> AUTH[SGM527 authority component]
    R --> DTU[Shared date utility set]
    CLP --> MQ[Job queue utilities: MENU16 MSGJOBQ]
    CLP --> BJ[Batch component: STC787JQ - source not staged]
    BJ --> WFL
    BJ --> WFP
```

## 21. Logical Architecture

1. **Presentation**: STC786FM/SCRN1 selection screen; SST632FM and SST640FM sub-screens
   (external components).
2. **Application (interactive)**: STC786 -- validation, school/course selection, work-file
   population.
3. **Controller / coordination**: STC786CL -- member lifecycle (two files, one member),
   job queue resolution, job submission, user notification. (No authentication layer.)
4. **Batch**: STC787JQ -- the actual class listing (outside staged sources).
5. **Shared services**: SGM527 (school authority), MBRGET/ADDMBR/ZAPMBR (member
   management), date utilities, MENU16/MSGJOBQ (job services), MENUCTL/MENUPRF (control).

Coupling: positional call parameters plus the shared work-file member name as the
data hand-off to the batch component.

## 22. Diagram Index

| Figure | Title | In this document | Also in |
|---|---|---|---|
| fig1 | Process Flow | Section 5.2 | BR Wiki Section 5 |
| fig2 | Component Dependency | Section 20 | -- |
| fig3 | Call Hierarchy | Section 19 | -- |
| fig4 | ERD | Section 12.5 | ERD document |

## 23. Technical Observations

### 23.1 Code Complexity

- Highest of the family so far: 461-line RPG with four subroutines and two work files;
  the all-schools and all-courses SETLL/READ scans in WRTDTA are nested with three-level
  conditional blocks (TBLSTX chain, STBSCI, STBCDT).
- The CL controller adds the second work file to the standard allocate -> screen -> submit
  structure (ADDMBR/OVRDBF/ZAPMBR x2).

### 23.2 Notable Patterns

- One member name shared by two work files -- a single hand-off covers both selection
  dimensions (contrast S343, where the teacher is a scalar parameter).
- Selection flags (MTRNUM/MCRSCD) tell the batch job whether the work files carry a scope.
- The schedule-date/time validation block is the same family copy as STC598/STC671 -- but
  here the INIT subroutine IS called (line 47), so the past-date and same-day checks are
  live (they are dead in STC671).
- SGM527 is called on every non-exit key press, including in multi-select mode where the
  school number is zero -- the zero-school authority semantics are SGM527's, not this
  program's.

### 23.3 Missing Documentation

- STC787JQ (batch print) has no staged source; report layout, source files read, and scope
  application inside the job are undocumented.
- TBLSTX's physical definition is not staged anywhere in `01_SOURCE_FILE`; STBSCI/STBCDT
  semantics are from usage only.
- MBRGET/ADDMBR/ZAPMBR are marked "Not found" per the batch instructions although the
  local staging mirror lists them as saved (discrepancy recorded).

### 23.4 Commented-out / removed code

- STC786CL.CLP line 46: `/* GOTO INTERACT */` commented out -- a leftover from an earlier
  interactive-run design (same family quirk as STC598CL line 32).
- ERR message 09 ("Report month must be <= system month.") is defined but never referenced;
  the system month (WSYSYM, computed in INIT at line 439) is never compared with the
  entered month -- future months are not blocked.
- ERR message 10 ("Company entered does not exist.") and message 11 ("Please key in 1,2 or
  3 only !") are defined but never referenced; no company or course-level validation
  exists in the code.
- STC786FM.DSPF declares CF04, CF05, and CF06 (N27); the RPG handles only KA/KB/KC/KG.
  Indicator 27 is never set, so CF06 can never fire -- dead command keys.
- WRTDTA writes the sub-class key zero twice (lines 338-339); the sequence key (INUMBR) is
  never explicitly initialised (implicit value).
- The START and SKIP tags (lines 51, 275) are live C-specs (verified at byte level); the
  apparent comment markers in some renderings are encoding artifacts, not comments.
- Change marker '25039' on line 55 (SETOF 4143): a 2025 modification clearing indicators
  41/43 on each key entry.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| MENUCTL | Read (chain, UC) | Available (CTLSRC) |
| MENUPRF | Read (chain by user ID) | Available (CTLSRC) |
| TBLSTR | Read (chain + read loop) | Available |
| TBLSTX | Read (chain) | Available (definition not staged) |
| SGMCCT (via SGMCCTL1) | Read (chain/setll/read) | Available |
| WRKDLC | Update (auto-locked; shared private member) | Available (MMSRC) |
| WRKDPT | Update (auto-locked; shared private member) | Available (MMSRC) |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| MBRGET | Member name allocation | Not found |
| ADDMBR | Add work-file members (2x) | Not found |
| ZAPMBR | Remove work-file members (2x) | Not found |
| STC786 | Selection screen | Available |
| SST632 | School multi-selection | Available |
| SST640 | Course multi-selection | Available |
| SGM527 | School authority check | Available |
| STC787JQ | Batch print (job STC787JQ) | Not found |
| MENU16 | Job queue lookup | Available (CTLSRC) |
| MSGJOBQ | Job submission message | Available (CTLSRC) |
| SGM525 | Month calendar validity | Available |
| DAT505 | 8- to 6-digit date conversion | Available (CTLSRC) |
| DAT506 | Year range; message | Available |
| DAT507 | Format conversion | Available (CTLSRC) |
| DAT508 | System date DDMMYYYY | Available |
| DATCHG | Century/date conversion (2x) | Available (CTLSRC) |
| DATGET | System date (INIT) | Available (CTLSRC) |
| IDATE | 6-digit date validity | Available |

### A.3 Display Files

| Display file | Availability |
|---|---|
| STC786FM | Available |
| SST632FM (owned by SST632) | Available |
| SST640FM (owned by SST640) | Available |

### A.4 Printer Files

None referenced by the staged sources of this module (any printer file belongs to
STC787JQ, which is not staged).

### A.5 Summary

- Database files: 7 (6 read, 2 update -- WRKDLC and WRKDPT)
- Programs called: 18 distinct (4 not found: MBRGET, ADDMBR, ZAPMBR, STC787JQ)
- Display files: 1 (plus 2 owned by callees)
- Printer files: 0

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| STC786CL.CLP | 77 | 01_SOURCE_FILE\STC786_Teacher_Class_List_By_End_Month\STC786CL.CLP |
| STC786.RPG | 461 | 01_SOURCE_FILE\STC786_Teacher_Class_List_By_End_Month\STC786.RPG |
| STC786FM.DSPF | 102 | 01_SOURCE_FILE\STC786_Teacher_Class_List_By_End_Month\STC786FM.DSPF |

Full text is in the staged source folder; no changes were made to the sources.

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 functional specification generated from staged sources per S301-S350 batch build instructions |

## Appendix D: Program Call Matrix

### D.1 STC786CL (8 called programs)

| Call target | Purpose | Where staged |
|---|---|---|
| MBRGET | Free member name | Not found (per batch instructions; mirror file _SUBPROGRAMS\MBRGET.rpg exists) |
| ADDMBR | Add WRKDLC + WRKDPT members (2x) | Not found (per batch instructions; mirror file _SUBPROGRAMS\ADDMBR.clp exists) |
| STC786 | Selection screen | 01_SOURCE_FILE\STC786_Teacher_Class_List_By_End_Month\ |
| ZAPMBR | Remove both members on cancel (2x) | Not found (per batch instructions; mirror file _SUBPROGRAMS\ZAPMBR.clp exists) |
| MENU16 | Job queue lookup (option 9322) | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\MENU16.rpg (CTLSRC utility) |
| STC787JQ | Batch print (via SBMJOB) | Not found |
| MSGJOBQ | Job submission message | 01_SOURCE_FILE\_SUBPROGRAMS\MSGJOBQ\MSGJOBQ.CLP (CTLSRC) |

### D.2 STC786 (18 distinct callees)

| Call target | Purpose | Where staged |
|---|---|---|
| SST632 | School multi-selection (Cmd02) | 01_SOURCE_FILE\_SUBPROGRAMS\SST632.rpg |
| SST640 | Course multi-selection (Cmd03) | 01_SOURCE_FILE\_SUBPROGRAMS\SST640.rpg |
| SGM527 | School authority (every key press) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM527.rpg |
| SGM525 | Month calendar validity | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |
| DAT507 | YMD->DMY conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg |
| DAT505 | 8- to 6-digit conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DAT505.rpg |
| IDATE | Schedule-date validity | 01_SOURCE_FILE\_SUBPROGRAMS\IDATE.rpg |
| DAT506 | Year range (month + schedule) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg |
| DATCHG | Century/date split (schedule + INIT) | 01_SOURCE_FILE\_SUBPROGRAMS\DATCHG.rpg (CTLSRC, placeholder note) |
| DATGET | System date (INIT) | 01_SOURCE_FILE\_SUBPROGRAMS\DATGET.clp |
| DAT508 | System date display (INIT) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |

### D.3 Summary Statistics

- Total distinct external programs: 18
- Total call sites: ~20 (CLP: 7 named + SBMJOB; RPG: SST632, SST640, SGM527, SGM525,
  DAT507, DAT505, IDATE, DAT506 x2, DATCHG x2, DATGET, DAT508)
- Not found: 4 (MBRGET, ADDMBR, ZAPMBR, STC787JQ)
