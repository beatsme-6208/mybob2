# STC556 -- Teacher Teaching School/Course Enquiry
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.5 of this document (also STC556-ERD.md) |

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

Teacher Teaching School/Course Enquiry (STC556) lists the deployment records that link a
teacher to a course at a school. A deployment record carries an effective date and an
optional end date; the module filters them into Active or Inactive lists relative to the
current day. The module is read-only. It can be launched from the menu (enquiry mode) or
internally by a maintenance program (caller mode), in which case the operator can mark one
record with X and have the teacher number, course number, school number and effective date
returned to the caller.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged path |
|---|---|---|---|
| STC556.RPG | RPG/400 (OPM) | 550 | 01_SOURCE_FILE/STC556_Teacher_Teaching_School_Course_Enquiry/ |
| STC556CL.CLP | CL | 40 | same folder |
| STC556FM.DSPF | DDS display file | ~210 | same folder |

### 1.2 Scope

In scope: the CLP, the RPG program and its screen, all called programs and files
documented for interface and availability. Out of scope: the internal logic of the called
search programs (TBL009, SGM507, STC501, SST508) beyond their call interface, and the
menu definition (not staged).

## 2. Program Overview

### 2.1 STC556CL -- CL Controller

- Retrieves the signed-on user profile (RTVUSRPRF).
- Calls SGM580 with type 'SCH', minimum level 1, program name 'STC556'; receives the user
  level, school number and special level.
- If the cancel code is not 'OK', ends the job (label ENDALL).
- Declares output variables for teacher number (5 digits), course number (6 digits),
  effective date (8 digits) and a call-mode flag fixed to 'I' (enquiry).
- Calls STC556 with: school number, teacher number (0), course number (0), effective date
  (0), call-mode flag.

### 2.2 STC556 -- Enquiry RPG

Entry parameters: school number (3), teacher number out (5), course number out (6),
effective date out (8), in/out mode flag (1).

Responsibilities:

- Determine the operating mode (enquiry vs caller) from the mode flag.
- Read MENUCTL record 1 (control values) at start-up.
- Obtain the current day (DATE10 + DAT507 into an 8-digit YMD working date).
- Load the default record status from the business table (SZSTSF).
- Pre-fill the search fields from the caller values (course number translated to short
  name via the course master).
- Run the search loop: display the search screen (SCRN3 control panel + SCRN1 control +
  SCRN2 subfile), route command keys, validate, rebuild the subfile page (LDSFLE), and
  process an X selection (caller mode only).

Subroutines: NEWOPT (re-key and re-load the subfile), LDSFLE (load one page), TOGGLE
(switch search layout), SETSRC (set key description and clear inactive fields), KEYS
(list the available search keys -- reachable from Cmd 04).

### 2.3 STC556FM -- Display File

- SCRN2: paging subfile (SFLSIZ 9 / SFLPAG 8) with the select column (indicator 60
  controls its enterability and colour), teacher name, school short name, course name,
  effective date (EDTWRD DD/MM/YY) and end date.
- SCRN1: subfile control panel -- school field (layout 1), teacher number, course short
  name, record status (prompted "Sel all/active/Inactive rec..:"), the two search-key
  description fields, command-key labels (including 04 and 05, whose commands are
  executable in the RPG), roll-key label, and the red error message line.
- SCRN3: control panel used at start-up (key descriptions).
- SCRN4: the "available searches" panel referenced by the KEYS subroutine.

## 3. Functional Specification

### 3.1 STC556CL -- User Authentication and Program Launch

The controller authenticates the school user (BR-001) and, on success, passes its school
number and the zeroed output variables plus the enquiry flag to the RPG program.

### 3.2 STC556 -- Initialisation

1. Mode flag 'I' puts the module in enquiry mode (select column inactive); any other value
   puts it in caller mode (select column active) -- BR-002.
