# STC511 -- Teacher Qualification Listing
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

The **Teacher Qualification Listing** (S345, written 28 Oct 2002 by Janice Tay; amended
281103, 260705 -- exam board added, course base changed to course code, and 240407 --
teacher-number option added) prints the qualification records of teachers according to
filters the user selects: school (single, multi-selected, or all), course (single,
multi-selected, or all), teacher type, teacher status, exam board, and/or a specific
teacher number as an exclusive alternative scope.

The controller (STC511CL) performs no authority check of any kind; it allocates one
private member name shared by BOTH work files (WRKDPT for courses, WRKDLC for schools),
overrides both files to it, and after the screen submits job **QUAL_LST** calling
**STC510JQ** with teacher type, teacher status, the school-selection flag, teacher number,
exam board, and member name (job queue from system option **8228** -- not 9322 as in the
sibling modules).

The selection screen (STC511) validates type/status against the code tables (via
TBLF03/TBLF04), the exam board against SGMEXB, school and course existence against
TBLSTR/SGMCCTL1, the type-'0' exclusivity rule, and the teacher-number exclusivity rule.
On accept it writes the school and course selections into the work files.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| STC511CL.CLP | 78 | CL controller: work-file member allocation, job submission |
| STC511.RPG | 499 | Selection screen: validation, selection logic, work-file writes |
| STC511FM.DSPF | 129 | Display file, record format SCRN1 |

