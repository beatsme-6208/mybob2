# STC730 -- Teacher Leave Application Enquiry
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

Teacher Leave Application Enquiry is an interactive, read-only enquiry of a teacher's leave
applications (the program header describes the original purpose as displaying teacher medical
leave records). The user enters a teacher number plus optional filters (leave status,
start-date-from, leave type) and the program lists up to 13 applications per page with
application number, type, dates, time, hours, hour/day unit, reason and status, alongside the
teacher's current-month leave balance totals for categories HL and MC. Row 'I' opens the
application detail via STC731. The program can also be called directly with a teacher number,
which locks the teacher field and runs the search automatically.

### 1.1 Source Files Analyzed

| File | Staged path | Role |
|---|---|---|
| STC730CL.CLP | 01_SOURCE_FILE\STC730_Teacher_Leave_Application_Enquiry\ | Controller (authority + call) |
| STC730.RPG | 01_SOURCE_FILE\STC730_Teacher_Leave_Application_Enquiry\ | Main OPM RPG program (439 lines) |
| STC730FM.DSPF | 01_SOURCE_FILE\STC730_Teacher_Leave_Application_Enquiry\ | Display file (SCRN1 control, SCRN2 subfile, SCRN3 help) |

### 1.2 Scope

In scope: the enquiry screen, validations, subfile loading, balance retrieval, the detail
hand-off and the locked-teacher mode. Out of scope: STC731 internals (not staged), SST508
internals (placeholder), date/table utility internals.

## 2. Program Overview

### 2.1 STC730CL (controller)

Retrieves the signed-on user profile, calls SGM580 ('SCH', MINLVL 1, PRGNM 'STC730'), exits
unless the cancel code is 'OK', then calls STC730 with the internal user number (INNBR) and
teacher number 0.

### 2.2 STC730 (main program)

OPM RPG. Entry parameters: user number and teacher number. A non-zero teacher number puts the
program in locked display mode (field protected, search run automatically); zero allows
interactive input. Processing: read menu control, obtain the system date (DAT508/DAT507),
derive the current year-month, resolve the teacher (name via SST508, quit date via DAT507),
then load a 13-row subfile from the leave-application logical filtered by status, start date
and leave type, and retrieve the teacher's HL and MC balance totals for the current month.

### 2.3 STC730FM (display file)

- SCRN1: control record -- program id, controller, date/time, teacher # (input or protected),
  teacher name, leave-status filter (+ description), start-date-from (DDMMYYYY), leave-type
  filter (+ '?', description), quit date, balance display "Bal HL/MC AsAtNow" (two hour
  fields), subfile control (14 slots, 13 per page, roll Cmd 03).
- SCRN2: subfile row -- Sel ('I' check-constrained), App#, leave type, start date, end date,
  start time, hours (2 decimals), hour/day unit, reason, status; hidden school, close date
  and sequence fields.
- SCRN3: help record -- "Cmd 01 = Return", "Roll Keys to Page", "I = View Detail", and the
  60-char error line.

## 3. Functional Specification

### 3.1 Entry and initialisation
Read MENUCTL; get the system date via DAT508 and convert via DAT507 to the current
YYYYMMDD; extract the current YYYYMM. Default leave status is blank (all statuses). If a
teacher number was passed in, resolve the teacher immediately and run the first search.

### 3.2 Validation (on each Enter)
Teacher # mandatory (error 04) and must exist in STCMST (error 05); on success resolve the
display name (SST508) and quit date. Leave status: '?' lists SAPSTS via TBLF03, value
validated via TBLF04 with description shown. Start date from: if entered, must be a valid
DDMMYYYY date (SGM525, error 03). Leave type: '?' lists SAPLVT; description from STCLVT.