2. MENUCTL record 1 is chained and the file closed.
3. The system date is obtained with century (DATE10) and converted to an 8-digit YMD
   working date (DAT507).
4. The default record status is looked up in the business table partition SZSTSF
   (BR-006).
5. Screen page size is set to 8; the subfile position is zeroed.
6. Caller values are pre-filled: school number and teacher number directly; the course
   number is chained to the course master and, when found, the course short name and
   number are placed in the layout-1 course field (BR-014).
7. Layout 1 is selected and the key description is set (BR-005); the search screen is
   displayed and the first page loaded (NEWOPT).

### 3.3 STC556 -- Search Screen Command Keys

- **Cmd 01 (Return):** ends the module.
- **Cmd 02 (school layout only):** opens the school search (TBL009) seeded with the
  current school field; a found school is written back and triggers a re-search (BR-011).
- **Cmd 03:** opens the course search (SGM507) with the course short name of the active
  layout; a found course is written back and triggers a re-search (BR-012).
- **Cmd 04 (search key fields) / Cmd 05 (toggle key):** executable in the staged source
  (see Section 23.4). Cmd 04 opens the key-description panel (KEYS); Cmd 05 switches
  between the two search layouts (TOGGLE).
- **Cmd 06:** opens the teacher number search (STC501); a found teacher is written into
  the teacher field of the active layout and triggers a re-search (BR-013).

### 3.4 STC556 -- Validation and Re-search

On Enter (no command key), the active layout's fields are validated:

- Layout 1: school number (if non-zero) must exist in the store file; course short name
  (if non-blank) must exist in the course logical.
- Layout 2: teacher number (if non-zero) must exist in the teacher master; course short
  name (if non-blank) must exist in the course logical.
- Record status: the default marker is replaced by the system default; any other
  non-blank value must be a valid value of the SZSTSF partition.

Any failure shows the corresponding error message (Section 17) and redisplay the search
screen. On success, a change-on-screen condition or the roll key re-runs the search:
NEWOPT re-keys the search (layout 1 by School/Course/Teacher, layout 2 by
Teacher/Course) and LDSFLE loads the first page.

### 3.5 STC556 -- Subfile Loading (LDSFLE)

For each record read from the search key view:

1. Layout filters: in layout 1 the record's school and course must equal the entered
   school and course (when supplied); in layout 2 the record's teacher and course must
   equal the entered teacher and course (when supplied).
2. Status filter (BR-007 / BR-008):
   - Active: skip records whose end date is non-zero and on or before the system date.
   - Inactive: skip records whose effective date is on or after the system date, or whose
     end date is zero or after the system date.
3. For each surviving record, the teacher name is derived from the teacher master through
   the name-formatting utility (SST508); the school short name from the store file; the
   course name from the course master; the effective and end dates are converted from
   YMD to DD/MM/YY display form (DAT507).
4. The row is written to the subfile with a blank select position; up to 8 rows per page
   (BR-010).

### 3.6 STC556 -- Selection Processing

After each screen cycle, if the subfile is not empty the subfile records are re-read. If
any record carries X in the select position (caller mode), the module copies that
record's teacher number, course number, school number and effective date to the four
output parameters and ends (BR-003). In enquiry mode the select field is not enterable,
so no selection occurs.

## 4. Logical Application Structure

- Controller (CLP): authentication and parameter hand-off only; no business logic.
- Enquiry program (RPG): a single screen cycle driven by the search control panel and a
  paging subfile; subroutines isolate search re-keying, page loading, layout toggling and
  key description handling.
- The module is read-only; all files are opened for read (IF).
- The only state persisted between cycles is the in-memory search key (two key lists) and
  the subfile cursor.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The controller authenticates the user and launches the enquiry in enquiry mode. The
