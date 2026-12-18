# STC619 -- Teacher Schedule Listing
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

The **Teacher Schedule Listing** (S343) prints the teaching schedules of active teachers
for a given report month (year + month). The user selects the report month (required), the
schools (single code, multi-selection, or blank for all), and optionally a specific teacher
(by name search). The listing runs immediately or is scheduled for a later date and time.

The controller (STC619CL) performs **no user-authority check**, allocates a private member
of the WRKDLC work file, and overrides the work file to that member. The selection screen
(STC619) validates the input and, on accept, writes the school selection into the work-file
member. The controller then submits a job calling **STC618JQ** with the report year-month,
the teacher number, and the member name, on the job queue from system option 9322.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| STC619CL.CLP | (staged) | CL controller: work-file member allocation, job submission |
| STC619.RPG | 426 | Selection screen: validation, school/teacher selection, work-file write |
| STC619FM.DSPF | (staged) | Display file, record format SCRN1 |

Staged path: `01_SOURCE_FILE\STC619_Teacher_Schedule_Listing\`.

### 1.2 Scope

In scope: controller, selection screen, work-file population, job submission.

Out of scope: batch program STC618JQ (source not staged) -- report layout and the exact
application of the month/teacher/school scope inside the job are "Unable to determine
from source code."

## 2. Program Overview

### 2.1 STC619CL -- CL Controller

1. Declarations: cancel code, report year-month, teacher number (numeric and character
   variants), run date/time, school/scope working variables, job-queue lookup variables,
   work-file member name.
2. CALL MBRGET (free member name), CALL ADDMBR ('WRKDLC' member), OVRDBF WRKDLC to that
   member.
3. CALL STC619 with the screen parameters (returning cancel code, report year-month,
   teacher number, run date/time).
4. If cancel code = 'CANCEL  ' (Cmd01): go to END1 -- ZAPMBR ('WRKDLC' member), ENDPGM.
5. Otherwise: look up option 9322 via MENU16 -> job queue; submit a job calling
   **STC618JQ** with (report year-month, teacher number, member name) -- job name TCH_CLS
   on one path and TCH_SCH on the other, with SCDDATE/SCDTIME when a schedule was entered;
   CALL MSGJOBQ with the job-name string ('TCH_SCHED' / 'TCH_SCHEDU'); end.

Note: there is **no SGM580 / GETUSR or any other authority call** in the controller.

### 2.2 STC619 -- Selection Screen RPG (426 lines)

File specifications:

| File | Type | Notes |
|---|---|---|
| STC619FM | CF WORKSTN | Workstation display file, record format SCRN1 |
| TBLSTR | IF K DISK | School table, read |
| MENUCTL | IF K DISK, UC | System control read |
| STCMST | IF K DISK | Teacher master, read |
| SCHUAL | (commented out) | 02032 authorised-schools file -- F-spec carries a comment marker (line 17) |
| MENUPRF | IF K DISK | Menu prerequisite, read |
| WRKDLC | UF K DISK, A | Work file -- update, keyed, automatic record locking |

- Entry parameters: user context, report year-month, school code, teacher working fields,
  run date/time, cancel code (returned).
- Subroutines: CHKSTR (school check / multi-select handling) and WRTDTA (write school
  selection to the work file on accept).
- Error array: messages 01-11 defined; message 10 unused; message 11 (authorisation)
  unreachable (its check is commented out).
- The 02/03/2012 change set (02032, Janice Tay, "Include check for sales team/staff file
  for user access stores") is present in the source but commented out: the SCHUAL F-spec
  (line 17), the authorisation check in the school-check path (around lines 307-313), and
  a start-up assignment (line 102).

### 2.3 STC619FM -- Display File (record format SCRN1)

- Header rows: centered header (CTLCTR), screen title "Active Teachers Tching Schedule
  Printing" (verbatim from the display file), system date/time.
- Selection fields: report month (year + month), school code with school name/description
  output area, teacher name (from the search) with teacher number output.
- Schedule block: optional run-at date and run-at time fields.
- Error line (red) for all validation messages.
- Command keys: Cmd 01 (Return), Cmd 03 (MultiSchoolSelect, SST632), Cmd 04
  (TeacherSearch, STC501), Cmd 05 (Accept Print).
- The school field is underlined in normal entry and write-protected in multi-select mode
  (indicator 24; the description area shows "Multi-selected").

## 3. Functional Specification

### 3.1 STC619CL -- Work-File Allocation and Submission

- A fresh WRKDLC member is allocated and the file overridden before the screen opens, so
  all writes from the screen go to the private member.
- No authentication or authorisation step exists in the controller.
- On accept the controller resolves the job queue (option 9322 via MENU16) and submits
  the batch job with the three parameters (report year-month, teacher number, member
  name), immediate or scheduled.

### 3.2 STC619 -- Start-up and Defaults

1. Chain MENUCTL (header fields referenced by the display file).
2. Chain MENUPRF for menu context.
3. Obtain the system date for the date display and for the schedule-date validations.
4. The authorisation flag (OUTCDA) is initialised blank; the 02032 code that could set it
   is commented out, so it stays blank for the life of the session (see Technical
   Observations).
5. Enter the EXFMT loop.

### 3.3 STC619 -- SCRN1 Command Key Routing

On every key entry: reset error indicators and clear the error line.

- Cmd01: set the cancel code ('CANCEL  '), end program (controller deletes the work-file
  member).
- Cmd03 (multi-school): call SST632 (school multi-selection), which stores the chosen
  schools in the work-file member. On return, if schools were selected, set indicator 24
  (write-protect the school field) and show "Multi-selected" in the school description
  area; otherwise clear the indicator and release the field.
- Cmd04 (teacher search, gated by indicator 27): call STC501; the found teacher number is
  taken into the working field, chained against STCMST, and the composed teacher name is
  displayed (SST508 context). If not found, the teacher-not-found error is shown.
- Validation sequence (3.4), then:
- Cmd05 (accept): execute WRTDTA; copy the teacher working field to the return parameter;
  set the cancel code to accept ('ACCEPT  '); end.
- Any other key: re-enter the screen.

### 3.4 STC619 -- Validation Sequence

1. Report month: required and must be a valid month not earlier than the current system
   month (messages 07-09 family).
2. School (single mode): if a school code is entered it must exist in TBLSTR (message 01);
   the 02032 authorisation check that would additionally verify the school against the
   user's authorised stores (SCHUAL chain + SGM527, message 11) is commented out.
3. Teacher: a searched teacher must exist in STCMST (message 02).
4. Schedule date/time (skipped when both zero):
   - Date present: calendar validity and year-range checks (messages 03-04 family).
   - Time: nonzero and within 00:00:00-23:59:59, minutes and seconds <= 59 (messages
     05-06 family).

### 3.5 STC619 Subroutines

**CHKSTR** -- school handling: single-school existence check against TBLSTR (with the
dormant 02032 authorisation code) and the multi-select indicator management after SST632.

**WRTDTA** -- on accept, write the school selection into the work file:
- The teacher working field is assigned (live assignment at line 272).
- Single school: chain WRKDLC by store; if absent, write one row (store key = school,
  remaining key parts zero).
- Blank school: read the school table in sequence (READ TBLSTR loop) and write one row
  per school, deduplicated by chaining the work file first. The live `OUTCDA IFEQ 'Y'`
  guard (line 314) surrounding the authorised-schools write branch can never be true
  because OUTCDA is never set to 'Y' (see Technical Observations).
- Multi-select mode: no further writes (SST632 already populated the member).

## 4. Logical Application Structure

```
STC619CL (CL controller)
|-- CALL MBRGET ................ free work-file member name
|-- CALL ADDMBR ................ add member to WRKDLC
|-- OVRDBF WRKDLC MBR(xxx) ..... private work file for the session
|-- CALL STC619 ................ selection screen (RPG)
|     |-- MENUCTL .............. screen header (read)
|     |-- MENUPRF .............. menu prerequisite (read)
|     |-- TBLSTR ............... school table (read; full scan for all-schools)
|     |-- STCMST ............... teacher master (read; found-teacher check)
|     |-- WRKDLC ............... school selection (update, auto-lock)
|     |-- SST632 ............... school multi-selection (Cmd03)
|     |-- STC501 ............... teacher search by name (Cmd04)
|     |-- (SCHUAL + SGM527) .... school authorisation -- commented out (02032)
|     `-- date utilities ....... schedule date/time validation
|-- CALL MENU16 ................ job queue lookup (option 9322)
|-- SBMJOB ..................... batch job
|     `-- STC618JQ ............. batch print program (source not staged)
|-- CALL MSGJOBQ ............... post job-submission message
`-- CALL ZAPMBR ................ delete member (cancel path only)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu invokes STC619CL. The controller allocates a private WRKDLC member and overrides
the work file to it, then opens the selection screen. (There is no authority check.)

On the screen the user enters the report month (required, validated against the current
system month), selects schools (single code validated against the school table, or
Cmd03 multi-selection via SST632 which write-protects the field, or blank for all), and
optionally finds a teacher by name (Cmd04 -> STC501 -> verified against the teacher
master). Each key press re-runs all validation; errors appear on the error line with the
offending field highlighted.

On Cmd05 (Accept Print) the program writes the school selection into the work-file member
(single -> one row; blank -> one row per school in the table; multi-select -> already
written) and copies the teacher number to the return parameter. The controller looks up
the job queue (option 9322 via MENU16) and submits a job calling STC618JQ with the report
year-month, teacher number, and member name -- immediately or scheduled per the entered
date/time. A submission message is posted via MSGJOBQ.

On Cmd01 (Return) the controller deletes the work-file member (ZAPMBR) and ends without
submitting.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Teacher Schedule Listing from menu] --> B[STC619CL allocates private WRKDLC member and overrides work file]
    B --> C[STC619 selection screen opens]
    C --> D{User action}
    D -->|Cmd03 MultiSchoolSelect| E[SST632 school multi-selection writes chosen schools to work file]
    E --> C
    D -->|Cmd04 TeacherSearch| F[STC501 teacher search finds teacher by name]
    F --> C
    D -->|Cmd01 Return| G[Delete work file member - no job submitted]
    D -->|Cmd05 Accept Print| H[Validate report month, school, teacher and schedule]
    H -->|Invalid| I[Show error - stay on screen]
    I --> C
    H -->|Valid| J[Write school selection into work file member]
    J --> K[Submit job calling STC618JQ with report month, teacher number and member name]
    K --> L[MSGJOBQ posts submission message]
```

