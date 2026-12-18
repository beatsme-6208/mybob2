# STC775 -- Teacher Leave Enquiry By Date
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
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

Teacher Leave Enquiry By Date is an interactive, read-only enquiry. A school administration
user enters a teacher number and a date range (with optional class, day-code and leave-type
filters) and the program lists the teacher's relief-leave records for that range, ten rows
per page. Each row shows the class, course unit, leave type, applied date, relieved dates,
times and the replacing teacher's name. Rows for schools the signed-on user is not authorised
for are shown protected. Marking a row with 'I' opens the leave-application detail via
program STC732.

### 1.1 Source Files Analyzed

| File | Staged path | Role |
|---|---|---|
| STC775CL.CLP | 01_SOURCE_FILE\STC775_Teacher_Leave_Enquiry_By_Date\ | Controller (authority + call) |
| STC775.RPG | 01_SOURCE_FILE\STC775_Teacher_Leave_Enquiry_By_Date\ | Main OPM RPG program (482 lines) |
| STC775FM.DSPF | 01_SOURCE_FILE\STC775_Teacher_Leave_Enquiry_By_Date\ | Display file (SCRN1 control, SCRN2 subfile, SCRN3 help) |

### 1.2 Scope

In scope: the enquiry screen, its validations, subfile loading and row protection, the
teacher-search command and the detail hand-off. Out of scope: STC732 detail behaviour (not
staged), SST508 internals (placeholder stub), date-utility internals (CTLSRC).

## 2. Program Overview

### 2.1 STC775CL (controller)

Declares the standard CLP variables, retrieves the signed-on user profile (RTVUSRPRF), calls
SGM580 with PARM 'SCH', user profile, MINLVL 1, program name 'STC775', and exits unless the
returned cancel code is 'OK'. It then calls STC775 with teacher number 0 and a blank flag.

### 2.2 STC775 (main program)

OPM RPG with an ENTRY parameter list (teacher number, call flag). A blank flag means the
program was started from its CLP; flag 'I' means an embedded call by another program and the
teacher-search command is hidden. Processing: read menu control/user profile, obtain the
system date, compute default date range values, validate inputs, then load a 10-row subfile
from the teacher relief leave file filtered by teacher, date range, class, day code and leave
type, applying per-row school authority.

### 2.3 STC775FM (display file)

- SCRN1: control record with teacher number, teacher name, class #, applied day (+ '?'),
  date From/To, leave type (+ '?'), and subfile control (11 slots, 10 per page, Cmd 01/02,
  roll Cmd 03).
- SCRN2: subfile detail row -- selection box ('I' = detail, check constrained), school,
  class #, room, leave type, relieved date, day, class start/end times, relieved date,
  replacing teacher name; hidden fields carry the application number/sequence and the
  authority indicator.
- SCRN3: help record -- "Cmd 01 = Return", "Cmd 02 = Search Teacher#", "'I' - Views Detail",
  and the 60-char error message line.

## 3. Functional Specification

### 3.1 Entry and initialisation
Read the MENUCTL control record; chain MENUPRF by signed-on user id to obtain the user number
(0 if not found). Call DATE10 for the system date, convert to internal date formats, and set
the default Date From to the first day of the current month. The default Date To is derived
through the date utilities; its exact value is unable to be determined from source code.

### 3.2 Command handling
- Cmd 01 (F3/Return): end the program.
- Cmd 02: call STC501 (teacher search); the returned teacher number replaces the current one
  and forces a re-search. Cmd 02 is offered only when the program was started from its CLP.

### 3.3 Validation (on each Enter)
Teacher number must exist in STCMST (else error 01). Day code, if entered, must be an active
SZDAYC entry (else error 03); '?' lists valid day codes. Date From and Date To are mandatory
and must be valid DDMMYYYY dates (errors 05-08); Date To must be >= Date From (error 09).
Leave type may be '?' to list SAPLVT values. On any error the screen restarts with the error
text on the help line.