Staged path: `01_SOURCE_FILE\STC511_Teacher_Qualification_Listing\`.

### 1.2 Scope

In scope: controller, selection screen, work-file population, job submission.

Out of scope: batch program STC510JQ (job QUAL_LST; source not staged) -- report layout,
the type-'0'/non-YMS teacher rule, and the exact application of the filters inside the
job are "Unable to determine from source code."

## 2. Program Overview

### 2.1 STC511CL -- CL Controller (78 lines)

1. Declarations: cancel code (8), school-selection flag (1), course-selection flag (1),
   teacher number (5 0 numeric and character 5), exam board (8), job-queue lookup
   variables (option 8228 shape), job queue (8).
2. CALL MBRGET (free member name); CALL ADDMBR ('WRKDPT' member); CALL ADDMBR ('WRKDLC'
   member); OVRDBF both files to the member.
3. CALL STC511 PARM(cancel code ... teacher type, status, school flag, teacher number,
   exam board).
4. If cancel code = 'CANCEL  ': ZAPMBR 'WRKDLC  ' member, ZAPMBR 'WRKDPT  ' member, then
   fall through to END.
5. Option 8228 via MENU16 -> job queue; teacher number converted to 5 characters.
6. Run date = 0 -> SCREEN1: SBMJOB CALL STC510JQ PARM(type, status, school flag, teacher
   number, exam board, member) JOB(QUAL_LST) JOBQ(queue); CALL MSGJOBQ 'QUAL_LST  '.
   Run date <> 0 -> same SBMJOB with SCDDATE/SCDTIME.
7. END: DLTOVR FILE(*ALL); ENDPGM.
8. Line 51 carries a commented-out `/* GOTO INTERACT */` (family leftover).

### 2.2 STC511 -- Selection Screen RPG (499 lines)

File specifications:

| File | Type | Notes |
|---|---|---|
| STC511FM | CF WORKSTN | Workstation display file, record format SCRN1 |
| MENUCTL | IF K DISK, UC | System control read |
| TBLSTR | IF K DISK | School table, read |
| SGMEXB | IF K DISK | Exam-board master, read |
| SGMCCTL1 | IF K DISK | Course master view, keyed by course short name |
| WRKDPT | UF K DISK, A | Course selection work file -- update, auto-locked |
| WRKDLC | UF K DISK, A | School selection work file -- update, auto-locked |

- Entry parameters: teacher type (1A), teacher status (1A), school-selection flag (1A),
  teacher number (5 0), exam board (8A), run date (6 0), run time (6 0), cancel code (8A).
- Subroutines: INIT (called at start-up, line 48 -- populates the system century/date so
  the past-date and same-day checks are LIVE), CHKSTR (school check), CHKBSE (course
  check), WRTDTA (write selections on accept).
- SDS: user-ID field declared (bytes 254-263) but NEVER referenced -- no authority logic.
- No MENUPRF and no SCHUAL file is opened.

### 2.3 STC511FM -- Display File (129 lines)

Record format SCRN1, 24x80, CHGINPDFT(CS), MSGLOC(24), PRINT; command keys declared:
CF01, CF02, CF04, CF07 (no dead command keys here). TEXT keyword is STALE: "Event
performance reporting selection screen" (inherited from an earlier screen; misleading in
directory listings -- see Technical Observations).

Layout (row numbers approximate per source):

- Row 1: program id; centered header (CTLCTR); "Date:" + system date.
- Header/title: "Teacher Qualification Listing".
- School field (up to 3 digits) with school-name output beside it; protected state shows
  "Multi-selected".
- Course Code field (8 chars) with course-description output beside it; protected state
  shows "Multi-selected".
- Teacher type (1 char) with description output; '?' retrieves the table default.
- Teacher status (1 char) with description output; '?' retrieves the table default.
- Teacher # field (5 digits) with an adjacent 40-character teacher-name display field
  that is NEVER populated by the program (no teacher master opened).
- Exam Board field (8 chars) with description output; "(Blank = all)".
- Note lines: type '0' -- if the teacher type is a non-YMS teacher, all non-YMS teachers
  will be printed out.
- Report Run At Date (DD/MM/YYYY, edit word "  /  /    ") and Run At Time (HH:MM:SS,
  edit word "  :  :  ").
- Error line (row 21): ERROR 60A, blinking, highlighted, red.
- Command-key labels: Cmd 01 = Return; Cmd 02 = Multi School; Cmd 04 = Multi Course;
  Cmd 07 = Accept Selections.

## 3. Functional Specification

### 3.1 STC511CL -- Work-File Allocation and Submission

- One member name is added to BOTH WRKDPT and WRKDLC and both files are overridden to it
  before the screen opens.
- No authentication/authority step in the controller.
- On accept: option 8228 -> job queue; submit job QUAL_LST calling STC510JQ with (teacher
  type, teacher status, school flag, teacher number, exam board, member name), immediate
  or scheduled; MSGJOBQ 'QUAL_LST  '.

### 3.2 STC511 -- Start-up and Defaults

1. Chain MENUCTL (header fields referenced by the display file).
2. EXSR INIT: initial field values; TITLE = program title; "(Blank = all)" descriptors;
   retrieve the system date (DATGET -> DATCHG -> XCENT/XDATE; DAT508 -> header date field;
   DAT507 -> SYSDAT and WSYSYM -- WSYSYM computed at line 479 but never used, see
   Technical Observations); zero the sequence key (INUMBR) area for work-file writes.
3. Enter the EXFMT loop.

### 3.3 STC511 -- SCRN1 Command Key Routing

- Cmd01 (KA): cancel code 'CANCEL  ', end program (controller deletes both members).
- Cmd02: CALL SST632 (school multi-selection) with the school flag returned: 'Y' ->
  write-protect the school field, show "Multi-selected"; else release the field, show
  "(Blank = all)", flag 'N'.
- Cmd04: CALL SST640 (course multi-selection) with the course flag returned: 'Y' ->
  write-protect the course field, show "Multi-selected"; else release, flag 'N'; then
  UNLCK WRKDPT.
- Enter/Cmd07: run the validation sequence (3.4); on Cmd07 with all valid: EXSR WRTDTA,
  cancel code 'OK'-equivalent path, end.

### 3.4 STC511 -- Validation Sequence (on key entry)

1. Teacher type (lines 93-127): if entered, TBLF04 validates against STCTTY and returns
   the description; invalid -> message 07 ("Teacher type is not valid."). '?' -> TBLF03
   retrieves the table default (or re-displays the previous entry).
2. Type-'0' rule (lines 128-137): type '0' with ANY of (school code entered, course code
   entered, multi-school mode, multi-course mode) -> message 08 ("If type is '0', school
   base & course code must be blank.").
3. Teacher status (lines 139-173): TBLF04 against SZSTSF; invalid -> message 09; '?' ->
   TBLF03 default; description displayed when valid.
4. Teacher number (lines 175-193): if non-zero, every other filter must be
   empty/zero -- otherwise message 11 ("Teacher # must be zeros if other is not blank.")
   and the school/course/type/status checks are skipped.
5. Exam board (lines 195-207): if entered, chain SGMEXB; found -> description displayed;
   not found -> message 10 ("Exam Board is not valid.").
6. School (CHKSTR, lines 406-420): single mode only; chain TBLSTR; found -> name
   displayed; not found -> message 01 ("School selected does not exist.").
7. Course (CHKBSE, lines 424-437): single mode only; chain SGMCCTL1; found -> description
   displayed; not found -> message 02 ("Course code selected does not exist.").
8. Schedule date/time (lines 209-318): skipped when both zero; otherwise the family
   validation chain (3.5).

### 3.5 STC511 -- Schedule Date/Time Validation (lines 209-318)

1. Run date zero with a nonzero time -> message 03, SETON 31.
2. DAT505 converts the 8-digit date to 6-digit; IDATE checks calendar validity ->
   message 03.
3. DAT506 year-range check -> DAT506-supplied message, SETON 31.
4. DATCHG splits into SCHDAT (YYYYMMDD) + SCHCEN (century).
5. SCHCEN < XCENT -> message 04; same century and SCHDAT < XDATE -> message 04 ("Run at
   Date cannot be before Current Date."). LIVE: INIT is called at start-up, so
   XCENT/XDATE hold the real system date.
6. Run time zero -> message 05; out of range / minutes > 59 / seconds > 59 -> message 06;
   same day and time < QTIME -> message 06 ("Invalid Run at Time entered."). LIVE.

### 3.6 STC511 Subroutines

**INIT** (lines 441-481): start-up initialisation described in 3.2; called at line 48.

**CHKSTR** (lines 406-420): single school chain against TBLSTR; found -> name displayed;
not found -> message 01. Blank school -> "(Blank = all)".

**CHKBSE** (lines 424-437): single course chain against SGMCCTL1; found -> description
displayed; not found -> message 02. Blank course -> "(Blank = all)".

**WRTDTA** (lines 338-401): on accept --
- Schools (only when not multi-selected):
  - Single school: school flag 'Y'; WSTORE = school; chain WRKDLC; if absent, WRITER.
  - Blank school: school flag **'A'** (all); SETLL TBLSTR *LOVAL; READ loop writing one
    row per school (deduplicated by chain). NO eligibility/close-date filter (contrast
    S344's TBLSTX gating).
- Courses (only when not multi-selected):
  - Single course: course flag 'Y'; ASNUM = course number, others zero (INUMBR zeroed at
    start-up); chain WRKDPT; if absent, WRITER.
  - Blank course: course flag 'Y'; SETLL SGMCCTL1 *LOVAL; READ loop, one row per course
    (deduplicated).
- Multi-select modes: no writes (SST632/SST640 already populated the members).

## 4. Logical Application Structure

```
STC511CL (CL controller)
|-- CALL MBRGET ................ free work-file member name
|-- CALL ADDMBR ................ add member to WRKDPT and WRKDLC
|-- OVRDBF WRKDPT/WRKDLC ....... private work files for the session
|-- CALL STC511 ................ selection screen (RPG)
|     |-- MENUCTL .............. screen header (read)
|     |-- TBLSTR ............... school table (read; full scan for all-schools)
|     |-- SGMEXB ............... exam-board master (read; existence + description)
|     |-- SGMCCTL1 (SGMCCT) .... course master (read; check + full scan)
|     |-- WRKDPT ............... course selection (update, auto-lock)
|     |-- WRKDLC ............... school selection (update, auto-lock)
|     |-- SST632 ............... school multi-selection (Cmd02)
|     |-- SST640 ............... course multi-selection (Cmd04)
|     |-- TBLF04 / TBLF03 ...... type/status table validation / default
|     `-- DAT505, IDATE, DAT506, DATCHG, DATGET, DAT508, DAT507
|            (schedule validation/conversion utilities)
|-- CALL MENU16 ................ job queue lookup (option 8228)
|-- SBMJOB STC510JQ JOB(QUAL_LST) ... batch job
|     `-- STC510JQ ............. batch print program (source not staged)
|-- CALL MSGJOBQ ............... post job-submission message
`-- CALL ZAPMBR ................ delete both members (cancel path only)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu invokes STC511CL. The controller allocates one private member shared by both
work files, overrides WRKDPT and WRKDLC to it, and opens the selection screen. (There is
no controller-level authority check, and none anywhere else either.)

On the screen the user selects schools (single / multi via Cmd02 / blank for all), courses
(single / multi via Cmd04 / blank for all), teacher type (with '?' default help and the
'0' non-YMS special meaning), teacher status (with '?' default help), exam board (optional
filter), and/or a teacher number as an exclusive alternative scope. Validation runs on key
entry; errors appear on row 21 with the offending field highlighted.

On Cmd07 (Accept), the program writes the school selection into the WRKDLC member (single
-> one row; blank -> one row per school, flag 'A') and the course selection into the WRKDPT
member, sets the selection flags, and returns. The controller resolves the job queue
(option 8228 via MENU16) and submits job QUAL_LST calling STC510JQ with (type, status,
school flag, teacher number, exam board, member name) -- immediately or scheduled. MSGJOBQ
posts the submission message.

On Cmd01 (Return) the controller deletes both members (ZAPMBR x2) and ends without
submitting.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Teacher Qualification Listing from menu] --> B[STC511CL allocates private members of WRKDPT and WRKDLC]
    B --> C[STC511 selection screen opens]
    C --> D{User action}
    D -->|Cmd02 Multi School| E[SST632 writes chosen schools to WRKDLC member]
    E --> C
    D -->|Cmd04 Multi Course| F[SST640 writes chosen courses to WRKDPT member]
    F --> C
    D -->|Cmd01 Return| G[Delete both work file members - no job submitted]
    D -->|Cmd07 Accept Selections| H[Validate type status teacher number exam board school course and schedule]
    H -->|Invalid| I[Show error - stay on screen]
    I --> C
    H -->|Valid| J[Write school and course selections into work file members]
    J --> K[Submit job QUAL_LST calling STC510JQ with filters and member name]
    K --> L[MSGJOBQ posts submission message]
```

