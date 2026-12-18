# STC571 -- Teacher Class Enquiry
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.6 of this document (also STC571-ERD.md) |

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

Teacher Class Enquiry (STC571) lists, for one teacher, every class the teacher
is scheduled to teach, with the current schedule detail: school number, class
number, course unit short name, class actual start date, schedule start date,
weekday code, schedule start/end times, studio number, class maximum size,
current enrolment, reserved size (shown net of kiosk bookings) and the kiosk
booking count. Optional filters narrow the list by course unit, weekday code,
class status, an actual-start-date lower bound and an end month; the end month
must agree with the class status relative to the current system month. The
teacher number is validated against the teacher master and the teacher's name
is assembled and displayed. Rows can open class detail ('L') or the class
student list ('S'), and Cmd 06 opens the relieved-classes view for the same
teacher. The module can also run in a hand-off mode (flag 'I' from the
class-selection module STC565) where the teacher number is fixed and the search
prompts are hidden. Matched rows are staged in a per-run member of the shared
attendance work file before being rendered to the screen.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged path |
|---|---|---|---|
| STC571.RPG | RPG/400 (OPM) | 661 | 01_SOURCE_FILE/STC571_Teacher_Class_Enquiry/ |
| STC571CL.CLP | CL | 42 | same folder |
| STC571FM.DSPF | DDS display file | 156 | same folder |

### 1.2 Scope

In scope: the CLP, the RPG program and its screen, all called programs and
files documented for interface and availability. Out of scope: the internal
logic of the callees (STC501, SGM551, STC773, SGM601, SST508, SGM525,
SGM580, date utilities, table utilities, work-member utilities) beyond their
call interfaces, the hand-off caller STC565 (Not found), and the menu
definition (not staged).

## 2. Program Overview

### 2.1 STC571CL -- CL Controller

- Retrieves the signed-on user profile (RTVUSRPRF).
- Calls SGM580 with type 'SCH', minimum level 1, program name 'STC571'; ends
  if the cancel code is not 'OK'.
- Sets up a per-run work-file member: MBRGET produces a member name, ADDMBR
  creates it in WRKREG, ADDLFMBR links it to the WRKREGL1 logical, and both
  files are overridden to that member.
- Calls STC571 with the teacher number (initially zero) and the flag (blank).
- After the call: removes all overrides (DLTOVR) and deletes the member from
  both files (ZAPMBR).

### 2.2 STC571 -- Enquiry RPG

Entry parameters: teacher number (5 digits), flag (1 char; 'I' = hand-off mode
from STC565, blank = normal). Responsibilities:

- Set the hand-off indicator from the flag; copy the teacher number to the
  working field; set the screen page size to 10.
- Read MENUCTL once; obtain the current date with century (DATE10) and derive
  the current year-month (DAT507 to YYYYMMDD, integer division by 100).
- Initialise the class-status field from the SZSTSF table default.
- Screen cycle: command keys (return, teacher search, course-unit search,
  relieved classes), validation of all criteria, list rebuild (NEWOPT/LDSFLE),
  subfile selection handling ('L'/'S').

Subroutines: NEWOPT (re-resolve the teacher name, position the schedule read
at the teacher, reset counters, clear the subfile, load), LDSFLE (delete the
work member rows, read the teacher's schedule rows forward, apply filters,
class-keyed schedule lookup, stage matched rows, render the subfile with date
conversions and the kiosk adjustment), INTSF2 (initialise the screen-row work
fields).

### 2.3 STC571FM -- Display File

- SCRN2: subfile (SFLSIZ 11 / SFLPAG 10) with columns: select mark (bypass,
  edit checked, underlined), school number, class number, unit short name,
  class actual start date, schedule start date (red), day code (yellow),
  start time, end time (pink), studio number, max size, current enrolment
  (yellow), reserved size, kiosk count (blue).
- SCRN1: subfile control panel -- program id "STC571", title "Teacher Teaching
  Class Enquiry-", Date/Time display, input fields Teacher Number (with
  resolved name), Course Unit (with description), Day (with '?' hint and
  description), Actual Start Date From, End Month >=, class status with
  "(Blank - All)" and '?' hints; column headings on rows 9-10; command keys
  CF01/CHANGE(02)/CF02 (normal mode only)/CF03/ROLLUP(03, while not at
  end-of-file)/CF06.
- SCRN3: bottom panel -- "Cmd 01 = Return", "Cmd 02 = Search Teacher#" and
  "Cmd 03 = Course Unit" and "Cmd 06 = Relieved Classes" (hidden in hand-off
  mode), "'L' - Class Detail", "'S' - Class Students", the red error line and
  the control-screen text from MENUCTL.

## 3. Functional Specification