### 3.3 Subfile loading (NEWOPT / LDSFLE)
Position on the leave-application logical (STCAPLL2) at the teacher number. Read forward up
to 13 rows: skip records whose status differs from the active status filter; skip records
whose start date is earlier than the start-date-from filter; skip records whose leave type
differs from the active type filter. For surviving records convert start/end dates to display
format, format hours (2 decimals), map the hours/day indicator ('H' -> Hour, 'D' -> Day),
copy the remark to Reason, and write the row.

### 3.4 Balance retrieval (RTRBAL)
For category 'HL': set position on the entitlement-balance logical (STCETLL2) at
('HL', teacher), read all records; accumulate the balance of every record whose effective
period (YYYYMM start/end) covers the current month. Repeat for category 'MC'. Display both
totals as "Bal HL/MC AsAtNow" in hours.

### 3.5 Selection and detail
Rows accept only 'I' or blank in Sel; anything else raises error 01. For an 'I' row the
program chains the subfile record, calls STC731 with the user number and the application
number, clears the selection and refreshes.

## 4. Logical Application Structure

- Controller CLP -> main RPG -> display file (3 record formats).
- Subroutines: NEWOPT (re-anchor read, reset counters, run balance + first page), RTRBAL
  (balance totals), LDSFLE (load one page with filtering).
- Read-only; no database writes.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user starts the CLP; authority is checked; the screen appears. The user enters a teacher
number and optional filters and presses Enter; the program validates, resolves the teacher,
computes the current balance totals and lists up to 13 matching applications. The user may
page with roll keys, change filters, open detail with 'I', or return.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via STC730CL] --> B{SGM580 school authority OK}
    B -- no --> Z[End]
    B -- yes --> C{Teacher number passed in}
    C -- non-zero --> D[Load teacher, run search automatically, lock teacher field]
    C -- zero --> E[Wait for user input]
    D --> F[List leave applications]
    E --> G{Validate teacher, status, date, type}
    G -- error --> E
    G -- valid --> F
    F --> H{Row filters: status, start date, leave type}
    H -- skip --> F
    H -- show --> I[Write row with hours, unit, reason, status]
    I --> J{User action}
    J -- Cmd01 Return --> Z
    J -- Cmd03 Roll --> F
    J -- Sel I --> K[Call STC731 detail with user number and app number]
    K --> E
    J -- Sel other --> L[Error 01 select by I] --> E