### 3.4 Subfile loading (NEWOPT / LDSFLE)
Position on the relief-leave file (STCRELLA) at (teacher number, Date From). Read forward:
stop at the first record whose leave-applied date is later than Date To; skip voided records
(class status 'V'); apply the class-number, day-code and leave-type filters (leave type taken
from the linked STCAPL application record). For each surviving record, call SGM527 with the
user number and the record's school; unauthorised rows are flagged protected. Convert the
relief and applied dates to display format, resolve the replacing teacher's name via SST508,
and write the row. Ten rows per page; end-of-file hides the roll command.

### 3.5 Row selection
Typing 'I' in the Sel column clears the marker, updates the subfile, and calls STC732 with
the user number, the row's leave-application number and application sequence. Any other
non-blank entry in Sel is simply cleared. Protected rows cannot carry a selection (the field
is protected in the display file when the authority flag is on).

## 4. Logical Application Structure

- Controller CLP -> main RPG -> display file with three record formats.
- Two internal subroutines: NEWOPT (re-anchor the read and clear counters) and LDSFLE (load
  one page of the subfile with filtering and authority).
- All external programs are called with parameter lists; no database writes occur.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user starts the CLP; authority is checked; the enquiry screen appears with a default date
range. The user enters a teacher number (or searches), optional filters and presses Enter.
The program validates, loads up to ten matching relief-leave records, protects rows the user
cannot access, and redisplays. The user may page, change filters, search another teacher,
open detail with 'I', or return.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via STC775CL] --> B{SGM580 school authority OK}
    B -- no --> Z[End]
    B -- yes --> C[Initialize default date range and screen]
    C --> D{User command}
    D -- Cmd01 Return --> Z
    D -- Cmd02 Search --> E[Call STC501 teacher search]
    E --> F[Validate teacher, day code, dates, leave type]
    D -- Enter --> F
    F -- error --> C
    F -- valid --> G[Load subfile from relief leave file by teacher and date range]
    G --> H{Row checks: voided, class, day, leave type}
    H -- skip --> G
    H -- show --> I{SGM527 school access check}
    I -- not authorised --> J[Row protected, not selectable]
    I -- authorised --> K[Row selectable]
    J --> L{Row marked with I}
    K --> L
    L -- yes --> M[Call STC732 detail for leave application]
    M --> C
    L -- no --> N{More pages}
    N -- yes --> G
    N -- no --> C