### 3.1 STC571CL -- Authentication, Work Member, Launch

The controller authenticates the school user (BR-001), creates the per-run
work member and overrides (BR-011), calls the enquiry with teacher number zero
and blank flag, then tears the member down.

### 3.2 STC571 -- Initialisation

1. Flag 'I' sets the hand-off indicator (protects the teacher-number field,
   hides Cmd 02/03/06 prompts); blank clears it (BR-002).
2. The entry teacher number is copied to the working field; page size set to
   10.
3. MENUCTL chained once and closed.
4. Current date with century (DATE10); converted to YYYYMMDD (DAT507); current
   year-month = division by 100.
5. Class-status field seeded from the SZSTSF table default via TBLFLDL1
   (blank when no default) (BR-007).
6. NEWOPT positions the list (teacher number is still zero at first display;
   the list is empty until a valid teacher is entered).

### 3.3 STC571 -- Screen Cycle and Commands

- **Cmd 01 (F3):** ends the module.
- **Cmd 02 (F4):** teacher-number search via STC501; the returned number
  replaces the working number; change-on-screen flag set.
- **Cmd 03 (F5):** course-unit search via SGM551; an empty result redisplays
  the screen; otherwise the short name is resolved through SGMCCUL1 to the
  unit number and description.
- **Cmd 06 (F6):** relieved-classes view via STC773 with the current teacher
  number in enquiry mode; returns to this screen.
- **Change on screen (Enter after a criteria change):** NEWOPT rebuilds the
  list.
- **No change, Enter:** the loaded subfile is scanned for selections.

### 3.4 STC571 -- Validation (on every search)

In order (BR-004, BR-005, BR-006, BR-014):

1. Teacher number chained in STCMST; not found: error 01, highlight, redisplay.
   Found: name assembled via SST508 and displayed.
2. Course unit: when a short name is entered it must resolve via SGMCCUL1;
   otherwise error 02.
3. Day code: '?' expands to the SZDAYC default (TBLF03); a non-blank code is
   validated via TBLF04; invalid: error 03, day description cleared,
   redisplay. Valid: description shown; the code is remembered.
4. Actual Start Date From: when non-zero, converted (DAT507) and format-checked
   (SGM525); invalid: error 06.
5. End Month: when non-zero, the first day of the month is built and converted;
   format-checked (SGM525, error 07) and year-range-checked (DAT506, its own
   error text); then the consistency rules: end month >= current month requires
   status 'A' (error 08), end month < current month requires status 'I'
   (error 09).
6. Class status: '?' expands to the SCLSTS default (TBLF03); a non-blank value
   is validated via TBLF04; invalid: error 04.

On success the change-on-screen flag causes NEWOPT to rebuild the list.

### 3.5 STC571 -- List Build (NEWOPT / LDSFLE)

1. Re-resolve the teacher name (STCMST chain + SST508); reset the row counter
   and the last-class marker; clear the subfile.
2. Delete every row in the work member (BR-011).
3. Position at the teacher on SGMCLJL2 and read forward (BR-008). For each
   schedule row:
   - Skip when the class number equals the last written class (one row per
     class).
   - Skip when a day filter is set and the row's day differs.
   - Skip when an end month is set and the row's schedule end date is earlier
     than the first day of that month.
   - Chain SGMCLS; skip when no class master record exists.
   - Skip when an actual-start lower bound is set and the class actual start
     date is earlier than it.
   - Skip when a status filter is set and the class status differs.
   - Skip when a unit filter is set and the class course unit differs.
   - Chain SGMCCU for the unit short name; copy class data to work fields.
   - Class-keyed schedule lookup (SGMCLJL1, BR-009): the schedule day, start/
     end times, studio number and schedule start date are taken from the
     looked-up row, used only when it belongs to this teacher, matches the day
     filter, is not a single-day schedule (start = end), and passes the two
     date checks (a started class does not take a future-starting schedule; a
     future class does not take a schedule starting after its actual start).
     A failing lookup drops the class row entirely.
   - When the schedule was found, write the row to the work member flagged
     with class type 'G'.
4. Read the work member back; for each staged row initialise the screen fields,
   convert the class start date and schedule start date to DDMMYYYY (DAT507),
   copy the remaining values, then chain KSCKLDL1 on class + status 'A': when
   found, the kiosk count is shown and subtracted from the reserved size
   (BR-010). Write the subfile row.
5. Set the subfile start row to 1 and save the row count.

### 3.6 STC571 -- Selection Handling

After each cycle the subfile rows are re-read. A row marked 'L' is cleared and
SGM601 (class detail) is called with the class number; 'S' is cleared and
SST605 (class students) is called with the class number; any other letter is
cleared (BR-012). The select column is defined Bypass in the current screen
definition, so the letters cannot be keyed as the screen stands (Section 23.5).

