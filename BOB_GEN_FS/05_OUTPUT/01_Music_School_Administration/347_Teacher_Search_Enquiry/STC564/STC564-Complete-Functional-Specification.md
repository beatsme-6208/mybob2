# STC564 -- Teacher Search Enquiry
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.6 of this document (also STC564-ERD.md) |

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

Teacher Search Enquiry (STC564) searches the teacher master and lists matching teachers
with teacher number, full name, school short name, course base short name and company
base, together with a total match count. Teachers can be searched by name, by
company/school/course base, by course base, or by teacher number, and filtered to
Active or Inactive via the teacher's quit date. The module is read-only. The selection
code that could advance a teacher to the teacher detail program (STC565) is executable
in the staged source, but the X-select field is defined Bypass (not enterable) in the
current screen definition, so the path cannot be keyed. The school-base authority
restriction is active: the default-school lookup and the per-teacher SGM527 check are
executable (see 23.4 for the corrected marker interpretation).

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged path |
|---|---|---|---|
| STC564.RPG | RPG/400 (OPM) | 552 | 01_SOURCE_FILE/STC564_Teacher_Search_Enquiry/ |
| STC564CL.CLP | CL | 29 | same folder |
| STC564FM.DSPF | DDS display file | 222 | same folder |

### 1.2 Scope

In scope: the CLP, the RPG program and its screen, all called programs and files
documented for interface and availability. Out of scope: the internal logic of TBL009,
SGM539, SGM527 and STC565 beyond their call interfaces, and the menu definition (not
staged).

## 2. Program Overview

### 2.1 STC564CL -- CL Controller

- Retrieves the signed-on user profile (RTVUSRPRF).
- Calls SGM580 with type 'SCH', minimum level 1, program name 'STC564'; receives the
  user number, user level, school number and special level.
- If the cancel code is not 'OK', ends the job.
- Calls STC564 with the user's number (the only parameter).

### 2.2 STC564 -- Enquiry RPG

Entry parameter: user number (from the CLP).

Responsibilities:

- Read the global control for the default company base.
- Read MENUCTL record 1 (control values) at start-up.
- Obtain the current day (DATE10 + DAT507 into an 8-digit YMD working date).
- Set up the user's default-school lookup key (user number + default flag) and open the
  user school authorisation file; the executable chain reads the default school from
  SCHUALL1 (see 23.4).
- Load the default record status from the business table (SZSTSF).
- Select layout 1 (teacher name) via the toggle routine and run the search loop:
  display the search screen, route command keys, validate, rebuild the list (NEWOPT /
  LDSFLE).

Subroutines: NEWOPT (re-key and load the list), LDSFLE (load list rows), TOGGLE
(switch search layout), SETSRC (set key description and clear inactive fields), KEYS
(list the available search keys -- reachable from Cmd 04).

### 2.3 STC564FM -- Display File

- SCRN2: paging subfile (SFLSIZ 11 / SFLPAG 10) with an underlined select column and the
  teacher number, teacher name, school short name, course base short name and company
  base.
- SCRN1: subfile control panel -- the name fields (layout 1), company/school/course base
  fields (layout 2), course base field (layout 3), teacher number (layout 4), the status
  field prompted "Sel Rec base on Teacher Quit Date:", the four search-key description
  fields, the match count, command-key labels, and the message line. The 2021 change
  also left a commented-out header line on this panel (former "Sel Teacher#/Name"
  variant text).
- SCRN3: control panel used at start-up.
- SCRN4: the "available searches" panel referenced by the KEYS subroutine (''X'' to
  Select prompt).

## 3. Functional Specification

### 3.1 STC564CL -- User Authentication and Program Launch

The controller authenticates the school user (BR-001) and passes the returned user
number to the RPG program.

### 3.2 STC564 -- Initialisation

1. The company base working value is set from the global control file.
2. MENUCTL record 1 is chained and the file closed.
3. The system date is obtained with century (DATE10) and converted to an 8-digit YMD
   working date (DAT507).
4. The user school authorisation key (user number + default flag 'Y') is built, the file
   opened, the default-school working value zeroed and the executable chain reads the
   default school from SCHUALL1 (23.4).