```

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Authority | SGM580 cancel code <> 'OK' | CLP ends, program never starts |
| Embedded mode | call flag = 'I' | Cmd 02 hidden (indicator 60 on) |
| Teacher check | STCMST chain fails | error 01, restart |
| Day code '?' | value = '?' | list SZDAYC via TBLF03 |
| Day validation | TBLF04 active flag <> 'Y' | error 03, restart |
| Date checks | missing / invalid / out of order | errors 05-09, restart |
| Range end | leave-applied date > Date To | stop reading |
| Voided | class status = 'V' | skip row |
| Filters | class/day/leave type mismatch | skip row |
| Row authority | SGM527 status <> 'Y' | row protected (indicators 62) |
| Detail | Sel = 'I' | call STC732 |
| Paging | end-of-file (ind 55) | roll command hidden |

## 7. State Transitions

The module is stateless and read-only. Screen states: initial (default range), after
validation error (error line shown), list displayed (rows selectable or protected), detail
hand-off (STC732 invoked, then back to the list), and exit (Cmd 01).

## 8. Business Rules

### BR-001: Entry is guarded by a school-user authority check
The controller (STC775CL) obtains the signed-on user profile, then calls SGM580 with the
'SCH' (school) check, the user profile, minimum level 1 and program name 'STC775'. If the
authority check does not return 'OK', the module ends without starting the enquiry program.
Source: STC775CL.CLP lines 21-27.

### BR-002: The module works both standalone and when embedded
The enquiry program accepts two parameters: a teacher number and a call flag. A blank flag
means it was started from its own CLP (interactive mode, teacher search command available);
the flag 'I' means another program called it and the teacher-search command is suppressed.
Source: STC775.RPG lines 46-58.

### BR-003: A valid teacher number is mandatory
The teacher number entered (or passed in) must exist in the teacher master file. If the
teacher is not found, error message 01 "Please enter valid teacher number." is shown and the
screen restarts.
Source: STC775.RPG lines 167-175, ERR line 474.

### BR-004: Day-code filter is optional but must be valid
The applied day filter may be left blank. Typing '?' requests the list of valid day codes
from the SZDAYC table. Any entered day code must exist in the SZDAYC table and be flagged
active; otherwise error 03 "Please eneter a valid day code" (sic) is shown.
Source: STC775.RPG lines 186-217, ERR line 476.

### BR-005: Date From is mandatory and must be a valid DDMMYYYY date
The applied date range must start on a date that is entered and is a valid calendar date in
DDMMYYYY format (validated by the SGM525 date-check utility). Errors 05 and 06 apply.
Source: STC775.RPG lines 219-244, ERR lines 478-479.

### BR-006: Date To is mandatory and must be a valid DDMMYYYY date
The end of the date range must be entered and be a valid calendar date in DDMMYYYY format.
Errors 07 and 08 apply.
Source: STC775.RPG lines 246-270, ERR lines 480-481.

### BR-007: Date To must not be earlier than Date From
If the end date is earlier than the start date, error 09 "Date To must be >= Date From." is
shown (indicators 25 and 26) and the screen restarts.
Source: STC775.RPG lines 271-275, ERR line 482.

### BR-008: Leave-type filter is optional but listable
The leave-type filter may be blank. Typing '?' requests the list of valid leave types from
the SAPLVT table. The entered value is remembered for the next screen refresh.
Source: STC775.RPG lines 278-292.

### BR-009: Class-number filter is optional
If a class number is entered it is matched exactly against the relief records; non-matching
records are skipped during subfile loading.
Source: STC775.RPG lines 389-392.

### BR-010: Voided relief records are never shown
Relief records carrying class status 'V' (voided) are skipped when the subfile is loaded.
Source: STC775.RPG lines 385-387.

### BR-011: Only records whose relief date falls inside the range are listed
Records are read in relief-date order starting at Date From; reading stops as soon as a
record with a leave-applied date later than Date To is reached. (Amended 14 Apr 2015: the
upper bound test uses the leave-applied date, not the relieve date.)
Source: STC775.RPG lines 363-365, 380-383.

### BR-012: Rows outside the user's authorised school are protected
For each displayed record the program calls SGM527 to check the signed-on user's access to
the record's school. If the user is not authorised, the row is shown protected (indicator 62:
protected, blue) and cannot be selected for detail.
Source: STC775.RPG lines 412-424; STC775FM.DSPF SCRN2 lines 18-23.

### BR-013: Detail is shown only for a selected row entered as 'I'
On a listed row the user types 'I' to view detail. The program clears the selection marker,
updates the subfile and calls program STC732 with the user number, the leave-application
number and the application sequence.
Source: STC775.RPG lines 317-326.

### BR-014: Results are paged ten rows at a time
The subfile holds 10 detail rows per page; the roll-up command moves to the next page when
more records exist, and is suppressed at end of file.
Source: STC775FM.DSPF SCRN1; STC775.RPG LDSFLE.

## 9. User Stories

### US-001 | List a teacher's relief leave by date range
As a school administration user, I want to list all relief-leave records for a teacher within
a date range, so that I can see which classes the teacher was relieved from and when.
Acceptance criteria: teacher must exist in master (error 01 otherwise); Date From/To mandatory
and valid DDMMYYYY (errors 05-08); To >= From (error 09); records ordered by relief date,
stopping when the leave-applied date passes Date To; 10 rows per page with Cmd 03 paging.

### US-002 | Filter the list by class, day code and leave type
As a school administration user, I want to narrow the enquiry by class number, applied day
code and leave type, so that I can focus on the records I care about.
Acceptance criteria: class number exact-match filter; day code validated against active
SZDAYC entries ('?' lists them, error 03 otherwise); leave type listable via '?'; voided
records never listed; last accepted day/leave-type values remembered on refresh.

### US-003 | Search for a teacher by number
As a school administration user, I want to use the teacher search screen from the enquiry, so
that I can find a teacher without typing the number.
Acceptance criteria: Cmd 02 starts STC501; the returned number replaces the entered one and
restarts the enquiry; Cmd 02 is hidden in embedded mode (flag 'I').

### US-004 | View the detail of a listed leave application
As a school administration user, I want to open the leave-application detail for a listed
relief record, so that I can see the application behind the relief.
Acceptance criteria: 'I' in Sel clears prior selection, refreshes the subfile, and calls
STC732 with user number, application number and application sequence; unmatched applications
still display with blank leave type/date; STC732 internals are outside this module (not
staged).

### US-005 | Be blocked from viewing rows outside your authorised school
As a school administration user, I want rows for schools I am not authorised for to be
visibly protected, so that I cannot open detail I have no right to see.
Acceptance criteria: each row is checked via SGM527 (user number + record school);
unauthorised rows are displayed protected (blue) and cannot be selected.

## 9A. Embedded ERD (Business View)

> **Module:** Teacher Leave Enquiry By Date (STC775CL / STC775)
> **Physical Files:** STCMST, STCRELLA, STCAPL, MENUCTL, MENUPRF, SZDAYC, SAPLVT

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Teacher Master | STCMST | Teacher number | Existence check for the entered teacher; class-teacher lookup for the replacing teacher |
| Teacher Relief Leave | STCRELLA | Teacher number + relief date | Enquiry result set -- the relief leave records listed |
| Leave Application | STCAPL | Application number | Supplies leave type and application date for each relief record |
| Menu Control | MENUCTL | Control record | Menu strip fields (controller, screen help) |
| Menu Profile | MENUPRF | User id | Signed-on user number used for authority checks |
| Day Code Table | SZDAYC | Day code | Valid/active day codes for the applied-day filter and list |
| Leave Type Table | SAPLVT | Leave type | Valid leave types for the leave-type filter list |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ TEACHER_RELIEF_LEAVE : "is relieved on"
    TEACHER_RELIEF_LEAVE }o--|| LEAVE_APPLICATION : "arises from"
    MENU_PROFILE ||--o{ TEACHER_RELIEF_LEAVE : "checks access to"
    DAY_CODE_TABLE ||--o{ TEACHER_RELIEF_LEAVE : "classifies day of"
    LEAVE_TYPE_TABLE ||--o{ LEAVE_APPLICATION : "classifies type of"
    TEACHER_MASTER {
        string TeacherNumber "enquiry key"
        string TeacherName "resolved via name lookup"
    }
    TEACHER_RELIEF_LEAVE {
        string TeacherNumber "key part 1"
        date ReliefDate "key part 2 - range filter"
        string ClassNumber "optional exact-match filter"
        string ClassStatus "voided records hidden"
        string AppliedDay "optional filter"
        string StartStr "class start"
        string EndStr "class end"
        string Room "class room"
        string ReplaceTeacher "replacing teacher number"
        string ReplacedTeacherName "resolved via name lookup"
        date LeaveAppliedDate "upper range bound"
        string LeaveApplicationNumber "link to application"
        string LeaveApplicationSeq "link to application"
        string School "row-level authority check"
    }
    LEAVE_APPLICATION {
        string ApplicationNumber "key"
        string ApplicationSeq "key"
        string LeaveType "optional filter"
        date ApplicationDate "shown on row"
    }
    MENU_PROFILE {
        string UserId "signed-on user"
        string UserNumber "authority check input"
    }
    DAY_CODE_TABLE {
        string DayCode "filter value"
        string Description "shown beside code"
        string ActiveFlag "only active codes accepted"
    }
    LEAVE_TYPE_TABLE {
        string LeaveType "filter value"
    }
```

