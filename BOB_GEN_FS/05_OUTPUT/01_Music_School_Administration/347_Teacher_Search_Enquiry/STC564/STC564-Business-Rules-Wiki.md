# Teacher Search Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki captures the business rules enforced by the Teacher Search Enquiry module
(program STC564, launched by controller STC564CL). It is written in plain business
language for business analysts, testers and future developers. RPG technical names appear
only in the source-evidence lines.

The module lists teachers from the teacher master. It can search by teacher name, by
company/school/course base, by course base, or by teacher number, and can filter the
result to Active or Inactive teachers based on the teacher's quit date. A total count of
matching teachers is shown. The selection code that could advance a teacher to the
teacher detail program (STC565) is executable in the staged source, but the X-select
field is defined Bypass (not enterable) in the current screen definition, so the path
cannot be triggered by keying and the module behaves as a browse-only list (see Known
Gaps).

Primary program: STC564 (STC564CL controller, STC564FM screen).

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

Teacher Search Enquiry searches the teacher master and lists matching teachers on a
subfile. Each list row shows the teacher number, the teacher's full name, the school
short name of the teacher's school base, the course base short name, and the company
base. A counter shows the total number of matching teachers.

The module offers four search keys (layouts):

1. Teacher Name (surname / middle / other name)
2. Company / School / Course Base
3. Course Base
4. Teacher Number

Layout 1 is the initial layout. The company base field defaults to the company number
held in the global control file, and in layout 2 it is pre-filled from that company.

Active/Inactive status is derived from the teacher's quit date: a teacher with no quit
date, or a quit date later than today, is Active; a teacher with a quit date on or before
today is Inactive. The default status comes from the system business table (SZSTSF).

A school-base authority restriction is active (a user must be authorised for the schools
their searched teachers are based at, unless the user's default school is 150): the
default school is read from the user school authorisation file, and for each searched
teacher the school authority check is run against the teacher's active deployments
(see BR-010).

## 2. How to Access This Module

- Menu: Music School Administration -- Teacher enquiry area (menu definition not staged).
- The user must be a school user with minimum access level 1 for program STC564. The
  controller authenticates through the school authority check (SGM580) and passes the
  user's number to the enquiry program.
- No internal caller mode exists for this module; it is always launched from the menu
  with the signed-on user's number.

## 3. User Stories

Full user stories with acceptance criteria are in `STC564-User-Stories.md`.

1. US-001 -- Access the enquiry as an authorised school user
2. US-002 -- Search teachers by name
3. US-003 -- Search teachers by company, school and course base
4. US-004 -- Search teachers by course base
5. US-005 -- Search teachers by teacher number
6. US-006 -- Filter the list to Active or Inactive teachers
7. US-007 -- Review list rows and the match count
8. US-008 -- Use the school and course base search aids

## 4. Business Rules

### BR-001: Access requires school-user authorisation at minimum level 1
Before the enquiry screen is shown, the controller retrieves the signed-on user ID and
passes it, with minimum level 1 and program name STC564, to the school authority check.
If the check does not return an OK cancel code, the module ends without displaying any
screen. The user's number is then passed to the enquiry program.
Source: STC564CL.CLP (RTVUSRPRF + CALL SGM580 'SCH', &MINLVL=1, &PRGNM='STC564', then
CALL STC564 with the user number).

### BR-002: Four search keys for the teacher master
The search screen offers four layouts: (1) teacher name -- surname, middle name and
other name; (2) company base + school base + course base; (3) course base; (4) teacher
number. Layout 1 is the initial layout. The layout determines which fields are shown and
which teacher-master key view is searched.
Source: STC564.RPG NEWOPT key lists and SETLL per layout indicator; STC564.RPG header
key table.

### BR-003: Company base defaults from the global control
The company base used in layout-2 searches defaults to the company number held in the
global control file. When the layout is set to Company/School/Course Base, the company
base field is filled with that company automatically.
Source: STC564.RPG GLCNTL read at start-up and SETSRC company-base pre-fill.

### BR-004: School and course base require a company base
If a school base or a course base is entered without a company base, the search is
rejected (the company base must be entered). If a course base is entered without a
school base, the search is rejected (the school must be entered).
Source: STC564.RPG validation blocks (error 6 and error 4).

### BR-005: Entered reference numbers must exist
The school base must exist in the school/store file; the company base must exist in the
company/school/course key view of the teacher master; the course base must exist in the
course base file.
Source: STC564.RPG validation chains (errors 2, 5 and 3).

### BR-006: Active/Inactive status is derived from the quit date
A teacher is Active when the quit date is zero (no quit date) or later than the current
day. A teacher is Inactive when the quit date is on or before the current day. The
status field defaults to the system business table setting (SZSTSF) and must be a valid
status value.
Source: STC564.RPG LDSFLE status filters on the quit date; TBLF03/TBLF04 status
handling.

### BR-007: The list shows identity and base details plus a match count
Each list row shows the teacher number, the teacher's full name (first, last and other
names concatenated), the school short name of the teacher's school base, the course base
short name, and the company base. A counter displays the total number of teachers
matching the search.
Source: STC564.RPG LDSFLE row build (name concatenation, TBLSTR and SGMBSE chains, match
counter).