## 6. Decision Logic

### 6.1 School Selection Mode

| Condition | Mode |
|---|---|
| Multi-select indicator 24 on (after Cmd03) | Multi-select: field protected; SST632's rows are the selection |
| School code non-blank | Single school: existence-checked against TBLSTR; one work-file row on accept |
| School code blank | All schools: full school-table scan; one work-file row per school on accept |

### 6.2 Teacher Scope

| Condition | Scope |
|---|---|
| No teacher searched (blank) | All teachers in the selected schools (teacher parameter zero) |
| Teacher found and verified | Single teacher (teacher number carried to the job) |

### 6.3 Input Validation

| Field | Condition | Outcome |
|---|---|---|
| Report month | Invalid month / earlier than current month | Messages 07-09 family, stay |
| School code | Not found in TBLSTR | Message 01, stay |
| Teacher (searched) | Not found in STCMST | Message 02, stay |
| Schedule date | Invalid calendar date / out-of-range year | Messages 03-04 family, stay |
| Schedule time | Zero with a date / out of range / min or sec over 59 | Messages 05-06 family, stay |
| School authorisation | Present in code but commented out | Never enforced (message 11 unreachable) |

### 6.4 Controller Submission

| Condition | Outcome |
|---|---|
| Cancel code 'CANCEL  ' | ZAPMBR + ENDPGM |
| Accept, no schedule entered | SBMJOB immediate, job name per path (TCH_SCH / TCH_CLS) |
| Accept, schedule entered | SBMJOB with SCDDATE/SCDTIME, job name TCH_CLS |