```

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Authority | SGM580 cancel code <> 'OK' | CLP ends |
| Locked mode | teacher parameter <> 0 | Field protected; auto-search |
| Teacher blank | MTCHR# = 0 on Enter | error 04, restart |
| Teacher unknown | STCMST chain fails | error 05, restart |
| Status '?' | WAPSTS = '?' | list SAPSTS via TBLF03 |
| Date filter | SFRDTE <> 0 and invalid DDMMYYYY | error 03, restart |
| Type '?' | WAPLVT = '?' | list SAPLVT via TBLF03 |
| Row status filter | WAPSTS set and <> record status | skip row |
| Row date filter | start date < filter date | skip row |
| Row type filter | WAPLVT set and <> record type | skip row |
| Selection | Sel <> 'I' and <> blank | error 01 |
| Detail | Sel = 'I' | call STC731 |
| Paging | end-of-file (ind 55) | roll command hidden |

## 7. State Transitions

Read-only module. Screen states: initial (interactive or locked), after validation error,
list displayed, detail hand-off (STC731 then back), exit (Cmd 01).

## 8. Business Rules

### BR-001: Entry is guarded by a school-user authority check
The controller (STC730CL) obtains the signed-on user profile, then calls SGM580 with the 'SCH'
check, the user profile, minimum level 1 and program name 'STC730'. If the cancel code is not
'OK' the module ends.
Source: STC730CL.CLP lines 18-21.

### BR-002: The teacher number is mandatory on the interactive screen
On each Enter the teacher number must not be blank; otherwise error 04 "Teacher# must not be
BLANK." is shown and the screen restarts.
Source: STC730.RPG lines 133-140, ERR line 438.

### BR-003: The teacher must exist in the teacher master
The teacher number is chained against the teacher master (STCMST). If not found, error 05
"Teacher# does not exist, please check." is shown. If found, the display name is resolved via
SST508 and the teacher's quit date is converted for display.
Source: STC730.RPG lines 142-162, ERR line 439.

### BR-004: Leave-status filter is optional and listable
The leave-status filter may be blank. '?' lists the valid status values from the SAPSTS table
(TBLF03); the entered value is validated against SAPSTS (TBLF04) and its description is shown
beside the field. Records whose status differs from the filter are skipped when the subfile is
loaded. (Amendment 15 Oct 2014 changed the default status from 'W' to blank -- all statuses
are listed by default.)
Source: STC730.RPG lines 87-89, 164-195, 331-336.

### BR-005: Start-date-from filter is optional but must be a valid DDMMYYYY date
When entered, the start-date-from value must be a valid calendar date in DDMMYYYY format
(SGM525); otherwise error 03 "Invalid date input, try again!" is shown. Applications whose
start date is earlier than the filter are skipped.
Source: STC730.RPG lines 197-219, 338-341; ERR line 437.

### BR-006: Leave-type filter is optional and listable
The leave-type filter may be blank. '?' lists values from the SAPLVT table; the description
is resolved from the leave-type master (STCLVT). Records of a different type are skipped.
(Amendment 25 Oct 2021 enabled searching by leave-type description.)
Source: STC730.RPG lines 220-239, 343-346.

### BR-007: Only 'I' selections are accepted
On a listed row the user may type 'I' (view detail) or leave the field blank. Any other entry
raises error 01 "Please select by 'I' the record !" and the subfile is refreshed.
Source: STC730.RPG lines 268-274; ERR line 435.

### BR-008: Detail is opened through STC731 with the application number
For a row selected with 'I', the program calls STC731 with the signed-on user number and the
row's leave-application number, then clears the selection and refreshes the subfile.
Source: STC730.RPG lines 278-292.

### BR-009: Results are paged thirteen rows at a time
The subfile holds 14 slots with 13 rows per page (reduced from 15 by the 25 Oct 2021
amendment). The roll command loads the next page while records remain; end-of-file hides it.
Source: STC730FM.DSPF SCRN1; STC730.RPG lines 65-66.

### BR-010: The screen shows the teacher's current leave balance in two categories
On every search the program totals the teacher's entitlement-balance records whose effective
period covers the current month, separately for balance category 'HL' and 'MC', and displays
both as "Bal HL/MC AsAtNow" in hours. The business meaning of the HL and MC category codes is
not defined in the staged source: "Unable to determine from source code."
Source: STC730.RPG lines 395-429 (RTRBAL).

### BR-011: A directly-passed teacher number locks the screen
When the program is called with a non-zero teacher number (parameter 2), that number is
loaded, the name and quit date resolved, the search run automatically and the teacher-number
field displayed as protected (not changeable).
Source: STC730.RPG lines 59-63, 100-121; STC730FM.DSPF lines 81-88.

### BR-012: Hours are shown with two decimals and unit Hour/Day
Each row shows the applied hours (format changed from 3,0 to 4,2 on 07 Jan 2022) and converts
the hours/day indicator: 'H' displays "Hour", 'D' displays "Day".
Source: STC730.RPG lines 29, 362-369; STC730FM.DSPF YAPTHR.

## 9. User Stories

### US-001 | List a teacher's leave applications
As a school administration user, I want to list a teacher's leave applications, so that I can
review their leave history on one screen.
Acceptance criteria: teacher # mandatory (error 04) and must exist (error 05); name and quit
date resolved; rows show App#, type, start/end date, start time, hours, hour/day, reason,
status; 13 rows per page with roll paging.

### US-002 | Filter by leave status, start date and leave type
As a school administration user, I want to filter the list by leave status, start date and
leave type, so that I can narrow the enquiry.
Acceptance criteria: status blank = all (default ' ' since 15 Oct 2014), '?' lists SAPSTS;
start-date-from must be valid DDMMYYYY (error 03) and excludes earlier applications; leave
type '?' lists SAPLVT with STCLVT description; filtered rows skipped.

### US-003 | View the teacher's current leave balance
As a school administration user, I want to see the teacher's leave balance as at now, so that
I can compare it against the applications.
Acceptance criteria: "Bal HL/MC AsAtNow" shows two hour totals; totals sum entitlement
records whose effective period covers the current month, per category; HL/MC meanings are
"Unable to determine from source code."

### US-004 | Open the detail of a selected application
As a school administration user, I want to open the detail of a listed application, so that I
can see the full application behind the row.
Acceptance criteria: 'I' calls STC731 with user number and application number, then clears
and refreshes; other Sel entries raise error 01; STC731 internals are not staged.

### US-005 | Use a locked teacher view when called by another program
As another school administration program, I want the enquiry to open directly on a given
teacher with the number locked, so that users cannot re-target the search.
Acceptance criteria: non-zero teacher parameter auto-loads the teacher, runs the search and
protects the field; zero parameter keeps the field editable.

## 9A. Embedded ERD (Business View)

> **Module:** Teacher Leave Application Enquiry (STC730CL / STC730)
> **Physical Files:** STCMST, STCAPL (via STCAPLL2), STCLVT, STCETL (via STCETLL2), MENUCTL, SAPSTS, SAPLVT

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Teacher Master | STCMST | Teacher number | Existence check; identity and quit date |
| Leave Application | STCAPL (logical STCAPLL2) | Application number (teacher-keyed logical) | Enquiry result set -- applications listed per teacher |
| Leave Type Master | STCLVT | Leave type | Description for the leave-type filter |
| Leave Entitlement Balance | STCETL (logical STCETLL2) | Category + teacher + period | Current-month balance totals (HL, MC) |
| Menu Control | MENUCTL | Control record | Menu strip |
| Application Status Table | SAPSTS | Status code | Status filter values and validation |
| Leave Type Table | SAPLVT | Leave type | Leave-type filter list |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ LEAVE_APPLICATION : "applies for"
    TEACHER_MASTER ||--o{ LEAVE_BALANCE_RECORD : "accrues"
    LEAVE_TYPE_MASTER ||--o{ LEAVE_APPLICATION : "classifies"
    LEAVE_TYPE_TABLE ||--o{ LEAVE_TYPE_MASTER : "matches code of"
    STATUS_TABLE ||--o{ LEAVE_APPLICATION : "sets status of"
    TEACHER_MASTER {
        string TeacherNumber "search key"
        string TeacherName "resolved via name lookup"
        date QuitDate "shown on screen"
    }
    LEAVE_APPLICATION {
        string ApplicationNumber "listed as App number"
        string TeacherNumber "setll key via logical"
        string LeaveType "filterable, shown"
        date StartDate "filterable, shown"
        date EndDate "shown"
        time StartTime "shown"
        decimal AppliedHours "shown with 2 decimals"
        string HoursOrDay "H shows Hour, D shows Day"
        string Status "filterable, shown"
        string Remark "shown as Reason"
    }
    LEAVE_BALANCE_RECORD {
        string Category "HL or MC"
        string TeacherNumber "read key part"
        string EffectiveFromYearMonth "period start"
        string EffectiveToYearMonth "period end"
        decimal Balance "summed for current month"
    }
    LEAVE_TYPE_MASTER {
        string LeaveType "key"
        string Description "shown for filter"
    }
    STATUS_TABLE {
        string StatusCode "filter value, validated"
    }
    LEAVE_TYPE_TABLE {
        string LeaveType "filter list value"
    }
```