## 6. Decision Logic

### 6.1 School Selection Mode

| Condition | Mode |
|---|---|
| Multi-school mode active (after Cmd02 with selections) | SST632's rows are the selection; field protected |
| School number non-zero | Single school: existence checked; one row on accept; flag 'Y' |
| School number zero | All schools: TBLSTR full scan; flag 'A'; NO eligibility filter |

### 6.2 Course Selection Mode

| Condition | Mode |
|---|---|
| Multi-course mode active (after Cmd04 with selections) | SST640's rows are the selection; field protected |
| Course code non-blank | Single course: existence-checked; one row on accept; flag 'Y' |
| Course code blank | All courses: full course-master scan; flag 'Y' |

### 6.3 Filter Validation

| Field | Condition | Outcome |
|---|---|---|
| Teacher type | Not a valid STCTTY value | Message 07, stay |
| Teacher type '0' | Combined with school/course filters or multi-select | Message 08, stay |
| Teacher status | Not a valid SZSTSF value | Message 09, stay |
| Teacher number | Any other filter set | Message 11, stay; other checks skipped |
| Exam board | Not found in SGMEXB | Message 10, stay |
| School (single) | Not found in TBLSTR | Message 01, stay |
| Course (single) | Not found in SGMCCTL1 | Message 02, stay |

### 6.4 Schedule Validation (only when date or time nonzero)

| Condition | Outcome |
|---|---|
| Date zero, time nonzero | Message 03 |
| Date invalid calendar (IDATE) | Message 03 |
| Year out of range (DAT506) | DAT506 message |
| Earlier century, or same century + earlier date | Message 04 (live check) |
| Time zero | Message 05 |
| Time out of range / min / sec | Message 06 |
| Same-day time earlier than now | Message 06 (live check) |

### 6.5 Controller Submission

| Condition | Outcome |
|---|---|
| Cancel code 'CANCEL  ' | ZAPMBR x2 + DLTOVR + end |
| Cancel code set, run date = 0 | SBMJOB immediate, JOB(QUAL_LST) |
| Cancel code set, run date <> 0 | SBMJOB with SCDDATE/SCDTIME, JOB(QUAL_LST) |

## 7. State Transitions

Screen states are driven by display indicators:

| State | Effect |
|---|---|
| Normal entry | All filter fields underlined and editable |
| Multi-school | School field non-display + protected; "Multi-selected" shown |
| Multi-course | Course field non-display + protected; "Multi-selected" shown |
| Field error | Offending field highlighted; message on row 21 (blinking) |

Transitions: any error state -> Normal on the next clean key entry; Normal -> multi states
on Cmd02/Cmd04 with selections; back to Normal when the selection programs return no
selection; any state -> exit on Cmd01 or Cmd07 (after validation). Work-file rows are
written only on accept.

## 8. Business Rules

Full list (from the Business Rules Wiki).

### BR-001: No authority check of any kind
Neither the controller nor the screen checks user authority: no SGM580, no SGM527/SCHUAL,
no MENUPRF lookup; the user-ID field is declared but never referenced.
Source: STC511CL.CLP (no authority call); STC511.RPG lines 26-27.

### BR-002: Private members are allocated for both work files
One member name (MBRGET) added to BOTH WRKDPT and WRKDLC (ADDMBR x2), both overridden
(OVRDBF x2); removed on cancel (ZAPMBR x2); member name passed to the batch job.
Source: STC511CL.CLP lines 36-40, 45-48.

### BR-003: School selection -- single, multi, or all
Single: must exist in TBLSTR (else message 01); name displayed. Multi: Cmd02 -> SST632;
protected, "Multi-selected". Blank: full TBLSTR scan on accept; no eligibility filter
(contrast S344).
Source: STC511.RPG CHKSTR lines 406-420, WRTDTA lines 338-363.