5. Screen page size is set to 10; the default record status is loaded from the
   business table (BR-006); the status-default indicator is turned off.
6. Layout 1 is selected (TOGGLE + SETSRC); the search screen is displayed and the first
   page loaded (NEWOPT).

### 3.3 STC564 -- Search Screen Command Keys

- **Cmd 01 (Return):** ends the module.
- **Cmd 02:** opens the school table search (TBL009); the returned school number is
  placed in the school base field and the screen redisplayed (BR-011).
- **Cmd 03:** opens the course base search (SGM539); the found course base is placed in
  the course base field of the active layout and a new search is started (BR-011).
- **Cmd 04 (search key fields) / Cmd 05 (toggle key):** executable in the staged source
  (23.4). Cmd 04 opens the key-description panel (KEYS); Cmd 05 switches between the four
  layouts (TOGGLE).

### 3.4 STC564 -- Validation

On Enter (no command key), the entered fields are validated in order:

1. Company base (if non-zero) must exist in the company/school/course key view of the
   teacher master; otherwise, if a school or course base was entered without a company
   base, the combination error is raised.
2. School base (if non-zero) must exist in the store file; otherwise, if a course base
   was entered without a school base, that combination error is raised.
3. Course base (layouts 2 or 3, if non-zero) must exist in the course base file.
4. Record status: the default marker is replaced by the system default (TBLF03); any
   other non-blank value must be valid in the SZSTSF partition (TBLF04).

Any failure shows the corresponding error message and redisplay the search screen.

### 3.5 STC564 -- List Loading (NEWOPT / LDSFLE)

NEWOPT re-keys the teacher master for the active layout (name view, company/school/
course view, course base view, or base key by teacher number) and calls LDSFLE.

LDSFLE reads the key view sequentially:

1. School-base authority check (active): for users whose default school is not 150, the
   teacher's deployment schools are checked via SGM527 over the teacher's active
   deployments; teachers with no active deployment or any unauthorised school are
   skipped (BR-010).
2. Status filter: Active skips teachers with a quit date that is non-zero and on or
   before today; Inactive skips teachers with no quit date or a quit date after today
   (BR-006).
3. Layout-2 base filters: skip rows whose company, school or course base differs from
   the entered values (when supplied).
4. Row build: teacher number; full name from the three name parts; school short name
   from the store file; course base short name from the course base file; company base;
   match counter incremented; row written to the subfile (BR-007).

The row loop in the current source has no page-limit check: all matching rows wrap the
11-row buffer on the first load. The roll-key block is executable but adds nothing after
the first load; the match counter reflects the total number of matching rows (23.4).

### 3.6 STC564 -- Selection (executable, but not keyable)

The subfile read-back loop that processes an X selection (calling the teacher detail
program STC565 with the teacher number and the user number) and clears any other
selection mark is executable in the staged source (the 290108 change removed only the
auto-advance to the next screen). However, the X-select field is defined Bypass (not
enterable) in the current screen definition, so the mark cannot be keyed and the module
behaves as a browse-only list through the screen attribute (23.4, 23.5).

## 4. Logical Application Structure

- Controller (CLP): authentication and user-number hand-off only.
- Enquiry program (RPG): a single screen cycle driven by the search control panel and a
  subfile; subroutines isolate search re-keying, list loading, layout toggling and key
  description handling.
- The module is read-only; all files are opened for read.
- Transient state: the active layout indicator, the search key list, the subfile cursor
  and the match counter.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The controller authenticates the user and launches the enquiry with the user number.