enquiry obtains the system date, the default record status, pre-fills any caller values,
selects layout 1 and displays the search screen with an empty list. The user enters
search criteria and presses Enter; the module validates the school, course, teacher and
status fields, then re-keys the deployment file and loads the first page of the filtered
list. Command keys open the school, course and teacher search aids, each of which
re-searches when it finds a value; the roll key loads subsequent pages. In caller mode
only, the user can mark a record with X; confirming returns the record's teacher, course,
school and effective date to the calling program and ends the module. Cmd 01 or program
return ends the module at any time.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[CLP: authenticate school user via SGM580] --> B[Initialise: system date, default status, caller values pre-filled]
    B --> C[Display search screen and first page of list]
    C --> D{User action}
    D -->|Cmd 01 Return| Z[End module]
    D -->|Cmd 02| E[School search aid] --> C
    D -->|Cmd 03| F[Course search aid] --> C
    D -->|Cmd 06| G[Teacher number search aid] --> C
    D -->|Roll key| H[Load next page] --> C
    D -->|Enter| I[Validate school, course, teacher, status]
    I -->|Error message| C
    I -->|OK| J[Rebuild list applying Active/Inactive filter] --> C
    J --> K{Record marked with X in caller mode}
    K -->|Yes| L[Return teacher, course, school and effective date to caller] --> Z
    K -->|No| C