### 9A.3 Entity Definitions

#### Teacher Master (STCMST)

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric (5) | Primary key; the teacher being enquired on |
| Teacher name | Text | Displayed as "Teacher On Leave"; resolved through the SST508 name lookup |

#### Teacher Relief Leave (STCRELLA)

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric (5) | First key part; SETLL starts at the entered teacher and Date From |
| Relief date | Numeric date | Second key part; drives range order and listing |
| Leave-applied date | Numeric date | Upper bound of the displayed range (amended 14 Apr 2015) |
| Class number | Numeric | Optional exact-match filter |
| Class status | Char | 'V' = voided; voided records are never listed |
| Applied day code | Char | Optional filter; validated against SZDAYC |
| Class start / end strings | Numeric | Class start and end times shown on the row |
| Room | Char | Class room shown on the row |
| Replacing teacher number | Char | Passed to the name lookup for the "Teacher Name" column |
| Leave application number / sequence | Numeric | Link to the leave application for detail |
| School | Numeric | Input to the SGM527 row-level access check |

#### Leave Application (STCAPL)

| Field | Type | Business meaning |
|---|---|---|
| Application number | Numeric | Key; chained from the relief record's application number |
| Application sequence | Numeric | Key; part of the detail call parameters |
| Leave type | Char (2) | Shown on the row; subject to the leave-type filter |
| Application date | Numeric date | Shown as the "Applied Date" column |