## 7. State Transitions

Screen states are driven by display indicators:

| State | Indicators | Effect |
|---|---|---|
| Normal entry | 24 off, 27 off | School and teacher fields editable (underlined) |
| Multi-school | 24 on | School field protected; school description shows "Multi-selected" |
| Teacher search active | 27 on | Cmd04 routes to STC501 |
| School error | school-error indicator | School field highlighted; message 01 |
| Teacher error | teacher-error indicator | Teacher field highlighted; message 02 |
| Month error | month-error indicator | Month field highlighted; messages 07-09 |
| Schedule error | date/time error indicators | Schedule fields highlighted; messages 03-06 |

Transitions: any error state -> Normal on the next clean key entry; Normal -> Multi-school
on Cmd03 with selections; Multi-school -> Normal on Cmd03 with no selections; any state ->
exit on Cmd01 or Cmd05 (after validation). Work-file rows are written only on accept.

## 8. Business Rules

Full list (from the Business Rules Wiki).

### BR-001: No school-user authority check is performed
The controller contains no call to SGM580 or any other user-authority program; anyone who
can reach the menu item can run the listing.
Source: STC619CL.CLP (absence of any SGM580/GETUSR call).

### BR-002: A private work-file member is allocated for the session
MBRGET/ADDMBR/OVRDBF allocate a private WRKDLC member before the screen; ZAPMBR removes it
on cancel; on accept the member name is passed to the batch job.
Source: STC619CL.CLP.

### BR-003: The report month is required and must be a valid month
Year + month; invalid or earlier-than-current-month values are rejected (messages 07-09).
Source: STC619.RPG (report-month validation block).