```

## 6. Decision Logic

### 6.1 Operating Mode

| In/out flag | Mode | Select column | "X - Select rec" prompt |
|---|---|---|---|
| 'I' | Enquiry (menu launch) | Not enterable (protected) | Hidden |
| other | Caller (maintenance program) | Active | Shown |

### 6.2 Search Key Selection

| Active layout | Search key view | Fields shown/valid |
|---|---|---|
| 1 (initial) | Logical view by School, Course, Teacher | School number, course short name, teacher number |
| 2 | Base key by Teacher, Course | Teacher number, course short name |

Both layouts are reachable: Cmd 04 opens the key-description panel and Cmd 05 switches
between layouts (see 23.4).

### 6.3 Record Inclusion per Status

| Status | Include when | Exclude when |
|---|---|---|
| Active | End date = 0, or end date after system date | End date non-zero and on or before system date |
| Inactive | End date non-zero and on or before system date, and effective date before system date | End date 0 or after system date; effective date on or after system date |
| (other valid value) | No status filter applied | -- |

### 6.4 Selection Outcome

| Select value | Effect |
|---|---|
| X (caller mode) | Return the record's teacher, course, school, effective date; end |
| blank | Row remains on the list |

## 7. State Transitions

The module holds no persisted state. Its runtime state is the active search layout and
the search result cursor:

- Initial state: layout 1, empty list, search screen displayed.
- After a successful search: list loaded at page 1; roll key advances pages.
- After a search aid returns a value: fields updated, search re-run, list at page 1.
- After X selection (caller mode): terminal -- module returns values and ends.
- After Cmd 01: terminal -- module ends with the output parameters zeroed (menu mode).

## 8. Business Rules

(Embedded from STC556-Business-Rules-Wiki.md, section 4.)

- **BR-001: Access requires school-user authorisation at minimum level 1.** Before the
  enquiry screen is shown, the controller retrieves the signed-on user ID and passes it,
  with minimum level 1 and program name STC556, to the school authority check (SGM580). If
  the check does not return an OK cancel code, the module ends without displaying any
  screen.
- **BR-002: Two operating modes -- enquiry and caller.** A flag of 'I' (enquiry, the value
  the menu controller always passes) hides the select column and the "X - Select rec"
  prompt. Any other flag (used by maintenance programs) activates the select column and
  shows the prompt.
- **BR-003: Selection returns the deployment details to the caller.** When a record on the
  list is marked with X (caller mode), the module returns that record's teacher number,
  course number, school number and effective date to the calling program and ends
  immediately.
- **BR-004: Two search key layouts.** Layout 1 searches by School + Course + Teacher
  number. Layout 2 searches by Teacher number + Course. Layout 1 is the initial layout.
- **BR-005: The active search key description is displayed.** The description text of the
  active search layout is displayed in the header area of the list screen.
- **BR-006: Record status defaults from the system setting.** The Active/Inactive/All
  filter defaults to the value configured in the system business table (partition SZSTSF).
- **BR-007: Active records are current deployments.** A deployment record appears in the
  Active list only when it has no end date, or its end date is after the current day.
- **BR-008: Inactive records must be ended deployments.** A deployment record appears in
  the Inactive list only when it has an end date on or before the current day; records
  with no end date are never shown as Inactive, and records whose effective date has not
  yet arrived are excluded.
- **BR-009: The list shows teacher name, school short name, course name and dates.** Each
  list row shows the teacher's full name, the school short name, the course name, the
  effective date and the end date, all dates in day-month-year display format.
- **BR-010: The list pages in blocks of 8 with a 9-row buffer.** Each screen page holds 8
  rows of results; the subfile buffer is 9 rows. The roll key loads the next page without
  re-running the search.
- **BR-011: School search aid (layout 1 only).** Command key 02 opens the school table
  search; a found school is placed in the school field and a new search is started.
- **BR-012: Course search aid.** Command key 03 opens the course search by short name; a
  found course is placed in the course field of the active layout and a new search starts.
- **BR-013: Teacher number search aid.** Command key 06 opens the teacher number search;
  a found teacher is placed in the teacher field of the active layout and a new search
  starts.
- **BR-014: Caller values are pre-filled and translated.** Caller-supplied school, teacher
  and course values are pre-filled; a course number is translated to its short name
  through the course master, left blank if not found.
- **BR-015: Changing any search field re-runs the search.** A search is re-executed when a
  search aid finds a value, or when the roll key is used after a previous search.

## 9. User Stories

(Embedded from STC556-User-Stories.md.)

**US-001 -- Access the enquiry as an authorised school user.** As a school administration
user I want to open the enquiry only after my user authority is checked, so that only
authorised users can see teacher deployment data. Acceptance: an authorised user (school
level 1+ for STC556) sees the search screen; an unauthorised user's job ends before any
screen; the first screen shows the default key description and an empty list.

**US-002 -- Search deployments by school, course and teacher.** As a school
administration user I want to enter a school, a course short name and/or a teacher number
and search, so that I can list the deployments that match. Acceptance: matching records
are listed for every field entered; an invalid school shows error 1; an invalid course
shows error 2; blank/zero fields act as wildcards.

**US-003 -- Search deployments by teacher and course.** As a school administration user I
want to search using the Teacher#/Course layout, so that I can find all schools a teacher
teaches a given course at. Acceptance: matching records are listed; an invalid teacher
number shows error 3; note the layout switch is disabled in the current staged source.

**US-004 -- Filter the list to Active, Inactive or All records.** As a school
administration user I want to choose Active, Inactive or All in the record status field,
so that I can see current, ended, or both sets of deployments. Acceptance: blank/default
uses the business-table default; Active excludes records ended on or before today;
Inactive shows only ended records with a past effective date; an invalid status shows
error 4.

**US-005 -- Use the search aids for school, course and teacher number.** As a school
administration user I want to open the school, course and teacher search aids from the
command keys, so that I can pick valid values without typing them from memory.
Acceptance: Cmd 02 (layout 1), Cmd 03 and Cmd 06 open the respective searches; a found
value is filled in and a new search starts automatically; a failed aid leaves the field
unchanged.

**US-006 -- Page through the list of deployment records.** As a school administration user
I want to page forward through a long result list, so that I can review all matching
deployments. Acceptance: the roll key loads the next page; at most 8 rows per page; each
row shows select position, teacher name, school short name, course name, effective date
and end date (DD/MM/YYYY).

**US-007 -- Select a record so the calling maintenance program receives the details.** As
an operator inside a maintenance program I want to mark one deployment record with X and
confirm, so that my program receives the teacher number, course number, school number and
effective date. Acceptance: in caller mode, X + Enter returns the four values and ends;
in enquiry mode the select column is not enterable and the prompt is hidden; only one
record can be selected per session.

**US-008 -- Receive caller-supplied school, teacher and course pre-filled.** As an
operator inside a maintenance program I want the enquiry to start with my program's
school, teacher and course already in the search fields, so that the list is relevant to
my current work. Acceptance: caller values are pre-filled on first display (course number
translated to short name); a caller course number that does not exist leaves the course
field blank.

## 10. Validation Rules

| Rule | Condition | Error |
|---|---|---|
| V-01 | Layout 1: school number non-zero and not found in the store file | ERR 1 |
| V-02 | Course short name non-blank and not found in the course logical (either layout) | ERR 2 |
| V-03 | Layout 2: teacher number non-zero and not found in the teacher master | ERR 3 |
| V-04 | Record status non-blank (after default substitution) and not a valid SZSTSF value | ERR 4 |

Blank/zero fields are optional and are not validated. The default status marker is
replaced by the system default before V-04 applies.

## 11. Business Objects

- **Deployment search criterion set** -- the in-memory combination of school, course and
  teacher (or teacher and course) plus the record status that defines one search.
- **Deployment list row** -- the display form of a deployment record: teacher name, school
  short name, course name, effective date, end date, select position.
- **Selection result** -- the tuple (teacher number, course number, school number,
  effective date) returned to a caller.

## 12. Database Analysis

### 12.1 STCTSC -- Teacher Deployment Record File

Opened for read; searched via two key views. Key (base): Teacher, Course. Re-keyed
logical view for layout 1: School, Course, Teacher. Fields used: school, course, teacher,
effective date (YMD), end date (YMD, 0 = open). No writes.

### 12.2 STCMST -- Teacher Master File

Opened for read. Chained by teacher number to derive names (with SST508) and to validate
the layout-2 teacher field. No writes.

### 12.3 TBLSTR -- School/Store File

Opened for read. Chained by store number to validate the layout-1 school field and to
supply the short name on the list. No writes.

### 12.4 SGMCCT (+ SGMCCTL1) -- Course Master File

Opened for read. Chained by course number (caller translation, list name) and by course
short name through the logical (validation, list name, key resolution in NEWOPT). No
writes.

### 12.5 TBLFLD / MENUCTL -- Control Files

TBLFLD (logical TBLFLDL1): chained for the SZSTSF default status; TBLF03/TBLF04 perform
default lookup and value validation. MENUCTL: record 1 chained once at start-up for
screen control. No writes to either.

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_DEPLOYMENT_RECORD }o--|| TEACHER_MASTER : "taught by"
    TEACHER_DEPLOYMENT_RECORD }o--|| SCHOOL_STORE : "held at"
    TEACHER_DEPLOYMENT_RECORD }o--|| COURSE_MASTER : "for course"
    BUSINESS_TABLE ||--o{ TEACHER_DEPLOYMENT_RECORD : "filters status of"
    MENU_CONTROL ||--|| TEACHER_DEPLOYMENT_RECORD : "initialises enquiry for"

    TEACHER_DEPLOYMENT_RECORD {
        string SchoolNumber PK
        string CourseNumber PK
        string TeacherNumber PK
        date EffectiveDate PK
        date EndDate
    }
    TEACHER_MASTER {
        string TeacherNumber PK
        string TeacherName
    }
    SCHOOL_STORE {
        string StoreNumber PK
        string StoreShortName
    }
    COURSE_MASTER {
        string CourseNumber PK
        string CourseShortName
    }
    BUSINESS_TABLE {
        string PartitionName PK
        string Value PK
        string Description
    }
    MENU_CONTROL {
        string ControlNumber PK
    }
```