## 4. Logical Application Structure

- Controller (CLP): authentication, per-run work-member lifecycle, parameter
  hand-off only; no business logic.
- Enquiry program (RPG): one screen cycle; validation pass, then a two-path
  keyed read (teacher-first schedule read, class-first schedule lookup) with
  staging through the work file before rendering.
- Subroutines isolate repositioning (NEWOPT), list build (LDSFLE) and row
  initialisation (INTSF2).
- Writes occur only to the per-run work-member; all master files are read.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The controller authenticates the user, creates the work member and launches the
enquiry. The user enters a teacher number (or receives one from the
class-selection module in hand-off mode) and any filters, then presses Enter.
The module validates the teacher against the master and the filters against
the tables and date utilities; on any error the screen redisplays with a red
message. On success the module reads the teacher's schedule rows forward,
applies the filters, fetches class master and course-unit data, performs the
class-keyed schedule lookup with its checks, stages the matched rows in the
work member, and renders them to the subfile with dates converted and the
reserved size netted against kiosk bookings. From the list the user can open
class detail or the student list per row, jump to relieved classes, search for
a teacher or course unit, or return with Cmd 01.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[CLP: authenticate school user via SGM580] --> B[CLP: create per-run work member]
    B --> C[Enter teacher number and filters]
    C --> D{Teacher in master}
    D -->|not found| E[Error 01: redisplay] --> C
    D -->|found| F{Validate unit, day, dates, status}
    F -->|error| G[Show message: redisplay] --> C
    F -->|ok| H[Read teacher schedule rows forward with filters]
    H --> I[Class-keyed schedule lookup and checks]
    I --> J{Schedule found and checks pass}
    J -->|no| K[Drop class row] --> H
    J -->|yes| L[Stage row in work member] --> H
    H --> M[Render subfile: dates converted, kiosk netted]
    M --> N{User action}
    N -->|Cmd 01| Z[End module]
    N -->|Cmd 02/03/06| C
    N -->|L or S select| O[Class detail or students] --> M