### BR-004: School selection -- single, multi, or all
Single school must exist in TBLSTR (message 01); Cmd03 -> SST632 multi-selection
write-protects the field ("Multi-selected"); blank means all schools (full scan on
accept).
Source: STC619.RPG (CHKSTR/WRTDTA; CF03 handling).

### BR-005: Teacher selection is optional and found by name
Blank = all teachers; Cmd04 -> STC501 search; found teacher verified against STCMST
(message 02 if not found); name displayed.
Source: STC619.RPG (CF04 handling).

### BR-006: The school-authorisation check exists in the code but is commented out
The 02032 change (SCHUAL chain + SGM527) is fully commented out; OUTCDA is never set, the
authorisation branch (live guard at line 314) can never fire, and message 11 is
unreachable. Any school can be selected by any user.
Source: STC619.RPG line 17 (commented F-spec), lines 307-313 (commented block), line 314
(live guard).

### BR-007: Run date and time are optional; both zero means run immediately
Both zero -> immediate job; otherwise scheduled via SCDDATE/SCDTIME.
Source: STC619.RPG; STC619CL.CLP.

### BR-008: The schedule date must be a valid calendar date
Calendar validity and year-range checks when present (messages 03-04).
Source: STC619.RPG.

### BR-009: The schedule time must be a valid 24-hour time
Nonzero, 00:00:00-23:59:59, minutes and seconds <= 59 (messages 05-06).
Source: STC619.RPG.

### BR-010: Accept writes the selected schools into the work file
Teacher working field assigned (line 272); single school -> one row; blank -> one row per
school in the table; multi-select -> nothing (SST632 already wrote). Dedup by chaining the
work file.
Source: STC619.RPG (WRTDTA subroutine).

### BR-011: The batch job carries the report month, teacher number, and member name
Job calls STC618JQ (number differs from the module -- family quirk); job names TCH_CLS /
TCH_SCH; MSGJOBQ strings 'TCH_SCHED' / 'TCH_SCHEDU'; job queue from option 9322.
Source: STC619CL.CLP.

### BR-012: Cancel removes the work-file member and submits nothing
Cmd01 -> cancel code -> ZAPMBR + end.
Source: STC619.RPG (Cmd01); STC619CL.CLP (cancel path).

### BR-013: The work file is locked while the screen is open
WRKDLC F-spec carries automatic record locking.
Source: STC619.RPG (F-spec WRKDLC ... A).

## 9. User Stories

Full list (from the User Stories document).

### US-001 | Access the Teacher Schedule Listing
As a school administration user, I want to open the Teacher Schedule Listing from the menu,
so that I can produce the teaching schedule report for a month.
Acceptance criteria:
- The menu item opens the screen with a session-private WRKDLC member allocated.
- Observed: no user-authority check in the controller.
- My session's work file is isolated; the member name travels with my batch job.

### US-002 | Select the report month
As a school administration user, I want to choose the month whose teaching schedules I
need, so that the listing covers exactly that month.
Acceptance criteria:
- Report month (year + month) is required.
- Invalid month or earlier-than-current-month is rejected (messages 07-09); the screen
  stays up for correction.

### US-003 | Select schools for the listing
As a school administration user, I want to choose which schools' teachers appear in the
schedule listing -- one school, several schools, or all schools, so that the report
matches the scope I need.
Acceptance criteria:
- Single school must exist in the school table (else message 01).
- Cmd03 multi-select: on selection the field shows "Multi-selected" and is
  write-protected.
- Blank means all schools.
- On accept the selection is stored in my session-private work file.

### US-004 | Optionally select a single teacher
As a school administration user, I want to restrict the listing to one specific teacher,
found by name, so that I can produce a schedule for a particular teacher only.
Acceptance criteria:
- Blank means all teachers in the selected schools.
- Cmd04 opens the teacher search; the found teacher is verified against the teacher
  master (else message 02).
- The teacher's name is displayed; the teacher number is carried to the batch job.

### US-005 | Schedule or immediately run the listing
As a school administration user, I want to either run the listing right away or schedule
it for a later date and time, so that the printout is produced when I need it.
Acceptance criteria:
- Both schedule fields zero -> immediate run.
- Date + time -> scheduled run (SCDDATE/SCDTIME).
- Date/time validation per BR-008/BR-009.
- Job queue from system option 9322.

### US-006 | Cancel the request and clean up
As a school administration user, I want to return to the menu without running the
listing, so that I can correct my selection or change my mind.
Acceptance criteria:
- Cmd01 ends the module without submitting any job.
- The session's work-file member is removed.