The enquiry loads the default company, the system date and the default status, selects
the teacher-name layout and displays the search screen with the list. The user enters
search criteria and presses Enter; the module validates the company, school, course base
and status fields (including the required combinations), re-keys the teacher master for
the active layout, and loads the list applying the school-base authority check and the
status and base filters. Command keys
open the school and course base search aids, each of which fills its field (the course
base aid re-searches immediately). Cmd 01 ends the module. The key-switching (Cmd
04/05) and change-on-screen paths are executable; the X-selection code is executable but
cannot be keyed because the select field is defined Bypass, and the roll-up adds nothing
after the single full load.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[CLP: authenticate school user via SGM580, pass user number] --> B[Initialise: company from global control, system date, default status, layout 1]
    B --> C[Display search screen and first page of list]
    C --> D{User action}
    D -->|Cmd 01 Return| Z[End module]
    D -->|Cmd 02| E[School search aid] --> C
    D -->|Cmd 03| F[Course base search aid, new search] --> C
    D -->|Enter| I[Validate company, school, course base, status]
    I -->|Error message| C
    I -->|OK| J[Search teacher master by active layout key]
    J --> K[Filter rows by Active/Inactive quit date and by entered base fields]
    K --> L[Show rows with teacher, name, school short, course base, company and match count] --> C