## 13. Data Flow

1. CLP: signed-on user profile in; authority result, school number, user level, special
   level out of SGM580; school number + zeroed outputs + flag 'I' into STC556.
2. STC556: system date (DATE10/DAT507), default status (TBLFLD), caller course number ->
   course short name (SGMCCT) into the search key.
3. Search: key into STCTSC (via logical or base key); surviving records enriched with
   teacher name (STCMST via SST508), school short name (TBLSTR), course name (SGMCCT),
   display dates (DAT507) into the subfile.
4. Selection (caller mode): subfile record out to the four output parameters; CLP receives
   them and ends.

## 14. User Interface Analysis

### 14.1 Search Screen (SCRN1 control panel + SCRN2 subfile)

- Title area: the search key description fields (active layout description shown
  highlighted).
- Search fields (layout-dependent): school number (layout 1), teacher number, course
  short name, record status with prompt "Sel all/active/Inactive rec..:".
- Command key labels: Cmd 02 (school search, layout 1), Cmd 03 (course search), Cmd 04
  (search key fields), Cmd 05 (toggle key), Cmd 06
  (teacher search), roll key to page, "X - Select rec" (visible in caller mode only).
- Subfile: 8 rows; columns for select, teacher name, school short name, course name,
  effective date and end date (EDTWRD DD/MM/YY).