### US-007 | Receive confirmation that the print job was submitted
As a school administration user, I want to be told that my schedule listing job was
submitted, so that I know the report is running and where to look for it.
Acceptance criteria:
- A submission message (MSGJOBQ, 'TCH_SCHED' / 'TCH_SCHEDU') is posted after submission.
- The job carries report year-month, teacher number, and the work-file member name.
- Report contents are produced by STC618JQ (source not staged -- Unable to determine from
  source code).

## 10. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | Report month | Required; valid month, not earlier than current month | Messages 07-09 (report-month family) |
| V2 | School code (single) | Must exist in the school table | School not exist (message 01) |
| V3 | Teacher (from search) | Must exist in the teacher master | Teacher-not-found (message 02) |
| V4 | Schedule date | Valid calendar date, if entered | Run-date family (messages 03-04) |
| V5 | Schedule date | Year within allowed range, if entered | Run-date family (messages 03-04) |
| V6 | Schedule time | Nonzero when a date is present | Run-time family (messages 05-06) |
| V7 | Schedule time | 00:00:00-23:59:59, min and sec <= 59 | Run-time family (messages 05-06) |
| V8 | School authorisation | Present in code but commented out -- never enforced | Message 11 defined but unreachable |

## 11. Business Objects

| Object | Persistence | Description |
|---|---|---|
| Schedule Listing Request | Work-file member (WRKDLC, session-private) | School selection rows plus the scalar parameters (report year-month, teacher number) carried to the job |
| Job Submission | IBM i job queue entry | Job (TCH_CLS / TCH_SCH) calling STC618JQ with report month, teacher number, member name |
| System Control Record | MENUCTL (persistent, read-only) | Screen header data |

## 12. Database Analysis

### 12.1 TBLSTR -- School Table

Physical file holding the list of schools. Read to validate a single school code
(chained by school code) and, for the all-schools case, enumerated in sequence (READ
loop) to populate the work file. Read-only in this module.

### 12.2 STCMST -- Teacher Master

Physical file of teachers, keyed by teacher number (STCNUM 5 0). Chained after the
STC501 search to verify the found teacher; the name fields (STFNAM/STLNAM/STONAM) are
composed for display. Read-only in this module.

### 12.3 WRKDLC -- Work Delivery Selection (Multi-Member Work File, MMSRC)

Unique work file keyed by store (WSTORE 3 0) + department (WDEPT 3 0), with additional
payload fields from the physical definition. This module writes WSTORE = selected school
with the remaining key parts zero, deduplicated by CHAIN. Session isolation: private
member allocated by the controller (MBRGET/ADDMBR/OVRDBF), removed on cancel (ZAPMBR),
consumed by the batch job by member name. Automatic record locking while open.

### 12.4 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL {
        numeric SchoolCode
        string SchoolName
    }
    TEACHER_MASTER {
        numeric TeacherNumber
        string TeacherFirstName
        string TeacherMiddleName
        string TeacherLastName
        string TeacherName
    }
    WORK_DELIVERY_SELECTION {
        numeric StoreKey
        numeric DepartmentKey
    }
    SYSTEM_CONTROL {
        string CenteredHeaderText
        string ScreenName
        string SystemName
        string ShortName
    }
    MENU_PREREQUISITE {
        string MenuPrefix
        string MenuDefinition
        string JobDescription
    }
    SCHOOL ||--o| WORK_DELIVERY_SELECTION : "selection copies school code into"
    SYSTEM_CONTROL ||--|| WORK_DELIVERY_SELECTION : "headers the selection screen for"
```

(See the ERD document `STC619-ERD.md` for full entity definitions and design notes.)

## 13. Data Flow

```
Menu (Teacher Schedule Listing)
   |  (program call)
   v
STC619CL
   |-- MBRGET/ADDMBR/OVRDBF <--> WRKDLC member allocation
   |
   v
STC619 <--> STC619FM (screen I/O)
   ^    |
   |    +-- MENUCTL (read: header)
   |    +-- MENUPRF (read: menu context)
   |    +-- TBLSTR (read: school check; full scan for all-schools)
   |    +-- STCMST (read: found-teacher check and name)
   |    +-- WRKDLC (write: school selection rows on accept)
   |    +-- SST632 (Cmd03; writes selection rows itself)
   |    +-- STC501 (Cmd04; teacher search by name)
   |    +-- date utilities (schedule date/time validation)
   v