```

## 6. Decision Logic

### 6.1 Teacher Validation

| Situation | Effect |
|---|---|
| Teacher number not in master | Error 01, field highlighted, redisplay, no list |
| Teacher exists | Name assembled and displayed; list build proceeds |

### 6.2 Filter Validation

| Filter | Rule | Error |
|---|---|---|
| Course unit short name | Must resolve via SGMCCUL1 | 02 |
| Day code | Valid SZDAYC value; '?' = default | 03 |
| Class status | Valid SCLSTS value; '?' = default; blank = all | 04 |
| Actual Start Date From | DDMMYYYY format (SGM525) | 06 |
| End Month | YYYYMM format (SGM525); year range (DAT506) | 07 / DAT506 text |
| End month vs status | >= current month needs 'A'; < current month needs 'I' | 08 / 09 |

### 6.3 Row-Level Filter Decisions (per schedule row)

| Condition | Action |
|---|---|
| Class number = last written class | Skip (one row per class) |
| Day filter set and day differs | Skip |
| End month set and schedule end < first of month | Skip |
| No class master record | Skip |
| Actual-start lower bound set and class start earlier | Skip |
| Status filter set and status differs | Skip |
| Unit filter set and unit differs | Skip |
| Schedule lookup fails teacher/day/date checks | Drop the class row |

### 6.4 Schedule Lookup Checks (class-keyed path)

| Check | Result on failure |
|---|---|
| Row's teacher = entered teacher | Drop row |
| Day filter set and row's day differs | Drop row |
| Schedule start > system date and class actual start < system date | Drop row |
| Schedule start = schedule end | Drop row |
| Class actual start > system date and schedule start > class actual start | Drop row |

### 6.5 Selection Outcome

| Select value | Effect |
|---|---|
| L | Clear mark; call SGM601 (class detail) with the class number |
| S | Clear mark; call SST605 (class students) with the class number |
| Other / blank | Clear mark |

### 6.6 Paging

| Condition | Behaviour |
|---|---|
| Subfile display | 10 rows per page (buffer 11) |
| Roll-up key | Active only while the schedule read is not at end-of-file; after the single full load the indicator is set, so paging beyond the first page is not available (Section 23.6) |

## 7. State Transitions

No persisted state. Runtime state: the working teacher number and name, the
filter values, the last-written class marker, the subfile row counter and the
work member contents.

- Initial: teacher number zero (or pre-set in hand-off mode), empty list.
- After a successful search: list rebuilt from the work member.
- After Cmd 01: terminal -- module ends and the controller deletes the member.

## 8. Business Rules

(Embedded from STC571-Business-Rules-Wiki.md, section 1: BR-001 to BR-014 --
access at school level 1; two entry modes; search commands Cmd 02/03/06;
teacher validation with assembled name; five optional filters; end-month/status
consistency against the current system month; table-default status seed; one
row per class with schedule detail; class-keyed schedule lookup with teacher/
day/date checks; kiosk bookings subtracted from reserved size; per-run work-
member staging; 'L'/'S' selection with the Bypass caveat; 10-row pages loaded
in a single pass; nine error messages with 05 unused.)

## 9. User Stories

(Embedded from STC571-User-Stories.md: US-001 access; US-002 open by teacher
number; US-012 search helpers; US-003 to US-008 filters including end-month
consistency; US-009/US-010 detail and students; US-011 relieved classes;
US-013 hand-off mode; US-014 return.)

## 10. Validation Rules

Nine defined messages (01-09). Message 05 "Actual Date From must be entered."
is defined but never referenced -- the field is optional. Error indicators 21-27
are cleared at every screen; the offending field is highlighted (reverse image
and colour change) while its indicator is on. Validation order: teacher, course
unit, day, Actual Start Date From, End Month (format, range, status
consistency), class status.

## 11. Business Objects

- **Teaching-class row** -- the display form of one matched class schedule:
  school number, class number, unit short name, class actual start date,
  schedule start date, day code, start/end times, studio number, max size,
  current enrolment, reserved size (net), kiosk count.
- **Teacher context** -- the validated teacher number and assembled name.
- **Filter set** -- course unit, day code, class status, actual-start lower
  bound, end month.

## 12. Database Analysis

### 12.1 STCMST -- Teacher Master

Opened for read. Chained on teacher number for validation and name assembly.
No writes.

### 12.2 SGMCLS -- Class Master

Opened for read. Chained on class number per candidate schedule row. Supplies
school number, course unit number, actual start date, max/current/reserved
sizes and class status. No writes.

### 12.3 SGMCLJ -- Class Schedule (via SGMCLJL2 and SGMCLJL1)

Opened for read through two logicals. SGMCLJL2 (key: teacher, class, schedule
start, schedule end) drives the forward read for the teacher. SGMCLJL1 (key:
class, schedule end desc, schedule start desc) provides the class-keyed
schedule-detail lookup, with the schedule dates carried in the shared record
area from the teacher-keyed read. No writes.

### 12.4 SGMCCU -- Course Unit (via SGMCCUL1)

Opened for read. SGMCCUL1 (key: unit short name) resolves the Cmd 03 search
and the unit filter; SGMCCU (key: unit number) supplies the row's unit short
name. No writes.

### 12.5 KSCKLD -- Kiosk Class Bookings (via KSCKLDL1)

Opened for read. Chained on class number + status 'A'; the booking count is
shown and subtracted from the reserved size. No writes.

### 12.6 WRKREG -- Attendance Work File (per-run member, via WRKREGL1)

Opened for update. The controller creates a unique member per run; LDSFLE
deletes all rows, writes matched rows (class type 'G'), and the member is read
back to render the subfile. Field reuse: the unit short name travels in the
field captioned "Telephone Number"; the schedule start date in the field
captioned "Printing Date". The member is deleted after the run.

### 12.7 MENUCTL / TBLFLD

MENUCTL: control record chained once at start-up. TBLFLD (via TBLFLDL1): SZSTSF
default seeds the class-status field; TBLF03/TBLF04 provide the SZDAYC default
and validate day codes and statuses. Read-only.

### 12.8 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER ||--o{ CLASS_SCHEDULE : "is scheduled for"
    CLASS ||--o{ CLASS_SCHEDULE : "has occurrences"
    COURSE_UNIT ||--o{ CLASS : "groups"
    CLASS ||--o| KIOSK_BOOKING : "may have"
    CLASS_SCHEDULE ||--o| CLASS_SCHEDULE_WORK : "staged as"

    TEACHER {
        integer TeacherNumber PK
    }
    CLASS {
        integer ClassNumber PK
        integer SchoolNumber
        integer CourseUnitNumber FK
        date ActualStartDate
        integer MaxSize
        integer CurrentSize
        integer ReservedSize
        string ClassStatus
    }
    CLASS_SCHEDULE {
        integer TeacherNumber PK
        integer ClassNumber PK
        date ScheduleStartDate PK
        date ScheduleEndDate PK
        string DayCode
        time ScheduleStartTime
        time ScheduleEndTime
        integer StudioNumber
    }
    COURSE_UNIT {
        integer CourseUnitNumber PK
        string UnitShortName
    }
    KIOSK_BOOKING {
        integer ClassNumber PK
        string BookingStatus PK
        integer BookingCount
    }
    CLASS_SCHEDULE_WORK {
        integer SchoolNumber
        integer ClassNumber
        string UnitShortNameSlot
        date ClassStartDate
        date ScheduleStartDateSlot
        string DayCode
        time ScheduleStartTime
        time ScheduleEndTime
        integer StudioNumber
        integer MaxSize
        integer CurrentSize
        integer ReservedSize
        string MatchedFlag
    }
```