### 9A.3 Entity Definitions

#### Teacher Master (STCMST)

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric (5) | Search key; validated for existence |
| Teacher name | Text | Resolved via SST508 name lookup for display |
| Qualifying/quit date | Numeric date | Converted YMD to DMY and shown ("Quit Date") |

#### Leave Application (STCAPL, accessed via logical STCAPLL2)

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric | Read position key on the logical (SETLL/READE) |
| Application number | Numeric | Shown as "App#"; passed to the detail program |
| Leave type | Char (2) | Filterable; shown on the row |
| Application start date | Numeric date | Filterable (start-date-from); shown as Start Date |
| Application end date | Numeric date | Shown as End Date |
| Application start time | Numeric (4) | Shown as STime (HH:MM edit) |
| Applied hours | Numeric | Shown with two decimals (format amended 07 Jan 2022) |
| Hours/day indicator | Char | 'H' = Hour, 'D' = Day; converted for display |
| Status | Char (1) | Filterable (validated against SAPSTS); shown on the row |
| Remark | Char | Shown as "Reason" |

#### Leave Entitlement Balance (STCETL, accessed via logical STCETLL2)

| Field | Type | Business meaning |
|---|---|---|
| Balance category | Char (2) | 'HL' or 'MC'; the two totals shown as "Bal HL/MC AsAtNow" |
| Teacher number | Numeric | Read key part with category |
| Effective period start/end (YYYYMM) | Numeric | Record counts only when it covers the current system month |
| Balance | Numeric | Accumulated into the category total (hours) |