STC619CL
   |-- MENU16 (option 9322 -> job queue)
   |-- SBMJOB (TCH_CLS / TCH_SCH): (report year-month, teacher number, member name)
   |        |
   |        v
   |   STC618JQ (batch report; source not staged) <--> WRKDLC member
   |-- MSGJOBQ ('TCH_SCHED' / 'TCH_SCHEDU')
   v
User message queue (submission notification)
```

## 14. User Interface Analysis

### 14.1 SCRN1 -- Active Teachers Tching Schedule Printing (STC619FM)

| Item | Business meaning |
|---|---|
| Header: program ID, centered header, title "Active Teachers Tching Schedule Printing" (verbatim), Date/Time | Standard screen furniture; header from system control |
| Report month (year + month) | Required scope; validated against the current system month |
| School code + name/description output | Single school (validated) or "Multi-selected" (protected) or blank = all schools |
| Teacher name + teacher number output | Optional single-teacher scope, populated by the Cmd04 search |
| Schedule report date / time | Optional; both zero = immediate run |
| Error line (red) | All validation errors appear here |
| Cmd 01 = Return / Cmd 03 = MultiSchoolSelect / Cmd 04 = TeacherSearch / Cmd 05 = Accept Print | Command key labels |

Command keys: CF01 Return, CF03 MultiSchoolSelect, CF04 TeacherSearch, CF05 Accept Print.

## 15. Reports

| Item | Detail |
|---|---|
| Report | Active teachers' teaching schedule for the selected month, schools, and (optionally) teacher |
| Delivery | Background batch job, immediate or scheduled |
| Program | STC618JQ, parameters: report year-month, teacher number, WRKDLC member name |
| Job names | TCH_CLS / TCH_SCH (path-dependent); notification strings 'TCH_SCHED' / 'TCH_SCHEDU' |
| Job queue | System option 9322 (looked up via MENU16) |
| Report contents, layout | Unable to determine from source code (STC618JQ not staged) |

No printer file is referenced by the staged sources of this module (any printer file
would belong to STC618JQ).

## 16. External Interfaces

### 16.1 Program Calls

| Caller | Called program | Purpose | Availability |
|---|---|---|---|
| STC619CL | MBRGET | Free work-file member name | Not found (per batch instructions) |
| STC619CL | ADDMBR | Add member to WRKDLC | Not found (per batch instructions) |
| STC619CL | STC619 | Selection screen | Available |
| STC619CL | ZAPMBR | Remove member on cancel | Not found (per batch instructions) |
| STC619CL | MENU16 | Job queue lookup (option 9322) | Available (CTLSRC) |
| STC619CL | STC618JQ | Batch print (via SBMJOB) | Not found |
| STC619CL | MSGJOBQ | Job submission message | Available (CTLSRC) |
| STC619 | SST632 | School multi-selection; writes WRKDLC | Available |
| STC619 | STC501 | Teacher search by name | Available |
| STC619 | SGM527 | School-authority check -- commented-out code only | Available |
| STC619 | Date utilities (DAT508/DAT507/DAT505/IDATE/DAT506 family) | System date, conversion, schedule validation | Available |

Note: there is no SGM580 call anywhere in this module.

### 16.2 Display Files

| Display file | Record format | Role | Availability |
|---|---|---|---|
| STC619FM | SCRN1 | Selection screen | Available |
| SST632FM | (its own) | School multi-selection (belonging to SST632) | Available |
| STC501FM | (its own) | Teacher search (belonging to STC501) | Available |

## 17. Error Handling

- All screen errors show on the error line; the program returns to the screen -- it never
  aborts on validation errors.
- Error indicators highlight the offending field; indicator 24 switches the school field
  between editable and protected; indicator 27 gates the teacher-search command.
- Messages 01-11 defined; message 10 unused; message 11 unreachable (its check is
  commented out).
- Controller: cancel -> member deleted; accept -> unconditional job submission (no error
  path on the SBMJOB itself).

## 18. Security

- **No authority gate:** the controller does not call SGM580/GETUSR; access is limited
  only by menu reachability. This is a gap relative to sibling modules (S342 enforces
  SGM580; S341 also lacks it).
- The 02032 per-school authorisation (SCHUAL + SGM527) is commented out; message 11 is
  dead text.
- Session isolation: private WRKDLC member; the batch job reads only the member named in
  its parameters.
- No data-level school restriction is active in this module's staged sources.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu - Teacher Schedule Listing] --> CLP[STC619CL]
    CLP --> M1[MBRGET]
    CLP --> M2[ADDMBR]
    CLP --> RPG[STC619 selection screen]
    CLP --> Z[ZAPMBR on cancel]
    CLP --> MENU16[MENU16 job queue lookup]
    CLP --> MSGJOBQ[MSGJOBQ job message]
    CLP -->|SBMJOB batch| JQ[TCH_CLS or TCH_SCH job]
    JQ --> B[STC618JQ batch print - source not staged]
    RPG --> SST632[SST632 multi-school select]
    SST632 --> WF[WRKDLC work file]
    RPG --> WF
    RPG --> STC501[STC501 teacher search]
    RPG --> T1[TBLSTR school table]
    RPG --> T2[STCMST teacher master]
    RPG --> VAL[Date validation set]
```