## 13. Data Flow

1. CLP: signed-on user profile into SGM580; member name through MBRGET into
   ADDMBR/ADDLFMBR/OVRDBF; teacher number (zero) and flag into STC571.
2. STC571: system date through DATE10/DAT507 to the current year-month;
   teacher number validated against STCMST and named via SST508; filters
   validated against TBLF03/TBLF04/SGM525/DAT506.
3. LDSFLE: schedule rows from SGMCLJL2 filtered; class data from SGMCLS; unit
   short name from SGMCCU; schedule detail from the SGMCLJL1 lookup; matched
   rows written to the work member.
4. Render: work-member rows read back; dates converted YMD to DMY (DAT507);
   kiosk count from KSCKLDL1 subtracted from reserved; subfile written.
5. Selection: class number passed to SGM601 or SST605; Cmd 06 passes the
   teacher number to STC773.
6. End: CLP removes overrides and deletes the member.

## 14. User Interface Analysis

### 14.1 Main Screen (SCRN1 control + SCRN2 subfile + SCRN3 panel)

- Header: program id "STC571", title "Teacher Teaching Class Enquiry-", Date
  and Time display.
- Inputs: "Teacher Number.:" (5 digits, with resolved 40-char name),
  "Course Unit....:" (8-char short name, with 40-char description),
  "Day............:" (1 char, '?' hint, with 30-char description),
  "Actual Start Date From:" (DDMMYYYY), "End Month >= :" (YYYYMM),
  "Sel rec base on class sts:" (1 char, "(Blank - All)" and '?' hints).
- Column headings (rows 9-10): "Sel Sch Number Unit StartDate - StartDate Day
  Time Time No.Max Ac-t Res Bal" / "Class Course Cls Actual-Teacher Str/End
  Studio Class-KIOSK" (verbatim wrap of the source strings; the columns map to
  the subfile fields listed in Section 2.3).
- Subfile: 10 rows; select mark (bypass, edit checked), school number, class
  number, unit short name, class actual start date, schedule start date (red),
  day code (yellow), start/end times (pink), studio number, max size, current
  enrolment (yellow), reserved size, kiosk count (blue).
- Bottom panel (SCRN3): "Cmd 01 = Return"; "Cmd 02 = Search Teacher#", "Cmd
  03 = Course Unit", "Cmd 06 = Relieved Classes" (hidden in hand-off mode);
  "'L' - Class Detail"; "'S' - Class Students"; red error line; control-screen
  text from MENUCTL.

### 14.2 Hand-Off Mode Visuals

With flag 'I' the teacher-number field is protected and coloured differently,
the CF02 key is disabled and the Cmd 02/03/06 prompts are hidden. Note: CF03
and CF06 remain active in hand-off mode even though their prompts are hidden.

### 14.3 Error Line

Errors appear on the red message line (row 21, column 12) via the ERROR field;
the offending field is highlighted while its error indicator is on.

## 15. Reports

This module produces no printed or spooled reports (the display file carries
the PRINT attribute but no printer file is used by the RPG).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC571CL | School-user authority check | Available (CTLSRC) |
| MBRGET | STC571CL | Generate a unique member name | Not found (source staged in _SUBPROGRAMS; library unconfirmed) |
| ADDMBR | STC571CL | Create the member in WRKREG | Not found (source staged in _SUBPROGRAMS; library unconfirmed) |
| ADDLFMBR | STC571CL | Link the member to WRKREGL1 | Not found (source staged in _SUBPROGRAMS; library unconfirmed) |
| ZAPMBR | STC571CL | Delete the member after the run | Not found (source staged in _SUBPROGRAMS; library unconfirmed) |
| STC501 | STC571 | Teacher-number search | Available |
| SGM551 | STC571 | Course-unit search | Available |
| SST508 | STC571 | Assemble the teacher name | Not found (155-byte stub staged) |
| SGM525 | STC571 | Date format validation | Available |
| DAT506 | STC571 | Date year-range validation | Available |
| DAT507 | STC571 | Date format conversion | Available (CTLSRC) |
| DATE10 | STC571 | Current date with century | Available (CTLSRC) |
| TBLF03 | STC571 | Table default lookup | Available |
| TBLF04 | STC571 | Table value validation | Available |
| STC773 | STC571 | Relieved-classes view (Cmd 06) | Available |
| SGM601 | STC571 | Class detail ('L' selection) | Available |
| SST605 | STC571 | Class students ('S' selection) | Not found |