#### Leave Type Master (STCLVT)

| Field | Type | Business meaning |
|---|---|---|
| Leave type | Char (2) | Chained from the filter value |
| Description | Text (35) | Shown beside the leave-type filter |

#### Status Table (SAPSTS) and Leave Type Table (SAPLVT)

| Field | Type | Business meaning |
|---|---|---|
| Status code / leave type | Char | Filter values; '?' triggers list retrieval (TBLF03) |
| Description | Text (35) | Status description shown on screen (via TBLF04) |

### 9A.4 Relationship Descriptions

- A **Teacher** has many **Leave Applications**; the enquiry positions the application
  logical at the teacher number and reads forward.
- Each **Leave Application** carries a **Leave Type** classified by the Leave Type Master and
  a **Status** classified by the SAPSTS table.
- A **Teacher** has many **Leave Balance Records**; only records whose effective period
  covers the current month contribute to the displayed HL and MC totals.

### 9A.5 Key Design Notes

- The application logical STCAPLL2 is teacher-keyed, so the result list is inherently
  per-teacher; there is no cross-teacher listing.
- Balance retrieval is a full scan of the teacher's entitlement records, filtered in program
  logic by month range -- not by key.
- Two filter-description mechanisms coexist: table services (SAPSTS via TBLF04) and a master
  file (STCLVT chain) for the leave type.

## 10. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Teacher # | Mandatory; must exist in STCMST | 04 / 05 |
| Leave status | Optional; '?' lists SAPSTS; validated via TBLF04 | 02 (legacy, unreachable) |
| Start date from | Optional; valid DDMMYYYY (SGM525) | 03 Invalid date input, try again! |
| Leave type | Optional; '?' lists SAPLVT; description from STCLVT | -- |
| Sel column | Only 'I' or blank accepted | 01 Please select by 'I' the record ! |

## 11. Business Objects

- Enquiry session (teacher + filters) in program storage.
- Subfile page buffer (13 application rows).
- Balance totals (HL, MC) refreshed on every search.
- Error message table (ERR, 5 messages).

## 12. Database Analysis

### 12.1 STCMST (Teacher Master)
Read-only chain by teacher number; failure raises error 05.

### 12.2 STCAPL via STCAPLL2 (Leave Applications)
Read-only. SETLL at teacher number on the teacher-keyed logical, then READE forward; filters
(status, start date, leave type) applied in the read loop; 13 rows per page.

### 12.3 STCLVT (Leave Type Master)
Read-only chain by leave-type filter value for the description.

### 12.4 STCETL via STCETLL2 (Leave Entitlement Balance)
Read-only. Two full scans per search (category 'HL' then 'MC') keyed at (category, teacher);
records counted only when the effective YYYYMM period covers the current month; balances
accumulated.