- Error message line (red) for ERR 1-4.

### 14.2 Available Searches Panel (SCRN4)

Referenced by the KEYS subroutine to list the available search layouts; reachable via
Cmd 04 (executable in the staged source).

## 15. Reports

This module produces no printed or spooled reports.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC556CL | School-user authority check | Available (CTLSRC) |
| DATE10 | STC556 | Current date with century | Available (CTLSRC) |
| DAT507 | STC556 | Date format conversion | Available (CTLSRC) |
| TBL009 | STC556 (Cmd 02) | School table search | Available (MMSRC) |
| SGM507 | STC556 (Cmd 03) | Course search by short name | Available |
| STC501 | STC556 (Cmd 06) | Teacher number search | Available |
| SST508 | STC556 (LDSFLE) | Teacher name formatting | Available (SCSRC, staged as placeholder) |
| TBLF03 | STC556 | Business-table default lookup | Available (MMSRC) |
| TBLF04 | STC556 | Business-table value validation | Available (MMSRC) |

### 16.2 Display Files

| File | Formats | Use |
|---|---|---|
| STC556FM | SCRN2 (subfile), SCRN1 (control), SCRN3, SCRN4 | Enquiry screens |

## 17. Error Handling

| Error | Text (as in source) | Handling |
|---|---|---|
| ERR 1 | Please eneter a valid school number. | Shown on the red message line; search screen redisplayed |
| ERR 2 | Please enter valid course short name. | As ERR 1 |
| ERR 3 | Please enter valid teacher number. | As ERR 1 |
| ERR 4 | Please eneter a valid record status or blank. | As ERR 1 |

No file errors or I/O error handling beyond the normal RPG indicator use is present. A
failed authentication in the CLP ends the job silently (no user message from this
module).

## 18. Security

- Authentication: SGM580 school-user check, type 'SCH', minimum level 1, program
  STC556, performed by the CLP before the RPG runs.
- Authorisation: no additional per-record checks; all deployment records visible to any
  authorised user.
- The module is read-only; no data creation, update or deletion.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC556CL]
    MTD[Maintenance program caller] --> CLP2[caller CL]
    CLP --> SGM580[SGM580 authority check]
    CLP --> RPG[STC556]
    CLP2 --> RPG
    RPG --> TBL009[TBL009 school search]
    RPG --> SGM507[SGM507 course search]
    RPG --> STC501[STC501 teacher search]
    RPG --> SST508[SST508 name format]
    RPG --> TBLF03[TBLF03 table default]
    RPG --> TBLF04[TBLF04 table validate]
    RPG --> DATE10[DATE10 current date]
    RPG --> DAT507[DAT507 date convert]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu / maintenance caller | Launch |