### BR-004: Course selection -- single or all
Single: must exist in SGMCCTL1 (else message 02); description displayed. Multi: Cmd04 ->
SST640. Blank: full course-master scan.
Source: STC511.RPG CHKBSE lines 424-437, WRTDTA lines 367-401.

### BR-005: Teacher type must be a valid STCTTY table value; '?' shows the default
TBLF04 validation + description; '?' -> TBLF03 default (or previous entry). Message 07 on
invalid.
Source: STC511.RPG lines 93-127.

### BR-006: Teacher type '0' must not be combined with school/course filters
Type '0' with any school/course filter or multi-select -> message 08. Screen note: if the
teacher type is a non-YMS teacher, all non-YMS teachers will be printed (enforcement is
inside the batch job -- not staged).
Source: STC511.RPG lines 128-137; STC511FM.DSPF note lines 110-114.

### BR-007: Teacher status must be a valid SZSTSF table value
TBLF04 validation + description; '?' -> TBLF03 default. Message 09 on invalid.
Source: STC511.RPG lines 139-173.

### BR-008: The teacher number is an exclusive, alternative scope
Non-zero teacher number requires every other filter empty/zero, else message 11 and the
other checks are skipped. Added by the 240407 amendment.
Source: STC511.RPG lines 175-193.

### BR-009: The exam board must exist in the exam-board master
Chain SGMEXB; found -> description displayed; not found -> message 10; blank = all. Added
by the 260705 amendment.
Source: STC511.RPG lines 195-207.

### BR-010: Run date and time are optional; both zero means run immediately
Both zero -> skip validation, immediate job.
Source: STC511.RPG lines 209-219; STC511CL.CLP lines 62-75.

### BR-011: The run-at date must be valid and not before the current date
Zero-with-time/invalid calendar -> message 03; year out of range -> DAT506 message;
earlier century or earlier same-century date -> message 04 (live: INIT called at line 48).
Source: STC511.RPG lines 221-279; INIT lines 441-481.

### BR-012: The run-at time must be a valid 24-hour time
Zero with a date -> message 05; range/min/sec -> message 06; same-day earlier-than-now ->
message 06 (live).
Source: STC511.RPG lines 281-318.

### BR-013: The batch job carries the filters and the member name; job queue from option 8228
Job QUAL_LST calling STC510JQ with (teacher type, status, school flag, teacher number,
exam board, member name); job queue from option 8228 via MENU16 (siblings use 9322);
MSGJOBQ 'QUAL_LST  '.
Source: STC511CL.CLP lines 55-75.

### BR-014: The selection flags distinguish "all" from "selected"
School flag 'Y' for single school, 'A' for the all-schools scan; course flag 'Y' for
single or all courses. Flags travel to the batch job.
Source: STC511.RPG WRTDTA lines 341, 350, 371, 387.

### BR-015: Cancel removes both work-file members and submits nothing
Cmd01 -> cancel code 'CANCEL  ' -> ZAPMBR x2 + DLTOVR + end.
Source: STC511.RPG lines 56-59; STC511CL.CLP lines 45-49.

### BR-016: Both work files are locked while the screen is open
WRKDPT and WRKDLC F-specs carry automatic record locking.
Source: STC511.RPG lines 18-19.

## 9. User Stories

Full list (from the User Stories document).

### US-001 | Access the Teacher Qualification Listing
As a school administration user, I want to open the Teacher Qualification Listing from
the menu, so that I can produce the teacher qualification report.
Acceptance criteria:
- The menu item opens the screen with session-private members of both work files.
- Observed: no authority check of any kind is performed.

### US-002 | Select schools for the listing
As a school administration user, I want to choose which schools' teachers appear in the
listing -- one school, several schools, or all schools, so that the report matches the
scope I need.
Acceptance criteria:
- Single school: existence-checked against TBLSTR (else message 01); name displayed.
- Multiple schools: Cmd02 -> SST632; field protected, "Multi-selected".
- All schools: blank; every school in the table is included (no eligibility filter).
- On accept the selection is stored in the WRKDLC member; flag 'Y' or 'A'.

### US-003 | Select courses for the listing
As a school administration user, I want to choose which courses' teachers appear in the
listing -- one course, several courses, or all courses, so that the report matches the
scope I need.
Acceptance criteria:
- Single course: existence-checked against the course master (else message 02);
  description displayed.
- Multiple courses: Cmd04 -> SST640; field protected, "Multi-selected".
- All courses: blank code.
- On accept the selection is stored in the WRKDPT member.

### US-004 | Filter by teacher type and status
As a school administration user, I want to filter the listing by teacher type and
teacher status, with help showing the valid defaults, so that I can isolate the teachers
I care about.
Acceptance criteria:
- Type validated against STCTTY via TBLF04; '?' shows the default; message 07 on invalid.
- Type '0' cannot be combined with school/course filters or multi-select (message 08);
  per the screen note, non-YMS type prints all non-YMS teachers.
- Status validated against SZSTSF; '?' shows the default; message 09 on invalid.
- Blank means no filter.

### US-005 | Optionally filter by exam board
As a school administration user, I want to filter the listing by examination board, so
that I can see qualifications awarded by a specific board.
Acceptance criteria:
- 8-character board code must exist in SGMEXB (else message 10); description displayed.
- Blank = all boards; the board travels to the batch job as its own parameter.

### US-006 | Alternatively select a single teacher number (exclusive scope)
As a school administration user, I want to run the listing for one specific teacher by
number, as an alternative to the school/course/type/status filters, so that I can produce
a single teacher's qualification record quickly.
Acceptance criteria:
- 5-digit teacher number; if any other filter is set -> message 11 and other checks
  skipped.
- On accept the teacher number is passed to the batch job as the scope.
- Observed: the teacher-name display field is never populated (no teacher master opened).