```

## 6. Decision Logic

### 6.1 Search Key Selection

| Layout | Key view searched | Fields |
|---|---|---|
| 1 (initial) | Teacher name (surname, middle, other) | Name fields |
| 2 | Company / School / Course base | Company base, school base, course base |
| 3 | Course base | Course base |
| 4 | Teacher number (base key) | Teacher number |

All four layouts are reachable: Cmd 04 opens the key-description panel and Cmd 05
switches between layouts (see 23.4).

### 6.2 Field Combination Rules

| Entered | Required | Error |
|---|---|---|
| Course base without school base | School base | ERR 4 |
| School base or course base without company base | Company base | ERR 6 |
| Company base | Must exist in teacher master company view | ERR 5 |
| School base | Must exist in store file | ERR 2 |
| Course base | Must exist in course base file | ERR 3 |

### 6.3 Record Inclusion per Status

| Status | Include when | Exclude when |
|---|---|---|
| Active | Quit date = 0, or quit date after system date | Quit date non-zero and on or before system date |
| Inactive | Quit date non-zero and on or before system date | Quit date 0 or after system date |

### 6.4 Layout-2 Base Filters

Each row is skipped when any of the entered company, school or course base values
differs from the row's corresponding base (only checked in layout 2).

## 7. State Transitions

- Initial state: layout 1, company base defaulted from the global control, empty list,
  search screen displayed.
- After a successful search: list loaded; match counter shows the total.
- After a search aid returns a value: field updated (school aid redisplay only; course
  base aid re-searches).
- After Cmd 01: terminal -- module ends.
- No persisted state; the module ends without writing anything.

## 8. Business Rules

(Embedded from STC564-Business-Rules-Wiki.md, section 4.)

- **BR-001: Access requires school-user authorisation at minimum level 1.** The
  controller authenticates through SGM580 (SCH, level 1, program STC564); on failure the
  job ends before any screen.
- **BR-002: Four search keys for the teacher master.** Teacher name; company/school/
  course base; course base; teacher number. Layout 1 (name) is initial.
- **BR-003: Company base defaults from the global control.** The company base field
  defaults to, and in layout 2 is pre-filled with, the company from the global control
  file.
- **BR-004: School and course base require a company base.** School or course base
  without company base is rejected; course base without school base is rejected.
- **BR-005: Entered reference numbers must exist.** School base, company base and
  course base are validated against their files.
- **BR-006: Active/Inactive status is derived from the quit date.** Active: no quit
  date or quit date after today. Inactive: quit date on or before today. Default status
  from the business table (SZSTSF).
- **BR-007: The list shows identity and base details plus a match count.** Teacher
  number, full name, school short name, course base short name, company base; total
  match counter displayed.
- **BR-008: Sensitive personal attributes were removed from the screen.** Gender, race,
  marital status and occupancy were removed in 2021 per the program change history.
- **BR-009: Teacher-detail selection exists in code but cannot be keyed.** The
  X-selection advance to STC565 is executable code (the 2008 change removed only the
  auto-advance), but the X-select field is defined Bypass, so the mark cannot be keyed
  and the module behaves as browse-only through the screen attribute.
- **BR-010: School-base authority check (active).**
  Users whose default school is not 150 are restricted to teachers based
  at schools they are authorised for (SGM527 over the teacher's active deployments);
  the default-school lookup and the check are executable, and teachers with no active
  deployment or any unauthorised school are skipped.
- **BR-011: School and course base search aids.** Cmd 02 opens the school search (value
  filled into the school field, redisplay); Cmd 03 opens the course base search (value
  filled, new search).
- **BR-012: The list shows 10 rows; the full result set wraps the buffer.** 10 rows per
  page, 11-row buffer; the page-load routine has no page limit and the counter shows the
  total matches; the executable roll-up block adds nothing after the first load.

## 9. User Stories

(Embedded from STC564-User-Stories.md.)

**US-001 -- Access the enquiry as an authorised school user.** As a school
administration user I want to open the enquiry only after my user authority is checked,
so that only authorised users can see teacher master data. Acceptance: authorised user
(level 1+ for STC564) sees the "Search For Teacher Number" screen; unauthorised user's
job ends before any screen; the status field defaults from the business table.

**US-002 -- Search teachers by name.** As a school administration user I want to enter
a teacher's surname, middle name and/or other name and search, so that I can find a
teacher when I only remember the name. Acceptance: matching teachers are listed for the
name parts entered; blank parts do not restrict; the list shows number, full name,
school short, course base short, company base and the match count.

**US-003 -- Search teachers by company, school and course base.** As a school
administration user I want to search by company base, school base and course base, so
that I can list the teachers based at a particular school or course base. Acceptance:
all three bases must match; school/course base without company base shows error 6;
course base without school base shows error 4; the company base is pre-filled from the
global control in this layout.

**US-004 -- Search teachers by course base.** As a school administration user I want to
search by course base alone, so that I can list all teachers assigned to a course base.
Acceptance: a valid course base lists its teachers; an invalid one shows error 3.

**US-005 -- Search teachers by teacher number.** As a school administration user I want
to search by teacher number, so that I can go directly to a specific teacher's record.
Acceptance: an entered teacher number lists that teacher; a non-existent number yields
an empty list.

**US-006 -- Filter the list to Active or Inactive teachers.** As a school
administration user I want to choose Active or Inactive in the status field, so that I
can see serving teachers or teachers who have quit. Acceptance: Active excludes
teachers with a quit date on or before today; Inactive shows only such teachers; an
invalid status shows error 1.

**US-007 -- Review list rows and the match count.** As a school administration user I
want to see the key identity and base details of each matching teacher plus the total
match count, so that I can identify the right teacher without opening records one by
one. Acceptance: each row shows select, teacher number, full name, school short name,
course base short name, company base; the counter shows the total matches; no gender,
race, marital status or occupancy is displayed.

**US-008 -- Use the school and course base search aids.** As a school administration
user I want to open the school and course base search aids from the command keys, so
that I can pick valid base values without typing them from memory. Acceptance: Cmd 02
fills the school field and redisplay s the screen; Cmd 03 fills the course base field
and re-searches; a failed aid leaves the field unchanged.

## 10. Validation Rules

| Rule | Condition | Error |
|---|---|---|
| V-01 | Status non-blank (after default substitution) and not a valid SZSTSF value | ERR 1 |
| V-02 | School base non-zero and not found in the store file | ERR 2 |
| V-03 | Course base non-zero (layouts 2/3) and not found in the course base file | ERR 3 |
| V-04 | Course base entered without a school base | ERR 4 |
| V-05 | Company base non-zero and not found in the teacher master company view | ERR 5 |
| V-06 | School or course base entered without a company base | ERR 6 |

Blank/zero fields are optional except for the V-04/V-06 combinations. The status default
marker is replaced before V-01 applies.

## 11. Business Objects

- **Teacher search criterion set** -- the in-memory combination of name parts, company /
  school / course base, or teacher number, plus the status filter.
- **Teacher list row** -- the display form of a teacher master record: number, full
  name, school short name, course base short name, company base, select position.
- **Match counter** -- the running total of rows written to the list for the current
  search.

## 12. Database Analysis

### 12.1 STCMST (+ STCMSTL5/L6/L7) -- Teacher Master File

Opened for read; searched via four key views (name; company/school/course base; course
base; base key by teacher number). Fields used: teacher number, name parts, company /
school / course base, quit date. No writes.

### 12.2 GLCNTL -- Global Control File

Opened for read; the first record read at start-up supplies the default company base. No
writes.

### 12.3 TBLSTR -- School/Store File

Opened for read. Chained by store number to validate the school base field and to
supply the short name on the list. No writes.

### 12.4 SGMBSE -- Course Base File

Opened for read. Chained by base number (with sub-base, category and sub-category
zeroed) to validate the course base field and to supply the short name on the list. No
writes.

### 12.5 TBLFLD / MENUCTL / SCHUALL1 / STCTSCL2 -- Control and Restriction Files

TBLFLD (logical TBLFLDL1): SZSTSF default status and value validation via
TBLF03/TBLF04. MENUCTL: record 1 chained once at start-up. SCHUALL1 (logical on
SCHUALL): opened for the default-school chain, which is executable and populates the
default-school working value. STCTSCL2 (logical on STCTSC): read by the active
authority block. No writes to any of
them.

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MASTER }o--|| SCHOOL_STORE : "based at"
    TEACHER_MASTER }o--|| COURSE_BASE : "assigned to course base"
    TEACHER_MASTER }o--|| COMPANY : "belongs to company"
    TEACHER_DEPLOYMENT_RECORD }o--|| TEACHER_MASTER : "records teaching of"
    USER_SCHOOL_AUTHORISATION ||--o{ TEACHER_MASTER : "restricts visibility of"
    BUSINESS_TABLE ||--o{ TEACHER_MASTER : "filters status of"
    MENU_CONTROL ||--|| TEACHER_MASTER : "initialises enquiry for"
    GLOBAL_CONTROL ||--|| COMPANY : "holds company of"

    TEACHER_MASTER {
        string TeacherNumber PK
        string Surname
        string MiddleName
        string OtherName
        string CompanyBase
        string SchoolBase
        string CourseBase
        date QuitDate
    }
    COMPANY {
        string CompanyNumber PK
    }
    SCHOOL_STORE {
        string StoreNumber PK
        string StoreShortName
    }
    COURSE_BASE {
        string BaseNumber PK
        string BaseShortName
    }
    TEACHER_DEPLOYMENT_RECORD {
        string SchoolNumber PK
        string CourseNumber PK
        string TeacherNumber PK
        date EffectiveDate PK
        date EndDate
    }
    USER_SCHOOL_AUTHORISATION {
        string UserNumber PK
        char DefaultSchoolFlag PK
        string StoreNumber PK
    }
    BUSINESS_TABLE {
        string PartitionName PK
        string Value PK
        string Description
    }
    MENU_CONTROL {
        string ControlNumber PK
    }
    GLOBAL_CONTROL {
        string CompanyNumber
    }
```