| 1 | STC556CL | Authenticate, launch STC556 |
| 2 | STC556 | Enquiry logic |
| 3 | SGM580, TBL009, SGM507, STC501, SST508, TBLF03, TBLF04, DATE10, DAT507 | Utilities and search aids |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    subgraph Module
        CLP[STC556CL]
        RPG[STC556]
        FM[STC556FM]
    end
    CLP --> RPG
    RPG --- FM
    subgraph Utilities
        SGM580[SGM580]
        DATE10[DATE10]
        DAT507[DAT507]
        TBLF03[TBLF03]
        TBLF04[TBLF04]
    end
    subgraph SearchAids
        TBL009[TBL009]
        SGM507[SGM507]
        STC501[STC501]
        SST508[SST508]
    end
    subgraph Files
        STCTSC[STCTSC]
        STCMST[STCMST]
        TBLSTR[TBLSTR]
        SGMCCT[SGMCCT]
        TBLFLD[TBLFLD]
        MENUCTL[MENUCTL]
    end
    CLP --> SGM580
    RPG --> DATE10
    RPG --> DAT507
    RPG --> TBLF03
    RPG --> TBLF04
    RPG --> TBL009
    RPG --> SGM507
    RPG --> STC501
    RPG --> SST508
    RPG --> STCTSC
    RPG --> STCMST
    RPG --> TBLSTR
    RPG --> SGMCCT
    RPG --> TBLFLD
    RPG --> MENUCTL