### US-007 | Schedule or immediately run the listing
As a school administration user, I want to either run the listing right away or schedule
it for a later date and time, so that the printout is produced when I need it.
Acceptance criteria:
- Both schedule fields zero -> immediate run.
- Date + time -> scheduled run (SCDDATE/SCDTIME).
- Validation per BR-011/BR-012 (past-date and same-day-past-time checks are live).
- Job queue from system option 8228 (differs from the family's 9322).

### US-008 | Cancel the request and clean up
As a school administration user, I want to return to the menu without running the listing,
so that I can correct my selection or change my mind.
Acceptance criteria:
- Cmd01 ends the module without submitting any job.
- Both session work-file members are removed.

### US-009 | Receive confirmation that the print job was submitted
As a school administration user, I want to be told that my qualification listing job was
submitted, so that I know the report is running and where to look for it.
Acceptance criteria:
- A submission message referencing job QUAL_LST is posted after submission.
- The job carries type, status, school flag, teacher number, exam board, member name.
- Report contents are produced by STC510JQ (source not staged -- Unable to determine from
  source code).

## 10. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | Teacher type | Valid STCTTY value (TBLF04), if entered | Teacher type is not valid. |
| V2 | Teacher type '0' | Not combinable with school/course filters or multi-select | If type is '0', school base & course code must be blank. |
| V3 | Teacher status | Valid SZSTSF value (TBLF04), if entered | Teacher status is not valid. |
| V4 | Teacher number | Exclusive: all other filters empty/zero | Teacher # must be zeros if other is not blank. |
| V5 | Exam board | Must exist in SGMEXB, if entered | Exam Board is not valid. |
| V6 | School (single) | Must exist in TBLSTR | School selected does not exist. |
| V7 | Course (single) | Must exist in course master | Course code selected does not exist. |
| V8 | Run-at date | Nonzero with time; valid calendar; year in range | Messages 03 / DAT506 text |
| V9 | Run-at date | Not before current date (live) | Run at Date cannot be before Current Date. |
| V10 | Run-at time | Nonzero with date; 00:00:00-23:59:59; min/sec <= 59 | Messages 05 / 06 |
| V11 | Run-at time | Same-day: not earlier than now (live) | Invalid Run at Time entered. |

## 11. Business Objects

| Object | Persistence | Description |
|---|---|---|
| Qualification Listing Request | Two work-file members (WRKDPT + WRKDLC, one shared member name) + scalar parameters | School rows, course rows, selection flags, teacher type/status/number, exam board |
| Job Submission | IBM i job queue entry | Job QUAL_LST (immediate or scheduled) calling STC510JQ |
| System Control Record | MENUCTL (persistent, read-only) | Screen header data |

## 12. Database Analysis

### 12.1 MENUCTL -- Control File

Single-record control; chained at start; CTLCTR/CTLSCR displayed via REFFLD. Read-only.
No user-profile file is involved in this module (contrast S344 -- MENUPRF).

### 12.2 TBLSTR -- School Table

The school list (STRNUM number, STRNAM name). Chained for single-school existence and name
display; READ-enumerated for the all-schools scan (no eligibility filter -- contrast S344's
TBLSTX gating). Read-only.

### 12.3 SGMCCT (via SGMCCTL1) -- Course Master

Unique physical file; LF re-keys by SGCSNM (8A course short name). Fields: SGCSNM, SGCNUM
6 0, SGCDSC 40A. Single-course chain, description display, all-courses SETLL/READ scan.
Read-only.

### 12.4 SGMEXB -- Exam Board Master

Exam-board master keyed by the 8-character board code; supplies SXMDSC (description) for
display. Physical definition not staged -- semantics from usage. Read-only.

### 12.5 WRKDPT / WRKDLC -- Selection Work Files (MMSRC)

WRKDPT: references INVMST; 6-part key ASNUM/IDEPT/ISDEPT/ICLAS/ISCLAS/INUMBR; this module
writes ASNUM = course number, others zero (INUMBR zeroed at start-up).
WRKDLC: keyed WSTORE 3 0 + WDEPT 3 0; this module writes WSTORE = school, department zero.
One shared private member per session (MBRGET/ADDMBR x2/OVRDBF x2), removed on cancel
(ZAPMBR x2), consumed by the batch job by member name. Automatic record locking on both.

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL {
        numeric SchoolNumber
        string SchoolName
    }
    COURSE_MASTER {
        numeric CourseNumber
        string CourseShortName
        string CourseDescription
    }
    EXAM_BOARD_MASTER {
        string BoardCode
        string BoardDescription
    }
    TEACHER_TYPE_TABLE {
        string TypeCode
        string TypeDescription
    }
    TEACHER_STATUS_TABLE {
        string StatusCode
        string StatusDescription
    }
    WORK_COURSE_SELECTION {
        numeric SelectedCourseNumber
        numeric DepartmentKey
        numeric SubDepartmentKey
        numeric ClassKey
        numeric SubClassKey
        numeric SequenceNumber
    }
    WORK_DELIVERY_SELECTION {
        numeric StoreKey
        numeric DepartmentKey
    }
    SYSTEM_CONTROL {
        string CenteredHeaderText
        string ScreenName
    }
    SCHOOL ||--o| WORK_DELIVERY_SELECTION : "selection copies school code into"
    COURSE_MASTER ||--o| WORK_COURSE_SELECTION : "selection copies course number into"
    SYSTEM_CONTROL ||--|| WORK_DELIVERY_SELECTION : "headers the selection screen for"
```

(See the ERD document `STC511-ERD.md` for full entity definitions and design notes.)

## 13. Data Flow

```
Menu (Teacher Qualification Listing)
   |  (program call)
   v
STC511CL
   |-- MBRGET/ADDMBR x2/OVRDBF x2 <--> shared private member (WRKDPT + WRKDLC)
   |
   v
STC511 <--> STC511FM (screen I/O)
   ^    |
   |    +-- MENUCTL (read: header)
   |    +-- TBLSTR (read: school check; full scan for all-schools)
   |    +-- SGMEXB (read: exam-board check; description)
   |    +-- SGMCCTL1/SGMCCT (read: course check; full scan for all-courses)
   |    +-- WRKDPT (write: course selection rows on accept)
   |    +-- WRKDLC (write: school selection rows on accept)
   |    +-- SST632 (Cmd02; writes WRKDLC rows itself, returns flag)
   |    +-- SST640 (Cmd04; writes WRKDPT rows itself, returns flag)
   |    +-- TBLF04 / TBLF03 (type/status validation + defaults)
   |    +-- schedule utilities (DAT505, IDATE, DAT506, DATCHG, DATGET, DAT508, DAT507)
   v
STC511CL
   |-- MENU16 (option 8228 -> job queue)
   |-- SBMJOB STC510JQ JOB(QUAL_LST): (type, status, school flag, teacher number,
   |        exam board, member name)
   |        |
   |        v
   |   STC510JQ (batch report; source not staged) <--> WRKDPT + WRKDLC member
   |-- MSGJOBQ 'QUAL_LST  '
   v
User message queue (submission notification)
```

## 14. User Interface Analysis

### 14.1 SCRN1 -- Teacher Qualification Listing (STC511FM)

| Row area | Item | Business meaning |
|---|---|---|
| 1-2 | Program id, centered header, title, Date/Time | Standard furniture |
| Mid | "School" + code + name output | School selection; "Multi-selected" when protected |
| Mid | "Course Code" + 8A code + description output | Course selection; "Multi-selected" when protected |
| Mid | "Teacher Type" + 1-char code + description output | Filtered scope; '?' default help |
| Mid | "Teacher Status" + 1-char code + description output | Filtered scope; '?' default help |
| Mid | "Teacher #" + 5 digits + (unused name display field) | Exclusive alternative scope |
| Mid | "Exam Board" + 8A code + description output; "(Blank = all)" | Optional filter |
| Note | Type '0' note: non-YMS -> all non-YMS teachers printed | Business hint for type '0' |
| Lower | "Report Run At Date..." (DD/MM/YYYY) / "...Time..." (HH:MM:SS) | Optional schedule; both zero = immediate |
| 21 | Error message line (60 chars, blinking, highlighted, red) | All validation errors |
| Bottom | Cmd 01 = Return / Cmd 02 = Multi School / Cmd 04 = Multi Course / Cmd 07 = Accept Selections | Command key labels |

Command keys handled: CF01 Return, CF02 Multi School, CF04 Multi Course, CF07 Accept.
No dead command keys are declared (contrast S344).

## 15. Reports

| Item | Detail |
|---|---|
| Report | Teacher qualification listing |
| Delivery | Background batch job QUAL_LST, immediate or scheduled |
| Program | STC510JQ, parameters: teacher type (1A), teacher status (1A), school-selection flag (1A), teacher number (5A char), exam board (8A), work-file member name (8A) |
| Job name | QUAL_LST (both paths); MSGJOBQ string 'QUAL_LST  ' |
| Job queue | System option 8228 (looked up via MENU16) -- differs from family's 9322 |
| Report contents, layout | Unable to determine from source code (STC510JQ not staged) |

No printer file is referenced by the staged sources of this module (any printer file
would belong to STC510JQ).

## 16. External Interfaces

### 16.1 Program Calls

| Caller | Called program | Purpose | Availability |
|---|---|---|---|
| STC511CL | MBRGET | Free work-file member name | Not found (per batch instructions) |
| STC511CL | ADDMBR | Add member to WRKDPT and WRKDLC (2x) | Not found (per batch instructions) |
| STC511CL | STC511 | Selection screen | Available |
| STC511CL | ZAPMBR | Remove both members on cancel (2x) | Not found (per batch instructions) |
| STC511CL | MENU16 | Job queue lookup (option 8228) | Available (CTLSRC) |
| STC511CL | STC510JQ | Batch print (via SBMJOB, job QUAL_LST) | Not found |
| STC511CL | MSGJOBQ | Job submission message | Available (CTLSRC) |
| STC511 | SST632 | School multi-selection (Cmd02) | Available |
| STC511 | SST640 | Course multi-selection (Cmd04) | Available |
| STC511 | TBLF04 | Type/status validation + description | Available (MMSRC) |
| STC511 | TBLF03 | Type/status table default ('?' help) | Available (MMSRC) |
| STC511 | DAT505 | 8- to 6-digit date conversion | Available (CTLSRC) |
| STC511 | IDATE | 6-digit date validity | Available |
| STC511 | DAT506 | Year range; supplied message | Available |
| STC511 | DATCHG | Century/date split (schedule + INIT) | Available (CTLSRC) |
| STC511 | DATGET | System date (INIT) | Available (CTLSRC) |
| STC511 | DAT508 | System date DDMMYYYY (INIT) | Available |
| STC511 | DAT507 | Date format conversion (INIT) | Available (CTLSRC) |

Note: there is no SGM580 or SGM527 call anywhere in this module.

### 16.2 Display Files

| Display file | Record format | Role | Availability |
|---|---|---|---|
| STC511FM | SCRN1 | Selection screen | Available |
| SST632FM | (its own) | School multi-selection (belonging to SST632) | Available |
| SST640FM | (its own) | Course multi-selection (belonging to SST640) | Available |

## 17. Error Handling

- All screen errors show on row 21; the program returns to the screen -- it never aborts
  on validation errors.
- The error indicators highlight the offending field; multi-select states switch fields
  between editable and protected.
- The error array declares 14 slots; 11 messages are defined and ALL 11 are used (no dead
  messages -- contrast S344).
- Two validations rely on callees (TBLF04 flag semantics, DAT506 message text).
- Controller: cancel -> members deleted; accept -> unconditional job submission (no error
  path on the SBMJOB itself).

## 18. Security

- **No security at all.** No controller-level gate (no SGM580/GETUSR), no per-school
  authority check (no SGM527/SCHUAL), no user-profile lookup (MENUPRF not opened; the
  declared user-ID field is unused).
- Access is limited solely by menu reachability -- the weakest control of the five modules
  in this batch.
- Session isolation is preserved: one shared private member for both work files, passed to
  the batch job by name.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu - Teacher Qualification Listing] --> CLP[STC511CL]
    CLP --> M1[MBRGET]
    CLP --> M2[ADDMBR x2]
    CLP --> RPG[STC511 selection screen]
    CLP --> Z[ZAPMBR x2 on cancel]
    CLP --> MENU16[MENU16 job queue lookup - option 8228]
    CLP --> MSGJOBQ[MSGJOBQ job message]
    CLP -->|SBMJOB batch| JQ[QUAL_LST job]
    JQ --> B[STC510JQ batch print - source not staged]
    RPG --> SST632[SST632 multi-school select]
    SST632 --> WFL[WRKDLC work file]
    RPG --> WFL
    RPG --> SST640[SST640 multi-course select]
    SST640 --> WFP[WRKDPT work file]
    RPG --> WFP
    RPG --> TBL[TBLF03 and TBLF04 table utilities]
    RPG --> VAL[Schedule validation set: DAT505 IDATE DAT506 DATCHG DATGET DAT508 DAT507]
```

| Level | Program | Called by |
|---|---|---|
| 0 | Menu | -- |
| 1 | STC511CL | Menu |
| 2 | MBRGET, ADDMBR, STC511, ZAPMBR, MENU16, MSGJOBQ, STC510JQ (SBMJOB) | STC511CL |
| 3 | STC510JQ | QUAL_LST job |
| 3 | SST632, SST640, TBLF03, TBLF04, DAT505, IDATE, DAT506, DATCHG, DATGET, DAT508, DAT507 | STC511 |
| 4 | WRKDPT, WRKDLC, TBLSTR, SGMEXB, SGMCCTL1, MENUCTL (data) | STC511 / SST632 / SST640 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[STC511CL controller] --> MEMC[Member management: MBRGET ADDMBR ZAPMBR]
    CLP --> R[STC511 screen program]
    R --> DF[STC511FM display file]
    R --> SCHC[SCHOOL TBLSTR]
    R --> CM[COURSE_MASTER SGMCCT via SGMCCTL1]
    R --> EB[EXAM_BOARD_MASTER SGMEXB]
    R --> TCT[TEACHER_TYPE_TABLE STCTTY via TBLF04]
    R --> TST[TEACHER_STATUS_TABLE SZSTSF via TBLF04]
    R --> WFP[WORK_COURSE_SELECTION WRKDPT]
    R --> WFL[WORK_DELIVERY_SELECTION WRKDLC]
    R --> SS[SST632 multi-school component]
    SS --> WFL
    R --> SC[SST640 multi-course component]
    SC --> WFP
    R --> DTU[Shared schedule date utility set]
    CLP --> MQ[Job queue utilities: MENU16 MSGJOBQ]
    CLP --> BJ[Batch component: STC510JQ - source not staged]
    BJ --> WFL
    BJ --> WFP
```

## 21. Logical Architecture

1. **Presentation**: STC511FM/SCRN1 selection screen; SST632FM and SST640FM sub-screens
   (external components).
2. **Application (interactive)**: STC511 -- validation, school/course selection, type/
   status/exam-board/teacher-number handling, work-file population.
3. **Controller / coordination**: STC511CL -- member lifecycle (two files, one member),
   job queue resolution, job submission, user notification. (No authentication layer.)
4. **Batch**: STC510JQ (job QUAL_LST) -- the actual qualification listing (outside staged
   sources).
5. **Shared services**: TBLF03/TBLF04 (table utilities), MBRGET/ADDMBR/ZAPMBR (member
   management), date utilities, MENU16/MSGJOBQ (job services), MENUCTL (control).

Coupling: positional call parameters plus the shared work-file member name as the data
hand-off to the batch component.

## 22. Diagram Index

| Figure | Title | In this document | Also in |
|---|---|---|---|
| fig1 | Process Flow | Section 5.2 | BR Wiki Section 5 |
| fig2 | Component Dependency | Section 20 | -- |
| fig3 | Call Hierarchy | Section 19 | -- |
| fig4 | ERD | Section 12.6 | ERD document |

## 23. Technical Observations

### 23.1 Code Complexity

- 499-line RPG (largest of the family) with four subroutines, two work files, and five
  filter dimensions plus the exclusive teacher-number scope.
- The CL controller follows the standard allocate -> screen -> submit structure with
  ADDMBR/OVRDBF/ZAPMBR x2.

### 23.2 Notable Patterns

- One member name shared by two work files -- single hand-off covering both selection
  dimensions (same pattern as S344).
- The school flag takes the value 'A' for the all-schools case (unique in the family;
  S344 uses only 'Y'), letting the batch job distinguish "all" from "selected" without
  counting rows.
- The schedule-date/time validation block is the same family copy as STC598/STC671/STC786
  -- and here INIT IS called (line 48), so the past-date and same-day checks are LIVE.
- TBLF03/TBLF04 are used for the first time in this batch: the '?' default-value pattern
  for code tables.
- The teacher number is passed as a scalar parameter, NOT via a work file -- the only
  filter with its own parameter slot.

### 23.3 Missing Documentation

- STC510JQ (batch print, job QUAL_LST) has no staged source; report layout, source files
  read, the type-'0'/non-YMS rule, and filter application inside the job are
  undocumented.
- SGMEXB's physical definition is not staged anywhere in `01_SOURCE_FILE`; SXMDSC/board
  semantics are from usage only.
- MBRGET/ADDMBR/ZAPMBR are marked "Not found" per the batch instructions although the
  local staging mirror lists them as saved (discrepancy recorded).
- The teacher master file used by the batch job is unknown (not opened by the screen
  program at all).

### 23.4 Commented-out / removed code and dead declarations

- STC511CL.CLP line 51: `/* GOTO INTERACT */` commented out -- leftover from an earlier
  interactive-run design (same family quirk as STC598CL/STC786CL).
- STC511.RPG line 479: WSYSYM (system YYMM) is computed in INIT but NEVER used -- a
  leftover from a removed "no future dates" style check (contrast S344, same pattern).
- STC511.RPG lines 26-27: the user-ID field (SDS bytes 254-263) is declared but never
  referenced -- a leftover from a removed authority design (compare S343, where the
  equivalent block was commented out; here the declaration simply remains).
- The 40-character teacher-name display field on SCRN1 has no program assignment and no
  backing file -- always blank.
- The DSPF TEXT keyword is stale: "Event performance reporting selection screen" --
  inherited from an earlier screen (directory-listing only; harmless at runtime).
- The START tag (line 50) is a live C-spec (c6='C', verified at byte level); the apparent
  comment markers in some renderings are encoding artifacts, not comments.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| MENUCTL | Read (chain, UC) | Available (CTLSRC) |
| TBLSTR | Read (chain + read loop) | Available |
| SGMEXB | Read (chain) | Referenced; definition not staged |
| SGMCCT (via SGMCCTL1) | Read (chain/setll/read) | Available |
| WRKDPT | Update (auto-locked; shared private member) | Available (MMSRC) |
| WRKDLC | Update (auto-locked; shared private member) | Available (MMSRC) |
| STCTTY / SZSTSF | Read (via TBLF04) | Available (table utilities, MMSRC) |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| MBRGET | Member name allocation | Not found |
| ADDMBR | Add work-file members (2x) | Not found |
| ZAPMBR | Remove work-file members (2x) | Not found |
| STC511 | Selection screen | Available |
| SST632 | School multi-selection | Available |
| SST640 | Course multi-selection | Available |
| TBLF04 | Table validation + description | Available (MMSRC) |
| TBLF03 | Table default value | Available (MMSRC) |
| STC510JQ | Batch print (job QUAL_LST) | Not found |
| MENU16 | Job queue lookup (option 8228) | Available (CTLSRC) |
| MSGJOBQ | Job submission message | Available (CTLSRC) |
| DAT505 | 8- to 6-digit date conversion | Available (CTLSRC) |
| DAT506 | Year range; message | Available |
| DAT507 | Format conversion (INIT) | Available (CTLSRC) |
| DAT508 | System date display (INIT) | Available |
| DATCHG | Century/date conversion (schedule + INIT) | Available (CTLSRC) |
| DATGET | System date (INIT) | Available (CTLSRC) |
| IDATE | 6-digit date validity | Available |

### A.3 Display Files

| Display file | Availability |
|---|---|
| STC511FM | Available |
| SST632FM (owned by SST632) | Available |
| SST640FM (owned by SST640) | Available |

### A.4 Printer Files

None referenced by the staged sources of this module (any printer file belongs to
STC510JQ, which is not staged).

### A.5 Summary

- Database files: 7 (6 read + 2 update -- WRKDPT and WRKDLC; STCTTY/SZSTSF accessed via
  utilities)
- Programs called: 18 distinct (4 not found: MBRGET, ADDMBR, ZAPMBR, STC510JQ)
- Display files: 1 (plus 2 owned by callees)
- Printer files: 0

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| STC511CL.CLP | 78 | 01_SOURCE_FILE\STC511_Teacher_Qualification_Listing\STC511CL.CLP |
| STC511.RPG | 499 | 01_SOURCE_FILE\STC511_Teacher_Qualification_Listing\STC511.RPG |
| STC511FM.DSPF | 129 | 01_SOURCE_FILE\STC511_Teacher_Qualification_Listing\STC511FM.DSPF |

Full text is in the staged source folder; no changes were made to the sources.

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 functional specification generated from staged sources per S301-S350 batch build instructions |

## Appendix D: Program Call Matrix

### D.1 STC511CL (7 called programs)

| Call target | Purpose | Where staged |
|---|---|---|
| MBRGET | Free member name | Not found (per batch instructions; mirror file _SUBPROGRAMS\MBRGET.rpg exists) |
| ADDMBR | Add WRKDPT + WRKDLC members (2x) | Not found (per batch instructions; mirror file _SUBPROGRAMS\ADDMBR.clp exists) |
| STC511 | Selection screen | 01_SOURCE_FILE\STC511_Teacher_Qualification_Listing\ |
| ZAPMBR | Remove both members on cancel (2x) | Not found (per batch instructions; mirror file _SUBPROGRAMS\ZAPMBR.clp exists) |
| MENU16 | Job queue lookup (option 8228) | 01_SOURCE_FILE\_SUBPROGRAMS\MENU16 (CTLSRC utility) |
| STC510JQ | Batch print (via SBMJOB, job QUAL_LST) | Not found |
| MSGJOBQ | Job submission message | 01_SOURCE_FILE\_SUBPROGRAMS\MSGJOBQ\MSGJOBQ.CLP (CTLSRC) |

### D.2 STC511 (11 distinct callees)

| Call target | Purpose | Where staged |
|---|---|---|
| SST632 | School multi-selection (Cmd02) | 01_SOURCE_FILE\_SUBPROGRAMS\SST632.rpg |
| SST640 | Course multi-selection (Cmd04) | 01_SOURCE_FILE\_SUBPROGRAMS\SST640.rpg |
| TBLF04 | Type/status validation + description | 01_SOURCE_FILE\_SUBPROGRAMS\TBLF04.rpg (MMSRC) |
| TBLF03 | Type/status default ('?') | 01_SOURCE_FILE\_SUBPROGRAMS\TBLF03.rpg (MMSRC) |
| DAT505 | 8- to 6-digit conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DAT505.rpg |
| IDATE | Schedule-date validity | 01_SOURCE_FILE\_SUBPROGRAMS\IDATE.rpg |
| DAT506 | Year range + message | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg |
| DATCHG | Century/date split (schedule + INIT) | 01_SOURCE_FILE\_SUBPROGRAMS\DATCHG.rpg (CTLSRC, placeholder note) |
| DATGET | System date (INIT) | 01_SOURCE_FILE\_SUBPROGRAMS\DATGET.clp |
| DAT508 | System date display (INIT) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |
| DAT507 | Format conversion (INIT) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg (CTLSRC) |

### D.3 Summary Statistics

- Total distinct external programs: 18
- Total call sites: ~20 (CLP: 7 named + SBMJOB; RPG: SST632, SST640, TBLF04, TBLF03,
  DAT505, IDATE, DAT506, DATCHG x2, DATGET, DAT508, DAT507)
- Not found: 4 (MBRGET, ADDMBR, ZAPMBR, STC510JQ)