### 16.2 Display Files

| File | Formats | Use |
|---|---|---|
| STC571FM | SCRN2 (subfile), SCRN1 (control), SCRN3 (panel) | Enquiry screens |

## 17. Error Handling

Nine defined messages (01-09); message 05 is never shown. Validation errors set
their indicators (21-27), copy the message into the red ERROR line and redisplay
the screen; indicators are cleared at every screen entry. DAT506 supplies its
own error text for out-of-range years. No file-error handling beyond the normal
RPG indicator use is present; an end-of-file on the schedule read simply ends
the list build.

## 18. Security

- Authentication: SGM580 school-user check, type 'SCH', minimum level 1,
  program STC571, performed by the CLP before any screen or work-file activity.
- No per-record security check; all of a teacher's schedule rows are visible to
  an authorised user.
- The only writes target the per-run work member, which is deleted after the
  run; no master data is modified.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC571CL]
    STC565[STC565 not found] -->|flag I| RPG[STC571]
    CLP --> SGM580[SGM580 authority check]
    CLP --> MBRGET[MBRGET member name]
    CLP --> ADDMBR[ADDMBR create member]
    CLP --> ADDLFMBR[ADDLFMBR link member]
    CLP --> RPG
    CLP --> ZAPMBR[ZAPMBR delete member]
    RPG --> DATE10[DATE10 current date]
    RPG --> DAT507[DAT507 date convert]
    RPG --> SST508[SST508 name assembly]
    RPG --> SGM525[SGM525 date validate]
    RPG --> DAT506[DAT506 year range]
    RPG --> TBLF03[TBLF03 table default]
    RPG --> TBLF04[TBLF04 table validate]
    RPG --> STC501[STC501 teacher search]
    RPG --> SGM551[SGM551 unit search]
    RPG --> STC773[STC773 relieved classes]
    RPG --> SGM601[SGM601 class detail]
    RPG --> SST605[SST605 class students not found]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu / STC565 | Launch / hand-off with flag 'I' |
| 1 | STC571CL | Authenticate, work-member lifecycle, launch STC571 |
| 2 | STC571 | Enquiry logic |
| 3 | SGM580, MBRGET, ADDMBR, ADDLFMBR, ZAPMBR, DATE10, DAT507, SST508, SGM525, DAT506, TBLF03, TBLF04, STC501, SGM551, STC773, SGM601, SST605 | Utilities, searches and detail views |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    subgraph Module
        CLP[STC571CL]
        RPG[STC571]
        FM[STC571FM]
    end
    CLP --> RPG
    RPG --- FM
    subgraph Utilities
        SGM580[SGM580]
        DATE10[DATE10]
        DAT507[DAT507]
        SST508[SST508]
        SGM525[SGM525]
        DAT506[DAT506]
        TBLF03[TBLF03]
        TBLF04[TBLF04]
        MBRGET[MBRGET]
        ADDMBR[ADDMBR]
        ADDLFMBR[ADDLFMBR]
        ZAPMBR[ZAPMBR]
    end
    subgraph Callees
        STC501[STC501]
        SGM551[SGM551]
        STC773[STC773]
        SGM601[SGM601]
        SST605[SST605]
    end
    subgraph Files
        STCMST[STCMST]
        SGMCLS[SGMCLS]
        SGMCLJ[SGMCLJ via JL1/JL2]
        SGMCCU[SGMCCU via CCUL1]
        KSCKLD[KSCKLD via KLDL1]
        TBLFLD[TBLFLD via FLDL1]
        MENUCTL[MENUCTL]
        WRKREG[WRKREG via REGL1]
    end
    CLP --> SGM580
    CLP --> MBRGET
    CLP --> ADDMBR
    CLP --> ADDLFMBR
    CLP --> ZAPMBR
    RPG --> DATE10
    RPG --> DAT507
    RPG --> SST508
    RPG --> SGM525
    RPG --> DAT506
    RPG --> TBLF03
    RPG --> TBLF04
    RPG --> STC501
    RPG --> SGM551
    RPG --> STC773
    RPG --> SGM601
    RPG --> SST605
    RPG --> STCMST
    RPG --> SGMCLS
    RPG --> SGMCLJ
    RPG --> SGMCCU
    RPG --> KSCKLD
    RPG --> TBLFLD
    RPG --> MENUCTL
    RPG --> WRKREG