## 13. Data Flow

1. CLP: signed-on user profile in; SGM580 returns user number, school number, levels;
   user number into STC564.
2. STC564 initialisation: company base from GLCNTL; system date from DATE10/DAT507;
   default status from TBLFLD; default school from SCHUALL1 (executable chain keyed by
   user number + default flag).
3. Search: key view of STCMST per active layout; rows filtered by status (quit date)
   and layout-2 base equality; each row enriched with school short name (TBLSTR) and
   course base short name (SGMBSE); match counter incremented.
4. Aids: TBL009 returns a school number into the school field; SGM539 returns a course
   base into the course base field and triggers a re-search.
5. Selection (executable, not keyable): subfile X mark -> STC565 (teacher number, user
   number); the X-select field is Bypass, so the path cannot be triggered by keying.

## 14. User Interface Analysis

### 14.1 Search Screen (SCRN1 control panel + SCRN2 subfile)

- Title: "Search For Teacher Number".
- Search fields (layout-dependent): surname / middle / other name (layout 1); company
  base, school base, course base (layout 2); course base (layout 3); teacher number
  (layout 4).
- Status field prompted "Sel Rec base on Teacher Quit Date:" (Active/Inactive/All per
  the business table).
- Four search-key description fields (active layout description shown highlighted).
- Match count display.
- Command key labels: Cmd 02 (school search), Cmd 03 (course base search), Cmd 04 and
  Cmd 05 (key management -- executable in the RPG), roll key; "'X' = Select" prompt on the
  subfile (the select field is defined Bypass, so the selection code cannot be keyed).