#### Menu Control (MENUCTL) / Menu Profile (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| Controller field | Char | Menu strip controller shown at top of screen |
| Screen help fields | Char | Command help lines (SCRN3 control record) |
| User id | Char | Signed-on user; chained to obtain the user number |
| User number | Numeric | Input to SGM527 row-level authority checks |

#### Day Code Table (SZDAYC) and Leave Type Table (SAPLVT)

| Field | Type | Business meaning |
|---|---|---|
| Day code / leave type | Char (6) | Filter values; '?' triggers a list retrieval (TBLF03) |
| Description | Text (35) | Day-code description shown on screen |
| Active flag | Char (1) | 'Y' = active; TBLF04 validation rejects inactive codes |

### 9A.4 Relationship Descriptions

- A **Teacher** has many **Relief Leave** records; the enquiry is always anchored on one
  teacher number (key part 1 of the relief-leave key).
- Each **Relief Leave** record arises from at most one **Leave Application** (application
  number + sequence). The link is optional in practice: if the application cannot be chained,
  the row still displays with blank leave type and application date.
- The **Leave Application** carries a **Leave Type** classified by the SAPLVT table.
- Each **Relief Leave** record is classified by a **Day Code** (SZDAYC) and belongs to a
  **School** used for row-level access checking against the signed-on **Menu Profile** user.

### 9A.5 Key Design Notes

- The relief-leave file is keyed (teacher number, date); the enquiry positions with SETLL on
  the teacher and Date From, then reads forward until the leave-applied date passes Date To.
- All filtering (class, day, leave type) is done in the read loop, not by the file key.
- Authority is enforced per displayed row, not per file open.

## 10. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Teacher number | Must exist in teacher master (STCMST) | 01 Please enter valid teacher number. |
| Class number | Optional; exact-match filter on relief records | -- |
| Applied day | Optional; '?' lists SZDAYC; value must be an active day code | 03 Please eneter a valid day code |
| Date From | Mandatory; valid DDMMYYYY calendar date | 05 / 06 |
| Date To | Mandatory; valid DDMMYYYY calendar date; must be >= Date From | 07 / 08 / 09 |
| Leave type | Optional; '?' lists SAPLVT | -- |

## 11. Business Objects

- Enquiry session (teacher + range + filters) held in program storage.
- Subfile page buffer (10 relief-leave rows with authority flags).
- Error message table (ERR, 9 messages).

## 12. Database Analysis

### 12.1 STCMST (Teacher Master)
Read-only. Chained by teacher number for existence (main screen) and by the replacing
teacher's number on each row (name resolution via SST508).

### 12.2 STCRELLA (Teacher Relief Leave)
Read-only. Keyed by teacher number + date. SETLL at (teacher, Date From); sequential READE
forward; loop ends when the leave-applied date passes Date To. All other filtering happens
in the read loop.

### 12.3 STCAPL (Leave Application)
Read-only. Chained by the relief record's application number to fetch leave type and
application date; a failed chain leaves both blank.

### 12.4 MENUCTL / MENUPRF
Read-only. MENUCTL control record for the menu strip; MENUPRF chained by user id for the
signed-on user number.

### 12.5 SZDAYC / SAPLVT (via TBLF03/TBLF04)
Read-only table services: list retrieval on '?' and validity/active-flag checks.