### BR-008: Sensitive personal attributes were removed from the screen
The screen previously showed gender, race, marital status and occupancy; these were
removed in 2021 on a request received by email, as recorded in the program change
history.
Source: STC564.RPG change history (170621 entry) and the commented-out encoding field in
the row build.

### BR-009: Teacher-detail selection exists in code but cannot be keyed
The original design allowed the user to mark a list row with X to open the teacher
detail program (STC565) for that teacher. A 2008 change removed the automatic advance to
the next screen after a selection. The selection-handling block (including the call to
STC565) is executable in the staged source, but the X-select field is defined Bypass
(not enterable) in the current screen definition, so the mark cannot be keyed and the
module behaves as a browse-only list through the screen attribute.
Source: STC564.RPG change history (290108 entry), the executable selection loop
(calling STC565 with the teacher number and user number), and STC564FM XSEL defined B.

### BR-010: School-base authority check (active)
A user whose default school is not 150 is checked, teacher by teacher, for authority
over the schools the searched teachers are based at (via the school authority check
program SGM527); teachers at schools the user is not authorised for are excluded. The
user's default school comes from the user school authorisation file (keyed by user
number with the default-school flag). A teacher with no active deployment record, or
with any school the user is not authorised for, is skipped from the list.
Source: STC564.RPG change history (281024 and 071124 entries), the executable SCHUALL1
default-school chain and the executable SGM527 block in LDSFLE (corrected: an earlier
revision of this wiki described these blocks as commented out -- that misread the
sequence-area markers in the staged file).

### BR-011: School and course base search aids
Command key 02 opens the school table search; the found school number is placed in the
school base field and the screen redisplayed. Command key 03 opens the course base
search; a found course base is placed in the course base field of the active layout and
a new search is started.
Source: STC564.RPG Cmd 02 (CALL TBL009) and Cmd 03 (CALL SGM539) blocks.

### BR-012: The list shows 10 rows; the full result set wraps the buffer
The subfile displays 10 rows per page with an 11-row buffer. The page-load routine has
no page limit: all matching rows wrap the buffer on the first load, and the match
counter reflects the total number of matching teachers. The roll-up block is executable
but adds nothing after the first load.
Source: STC564.RPG LDSFLE (no page limit; counter = total matches); STC564FM
SFLSIZ(0011) SFLPAG(0010).

## 5. Process Flow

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

## 6. Validation Rules

| Rule | Condition | Error shown |
|---|---|---|
| V-01 | Record status entered (other than the default marker or blank) but not a valid status value | ERR 1 -- "Please enter valid status code." |
| V-02 | School base entered but not a valid school | ERR 2 -- "Please enter valid school number." |
| V-03 | Course base entered (layouts 2 or 3) but not a valid course base | ERR 3 -- "Please enter valid course base." |
| V-04 | Course base entered without a school base | ERR 4 -- "Please enter school if course base is entered." |
| V-05 | Company base entered but not valid in the teacher master company/school/course key | ERR 5 -- "Please enter valid teacher company base." |
| V-06 | School base or course base entered without a company base | ERR 6 -- "Pls enter valid co base if sch/crse base is entered." |

Notes:

- Blank/zero fields are optional search criteria, except where V-04 and V-06 impose
  combinations.
- The status default marker is replaced with the system default before V-01 applies.
- Errors are shown in the message line and the search screen redisplayed.

## 7. Data Entities

- **Teacher master** (STCMST, with key views for name, company/school/course base, and
  course base) -- the searched entity; carries names, bases, teacher number and quit
  date.
- **Global control** (GLCNTL) -- the company number that defaults the company base.
- **School/store** (TBLSTR) -- validates the school base and supplies the short name.
- **Course base** (SGMBSE) -- validates the course base and supplies its short name.
- **Business table** (TBLFLD) -- default and valid record status values (SZSTSF).
- **Menu control** (MENUCTL) -- screen control values read at start-up.
- **User school authorisation** (SCHUALL / SCHUALL1) -- user's default school, used by
  the (active) authority restriction.