- Message line for ERR 1-6.

### 14.2 Available Searches Panel (SCRN4)

Referenced by the KEYS subroutine to list the four available search layouts (''X'' to
Select); reachable via Cmd 04 (executable in the staged source).

## 15. Reports

This module produces no printed or spooled reports.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC564CL | School-user authority check | Available (CTLSRC) |
| DATE10 | STC564 | Current date with century | Available (CTLSRC) |
| DAT507 | STC564 | Date format conversion | Available (CTLSRC) |
| TBL009 | STC564 (Cmd 02) | School table search | Available (MMSRC) |
| SGM539 | STC564 (Cmd 03) | Course base search | Available |
| TBLF03 | STC564 | Business-table default lookup | Available (MMSRC) |
| TBLF04 | STC564 | Business-table value validation | Available (MMSRC) |
| SGM527 | STC564 (active; per-teacher authority check) | School-base authority check | Available |
| STC565 | STC564 (executable code; X-select field is Bypass, so not keyable) | Teacher detail program | Not found |

### 16.2 Display Files

| File | Formats | Use |
|---|---|---|
| STC564FM | SCRN2 (subfile), SCRN1 (control), SCRN3, SCRN4 | Enquiry screens |

## 17. Error Handling

| Error | Text (as in source) | Handling |
|---|---|---|
| ERR 1 | Please enter valid status code. | Message line; search screen redisplayed |
| ERR 2 | Please enter valid school number. | As ERR 1 |
| ERR 3 | Please enter valid course base. | As ERR 1 |
| ERR 4 | Please enter school if course base is entered. | As ERR 1 |
| ERR 5 | Please enter valid teacher company base. | As ERR 1 |
| ERR 6 | Pls enter valid co base if sch/crse base is entered. | As ERR 1 |

A failed authentication in the CLP ends the job silently. No I/O error handling beyond
normal RPG indicator use is present.

## 18. Security

- Authentication: SGM580 school-user check (SCH, level 1, program STC564) in the CLP.
- School-base authorisation: active per BR-010; the default-school lookup (SCHUALL1) and
  the per-teacher SGM527 check are executable, so users other than default school 150 are
  restricted to schools they are authorised for.
- The module is read-only; no data creation, update or deletion.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC564CL]
    CLP --> SGM580[SGM580 authority check]
    CLP --> RPG[STC564]
    RPG --> TBL009[TBL009 school search]
    RPG --> SGM539[SGM539 course base search]
    RPG --> TBLF03[TBLF03 table default]
    RPG --> TBLF04[TBLF04 table validate]
    RPG --> DATE10[DATE10 current date]
    RPG --> DAT507[DAT507 date convert]
    RPG -->|per teacher| SGM527[SGM527 school authority]
    RPG -.->|X select, Bypass field| STC565[STC565 teacher detail]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu | Launch |
| 1 | STC564CL | Authenticate, launch STC564 |
| 2 | STC564 | Enquiry logic |
| 3 | SGM580, TBL009, SGM539, TBLF03, TBLF04, DATE10, DAT507, SGM527 (active); STC565 (code executable, X-select Bypass) | Utilities, aids, detail |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    subgraph Module
        CLP[STC564CL]
        RPG[STC564]
        FM[STC564FM]
    end
    CLP --> RPG
    RPG --- FM
    subgraph Utilities
        SGM580[SGM580]
        DATE10[DATE10]
        DAT507[DAT507]
        TBLF03[TBLF03]
        TBLF04[TBLF04]
        SGM527[SGM527 authority]
        STC565[STC565 detail]
    end
    subgraph SearchAids
        TBL009[TBL009]
        SGM539[SGM539]
    end
    subgraph Files
        STCMST[STCMST]
        GLCNTL[GLCNTL]
        TBLSTR[TBLSTR]
        SGMBSE[SGMBSE]
        TBLFLD[TBLFLD]
        MENUCTL[MENUCTL]
        SCHUALL1[SCHUALL1]
        STCTSCL2[STCTSCL2 deployment]
    end
    CLP --> SGM580
    RPG --> DATE10
    RPG --> DAT507
    RPG --> TBLF03
    RPG --> TBLF04
    RPG --> SGM527
    RPG --> STC565
    RPG --> TBL009
    RPG --> SGM539
    RPG --> STCMST
    RPG --> GLCNTL
    RPG --> TBLSTR
    RPG --> SGMBSE
    RPG --> TBLFLD
    RPG --> MENUCTL
    RPG --> SCHUALL1
    RPG --> STCTSCL2