### 12.6 ERD Diagram
See section 9A.2 (fig4 mermaid source) and the standalone ERD document.

## 13. Data Flow

Signed-on user -> SGM580 -> user number (MENUPRF) -> STC775. Teacher number + range +
filters -> STCRELLA read loop -> per-row STCAPL enrichment + SGM527 authority -> subfile ->
screen. Row 'I' -> (application number, sequence) -> STC732.

## 14. User Interface Analysis

### 14.1 SCRN1 (control record)
Menu strip (program id STC775, controller), date/time header, teacher number (edit code
zero-suppressed), teacher name (output), class # (input), applied day (input, '?' hint,
description output), date From / To (inputs, DDMMYYYY edit), leave type (input, '?' hint).
Subfile control: 11 slots, 10 displayed, roll (Cmd 03) hidden at end of file, error fields
under indicators 21-26.

### 14.2 SCRN2 (subfile detail row)
Columns: Sel (check-constrained), Str (school), Class #, Course Unit (room), Leave Type,
Applied Date, Day, class start/end times, Relieved Date, Teacher Name (replacing teacher).
Hidden: application number/sequence, authority indicator. Unauthorised rows render protected
and blue.

### 14.3 SCRN3 (help record)
"Cmd 01 = Return", "Cmd 02 = Search Teacher#" (hidden in embedded mode), "'I' - Views
Detail", and the 60-character error message field.

## 15. Reports

None. The module is screen enquiry only.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Parameters | Purpose |
|---|---|---|
| SGM580 | 'SCH', user profile, 1, 0, 'STC775', cancel code, ... | Authority (CLP) |
| DATE10 | system date out | Current date with century |
| DAT507 | date in/out, format pair | Date format conversion |
| DAT512 | century flag, dates | Date build |
| DATE06 | dates, format, month/day diff out | Month/day difference |
| SGM525 | date, error flag | DDMMYYYY validity check |
| SST508 | name parts, full name out | Teacher name lookup |
| TBLF03 | table name, value | List first table value (SZDAYC, SAPLVT) |
| TBLF04 | table name, value, description, active flag | Validate table value |
| STC501 | teacher number in/out | Teacher search screen |
| SGM527 | user number, school, status out | Row-level school access check |
| STC732 | user number, application number, sequence | Leave-application detail (not staged) |

### 16.2 Display Files

STC775FM (SCRN1, SCRN2, SCRN3) as described in section 14.

## 17. Error Handling

All validation failures set indicators 21-26 and move the relevant ERR message text (01-09)
into the 60-char ERROR field on SCRN3, then GOTO START (screen re-initialisation). No
database error paths exist (read-only). File-not-found indicators (90/91/99) drive the
teacher and application lookups.

## 18. Security

- CLP: SGM580 'SCH' check with MINLVL 1, PRGNM 'STC775'; exit unless CANCOD = 'OK'.
- Row level: SGM527 per displayed record; unauthorised rows are protected in the display
  file and cannot carry the 'I' selection.
- No write authority is exercised anywhere in the module.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[School admin menu] --> CLP[STC775CL]
    CLP --> AUTH[SGM580 authority check]
    CLP --> PGM[STC775]
    PGM --> D10[DATE10]
    PGM --> D507[DAT507]
    PGM --> D512[DAT512]
    PGM --> D06[DATE06]
    PGM --> SGM525[SGM525 date validity]
    PGM --> TBL03[TBLF03 table list]
    PGM --> TBL04[TBLF04 table validate]
    PGM --> SST508[SST508 name lookup]
    PGM --> STC501[STC501 teacher search]
    PGM --> SGM527[SGM527 row access check]
    PGM --> STC732[STC732 detail - not staged]
```

| Level | Program | Role |
|---|---|---|
| 0 | STC775CL | Controller |
| 1 | STC775 | Main enquiry |
| 2 | SGM580, DATE10, DAT507, DAT512, DATE06, SGM525, TBLF03, TBLF04, SST508, STC501, SGM527, STC732 | Utilities and callees |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[STC775CL] --> RPG[STC775]
    RPG --> DSPF[STC775FM]
    RPG --> F1[(STCMST)]
    RPG --> F2[(STCRELLA)]
    RPG --> F3[(STCAPL)]
    RPG --> F4[(MENUCTL MENUPRF)]
    RPG --> U1[DATE utilities]
    RPG --> U2[TBLF03 TBLF04]
    RPG --> C1[STC501]
    RPG --> C2[SGM527]
    RPG --> C3[STC732]
```