```

## 21. Logical Architecture

Classic OPM three-tier screen application: a CL controller for authentication and
parameter marshalling, an RPG program bound to a DDS display file for the interactive
cycle, and shared utility programs for tables, dates and search aids. All data access is
direct chained/keyed reads against disk files. There is no intermediate cache layer; the
in-memory search key and subfile cursor are the only transient state. The module fits the
standard Yamaha enquiry pattern used across the STC/SGM family (auth CLP + subfile
enquiry + search-aid command keys).

## 22. Diagram Index

| Figure | Title | Sections | File |
|---|---|---|---|
| 1 | Process Flow | 5.2 (also BR wiki section 5) | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency | 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | 12.6 (also STC556-ERD.md) | diagrams/fig4_erd.jpg |

All figures are supplied as mermaid blocks in this document; the .jpg renderings are to
be created separately.

## 23. Technical Observations

### 23.1 Code Complexity

- Single screen cycle with four command-key search aids, two key layouts, and a status
  filter; overall complexity is moderate and typical of the family.
- The LDSFLE subroutine performs four chained lookups per surviving record (teacher,
  store, course, two date conversions); performance depends on result-set size.

### 23.2 Notable Patterns

- Dual-purpose program: enquiry and caller (parameter-return) mode selected by a one-char
  flag -- the same pattern as STC566/STC571 in this batch.
- Status filtering computed from interval dates (effective/end) rather than a stored
  status column.
- Search aids write back into the search key and force a re-search (SETON of the
  change-on-screen indicator).

### 23.3 Missing Documentation

- The menu definition that launches the module is not staged.
- The logical file DDS for STCTSCL1/STCTSC1 and SGMCCTL1 is not staged; key composition is
  inferred from the RPG key lists.
- MENUCTL record 1 field meanings beyond screen control: Unable to determine from source
  code.

### 23.4 Staged Source Marker Interpretation (corrected)

- In this family of staged sources the specification letter sits in column 6 and a `*`
  immediately after it marks a comment line; `-`/`|`/digit characters in columns 1-5 are
  sequence-area markers on executable lines. An earlier revision of this document misread
  the `-` markers as comment markers.
- Corrected: Cmd 04 (search key fields, EXSR KEYS + GOTO START), Cmd 05 (toggle search
  key, including the command DO..ENDDO wrapper and the layout-1/layout-2 field-swap
  statements), the TOGGLE wrap check and layout-indicator activation loop, and the KEYS
  key-selection loop are all executable. No commented-out command code exists in this
  module; all command, roll and selection code is executable.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| STCTSC | Deployment records (searched) | Available |
| STCTSCL1 / STCTSC1 | Logical key views (not staged as DDS) | Not found (logical DDS) |
| STCMST | Teacher master | Available |
| TBLSTR | School/store | Available |
| SGMCCT | Course master | Available |
| SGMCCTL1 | Course logical (short-name key) | Not found (logical DDS) |
| TBLFLD | Business table | Available |
| TBLFLDL1 | Business table logical | Not found (logical DDS) |
| MENUCTL | Menu control | Available (CTLSRC) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School-user authority check | Available (CTLSRC) |
| DATE10 | Current date with century | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| TBL009 | School table search | Available (MMSRC) |
| SGM507 | Course search | Available |
| STC501 | Teacher number search | Available |
| SST508 | Name formatting | Available (SCSRC, staged as placeholder) |
| TBLF03 | Table default lookup | Available (MMSRC) |
| TBLF04 | Table value validation | Available (MMSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC556FM | Available (staged with this module) |

### A.4 Printer Files

None.

### A.5 Summary

All programs required by the CLP and the RPG are available in staging, except the logical
file DDS definitions (staged source mirrors the physical files). No missing programs block
this module.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| STC556.RPG | 550 | 01_SOURCE_FILE/STC556_Teacher_Teaching_School_Course_Enquiry/STC556.RPG |
| STC556CL.CLP | 40 | 01_SOURCE_FILE/STC556_Teacher_Teaching_School_Course_Enquiry/STC556CL.CLP |
| STC556FM.DSPF | ~210 | 01_SOURCE_FILE/STC556_Teacher_Teaching_School_Course_Enquiry/STC556FM.DSPF |

Full text is in the staged source folder; no source text is reproduced in this document.

## Appendix C: Prompt Version History

| Version | Date | Prompt standard |
|---|---|---|
| 1.0 | Earlier batch | Business View v1 (physical file names in ERD) |
| 2.0 | December 2026 | Business View v2 -- menu-name titles, UPPER_SNAKE business-term ERD entities, ASCII only |

## Appendix D: Program Call Matrix

### D.1 STC556CL (2 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | Authority check (SCH, level 1, STC556) | 01_SOURCE_FILE/_SUBPROGRAMS/ (CTLSRC) |
| STC556 | Launch the enquiry | this module folder |

### D.2 STC556 (9 external calls)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with century | _SUBPROGRAMS (CTLSRC) |
| DAT507 | YMD/DMY conversions | _SUBPROGRAMS (CTLSRC) |
| TBL009 | School search aid (Cmd 02) | _SUBPROGRAMS (MMSRC, placeholder) |
| SGM507 | Course search aid (Cmd 03) | _SUBPROGRAMS |
| STC501 | Teacher search aid (Cmd 06) | _SUBPROGRAMS |
| SST508 | Teacher name formatting | _SUBPROGRAMS (SCSRC, placeholder) |
| TBLF03 | Status default lookup | _SUBPROGRAMS (MMSRC) |
| TBLF04 | Status value validation | _SUBPROGRAMS (MMSRC) |
| (internal) MENUCTL/STCTSC/STCMST/TBLSTR/SGMCCT/TBLFLD | Chained reads | _SUBPROGRAMS (PFs) |

### D.3 Summary Statistics

- Total external program calls from the CLP: 2.
- Total external program calls from the RPG: 9 (DATE10, DAT507, TBL009, SGM507, STC501,
  SST508, TBLF03, TBLF04) plus 6 file opens.
- Files opened: 7 (STC556FM display, MENUCTL, STCTSC + logical, STCMST, TBLSTR, TBLFLD
  logical, SGMCCT + logical).
- Writes to any file: 0.