### 12.5 MENUCTL
Read-only control record.

### 12.6 SAPSTS / SAPLVT (via TBLF03/TBLF04)
Read-only table services for filter lists and validation.

### 12.7 ERD Diagram
See section 9A.2 (fig4 mermaid source) and the standalone ERD document.

## 13. Data Flow

Signed-on user -> SGM580 -> STC730(user#, teacher#). Teacher + filters -> STCAPLL2 read loop
(+ STCLVT description) -> subfile; (category, teacher) -> STCETLL2 scan -> HL/MC totals ->
screen. Row 'I' -> (user#, app#) -> STC731.

## 14. User Interface Analysis

### 14.1 SCRN1 (control record)
Program id STC730, controller strip, date/time header. Teacher # (input, protected when a
teacher was passed in), teacher name (output), leave-status filter with description, quit
date (output), start-date-from (DDMMYYYY input), leave-type filter with '?' and description,
"Bal HL/MC AsAtNow" with two hour fields. Subfile control: 14 slots, 13 displayed, roll
hidden at end of file.

### 14.2 SCRN2 (subfile detail row)
Columns: Sel ('I' check-constrained), App# (zero-suppressed, blue), leave type (yellow), start
date (green), end date, start time (red, HH:MM), hours (pink, 2 decimals), hour/day unit
(blue), reason (white), status (pink). Hidden: school, close date, application sequence.

### 14.3 SCRN3 (help record)
"Cmd 01 = Return", "Roll Keys to Page", "I = View Detail", 60-char error field.

## 15. Reports

None. Screen enquiry only.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Parameters | Purpose |
|---|---|---|
| SGM580 | 'SCH', user profile, 1, 0, 'STC730', cancel code, ... | Authority (CLP) |
| DAT508 | date out | Screen date with century |
| DAT507 | date in/out, format pair | Date format conversion |
| SGM525 | date, error flag | DDMMYYYY validity check |
| TBLF03 | table name, value | List table value (SAPSTS, SAPLVT) |
| TBLF04 | table name, value, description, flag | Validate table value |
| SST508 | name parts, full name out | Teacher name lookup |
| STC731 | user number, application number | Application detail (not staged) |

### 16.2 Display Files

STC730FM (SCRN1, SCRN2, SCRN3) as described in section 14.

## 17. Error Handling

Validation failures set indicators 21-25 and move ERR text (01-05) to the SCRN3 error line,
then restart the screen. File indicators (95/96/97/98) drive teacher, balance and subfile
lookups. No write paths, so no update errors are possible.

## 18. Security

- CLP: SGM580 'SCH' check, MINLVL 1, PRGNM 'STC730'; exit unless CANCOD = 'OK'.
- The user number is passed through to STC731 for the detail call.
- No per-row authority check in this module (contrast with STC775).
- Read-only; no write authority exercised.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[School admin menu] --> CLP[STC730CL]
    CLP --> AUTH[SGM580 authority check]
    CLP --> PGM[STC730]
    PGM --> D508[DAT508 screen date]
    PGM --> D507[DAT507 date conversion]
    PGM --> SGM525[SGM525 date validity]
    PGM --> TBL03[TBLF03 table list]
    PGM --> TBL04[TBLF04 table validate]
    PGM --> SST508[SST508 name lookup]
    PGM --> STC731[STC731 detail - not staged]
```

| Level | Program | Role |
|---|---|---|
| 0 | STC730CL | Controller |
| 1 | STC730 | Main enquiry |
| 2 | SGM580, DAT508, DAT507, SGM525, TBLF03, TBLF04, SST508, STC731 | Utilities and callees |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[STC730CL] --> RPG[STC730]
    RPG --> DSPF[STC730FM]
    RPG --> F1[(STCMST)]
    RPG --> F2[(STCAPL via STCAPLL2)]
    RPG --> F3[(STCLVT)]
    RPG --> F4[(STCETL via STCETLL2)]
    RPG --> F5[(MENUCTL)]
    RPG --> U1[DATE utilities]
    RPG --> U2[TBLF03 TBLF04]
    RPG --> C1[SST508]
    RPG --> C2[STC731]
```

## 21. Logical Architecture

Presentation: SCRN1/2/3. Application: single OPM RPG with three subroutines (NEWOPT, RTRBAL,
LDSFLE). Data: five files read-only plus table services. Security: CLP-level only. No
persistence beyond the interactive job.

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.7 |

## 23. Technical Observations

### 23.1 Code Complexity
Balance retrieval (RTRBAL) performs two full reads of the entitlement logical per search with
in-program month-range filtering -- O(records) per refresh. The date defaulting is simple
here (no range defaults), but the quit-date field label ("Quit Date") is bound to the
master's qualifying date field (STQDAT) whose exact business meaning is not documented.

### 23.2 Notable Patterns
- Dual-mode entry (interactive vs locked display) via the teacher parameter and indicator 12.
- '?' list-and-validate pattern for status and leave type.
- Hours/day indicator translation in program logic rather than the display file.

### 23.3 Missing Documentation
- STC731: not staged, no README entry -- detail behaviour "Unable to determine from source
  code." beyond (user number, application number).
- SST508: placeholder stub.
- HL/MC category semantics: undefined in staged source.
- STC730FM timestamps show maintenance through 07 Jan 2022 (TAYLH).

### 23.4 Commented-out / removed code
- Lines 87-88: old default status 'W' then blank (15104 amendment) -- now blank via line 89.
- Lines 164-172: old status whitelist validation (W/V/C) removed by the 10021 amendment;
  ERR message 02 consequently unreachable.
- Lines 198, 272, 288, 331-333, 371-376: 25011/10021 amendments (start-date handling,
  subfile-start resets, status field rename STS -> WAPSTS, removal of cancel-date conversion).
- Line 65: SCRNSZ 15 replaced by 13 (25 Oct 2021, page size reduction).
- Line 81 (DSPF): old output-only teacher field replaced by input field (25011).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| STCMST | Read (chain) | Available |
| STCAPL (via STCAPLL2) | Read (SETLL/READE) | Available |
| STCLVT | Read (chain) | Available |
| STCETL (via STCETLL2) | Read (SETLL/READE) | Available |
| MENUCTL | Read (chain) | Available |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available |
| DAT508, DAT507 | Available (DAT508 staged in _SUBPROGRAMS; DAT507 CTLSRC) |
| SGM525 | Available |
| TBLF03, TBLF04 | Available (MMSRC) |
| SST508 | Available |
| STC731 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| STC730FM | Available |

### A.4 Printer Files

None.

### A.5 Summary

8 programs called, 5 database files read, 1 display file. One dependency (STC731) is Not
found in staging and is listed under Known Gaps.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| STC730.RPG | 439 | 01_SOURCE_FILE\STC730_Teacher_Leave_Application_Enquiry\STC730.RPG |
| STC730CL.CLP | 29 | 01_SOURCE_FILE\STC730_Teacher_Leave_Application_Enquiry\STC730CL.CLP |
| STC730FM.DSPF | 143 | 01_SOURCE_FILE\STC730_Teacher_Leave_Application_Enquiry\STC730FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build from S401_S450_DOC_BUILD_INSTRUCTIONS.md |

## Appendix D: Program Call Matrix

### STC730CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority check | _SUBPROGRAMS (README L113) |
| STC730 | Start the enquiry program | Own folder |

### STC730.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | Screen date with century | _SUBPROGRAMS\DAT508.rpg |
| DAT507 | Date format conversion | CTLSRC (available) |
| SGM525 | Date validity check | _SUBPROGRAMS\SGM525.rpg |
| TBLF03 / TBLF04 | Table list / validate | MMSRC (available) |
| SST508 | Teacher name lookup | _SUBPROGRAMS (placeholder stub) |
| STC731 | Application detail | Not found |