## 21. Logical Architecture

Presentation: SCRN1/2/3. Application: single OPM RPG program with two subroutines
(NEWOPT, LDSFLE). Data: four database files accessed read-only plus table services. Security:
two-layer (program entry + row level). No persistence beyond the interactive job.

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.6 |

## 23. Technical Observations

### 23.1 Code Complexity
The date-range defaulting block (lines 71-144) chains DATE10/DAT507/DAT512/DATE06 with
month-arithmetic (add 88 when month exceeds 12) that is hard to interpret; the default Date
To value is unable to be determined from source code without the date utilities' internals.

### 23.2 Notable Patterns
- Dual-mode entry (CLP vs embedded flag 'I') controlling command availability.
- Per-row authority via SGM527 with display-file protection (indicators 62).
- 14045 amendment switched the range upper-bound test from the relieve date to the
  leave-applied date (commented original line retained at line 380).

### 23.3 Missing Documentation
- STC732 (detail viewer): not staged, no README entry -- behaviour beyond the call interface
  is unable to be determined from source code.
- SST508: staged as a 3-line placeholder stub.
- Physical file definitions (STCMST, STCRELLA, STCAPL) not staged; layouts inferred from
  field usage.

### 23.4 Commented-out / removed code
- Lines 87-92 and 135-144: the original date-range defaulting via DAT507 conversion,
  commented out by the 130515/13055 amendments (change date range to 1/1/yyyy).
- Line 380: original range test `SCRDTE IFGT WTODTE` replaced by `SCLADT IFGT WTODTE`
  (14045 amendment).
- ERR messages 02 ("valid course unit") and 04 ("valid class status") are unreachable in the
  current logic -- remnants of a related screen.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| STCMST | Read (chain) | Available |
| STCRELLA | Read (SETLL/READE) | Available |
| STCAPL | Read (chain) | Available |
| MENUCTL | Read (chain) | Available |
| MENUPRF | Read (chain) | Available |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available |
| DATE10, DAT507, DAT512, DATE06 | Available (CTLSRC) |
| SGM525, SGM527, SST508, STC501 | Available |
| TBLF03, TBLF04 | Available (MMSRC) |
| STC732 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| STC775FM | Available |

### A.4 Printer Files

None.

### A.5 Summary

11 programs called, 5 database files read, 1 display file. One dependency (STC732) is Not
found in staging and is listed under Known Gaps.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| STC775.RPG | 482 | 01_SOURCE_FILE\STC775_Teacher_Leave_Enquiry_By_Date\STC775.RPG |
| STC775CL.CLP | 28 | 01_SOURCE_FILE\STC775_Teacher_Leave_Enquiry_By_Date\STC775CL.CLP |
| STC775FM.DSPF | 147 | 01_SOURCE_FILE\STC775_Teacher_Leave_Enquiry_By_Date\STC775FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build from S401_S450_DOC_BUILD_INSTRUCTIONS.md |

## Appendix D: Program Call Matrix

### STC775CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority check | _SUBPROGRAMS (README L113) |
| STC775 | Start the enquiry program | Own folder |

### STC775.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date | CTLSRC (available) |
| DAT507 | Date format conversion | CTLSRC (available) |
| DAT512 | Date build | CTLSRC (available) |
| DATE06 | Month/day difference | CTLSRC (available) |
| SGM525 | Date validity check | _SUBPROGRAMS\SGM525.rpg |
| SST508 | Teacher name lookup | _SUBPROGRAMS (placeholder stub) |
| TBLF03 / TBLF04 | Table list / validate | MMSRC (available) |
| STC501 | Teacher search | _SUBPROGRAMS\STC501.rpg |
| SGM527 | Row school access check | _SUBPROGRAMS\SGM527.rpg |
| STC732 | Leave-application detail | Not found |