| Level | Program | Called by |
|---|---|---|
| 0 | Menu | -- |
| 1 | STC619CL | Menu |
| 2 | MBRGET, ADDMBR, STC619, ZAPMBR, MENU16, MSGJOBQ, batch job (SBMJOB) | STC619CL |
| 3 | STC618JQ | Batch job |
| 3 | SST632, STC501, (SGM527 in commented code), date utilities | STC619 |
| 4 | WRKDLC, TBLSTR, STCMST, MENUCTL, MENUPRF (data) | STC619 / SST632 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[STC619CL controller] --> MEMC[Member management: MBRGET ADDMBR ZAPMBR]
    CLP --> R[STC619 screen program]
    R --> DF[STC619FM display file]
    R --> SCHC[SCHOOL TBLSTR]
    R --> TCHC[TEACHER_MASTER STCMST]
    R --> WF[WORK_DELIVERY_SELECTION WRKDLC]
    R --> SS[SST632 multi-school component]
    SS --> WF
    R --> TS[STC501 teacher search component]
    R --> DTU[Shared date utility set]
    CLP --> MQ[Job queue utilities: MENU16 MSGJOBQ]
    CLP --> BJ[Batch component: STC618JQ, source not staged]
    BJ --> WF
```

## 21. Logical Architecture

1. **Presentation**: STC619FM/SCRN1 selection screen; SST632FM and STC501FM sub-screens
   (external components).
2. **Application (interactive)**: STC619 -- validation, school/teacher selection,
   work-file population.
3. **Controller / coordination**: STC619CL -- member lifecycle, job queue resolution, job
   submission, user notification. (No authentication layer.)
4. **Batch**: STC618JQ -- the actual schedule listing (outside staged sources).
5. **Shared services**: MBRGET/ADDMBR/ZAPMBR (member management), date utilities,
   MENU16/MSGJOBQ (job services), MENUCTL (screen control), MENUPRF (menu context).

Coupling: positional call parameters plus the work-file member name as the data hand-off
to the batch component.

## 22. Diagram Index

| Figure | Title | In this document | Also in |
|---|---|---|---|
| fig1 | Process Flow | Section 5.2 | BR Wiki Section 5 |
| fig2 | Component Dependency | Section 20 | -- |
| fig3 | Call Hierarchy | Section 19 | -- |
| fig4 | ERD | Section 12.4 | ERD document |

## 23. Technical Observations

### 23.1 Code Complexity

- Moderate: 426-line RPG with two main subroutines (CHKSTR, WRTDTA); the all-schools
  READ loop in WRTDTA is the only scan loop. The CL controller is a straightforward
  allocate -> screen -> submit structure.
- The 02032 change set left a large commented-out block in place rather than removing it.

### 23.2 Notable Patterns

- Multi-member work file as the session/data hand-off to the batch job (MBRGET -> ADDMBR
  -> OVRDBF -> member name in the batch call -> ZAPMBR on cancel) -- same family pattern
  as STC598/STC671.
- Two mutually exclusive school-input modes (manual code vs multi-select) coordinated by a
  single indicator (24) that also drives display write-protection.
- Teacher scope travels as a scalar parameter while school scope travels via the work
  file -- two different hand-off mechanisms in one request.

### 23.3 Missing Documentation

- STC618JQ (batch print) has no staged source; report layout, source files read, and scope
  application inside the job are undocumented.
- MBRGET/ADDMBR/ZAPMBR are marked "Not found" per the batch instructions although the
  local staging mirror lists them as saved (discrepancy recorded).
- The batch program number (STC618JQ) does not match the module number (STC619); no
  documentation explains the relationship.

### 23.4 Commented-out / removed code

- STC619.RPG line 17: the SCHUAL F-spec (02032) carries a comment marker -- the
  authorised-schools file is never opened.
- STC619.RPG around lines 307-313: the 02032 authorisation block (chain SCHUAL, *IN97
  check, MOVEL *BLANK OUTCDA, CALL SGM527 with OUTCDA) is commented out. Consequence:
  OUTCDA is never 'Y', so the live guard at line 314 (`OUTCDA IFEQ 'Y'`) can never pass,
  and message 11 ("not authorised to access this school") is unreachable.
- STC619.RPG line 102: a 02032 start-up assignment (`Z-ADD WTCNUM MTCNUM`) is commented
  out; the equivalent live assignment occurs in WRTDTA at line 272.
- Message 10 is defined but never referenced.
- The DSPF screen title "Active Teachers Tching Schedule Printing" contains a verbatim
  typo ("Tching").

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| TBLSTR | Read (chain + read loop) | Available |
| STCMST | Read (chain) | Available |
| MENUCTL | Read (chain, UC) | Available (CTLSRC) |
| MENUPRF | Read (chain) | Available (CTLSRC) |
| WRKDLC | Update (auto-locked; private member) | Available (MMSRC) |
| SCHUAL | None (F-spec commented out) | Available |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| MBRGET | Member name allocation | Not found |
| ADDMBR | Add work-file member | Not found |
| ZAPMBR | Remove work-file member | Not found |
| STC619 | Selection screen | Available |
| SST632 | School multi-selection | Available |
| STC501 | Teacher search by name | Available |
| STC618JQ | Batch print | Not found |
| MENU16 | Job queue lookup | Available (CTLSRC) |
| MSGJOBQ | Job submission message | Available (CTLSRC) |
| SGM527 | School-authority check (commented code only) | Available |
| Date utilities (DAT508/DAT507/DAT505/IDATE/DAT506 family) | Schedule validation | Available |

### A.3 Display Files

| Display file | Availability |
|---|---|
| STC619FM | Available |
| SST632FM (owned by SST632) | Available |
| STC501FM (owned by STC501) | Available |

### A.4 Printer Files

None referenced by the staged sources of this module (any printer file belongs to
STC618JQ, which is not staged).

### A.5 Summary

- Database files: 6 (5 read, 1 update; 1 file spec commented out)
- Programs called: 11+ distinct (4 not found: MBRGET, ADDMBR, ZAPMBR, STC618JQ)
- Display files: 1 (plus 2 owned by callees)
- Printer files: 0

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| STC619CL.CLP | (staged) | 01_SOURCE_FILE\STC619_Teacher_Schedule_Listing\STC619CL.CLP |
| STC619.RPG | 426 | 01_SOURCE_FILE\STC619_Teacher_Schedule_Listing\STC619.RPG |
| STC619FM.DSPF | (staged) | 01_SOURCE_FILE\STC619_Teacher_Schedule_Listing\STC619FM.DSPF |

Full text is in the staged source folder; no changes were made to the sources.

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 functional specification generated from staged sources per S301-S350 batch build instructions |

## Appendix D: Program Call Matrix

### D.1 STC619CL (7 called programs)

| Call target | Purpose | Where staged |
|---|---|---|
| MBRGET | Free member name | Not found (per batch instructions; mirror file _SUBPROGRAMS\MBRGET.rpg exists) |
| ADDMBR | Add WRKDLC member | Not found (per batch instructions; mirror file _SUBPROGRAMS\ADDMBR.clp exists) |
| STC619 | Selection screen | 01_SOURCE_FILE\STC619_Teacher_Schedule_Listing\ |
| ZAPMBR | Remove member on cancel | Not found (per batch instructions; mirror file _SUBPROGRAMS\ZAPMBR.clp exists) |
| MENU16 | Job queue lookup (option 9322) | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\MENU16.rpg (CTLSRC utility) |
| STC618JQ | Batch print (via SBMJOB) | Not found |
| MSGJOBQ | Job submission message | 01_SOURCE_FILE\_SUBPROGRAMS\MSGJOBQ\MSGJOBQ.CLP (CTLSRC) |

### D.2 STC619 (external calls; 1 in commented code)

| Call target | Purpose | Where staged |
|---|---|---|
| SST632 | School multi-selection (Cmd03) | 01_SOURCE_FILE\_SUBPROGRAMS\SST632.rpg |
| STC501 | Teacher search (Cmd04) | 01_SOURCE_FILE\_SUBPROGRAMS\STC501.rpg (SAVED per README) |
| SGM527 | School-authority check (commented out, 02032) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM527.rpg |
| Date utilities | Schedule validation | 01_SOURCE_FILE\_SUBPROGRAMS\ (DAT505/DAT506/DAT507/DAT508/IDATE) |

### D.3 Summary Statistics

- Total distinct external programs: 11+ (excluding the shared date-utility set count)
- Not found: 4 (MBRGET, ADDMBR, ZAPMBR, STC618JQ)
- Commented-out call sites: 1 (SGM527, 02032)