```

## 21. Logical Architecture

Classic OPM three-tier screen application with a work-file staging pattern: a
CL controller for authentication and per-run member isolation, an RPG program
bound to a DDS display file for the interactive cycle, and shared utility
programs for dates, table defaults/validation, name assembly and authority.
Data access is direct keyed reads against disk files, plus update of the
per-run work member. The two-path schedule access (teacher-first read,
class-first lookup) and the stage-then-render design decouple filtering from
display. The module fits the Yamaha enquiry family pattern (auth CLP + validated
search + subfile list + roll paging), with the added work-member staging used
by the register-style modules.

## 22. Diagram Index

| Figure | Title | Sections | File |
|---|---|---|---|
| 1 | Process Flow | 5.2 (also BR wiki section 3) | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency | 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | 12.8 (also STC571-ERD.md) | diagrams/fig4_erd.jpg |

All figures are supplied as mermaid blocks in this document; the .jpg
renderings are to be created separately.

## 23. Technical Observations

### 23.1 Code Complexity

- 661 RPG lines: one screen cycle, five subroutines (NEWOPT, LDSFLE, INTSF2
  plus the command/validation blocks), a nine-message ERR array and seven error
  indicators.
- The validation chain is long but linear; the list build is the complex part
  (two access paths plus filter and lookup checks).

### 23.2 Notable Patterns

- **Work-member staging:** rows are staged in WRKREG (per-run member) before
  display -- the register-family pattern applied to an enquiry.
- **Two access paths over one physical file:** SGMCLJL2 (teacher-first) finds
  candidate rows; SGMCLJL1 (class-first) supplies schedule detail.
- **One row per class:** the last-class marker (VCLNUM) suppresses later
  schedule rows for a class already written.
- **Net reserved size:** the reserved column is computed (reserved minus kiosk
  'A' bookings) at render time.
- **Field reuse in WRKREG:** WSTELH (captioned "Telephone Number") carries the
  unit short name; WPRDTE (captioned "Printing Date") carries the schedule
  start date; WGUTYP 'G' flags a matched row. Captions are stale for this
  module.

### 23.3 Missing Documentation / Source Hygiene

- The change history spans 2002-2020 (ten dated entries), including several
  bug fixes (13/09/16) and behaviour changes: the day-code second-retrieve
  (04/06/02), removal of the "skip get last rec" check (15/01/07), the
  actual-start lower bound (15/01/07), schedule-time selection by system date
  (27/01/11), the end-month filter (02/03/17), the kiosk count (17/09/19) and
  the class end month (20/02/20).
- The header note "Search E-Commerce Course Unit Records" does not appear in
  this file; the header correctly describes "Teacher Teaching Class Enquiry".
- The menu definition that launches the module is not staged; access is
  documented from the CLP authentication only.

### 23.4 Staged Source Marker Interpretation

- In the staged RPG file the specification letter sits in column 6 and a `*`
  immediately after it marks a comment line; `-`/`|`/digit characters in
  columns 1-5 are sequence-area markers on executable lines. In this module the
  genuinely commented-out blocks are the forward JL1 scan (lines 474-528), the
  old "skip get last rec" check (lines 531-534), the YTDSTR initialisation and
  copy (lines 612, 647), and the 12017 SCJSDT>SYSDAT variant (lines 500-510).
  All command, roll and selection code elsewhere is executable.

### 23.5 Unreachable Selection Path

- The SEL field on SCRN2 is defined Bypass with CHECK(ER) and DSPATR(UL), while
  the screen prompts 'L'/'S' selection and the RPG actively handles both. As
  the screen stands the letters cannot be keyed. Whether this is intentional is
  Unable to determine from source code.

### 23.6 Paging Limitation

- The subfile displays 10 rows but LDSFLE loads the teacher's entire matching
  schedule set in one pass (no page loop). The roll-up key is active only while
  the schedule read is not at end-of-file, which is already set after the full
  load. Teachers with more than 10 matching rows cannot page to the remainder.
  Whether this is intentional is Unable to determine from source code.

### 23.7 End-Month Check Ordering

- The end-month/status consistency check (BR-006) runs before the '?' default
  expansion and status validation, so a '?' status passes it. The order is
  reproduced as-is; correcting it would change behaviour.

### 23.8 JL1 Lookup Key Semantics

- The class-keyed schedule read (CHAIN SGMCLJL1) relies on the record area
  carrying the schedule end/start dates from the teacher-keyed read; the exact
  key-match behaviour is Unable to determine from source code. The teacher/day/
  date checks show the code anticipates a lookup result that may differ from
  the row just read (for example a co-teacher row for the same class and
  dates).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| STCMST | Teacher master | Available |
| SGMCLS | Class master | Available |
| SGMCLJ (JL1/JL2) | Class schedule | Available |
| SGMCCU (CCUL1) | Course unit | Available |
| KSCKLD (KLDL1) | Kiosk class bookings | Available |
| TBLFLD (FLDL1) | Table defaults/validation | Available |
| MENUCTL | Menu control | Available (CTLSRC) |
| WRKREG (REGL1) | Attendance work file (per-run member) | Available |
| STCTSCL1/STCTSCL2 | (Not used by this module) | Not found |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School-user authority check | Available (CTLSRC) |
| STC501 | Teacher-number search | Available |
| SGM551 | Course-unit search | Available |
| SST508 | Teacher name assembly | Not found (stub staged) |
| SGM525 | Date format validation | Available |
| DAT506 | Date year-range validation | Available |
| DAT507 | Date format conversion | Available (CTLSRC) |
| DATE10 | Current date with century | Available (CTLSRC) |
| TBLF03 | Table default lookup | Available |
| TBLF04 | Table value validation | Available |
| STC773 | Relieved-classes view | Available |
| SGM601 | Class detail | Available |
| SST605 | Class students | Not found |
| MBRGET | Member-name generator | Not found (source staged; library unconfirmed) |
| ADDMBR | Member creator | Not found (source staged; library unconfirmed) |
| ADDLFMBR | Member linker | Not found (source staged; library unconfirmed) |
| ZAPMBR | Member deleter | Not found (source staged; library unconfirmed) |
| STC565 | Hand-off caller (flag 'I') | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| STC571FM | Available (staged with this module) |

### A.4 Printer Files

None.

### A.5 Summary

Missing dependencies: STC565 (hand-off caller), SST605 ('S' selection callee),
SST508 (stub only) and the four work-member utilities (MBRGET, ADDMBR,
ADDLFMBR, ZAPMBR -- source staged, library membership unconfirmed). None of
these blocks the documented behaviour of the enquiry itself; they limit
verification of the hand-off path, the student-list view, the exact name format
and the member utilities' internals.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| STC571.RPG | 661 | 01_SOURCE_FILE/STC571_Teacher_Class_Enquiry/STC571.RPG |
| STC571CL.CLP | 42 | 01_SOURCE_FILE/STC571_Teacher_Class_Enquiry/STC571CL.CLP |
| STC571FM.DSPF | 156 | 01_SOURCE_FILE/STC571_Teacher_Class_Enquiry/STC571FM.DSPF |

Full text is in the staged source folder; no source text is reproduced in this
document.

## Appendix C: Prompt Version History

| Version | Date | Prompt standard |
|---|---|---|
| 1.0 | Earlier batch | Business View v1 (physical file names in ERD) |
| 2.0 | December 2026 | Business View v2 -- menu-name titles, UPPER_SNAKE business-term ERD entities, ASCII only |

## Appendix D: Program Call Matrix

### D.1 STC571CL (6 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | Authority check (SCH, level 1, STC571) | _SUBPROGRAMS (CTLSRC) |
| MBRGET | Generate unique member name | _SUBPROGRAMS |
| ADDMBR | Create member in WRKREG | _SUBPROGRAMS |
| ADDLFMBR | Link member to WRKREGL1 | _SUBPROGRAMS |
| STC571 | Launch the enquiry | this module folder |
| ZAPMBR | Delete member (x2: WRKREGL1, WRKREG) | _SUBPROGRAMS |

### D.2 STC571 (13 external calls)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with century | _SUBPROGRAMS (CTLSRC) |
| DAT507 | Date conversions (screen/system date, row dates) | _SUBPROGRAMS (CTLSRC) |
| SST508 | Teacher name assembly | _SUBPROGRAMS (stub) |
| SGM525 | Date format validation (x2: from-date, end-month) | _SUBPROGRAMS |
| DAT506 | End-month year-range validation | _SUBPROGRAMS |
| TBLF03 | Table defaults (SZDAYC day, SCLSTS status) | _SUBPROGRAMS |
| TBLF04 | Table validation (day code, class status) | _SUBPROGRAMS |
| STC501 | Teacher-number search (Cmd 02) | _SUBPROGRAMS |
| SGM551 | Course-unit search (Cmd 03) | SGM551 module folder |
| STC773 | Relieved classes (Cmd 06) | STC773 module folder |
| SGM601 | Class detail ('L' selection) | _SUBPROGRAMS |
| SST605 | Class students ('S' selection) | Not found |

### D.3 Summary Statistics

- Total external program calls from the CLP: 6.
- Total external program calls from the RPG: 13 call sites (12 distinct
  programs; SST605 Not found).
- Files opened: 11 (STC571FM display, MENUCTL, STCMST, SGMCLS, SGMCLJL1,
  SGMCLJL2, SGMCCU, SGMCCUL1, TBLFLDL1, KSCKLDL1, WRKREGL1).
- Writes to disk: WRKREGL1 only (per-run work member; delete + write of
  matched rows).