```

## 21. Logical Architecture

Standard OPM screen application: a CL controller for authentication and user-number
hand-off, an RPG program bound to a DDS display file for the interactive cycle, and
shared utilities for tables, dates and search aids. All data access is direct chained/
keyed reads plus one sequential read per searched teacher for the school-base authority
check. All command, selection and authority blocks are executable in the staged source
(see 23.4); the only screen-level restriction is the Bypass attribute on the
X-select field.

## 22. Diagram Index

| Figure | Title | Sections | File |
|---|---|---|---|
| 1 | Process Flow | 5.2 (also BR wiki section 5) | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency | 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | 12.6 (also STC564-ERD.md) | diagrams/fig4_erd.jpg |

All figures are supplied as mermaid blocks in this document; the .jpg renderings are to
be created separately.

## 23. Technical Observations

### 23.1 Code Complexity

- Moderate: four key layouts, six validation rules, and a status filter, plus an
  active per-teacher authority check (deployment sequential read + SGM527 per row).
- The row loop performs up to two chained lookups per row (store, course base); the
  authority block adds a sequential read of the deployment
  file plus an SGM527 call per row.

### 23.2 Notable Patterns

- Change history in the header is informative: 290108 removed the auto-advance after
  selection; 170621 removed gender/race/marital/occupancy from the screen on a 2021
  request; 281024 introduced the school-base authorisation restriction; 071124 (code
  date-stamped 07114) added the default-school-150 exemption.
- Status derived from an interval-style quit date rather than a stored status column.
- The match counter (WCOUNT) is maintained in the row loop, not via the subfile
  position.

### 23.3 Missing Documentation

- The menu definition that launches the module is not staged.
- Logical file DDS for STCMSTL5/L6/L7, TBLFLDL1 and STCTSCL2 not staged; key
  compositions inferred from the RPG key lists.
- STC565 (teacher detail) is not found in staging.
- Fields beyond the company number in GLCNTL: Unable to determine from source code.

### 23.4 Staged Source Marker Interpretation (corrected) and Commented-out Code

- In this family of staged sources the specification letter sits in column 6 and a `*`
  immediately after it marks a comment line; `-`/`|`/digit characters in columns 1-5 are
  sequence-area markers on executable lines. An earlier revision of this document misread
  these markers as comment markers.
- Corrected -- all executable in the staged source: the selection-processing loop
  (subfile read-back; X mark calling STC565 with the teacher number and user number;
  clearing other marks), Cmd 04 (search key fields, EXSR KEYS), Cmd 05 (toggle key,
  EXSR TOGGLE), the change-on-screen re-search block, the roll-up block, the TOGGLE wrap
  check (counter greater than 4 resets to 1) and the loop that sets the four layout
  indicators, the KEYS subroutine key-selection loop, the default-school chain (SCHUALL1
  by user number + default flag), and the school-base authority block (STCTSCL2
  setll/read with CALL 'SGM527' over the teacher's deployment schools). All four layouts
  are reachable and the authority check is active (BR-010).
- Genuinely commented out: the row build's former encoding field assignment
  (MOVEL*TGENC, 17061 date-stamped), consistent with the 170621 removal of the sensitive
  attributes; the display file keeps a commented-out header record variant on the search
  panel.
- A stale ENDDO label ("KD") remains on the Cmd 02 block (verified in the staged source).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| STCMST | Teacher master (searched) | Available |
| STCMSTL5 / STCMSTL6 / STCMSTL7 | Teacher master key views (not staged as DDS) | Not found (logical DDS) |
| GLCNTL | Global control | Available |
| TBLSTR | School/store | Available |
| SGMBSE | Course base | Available |
| TBLFLD | Business table | Available |
| TBLFLDL1 | Business table logical | Not found (logical DDS) |
| MENUCTL | Menu control | Available (CTLSRC) |
| SCHUALL / SCHUALL1 | User school authorisation | Available (SCHUALL1 logical staged) |
| STCTSC / STCTSCL2 | Teacher deployment record (authority-check use) | Available (PF); STCTSCL2 logical Not found (logical DDS) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School-user authority check | Available (CTLSRC) |
| DATE10 | Current date with century | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| TBL009 | School table search | Available (MMSRC) |
| SGM539 | Course base search | Available |
| TBLF03 | Table default lookup | Available (MMSRC) |
| TBLF04 | Table value validation | Available (MMSRC) |
| SGM527 | School-base authority check (active, per teacher) | Available |
| STC565 | Teacher detail (executable code; X-select field Bypass, not keyable) | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| STC564FM | Available (staged with this module) |

### A.4 Printer Files

None.

### A.5 Summary

All actively-called programs are available in staging. STC565, referenced by executable
selection code that cannot be keyed (the X-select field is Bypass), is Not found.
Logical file DDS definitions are absent from staging.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| STC564.RPG | 552 | 01_SOURCE_FILE/STC564_Teacher_Search_Enquiry/STC564.RPG |
| STC564CL.CLP | 29 | 01_SOURCE_FILE/STC564_Teacher_Search_Enquiry/STC564CL.CLP |
| STC564FM.DSPF | 222 | 01_SOURCE_FILE/STC564_Teacher_Search_Enquiry/STC564FM.DSPF |

Full text is in the staged source folder; no source text is reproduced in this document.

## Appendix C: Prompt Version History

| Version | Date | Prompt standard |
|---|---|---|
| 1.0 | Earlier batch | Business View v1 |
| 2.0 | December 2026 | Business View v2 -- menu-name titles, UPPER_SNAKE business-term ERD entities, ASCII only |

## Appendix D: Program Call Matrix

### D.1 STC564CL (2 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | Authority check (SCH, level 1, STC564) | 01_SOURCE_FILE/_SUBPROGRAMS/ (CTLSRC) |
| STC564 | Launch the enquiry | this module folder |

### D.2 STC564 (9 external calls)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with century | _SUBPROGRAMS (CTLSRC) |
| DAT507 | YMD/DMY conversions | _SUBPROGRAMS (CTLSRC) |
| TBL009 | School search aid (Cmd 02) | _SUBPROGRAMS (MMSRC, placeholder) |
| SGM539 | Course base search aid (Cmd 03) | 01_SOURCE_FILE/SGM539_Course_Base_Search/ |
| TBLF03 | Status default lookup | _SUBPROGRAMS (MMSRC) |
| TBLF04 | Status value validation | _SUBPROGRAMS (MMSRC) |
| SGM527 | School-base authority (active, per teacher) | _SUBPROGRAMS |
| STC565 | Teacher detail (executable; X-select Bypass) | Not found |
| (internal) GLCNTL/STCMST/TBLSTR/SGMBSE/TBLFLD/MENUCTL/SCHUALL1/STCTSCL2 | Chained reads | _SUBPROGRAMS (PFs/logicals) |

### D.3 Summary Statistics

- Total external program calls from the CLP: 2.
- Total external program calls from the RPG: 8 (DATE10, DAT507, TBL009, SGM539,
  TBLF03, TBLF04, SGM527, STC565) -- all executable; the STC565 path is not keyable
  because the X-select field is defined Bypass.
- Files opened: 9 (STC564FM display, GLCNTL, STCMST + 3 logicals, TBLSTR, SGMBSE,
  TBLFLD logical, MENUCTL, SCHUALL1).
- Writes to any file: 0.