- **Teacher deployment record** (STCTSC / STCTSCL2) -- teacher's teaching schools, used
  by the (active) authority restriction.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School-user authority check (called by the CLP) | Available (CTLSRC) |
| DATE10 | Current date with century | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| TBL009 | School table search aid (Cmd 02) | Available (MMSRC) |
| SGM539 | Course base search (Cmd 03) | Available |
| TBLF03 | Business-table default lookup | Available (MMSRC) |
| TBLF04 | Business-table value validation | Available (MMSRC) |
| SGM527 | School-base authority check (active in current source) | Available |
| STC565 | Teacher detail program (called by executable code, but the X-select field is Bypass so the path cannot be keyed) | Not found |

### Database Files Used

| File | Business entity | Role |
|---|---|---|
| STCMST (+ logicals STCMSTL5/L6/L7) | Teacher master | Searched and listed |
| GLCNTL | Global control | Default company |
| TBLSTR | School/store | School validation, short name |
| SGMBSE | Course base | Course base validation and short name |
| TBLFLD (logical TBLFLDL1) | Business table | Status default and validation |
| MENUCTL | Menu control | Start-up control values |
| SCHUALL1 | User school authorisation | Default school lookup (active) |
| STCTSCL2 | Teacher deployment record | Authority check (active) |

## 9. Security and Authorization

- Authentication: SGM580 school-user check (type SCH, minimum level 1, program STC564)
  in the CLP, before the RPG runs.
- School-base authorisation: active per BR-010 (users other than default school 150
  restricted to schools they are authorised for); the SCHUALL1 default-school lookup and
  the SGM527 per-teacher check are executable in the current source.
- The module is read-only; no data is written.

## 10. Error Messages

| # | Message (as in source) | Trigger |
|---|---|---|
| 1 | Please enter valid status code. | Status value not in the business table |
| 2 | Please enter valid school number. | School base not found |
| 3 | Please enter valid course base. | Course base not found |
| 4 | Please enter school if course base is entered. | Course base without school base |
| 5 | Please enter valid teacher company base. | Company base not found |
| 6 | Pls enter valid co base if sch/crse base is entered. | School or course base without company base |

## 11. Known Gaps and Business Risks

1. **Selection to detail cannot be keyed.** The X-selection loop that called the teacher
   detail program STC565 is executable in the staged source (the 290108 change removed
   only the auto-advance), but the X-select field is defined Bypass (not enterable) in
   the current screen definition, so the mark cannot be keyed and the module behaves as
   a browse-only list through the screen attribute. STC565 source is not found in
   staging.
2. **School-base authority check active (corrected).** The default-school lookup (SCHUALL1
   chain keyed by user number + default-school flag) and the SGM527 authority block are
   executable: users whose default school is not 150 are restricted, teacher by teacher,
   to schools they are authorised for; teachers with no active deployment or any
   unauthorised school are skipped. (An earlier revision described these blocks as
   commented out -- that misread the sequence-area markers.)
3. **Key switching and change-on-screen blocks executable (corrected).** The Cmd 04 (key
   fields) and Cmd 05 (toggle key) blocks, the toggle wrap and indicator-setting loop,
   and the change-on-screen re-search block are executable; all four layouts are
   reachable. (An earlier revision described these blocks as commented out -- that
   misread the sequence-area markers.)
4. **No page limit in the page-load routine.** The page-load routine counts rows but has
   no page limit: all matching rows wrap the 11-row subfile buffer on the first load and
   the counter reflects the total matches; the executable roll-up block adds nothing
   after the first load.
5. **Logical file definitions not staged.** STCMSTL5/L6/L7, TBLFLDL1, STCTSCL2 and
   SCHUALL1 are not staged as DDS; key compositions are inferred from the RPG key lists
   and the staged SCHUALL1 logical (school number, default-school flag, store number).
6. **Sensitive data removed.** Gender, race, marital status and occupancy were removed
   from the screen in 2021 (BR-008); the underlying teacher-master fields may still exist
   in the file -- only the screen usage was removed.

## 12. Considerations for Modernisation

- Rebuild as a single teacher search form with optional name, school, course base,
  teacher number and status fields; remove the four-layout toggle machinery.
- Re-implement the school-base authorisation restriction in a data-driven way if it is
  still a business requirement (the current per-teacher SGM527 check is active).
- Restore or formally retire the teacher-detail drill-down (the executable STC565 call,
  currently unreachable because the X-select field is Bypass) and the roll/paging path;
  a paged or virtualised grid replaces the subfile wrap
  behaviour.
- Consolidate DATE10/DAT507 date handling into platform date facilities.
- Move the status default out of the business table hard-coding into an explicit
  dropdown.
