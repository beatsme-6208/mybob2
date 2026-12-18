# SST957 -- To Remind Exam Schedule
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | To be rendered separately | Section 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | To be rendered separately | Section 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | To be rendered separately | Section 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A / 12.7 |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

The To Remind Exam Schedule module (SST957) lets an authorised user list upcoming exam
schedule entries for an exam period (optionally narrowed by exam code and exam centre),
mark a schedule batch for an SMS reminder, and hand the selected batch to a controller
chain that submits the SMS sending programs in batch.

The screen is a subfile listing (11 rows per page) of scheduled exam batches with exam
date, code, name, centre, batch number, start/end times, and candidate count. Rows are
limited to schedule status 'S' inside the period window (1st to 31st of the entered
month) and to schools the signed-in user is authorised for (per-row check). In the Sel
column the user keys 'I' to view a row's detail (SXM542) or 'X' to select it; Cmd07
(Accept) returns the batch number of the first 'X'-marked row to the controller, which
then prepares per-batch work-file members and calls SST958 (SMS sender) and, on success,
SST895, before cleaning up.

The module targets the OPM (Open Production Library) compilation environment on IBM i
(AS/400) and uses classic fixed-format RPG III with command-key driven processing.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SST957CL.CLP | CL controller (auth, launch, SMS chain, cleanup) | 01_SOURCE_FILE\SST957_To_Remind_Exam_Schedule\SST957CL.CLP |
| SST957.RPG | Main RPG program | 01_SOURCE_FILE\SST957_To_Remind_Exam_Schedule\SST957.RPG |
| SST957FM.DSPF | Display file (SCRN1/SCRN2/SCRN3) | 01_SOURCE_FILE\SST957_To_Remind_Exam_Schedule\SST957FM.DSPF |
| MENUPRF.pf | User Profile Preferences layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf |
| TBLSTR.pf | School Master layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf |
| MENUCTL.pf | System Control layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| DAT506.rpg | Year-range date check (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg |

### 1.2 Scope

**In scope:** everything done by SST957CL and SST957 with the staged sources, including
the authentication gate, the subfile listing and filters, the validation chain, the
selection model, and the controller's SMS submission and cleanup chain.

**Out of scope (source not staged, marked Not found in Appendix A):** the SMS sending
program SST958, the follow-on program SST895, the exam code search SXM505, the schedule
detail viewer SXM542, the member utilities MBRGET/ADDMBR/ZAPMBR, the work-file definitions
(WRKLBL/WRKLBLL1/WRKFIL), and the physical file definitions of SXMSDHL3, SXMSDD, SGMEXM,
and SGMEXML1.

---

## 2. Program Overview

### 2.1 SST957CL -- CL Controller

The controller performs three jobs: the entry security check, the launch of the screen
program, and the post-selection SMS submission chain.

1. Retrieves the current IBM i user profile (RTVUSRPRF).
2. Calls the shared School User authentication program SGM580 with program type 'SCH',
   minimum access level 1, and the program name 'SST957'. If the check returns anything
   other than 'OK', the program ends immediately and silently.
3. Calls SST957 passing a batch-number variable and a status variable.
4. If the status returned is not 'OK', ends without further action.
5. If 'OK': obtains a work-file member name (MBRGET), creates members in WRKLBL, WRKLBLL1
   (via ADDLFMBR, the logical-member utility), and WRKFIL (ADDMBR), overrides the three
   files to the new member (SHARE(*YES)), calls SST958 with the batch number and message
   variables, and -- if SST958 returns 'OK' -- calls SST895 with the same message
   variables.
6. At the end: removes all overrides (DLTOVR *ALL) and zeroes the three work members
   (ZAPMBR).

Called programs: SGM580, SST957, MBRGET, ADDMBR, ADDLFMBR, SST958, SST895, ZAPMBR.

### 2.2 SST957 -- To Remind Exam Schedule RPG

A fixed-format OPM RPG program (377 lines staged). Main characteristics:

- Opens the work-station display file SST957FM and the database files MENUCTL (system
  header), MENUPRF (user profile preferences), SXMSDHL3 (exam schedule listing), SXMSDD
  (exam schedule detail), SGMEXML1 (exam code lookup), SGMEXM (exam master), TBLSTR
  (school master). All database files are opened for input only.
- Accepts two parameters: the batch-number output field (WXSBCH) and the 2-character
  status field (WSTS, 'KA' exit / 'OK' selected).
- Resolves the internal user number from MENUPRF (0 when the profile is unknown).
- Reads the system control record; gets the current date with century (DATE10) and
  converts it (DAT507); defaults the exam period to the current year-month and computes
  the listing window (1st to 31st of the month).
- Defines a two-field key list (KEYFDS) that is never used in the staged source.
- Enters a main loop (EXFMT on SCRN1 with subfile SCRN2) routing on the command keys and
  the change indicator.
- Contains 2 subroutines: NEWOPT (reposition and reload) and LDSFLE (load one page of
  subfile rows with filters, authority checks, and candidate counting).
- Contains a compile-time error message table with 15 elements; 6 messages are assigned
  (see Section 17).

### 2.3 SST957FM -- Display File

Three record formats:

- **SCRN1** (control record, SFLCTL of SCRN2, SFLSIZ 12 / SFLPAG 11): header 'SST957',
  centred system name (row 1), 'Date:' + current date (row 1), title 'Send SMS To Remind
  Exam Schedule' (row 2), 'Time:' + current time (row 2), subfile column headers (rows
  8-9), and the three search fields: Exam Period (YYYYMM, row 4), Exam Code (row 5),
  Exam Centre (row 6) with resolved-name output fields. Command keys: CF01 (Cmd01),
  CF07 (Cmd07), CF02 (Cmd02), CHANGE(02) change detection.
- **SCRN2** (subfile detail row): Sel (1 char, check-validated), Exam Date (displayed
  day/month/year), Exam Code, Exam Name (21 chars), Centre short name, Batch number,
  Start Time, End Time, No.Of candidates.
- **SCRN3** (overlay): error message line (row 21, red), screen footer from System Control
  (row 22), and command-key labels: 'Cmd 01 = Return', '''I'' - View Details',
  'Cmd 07 = Accept', 'Cmd 02 = Search Exam', '''X'' - Sel rec to send SMS', 'Roll keys
  To Page'.

---

## 3. Functional Specification

### 3.1 SST957CL -- User Authentication and Program Launch

When the user selects the module from the menu, the controller retrieves the IBM i user
profile and calls SGM580 (program type 'SCH', minimum level 1, program name 'SST957'). If
the returned code is not 'OK', the program ends without any message. Otherwise SST957 is
launched with the batch-number and status variables.

Business effect: only registered school users at level 1 or higher ever see the screen;
everyone else is returned to the menu silently.

### 3.2 SST957 -- Mainline Initialisation (before the loop)

Before the screen first appears, the program:

1. Opens/reads/closes the system control record for the screen header text.
2. Resolves the internal user number: chains MENUPRF by the signed-in user profile; if
   found, the user number comes from the profile record; if not found, it is 0.
3. Calls DATE10 for the current date with century and DAT507 to convert it; derives the
   current year-month (CURDTE / 100) as the default Exam Period.
4. Computes the listing window: start = period * 100 + 1 (the 1st of the month), end =
   start + 30 days (the 31st).
5. Sets the initial status to 'KA' (exit without selection), defines the (unused) KEYFDS
   key list, and runs NEWOPT to position and load the first page of the subfile.

### 3.3 SST957 -- SCRN1/SCRN2 Command Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (Return) | Exit | Sets status 'KA' and ends; the controller skips the SMS chain. |
| Cmd02 (Search Exam) | Exam code search | Calls SXM505 passing the Exam Code field. If a code is returned, the exam name and course base number are resolved from the exam master (best effort). The screen then reloads the subfile (change path). |
| Cmd07 (Accept) | Accept selection | After the validation chain and the Sel-value scan, returns the batch number of the first 'X'-marked row with status 'OK' and ends. With no 'X' row, returns to the screen. |
| Enter with field changes | Reload | The validation chain runs on the new values; if they pass, NEWOPT reloads the subfile. |
| Roll-Up | Next page | Loads the next page of subfile rows. |
| Enter (no changes) | Process Sel marks | Scans subfile rows: invalid Sel values are cleared with an error message; 'I' rows open the detail viewer (SXM542) and are cleared; 'X' rows are counted. |

### 3.4 SST957 -- Enter Validation Chain

On every screen pass the following checks run in strict order. Any failure shows the
corresponding message on the error line, highlights the field at fault, and returns to the
screen.

1. **Exam Period not blank** -- else "Exam Period must not be blank."
2. **Exam Period valid** -- the period's first day (converted to day/month/year) is
   checked as a real calendar date by SGM525; else "Exam Period not valid, please
   check."
3. **Year range** -- DAT506 checks the year range and writes its own message into the
   error line when it rejects the date.
4. **Exam Code exists (when entered)** -- chained through the exam-code lookup; else
   "Exam Code does not exist, please check." On success the exam number, exam name, and
   course base number are resolved.
5. **Exam Centre exists (when entered)** -- chained against the School Master; else
   "Exam centre not valid, please check." On success the centre name is displayed.
6. **Exam Centre authority** -- SGM527 checks the user against the entered centre; else
   "You are not authorised to access this exam centre records."

If the period was re-keyed, the listing window (start/end) is recomputed from it.

### 3.5 SST957 -- Subfile Load (NEWOPT / LDSFLE)

NEWOPT positions the schedule listing read at the window start and clears the subfile
counters; LDSFLE then loads up to one page (11 rows):

- Reads the exam schedule listing forward from the positioned point.
- Skips rows whose schedule status is not 'S'.
- Skips rows whose exam date is after the window end.
- Skips rows whose exam number does not match the entered exam filter (when set).
- Skips rows whose school number does not match the entered centre filter (when set).
- For each surviving row: converts the exam date for display, checks per-row authority
  with SGM527 (skips silently if not authorised), resolves the centre short name (best
  effort) and the exam name/short code from the exam master (best effort), sets start and
  end times, and counts candidate detail rows (SXMSDD status 'S') for the batch.
- Writes the row to the subfile with a blank Sel flag.

When the end of file is reached the page load stops (no wrap-around).

### 3.6 SST957 -- Sel Processing and Accept

After validation, the program scans the loaded subfile rows:

- **Sel not 'I', not 'X', not blank:** the value is cleared on the row and the message
  "Please key in X=SELECT and I=VIEW Detail only." is queued for the next screen pass.
- **Sel = 'I':** the detail viewer SXM542 is called for the row's batch number with the
  course base number, a "cannot select" option flag ('2'), and an exam type flag ('1').
  Three further parameters (report time, from date, to date) are passed but never assigned
  in this program. The Sel flag is cleared on the row afterwards.
- **Sel = 'X':** the row is counted (the counter itself is not used elsewhere).

If Cmd07 was pressed, a second scan finds the FIRST row marked 'X': its batch number is
copied to the output parameter, the status is set to 'OK', and the program ends. Any
other path returns to the screen.

### 3.7 SST957CL -- SMS Submission Chain (after status 'OK')

1. MBRGET obtains a member name.
2. ADDMBR creates the member in WRKLBL; ADDLFMBR adds it to the WRKLBLL1 logical; ADDMBR
   creates it in WRKFIL.
3. OVRDBF overrides all three files to the member (SHARE(*YES)).
4. SST958 is called with the selected batch number and message-source variables.
5. If SST958 returns 'OK', SST895 is called with the message variables.
6. Cleanup: DLTOVR *ALL, then ZAPMBR zeroes the three members.

The internal behaviour of SST958, SST895, MBRGET, ADDMBR, and ZAPMBR is Unable to
determine from source code (those programs are not staged).

---

## 4. Logical Application Structure

```
SST957CL (CL controller)
 |-- SGM580            School User authentication (type SCH, MINLVL = 1)
 |-- SST957            Main screen program (returns batch number + status)
 |-- [only if status = OK]
 |    |-- MBRGET       Work-file member name          (not staged)
 |    |-- ADDMBR       Create WRKLBL / WRKFIL members (not staged)
 |    |-- ADDLFMBR     Add WRKLBLL1 logical member    (staged in _SUBPROGRAMS)
 |    |-- OVRDBF       Override WRKLBL/WRKLBLL1/WRKFIL to the member
 |    |-- SST958       Batch SMS sending              (not staged)
 |    |-- SST895       Follow-on program (only if SST958 = OK)  (not staged)
 |    |-- ZAPMBR       Zero the three members         (not staged)
 |-- SST957 internals
      |-- SCRN1/2/3    Search fields + subfile listing + error/footer overlay
      |-- Cmd01        Exit (status KA)
      |-- Cmd02        Exam code search (SXM505)
      |-- Cmd07        Accept -> first X row batch (status OK)
      |-- Enter        Validation chain + Sel processing + reload
      |-- Roll         Next page of subfile
      |-- Validation references
      |    |-- SGMEXML1 / SGMEXM  Exam code lookup / Exam master
      |    |-- TBLSTR             School Master
      |    |-- SGM527             Per-row and filter authority check
      |    |-- SGM525 / DAT506    Date validity / year range
      |-- Listing sources
      |    |-- SXMSDHL3  Exam schedule listing (status S, date window)
      |    |-- SXMSDD    Exam schedule detail (candidate count)
      |-- Utilities
           |-- DATE10, DAT507  Current date / format conversion
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects "To Remind Exam Schedule" from the menu. SST957CL runs the SGM580
   School User check (type 'SCH', minimum level 1). On failure the program ends silently.
2. SST957 resolves the internal user number, reads the header text, defaults the exam
   period to the current month, and loads the first subfile page (scheduled rows in the
   window, authorised schools only, with candidate counts).
3. The user narrows the list (period / exam code via Cmd02 / exam centre) or marks rows:
   'I' for detail (SXM542), 'X' for SMS selection.
4. Cmd07 (Accept) validates, scans the Sel values, and returns the first 'X'-marked batch
   number with status 'OK'.
5. The controller (on 'OK') prepares the work files and submits SST958 (and SST895 on
   success), then cleans up. On any other status the controller ends without sending.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: To Remind Exam Schedule] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SST957: resolve user number, default period to current month]
    D --> E[Load subfile: schedule rows status S, date inside period window, authorised schools only]
    E --> F[SCRN1/SCRN2: search fields plus subfile list open]
    F --> G{User action}
    G -- Cmd01 Return --> H[Status KA, end, controller skips send]
    G -- Cmd02 Search Exam --> I[Open exam code search SXM505, fill exam code] --> J
    G -- Enter or Cmd07 --> J{Exam Period present, valid, in year range?}
    J -- no --> K[Error on period, highlight, redisplay] --> F
    J -- yes --> L{Exam Code entered and exists?}
    L -- no --> M[Error: Exam Code does not exist] --> F
    L -- yes --> N{Exam Centre entered, exists, and user authorised?}
    N -- no --> O[Error: centre invalid or not authorised] --> F
    N -- yes --> P{Field changed or search used?}
    P -- yes --> Q[Reload subfile with new criteria] --> F
    P -- no --> R{Sel values valid X or I or blank?}
    R -- no --> S[Clear invalid Sel, show X=SELECT I=VIEW message] --> F
    R -- yes --> T{Any row marked I?}
    T -- yes --> U[Call SXM542 detail viewer for that batch, clear Sel] --> F
    T -- no --> V{Cmd07 pressed?}
    V -- no --> F
    V -- yes --> W{Any row marked X?}
    W -- no --> F
    W -- yes --> X[Return first X row batch number, status OK]
    X --> Y{Controller: status OK?}
    Y -- no --> Z[End without sending]
    Y -- yes --> AA[Create work file members, override, call SST958 batch SMS, then SST895 on OK, cleanup and zero members]
```

---

## 6. Decision Logic

### 6.1 Exit vs Accept

Both keys end the program, but the status differs: Cmd01 sets 'KA' (controller skips the
SMS chain); Cmd07 sets 'OK' only when at least one 'X'-marked row exists (the controller
then runs the chain). With no 'X' row, Cmd07 falls back to the screen.

### 6.2 First-X-Wins

The accept scan stops at the first 'X'-marked subfile row (lowest row number). Later
marks are ignored -- one batch per session.

### 6.3 Reload vs Process

The change indicator (shared with Cmd02) decides the path after validation: on -> reload
the subfile with the current criteria; off -> process the Sel marks.

### 6.4 Row Filtering

A listing row survives only if: status 'S'; exam date <= window end (the read starts at
the window start); exam filter match (when set); centre filter match (when set); and
SGM527 authority for the row's school. Failures skip the row silently.

### 6.5 Date Validity

SGM525 receives the period's first day (day/month/year) and returns 'Y' if invalid
(calendar check). DAT506 then checks the year range and writes its own message on
rejection. Both failures abort with the field highlighted.

---

## 7. State Transitions

The module has two working flags (the status and the allow-selection semantics are simple)
and one screen.

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Listing loaded | Subfile shows the current criteria's rows | Program start; after every reload; after every validation failure | Any user action |
| Sel marked | One or more rows carry 'X' or 'I' | User keys Sel values | Cmd07 accept scan; reload; Cmd01 |
| Detail viewed | SXM542 returned, Sel cleared | Sel = 'I' + Enter | Next user action |
| Batch selected | Status 'OK', batch number set | Cmd07 with an 'X' row | Controller chain completes |
| Program ended | Return to menu (status 'KA' or 'OK') | Cmd01; Cmd07 with 'X'; SGM580 failure in controller | -- |

Screen state note: after a failed validation the fields remain as entered so the user can
correct and retry; the Sel marks survive reloads only while the same subfile rows remain
loaded (a reload re-queries the listing and rewrites blank Sel flags).

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki). Rule text in business language; the
evidence reference identifies the staged source location.

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL controller
retrieves the IBM i user profile and calls SGM580 (program type 'SCH', minimum level 1,
program name 'SST957') before launching SST957. If the check fails, the program ends
silently with no message.

Source: SST957CL.CLP lines 27-31.

### BR-002: Access Level Minimum of 1 Required

The minimum access level required to use this module is 1, fixed in the controller
program. It cannot be changed without a source code change and recompile.

Source: SST957CL.CLP line 10 (DCL &MINLVL VALUE(1)).

### BR-003: Signed-In User Profile Resolves to an Internal User Number

On startup the module looks up the signed-in user profile in the User Profile Preferences
file (MENUPRF). If the profile is registered, its user number becomes the internal user
number used for all exam-centre authority checks; if not registered, the number is 0.

Source: SST957.RPG lines 32-33, 43-45.

### BR-004: Exam Period Defaults to the Current Month

The Exam Period field (YYYYMM) defaults to the current system year-month. The listing
window runs from the 1st to the 31st of the entered month (start = YYYYMM01; end = start
+ 30 days).

Source: SST957.RPG lines 48-65 and 144-149.

### BR-005: Exam Period Must Not Be Blank on Every Enter

On every screen refresh the Exam Period must be entered; otherwise "Exam Period must not
be blank." is shown and the field highlighted.

Source: SST957.RPG lines 105-108.

### BR-006: Exam Period Must Be a Valid Calendar Period and Within the Allowed Year Range

The period's first day is validated as a real calendar date by SGM525 ("Exam Period not
valid, please check." on failure); DAT506 then checks the year range and writes its own
message into the error line when it rejects the date.

Source: SST957.RPG lines 110-142.

### BR-007: Exam Code Filter Is Optional but Must Exist

If an Exam Code is entered, it must exist in the Exam Master (via the exam-code logical).
The exam number, name, and course base number are then resolved. Otherwise "Exam Code does
not exist, please check."

Source: SST957.RPG lines 155-170.

### BR-008: Exam Centre Filter Is Optional but Must Exist

If an Exam Centre (school number) is entered, it must exist in the School Master; the
centre name is displayed. Otherwise "Exam centre not valid, please check."

Source: SST957.RPG lines 173-181.

### BR-009: User Must Be Authorised for the Entered Exam Centre

SGM527 checks the user against the entered centre; otherwise "You are not authorised to
access this exam centre records."

Source: SST957.RPG lines 183-194.

### BR-010: The Listing Shows Only Scheduled Rows Inside the Period Window the User May See

Subfile rows require status 'S', exam date within the window (read positioned at the
window start), code/centre filter matches when given, and per-row SGM527 authority (rows
for unauthorised schools are skipped silently).

Source: SST957.RPG subroutine LDSFLE lines 287-358.

### BR-011: Candidate Count Comes from the Schedule Detail Rows

For each listed batch, detail records (SXMSDD) with status 'S' are counted and shown in
the No.Of column.

Source: SST957.RPG lines 341-350.

### BR-012: Exam Code Search (Cmd02) Fills the Exam Code

Cmd02 opens SXM505; a picked code fills the Exam Code field and resolves the exam name and
course base number. SXM505's own layout: Unable to determine from source code (not staged).

Source: SST957.RPG lines 90-101.

### BR-013: Sel Column Accepts Only X, I, or Blank

Any other value is cleared on the row with "Please key in X=SELECT and I=VIEW Detail
only." shown on the next pass.

Source: SST957.RPG lines 220-228; error table line 374.

### BR-014: Sel = I Opens the Schedule Detail Viewer

SXM542 is called with the row's batch number, the course base number, option '2' (cannot
select), and exam type '1'; three parameters (report time, from date, to date) are passed
but never assigned. The Sel flag is cleared afterwards. SXM542 internals: Unable to
determine from source code (not staged).

Source: SST957.RPG lines 230-243.

### BR-015: Cmd07 (Accept) Returns the First X-Marked Batch and Lets the Controller Send

The first 'X'-marked row's batch number is copied to the output parameter and the status
set to 'OK'; the controller continues only on 'OK'.

Source: SST957.RPG lines 250-267; SST957CL.CLP lines 34-36.

### BR-016: Only One Schedule Batch Is Sent Per Session

Later 'X' marks are ignored; the module cannot queue several batches for one SMS run.

Source: SST957.RPG lines 253-263 (loop ends at the first 'X' row).

### BR-017: Controller Prepares Per-Batch Work Files and Submits the SMS Chain

On 'OK': member name from MBRGET; members created in WRKLBL / WRKLBLL1 / WRKFIL; overrides
set; SST958 called with the batch number; SST895 called if SST958 returns 'OK'; cleanup
removes overrides and zeroes the members. SST958/SST895/MBRGET/ADDMBR/ZAPMBR internals:
Unable to determine from source code (not staged).

Source: SST957CL.CLP lines 38-56.

### BR-018: Cmd01 (Return) Exits Without Sending

Status 'KA'; the controller skips the chain.

Source: SST957.RPG lines 82-86; SST957CL.CLP lines 34-36.

### BR-019: Change Detection Reloads the Listing

A field change (or a Cmd02 return) triggers validation on the new values and, if they
pass, a subfile reload with the new criteria.

Source: SST957FM.DSPF CHANGE(02); SST957.RPG lines 196-202.

---

## 9. User Stories

Full stories (also in the User Stories document). Acceptance criteria are testable and
traceable to the staged source.

### US-001 | Secure Access to the Exam Schedule Reminder

**As a** School administration user,
**I want to** be sure that only authorised staff can open the exam schedule reminder,
**so that** exam schedules and candidate information are only visible to authorised staff.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (program type 'SCH'), then only users with
  a School User account and access level 1 or higher are allowed in.
- Given an authorised user passes the access check, then the internal user number is
  resolved from the user profile and the schedule screen opens.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.
- Given a user is authorised overall but not for a particular school, then schedule rows
  for that school never appear in the listing, and entering that school as the Exam Centre
  filter raises the "not authorised" error.

**Business Rules Covered:** BR-001, BR-002, BR-003, BR-009, BR-010

### US-002 | List Upcoming Exam Schedules for a Period

**As a** Exam administration user,
**I want to** list the exam schedule entries for an exam period, optionally narrowed by
exam code and exam centre,
**so that** I can see which exam batches are coming up and which ones need an SMS
reminder.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I open the module, then the Exam Period defaults to the current year-month and
  the listing shows scheduled rows (status 'S') with exam dates between the 1st and 31st
  of that month, for schools I am authorised for.
- Given each listed row, then the screen shows the Sel flag, exam date (day/month/year),
  exam code, exam name, centre short name, batch number, start time, end time, and
  candidate count.
- Given I re-key the Exam Period and press Enter, then the period is validated (not
  blank; valid calendar period; allowed year range) and the listing reloads from the new
  period's 1st.
- Given the period is blank, then "Exam Period must not be blank." is shown.
- Given a non-existent Exam Code, then "Exam Code does not exist, please check." is
  shown; given a non-existent Exam Centre, then "Exam centre not valid, please check.";
  given an unauthorised centre, then "You are not authorised to access this exam centre
  records."
- Given I change any field and press Enter, then the listing reloads with the new
  criteria.

**Business Rules Covered:** BR-004 to BR-011, BR-019

### US-003 | Search the Exam Code

**As a** Exam administration user,
**I want to** look up the exam code from a search screen instead of remembering it,
**so that** I can narrow the schedule listing to one exam.

**Priority:** P1 -- Should Have | **Confidence:** Medium (SXM505 not staged)

**Acceptance Criteria**

- Given I press Cmd02 (Search Exam), then the exam code search program (SXM505) opens.
- Given I pick an exam code, then the Exam Code field is filled, the exam name is
  resolved, and the listing reloads.
- Given I cancel, then nothing changes.
- Given the search program's layout: Unable to determine from source code (SXM505 not
  staged).

**Business Rules Covered:** BR-012, BR-019

### US-004 | View Schedule Detail for a Row

**As a** Exam administration user,
**I want to** view the detail of a scheduled exam batch directly from the list,
**so that** I can check its content before deciding to send the SMS reminder.

**Priority:** P1 -- Should Have | **Confidence:** Medium (SXM542 not staged)

**Acceptance Criteria**

- Given I key 'I' in the Sel column and press Enter, then the detail viewer (SXM542)
  opens for that batch with the course base number and a "cannot select" option flag.
- Given the viewer returns, then the Sel flag is cleared.
- Given any other Sel value, then it is cleared and "Please key in X=SELECT and I=VIEW
  Detail only." is shown.
- Given the viewer internals: Unable to determine from source code (SXM542 not staged);
  note that three viewer parameters are never assigned by this module.

**Business Rules Covered:** BR-013, BR-014

### US-005 | Select a Schedule Batch for the SMS Reminder

**As a** Exam administration user,
**I want to** mark the exam schedule batch I want to remind by SMS,
**so that** the system sends the reminder for that batch.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I key 'X' on a row, then the row stays marked.
- Given I press Cmd07 with at least one 'X' row, then the first 'X' row's batch number is
  returned and the module ends with status 'OK'.
- Given I press Cmd07 with no 'X' row, then nothing is sent and I return to the screen.
- Given I mark several rows, then only the top-most is used.
- Given I press Cmd01 at any time, then nothing is sent.

**Business Rules Covered:** BR-013, BR-015, BR-016, BR-018

### US-006 | Batch SMS Reminder Submission and Cleanup

**As a** Exam administration user,
**I want to** the selected batch to be handed to the SMS sending chain automatically
after I accept,
**so that** the reminder is dispatched in the background without further steps.

**Priority:** P0 -- Must Have | **Confidence:** Low (SST958/SST895 not staged)

**Acceptance Criteria**

- Given status 'OK', then the controller creates the work-file members, overrides the
  files, and calls SST958 with the batch number.
- Given SST958 returns 'OK', then SST895 is called.
- Given any other status, then the controller ends without touching work files.
- Given the chain finishes, then overrides are removed and the members zeroed.
- Given the SMS content and the chain internals: Unable to determine from source code
  (programs not staged).

**Business Rules Covered:** BR-017, BR-018

---

## 9A. Embedded ERD (Business View)

> **Module:** To Remind Exam Schedule (SST957CL / SST957)
> **Physical Files:** SXMSDHL3, SXMSDD, SGMEXM, SGMEXML1, TBLSTR, MENUPRF, MENUCTL,
> WRKLBL, WRKLBLL1, WRKFIL

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Schedule Listing | SXMSDHL3 | SCSRC | Keyed; read positioned at the period start date | Central -- subfile rows are read from it (status 'S', date window, filters) |
| Exam Schedule Detail | SXMSDD | SCSRC | Batch number | Candidate counting per batch (detail rows with status 'S') |
| Exam Master | SGMEXM | SCSRC | Exam number | Exam name / short code resolution for listed rows |
| Exam Code Lookup | SGMEXML1 | SCSRC | Exam code (8 chars) -- logical over the exam master family | Exam code filter validation; exam number, name, course base resolution |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number (STRNUM) | Exam centre validation, centre name, centre short name |
| User Profile Preferences | MENUPRF | CTLSRC | User profile (MENPRF) | Resolves the signed-in profile to the internal user number |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| Work Label File | WRKLBL | -- | Multi-member (member per run) | Controller work file; member created and zeroed per session |
| Work Label Logical | WRKLBLL1 | -- | Multi-member logical over WRKLBL | Controller work file |
| Work File | WRKFIL | -- | Multi-member (member per run) | Controller work file; member created and zeroed per session |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE_LISTING {
        numeric ScheduleBatchNumber
        numeric ExamDate
        numeric ExamNumber
        numeric SchoolNumber
        string ScheduleStatus
        numeric StartTime
        numeric EndTime
    }
    EXAM_SCHEDULE_DETAIL {
        numeric ScheduleBatchNumber FK
        string DetailStatus
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamShortCode
        string ExamName
        numeric CourseBaseNumber
    }
    EXAM_CODE_LOOKUP {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
        numeric CourseBaseNumber
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
        string ShortName
    }
    USER_PROFILE_PREFS {
        string UserProfile PK
        numeric UserNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_SCHEDULE_LISTING ||--o{ EXAM_SCHEDULE_DETAIL : "batch has details"
    EXAM_SCHEDULE_LISTING }o--|| EXAM_MASTER : "references exam"
    EXAM_SCHEDULE_LISTING }o--|| SCHOOL_MASTER : "held at centre"
    EXAM_CODE_LOOKUP ||--|| EXAM_MASTER : "code view over exam master"
    USER_PROFILE_PREFS ||--o{ EXAM_SCHEDULE_LISTING : "authority filters rows for"
    SYSTEM_CONTROL ||--o{ EXAM_SCHEDULE_LISTING : "screen header for"
```

> **Rendering note:** EXAM_CODE_LOOKUP represents the SGMEXML1 logical file, a code-keyed
> view over the exam master family; the USER_PROFILE_PREFS relationship is an
> application-level authority filter (SGM527), not a database relationship.

### 9A.3 Entity Definitions

#### 9A.3.1 Exam Schedule Listing (SXMSDHL3)

Primary read source for the subfile. Gap: file source not staged; fields provable from
SST957.RPG usage only. Full layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Schedule Batch Number | SXSBCH | Numeric 8,0 (inferred) | Returned to the controller on Accept; keys the detail count |
| Exam Date | SXSDTE | Numeric 8,0 | YMD; read positioned at window start, filtered at window end |
| Exam Number | SXEXMN | Numeric 6,0 (inferred) | Chains the Exam Master for name resolution |
| School Number | SXSSTR | Numeric 3,0 (inferred) | Centre filter + per-row authority |
| Schedule Status | SXSSTS | Character 1 | Only 'S' rows listed |
| Start Time | SXSSTI | Numeric 4,0 (inferred) | Displayed with colon edit code |
| End Time | SXSETI | Numeric 4,0 (inferred) | Displayed with colon edit code |

#### 9A.3.2 Exam Schedule Detail (SXMSDD)

Detail rows per batch; read by batch number to count candidates. Gap: file source not
staged. Full layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Schedule Batch Number | SXSBCH (chain field, inferred) | Numeric 8,0 | SETLL/READE key |
| Detail Status | SXDSTS | Character 1 | 'S' rows counted as candidates |

#### 9A.3.3 Exam Master (SGMEXM) and Exam Code Lookup (SGMEXML1)

Register of exams; read-only. Gap: neither file source is staged; fields inferred from
usage. Full layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | PK of SGMEXM; resolved from the code filter |
| Exam Name | SXMNAM | Character (inferred) | Displayed next to the exam code |
| Exam Short Code | SXMSNM | Character 8 (inferred) | Subfile exam-code column |
| Exam Code | (chain field on SGMEXML1) | Character 8 | PK of the lookup view; the filter value |
| Course Base Number | SGBNUM | Numeric 3,0 (inferred) | Passed to the detail viewer |

#### 9A.3.4 School Master (TBLSTR)

JDA Store Table; read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 (signed) | PK | The Exam Centre number |
| Store Name | STRNAM | Character 30 | -- | Centre name on SCRN1 |
| Short Name | STSHRT | Character 8 | -- | Subfile Centre column |

#### 9A.3.5 User Profile Preferences (MENUPRF)

Maps user profile to internal user number. Read-only. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | Signed-in profile |
| User Number | MENUSR | Numeric 5,0 | -- | Internal number for SGM527 |
| Default Menu | MENDEF | Character 6 | -- | Not used |
| Default Job Description | MENJBD | Character 10 | -- | Not used |
| Override Outq / Jobq | MENPRQ / MENUJQ | Character 10 | -- | Not used |
| Default G/L Company | MENCMP | Numeric 3,0 | -- | Not used |

#### 9A.3.6 System Control (MENUCTL)

Screen header/footer source. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer at SCRN3 row 22 |

#### 9A.3.7 Controller Work Files (WRKLBL, WRKLBLL1, WRKFIL)

Multi-member work files prepared by the controller after Accept; members are created,
overridden (SHARE(*YES)), and zeroed per session. Definitions and member utilities
(MBRGET, ADDMBR, ADDLFMBR, ZAPMBR) are not documented from staged source: Unable to
determine from source code. ADDLFMBR is staged in _SUBPROGRAMS per the sub-program
README; MBRGET, ADDMBR, ZAPMBR are Not found.

### 9A.4 Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys.

| ID | From | To | Physical Files | Type | Description |
|---|---|---|---|---|---|
| R-001 | Exam Schedule Detail | Exam Schedule Listing | SXMSDD -> SXMSDHL3 | Many-to-one (by batch) | Detail rows counted per listing batch (status 'S'). |
| R-002 | Exam Schedule Listing | Exam Master | SXMSDHL3 -> SGMEXM | Many-to-one, read-only | Exam number chains the master for short code/name; missing references leave fields blank (best effort). |
| R-003 | Exam Schedule Listing | School Master | SXMSDHL3 -> TBLSTR | Many-to-one, read-only | Centre filter match + short name; per-row SGM527 authority skips unauthorised rows. |
| R-004 | Exam Code Lookup | Exam Master | SGMEXML1 -> SGMEXM | One-to-one (view) | Inferred from usage; file sources not staged. |
| R-005 | User Profile Preferences | Exam Schedule Listing | MENUPRF -> (authority filter) | Application filter | Internal user number drives per-row SGM527 checks. |
| R-006 | Exam Schedule Listing | System Control | SXMSDHL3 -> MENUCTL | n/a (screen header) | Header/footer text read at startup. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Period-window read | SETLL at YYYYMM01, filter at +30 days: only one month's schedules are read. |
| Status-gated rows | Only 'S' rows listed; only 'S' detail rows counted. Other statuses: Unable to determine from source code. |
| Per-row authority | SGM527 per row; unauthorised rows skipped without message. |
| Best-effort names | Exam/centre names resolved without error branching. |
| One-batch return | First 'X' row wins; later marks ignored. |
| Transient work files | Created, overridden, zeroed per session; no permanent writes. |
| Runtime date conversion | YMD numerics converted by DAT507 for display; times use colon edit codes. |

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | School User account (controller) | SGM580, type 'SCH', minimum level 1 | Silent exit, no message |
| V-002 | Exam Period (every Enter) | Must not be blank | "Exam Period must not be blank." |
| V-003 | Exam Period (every Enter) | First day must be a valid calendar date (SGM525) | "Exam Period not valid, please check." |
| V-004 | Exam Period (every Enter) | Year range check (DAT506) | Message supplied by DAT506 |
| V-005 | Exam Code (when entered) | Must exist in the Exam Master (SGMEXML1) | "Exam Code does not exist, please check." |
| V-006 | Exam Centre (when entered) | Must exist in the School Master (TBLSTR) | "Exam centre not valid, please check." |
| V-007 | Exam Centre (when entered) | User authorised for the school (SGM527) | "You are not authorised to access this exam centre records." |
| V-008 | Sel column | Only 'X', 'I', or blank | Row cleared; "Please key in X=SELECT and I=VIEW Detail only." |
| V-009 | Accept result (controller) | Status must be 'OK' (an 'X' row must exist) | Controller ends without submitting |

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Search Criteria | Exam Period (default current month), Exam Code, Exam Centre | Entered on the screen; drives every reload |
| Schedule Row | One listed exam schedule batch with resolved names, times, and candidate count | Loaded per page; Sel flags live on the row |
| Selection | The 'X' mark identifying the batch to remind | Survives until reload or Accept |
| Batch Return | The selected batch number + status ('OK'/'KA') returned to the controller | Created on Accept/Cmd01; consumed by the controller |
| Work Member | The per-session member created in WRKLBL/WRKLBLL1/WRKFIL | Created after Accept; zeroed at chain end |
| SMS Request | The call into SST958 with the batch number and message variables | Created after Accept; outcome tracked only via SST958's return code |

---

## 12. Database Analysis

### 12.1 SXMSDHL3 -- Exam Schedule Listing

Opened read-only (IF, keyed). Read sequentially from the period start. Fields used:
schedule batch number (SXSBCH), exam date (SXSDTE), exam number (SXEXMN), school number
(SXSSTR), status (SXSSTS = 'S' filter), start time (SXSSTI), end time (SXSETI). File
definition not staged: full layout Unable to determine from source code.

### 12.2 SXMSDD -- Exam Schedule Detail

Opened read-only (IF, keyed). Read by batch number (SETLL/READE); counts rows with
detail status 'S'. File definition not staged.

### 12.3 SGMEXM -- Exam Master

Opened read-only (IF, keyed). Chained by exam number to resolve the exam short code
(SXMSNM) and exam name. Best-effort (no error branching). File definition not staged.

### 12.4 SGMEXML1 -- Exam Code Lookup

Opened read-only (IF, keyed). Chained by the 8-character exam code to validate the filter
and resolve exam number (SXMNUM), exam name (SXMNAM), and course base number (SGBNUM).
File definition not staged.

### 12.5 TBLSTR -- School Master (JDA Store Table)

Opened read-only. Chained by store number: centre filter validation (error 8) and centre
name; per-row short name (STSHRT) for the subfile. Staged at
01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf.

### 12.6 MENUPRF / MENUCTL

MENUPRF: chained by user profile (key MENPRF) to resolve the internal user number
(MENUSR); 0 when the profile is unknown. Staged at
01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf.
MENUCTL: single control record (key 1) for the header (CTLCTR) and footer (CTLSCR).
Staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf.

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE_LISTING {
        numeric ScheduleBatchNumber
        numeric ExamDate
        numeric ExamNumber
        numeric SchoolNumber
        string ScheduleStatus
        numeric StartTime
        numeric EndTime
    }
    EXAM_SCHEDULE_DETAIL {
        numeric ScheduleBatchNumber FK
        string DetailStatus
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamShortCode
        string ExamName
        numeric CourseBaseNumber
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
        string ShortName
    }
    USER_PROFILE_PREFS {
        string UserProfile PK
        numeric UserNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_SCHEDULE_LISTING ||--o{ EXAM_SCHEDULE_DETAIL : "batch has details"
    EXAM_SCHEDULE_LISTING }o--|| EXAM_MASTER : "references exam"
    EXAM_SCHEDULE_LISTING }o--|| SCHOOL_MASTER : "held at centre"
    USER_PROFILE_PREFS ||--o{ EXAM_SCHEDULE_LISTING : "authority filters rows for"
    SYSTEM_CONTROL ||--o{ EXAM_SCHEDULE_LISTING : "screen header for"
```

(The exam-code lookup SGMEXML1 is a logical view over the exam master family and is
documented in section 9A; it is not drawn as a separate physical entity here.)

---

## 13. Data Flow

```
User entry (SCRN1)
  |  Exam Period (default current YYYYMM), Exam Code, Exam Centre
  v
SST957 validation chain
  |-- read: MENUPRF (user profile -> internal user number)
  |-- call: SGM525 (period date validity), DAT506 (year range)
  |-- read: SGMEXML1 (exam code -> number, name, base)
  |-- read: TBLSTR (centre validation + name)
  |-- call: SGM527 (centre authority)
  v
Subfile load (NEWOPT / LDSFLE)
  |-- read: SXMSDHL3 (rows: status S, window, filters)
  |-- call: SGM527 per row (skip unauthorised)
  |-- read: TBLSTR (centre short name), SGMEXM (exam name/short code)
  |-- read: SXMSDD (candidate count, status S)
  v
Sel processing
  |-- Sel I -> call SXM542 (detail viewer, not staged); clear Sel
  |-- Sel X -> counted
  v
Cmd07 Accept -> first X row batch number + status OK -> controller
  |-- MBRGET / ADDMBR / ADDLFMBR (work members, not staged except ADDLFMBR)
  |-- OVRDBF WRKLBL / WRKLBLL1 / WRKFIL
  |-- SST958 (SMS sender, not staged)
  |-- SST895 (only if SST958 OK, not staged)
  |-- DLTOVR *ALL; ZAPMBR x3 (cleanup, not staged)
```

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control Record (SST957FM)

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,3 | 'SST957' | Text | Program id |
| 1,20 | Centred system name (System Control) | Output | System branding |
| 1,65 | 'Date:' + current date (yellow) | Output (DATE10) | Today's date with century |
| 2,20 | Title 'Send SMS To Remind Exam Schedule' | Text | Screen purpose |
| 2,65 | 'Time:' + current time | Output | Current time |
| 4,4 | 'Exam Period.......:' label | Text | Period prompt |
| 4,24 | Exam Period | Input, 6-digit numeric (YYYYMM) | The period to list (default current month) |
| 4,33 | '( YYYYMM )' | Text | Format hint |
| 5,4 | 'Exam Code.........:' label | Text | Code filter prompt |
| 5,24 | Exam Code | Input, 8 chars | Optional code filter |
| 5,33 | Exam Name | Output, 40 chars, pink | Resolved from the exam master |
| 6,4 | 'Exam Centre.......:' label | Text | Centre filter prompt |
| 6,24 | Exam Centre | Input, 3-digit numeric | Optional centre filter |
| 6,33 | Centre Name | Output, 30 chars, blue | Resolved from the School Master |
| 7-9 | Subfile column headers | Text | X / Date / Exam Code / Description / Centre / Batch# / Start / End / No.Of |

### 14.2 SCRN2 -- Subfile Detail Row

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 8,2 | Sel | Input, 1 char, check-validated | 'X' select / 'I' view detail |
| 8,4 | Exam Code | Output, 8 chars | From the schedule/exam master |
| 8,13 | Exam Name (Description) | Output, 26 chars, pink | Resolved |
| 8,40 | Grade/Exam Type | Output, 1 char | Record type flag |
| 8,42 | Exam Number suffix | Output, 6-digit zero-edited | -- |
| 8,49 | Exam Number | Output, 6-digit zero-edited | From the schedule row |
| 8,56 | Exam Short Code | Output, 8 chars, red | From the exam master |
| 8,65 | Updated By id | Output, 5-digit | -- |
| 8,71 | Exam Date | Output, 8-digit day/month/year | Converted from YMD |
| 10,56 | Batch Number | Output, 8-digit zero-edited, blue | The schedule batch; returned on Accept |
| 10,65 | Start Time | Output, colon edit, yellow | -- |
| 10,71 | End Time | Output, colon edit, red | -- |
| 10,77 | No.Of candidates | Output, 3-digit, green | Detail rows with status 'S' |

### 14.3 SCRN3 -- Overlay

| Position | Item | Business meaning |
|---|---|---|
| 21,11 | Error message (60 chars, red) | Validation / Sel error text |
| 22,2 | Screen footer (System Control) | Standard footer |
| 23,2 | 'Cmd 01 = Return' | Exit |
| 23,31 | '''I'' - View Details' | Sel help |
| 23,64 | 'Cmd 07 = Accept' | Accept selection |
| 24,2 | 'Cmd 02 = Search Exam' | Code search |
| 24,31 | '''X'' - Sel rec to send SMS' | Sel help |
| 24,64 | 'Roll Keys to Page' (implied) | Browse help |

Field highlighting on error: Exam Period (indicator 21), Exam Code (indicator 22), Exam
Centre (indicator 23) -- reverse video with protection.

---

## 15. Reports

| Report | Trigger | Delivery | Contents |
|---|---|---|---|
| SMS reminder (not a printed report) | Cmd07 Accept with an 'X' row | Background batch chain via the controller (SST958, then SST895 on success) | Unable to determine from source code (SST958/SST895 not staged) |

The module submits nothing until Accept succeeds; the user returns to the menu immediately
after submission.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST957CL | School User authentication gate (type 'SCH', minimum level 1) | Available (SCSRC) |
| SST957 | SST957CL | Main screen program | This module |
| DATE10 | SST957 | Current date with century | Available (CTLSRC) |
| DAT507 | SST957 | Date format conversion (YMD<->DMY) | Available (CTLSRC) |
| SXM505 | SST957 (Cmd02) | Exam code search popup | Not found |
| SGM525 | SST957 | Calendar date validation | Available (staged in _SUBPROGRAMS) |
| DAT506 | SST957 | Year-range date check (writes its own message) | Available (staged in _SUBPROGRAMS\DAT506.rpg) |
| SGM527 | SST957 | School access authority check (filter + per row) | Available (SCSRC, staged in _SUBPROGRAMS per README) |
| SXM542 | SST957 (Sel = I) | Exam schedule detail viewer | Not found |
| MBRGET | SST957CL | Work-file member name | Not found |
| ADDMBR | SST957CL | Add work-file member | Not found |
| ADDLFMBR | SST957CL | Add logical work-file member | Available (staged in _SUBPROGRAMS per README) |
| SST958 | SST957CL | Batch SMS sending | Not found |
| SST895 | SST957CL | Follow-on after SST958 | Not found |
| ZAPMBR | SST957CL | Zero work-file member (cleanup) | Not found |

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| SST957FM | SCRN1 (control), SCRN2 (subfile row), SCRN3 (overlay) | Search, listing, Sel marks, error/footer |

---

## 17. Error Handling

Errors are handled with a compile-time message table (15 elements, 60 characters each)
and three field-highlight indicators (21-23). No errors are raised to the operating
system; all failures are shown on screen and the user corrects and retries.

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "Exam Period must not be blank." | Period blank on any Enter | Exam Period (21) |
| ERR,2 | "Exam Period not valid, please check." | SGM525 rejects the period's first day | Exam Period (21) |
| ERR,3 | "Exam Code does not exist, please check." | Code not found in the Exam Master | Exam Code (22) |
| ERR,6 | "Please key in X=SELECT and I=VIEW Detail only." | Invalid Sel value on a row | -- |
| ERR,8 | "Exam centre not valid, please check." | Centre not found in the School Master | Exam Centre (23) |
| ERR,9 | "You are not authorised to access this exam centre records." | SGM527 rejects the centre | Exam Centre (23) |

Messages ERR,4, ERR,5, and ERR,7 are declared but never assigned in the staged source
(see Section 23). The DAT506 year-range message is written by DAT506 itself into the error
line.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SST957CL with type 'SCH' and minimum level 1 |
| Access level | Hardcoded as 1 in SST957CL (fixed value) |
| Internal user number | Resolved from MENUPRF at startup; 0 when the profile is unknown |
| Per-school authority | SGM527 for the entered centre (error 9) and per listed row (silent skip) |
| Write authority | No database writes in the screen program; the controller creates/zeroes work-file members only |
| Failure behaviour | Unauthorised access ends the program silently (no message) |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SST957CL]
    CLP --> SGM580[SGM580 School User check]
    CLP --> MAIN[SST957 main program]
    MAIN --> SXM505[SXM505 exam code search, not staged]
    MAIN --> SXM542[SXM542 detail viewer, not staged]
    MAIN --> UTILS[DATE10, DAT507, SGM525, DAT506, SGM527]
    CLP --> MBRGET[MBRGET member name, not staged]
    CLP --> ADDMBR[ADDMBR add member, not staged]
    CLP --> ADDLFMBR[ADDMBR logical member, staged]
    CLP --> SST958[SST958 SMS sender, not staged]
    SST958 -. on OK .-> SST895[SST895 follow-on, not staged]
    CLP --> ZAPMBR[ZAPMBR zero members, not staged]
    MAIN -->|read| SXMSDHL3[(SXMSDHL3 schedule listing)]
    MAIN -->|read| SXMSDD[(SXMSDD schedule detail)]
    MAIN -->|read| SGMEXM[(SGMEXM exam master)]
    MAIN -->|read| SGMEXML1[(SGMEXML1 code lookup)]
    MAIN -->|read| TBLSTR[(TBLSTR school master)]
    MAIN -->|read| MENUPRF[(MENUPRF user prefs)]
    MAIN -->|read| MENUCTL[(MENUCTL system control)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | SST957CL | 1 |
| 2 | SGM580, SST957, MBRGET, ADDMBR, ADDLFMBR, SST958, ZAPMBR | 2 |
| 3 | SXM505, SXM542, DATE10, DAT507, SGM525, DAT506, SGM527, SST895 (via SST958 success) | 3 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[SST957FM screen file] --> RPG[SST957]
    CLP[SST957CL] --> RPG
    CLP --> SGM580[SGM580]
    RPG --> SXMSDHL3[SXMSDHL3 not staged]
    RPG --> SXMSDD[SXMSDD not staged]
    RPG --> SGMEXM[SGMEXM not staged]
    RPG --> SGMEXML1[SGMEXML1 not staged]
    RPG --> TBLSTR[TBLSTR]
    RPG --> MENUPRF[MENUPRF]
    RPG --> MENUCTL[MENUCTL]
    RPG --> SXM505[SXM505 not staged]
    RPG --> SXM542[SXM542 not staged]
    RPG --> UTILS[DATE10, DAT507, SGM525, DAT506, SGM527]
    CLP --> CHAIN[MBRGET, ADDMBR, ADDLFMBR, SST958, SST895, ZAPMBR]
    CLP --> WRK[WRKLBL, WRKLBLL1, WRKFIL work files]
```

Dependencies not available in staging: SXM505, SXM542, SST958, SST895, MBRGET, ADDMBR,
ZAPMBR (marked Not found). ADDLFMBR is staged in _SUBPROGRAMS per the README.

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III. The program
  references database files and other programs by simple name without library
  qualification, consistent with OPM binding.
- **Screen processing:** classic work-station display file with EXFMT-driven main loop,
  command-key routing, and change detection (indicator shared with Cmd02).
- **Data access:** sequential read with positioning for the listing; keyed chains for
  reference lookups. No write operations in the RPG program.
- **Controller pattern:** the CLP is a three-phase controller (auth -> interactive ->
  batch chain), unusual for this family and specific to reminder/sender modules.
- **Error model:** screen-level message table with field highlighting; DAT506 writes its
  own message text into the error line.
- **Sharing:** date handling (DATE10, DAT507, SGM525, DAT506), authority (SGM527),
  authentication (SGM580), and member utilities (MBRGET, ADDMBR, ADDLFMBR, ZAPMBR) are
  shared programs used across the application.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including validation chain and controller hand-off |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu through controller to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 9A.2 / 12.7 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Moderate: one screen with a subfile, two subroutines (NEWOPT, LDSFLE), a validation
  chain, and a controller that spans three phases (auth, interactive, batch chain).
- The LDSFLE row filter combines four conditions plus a per-row external authority call.
- Control flow is tag/goto based (START, END, READER, NXTSDH), typical of OPM RPG III.

### 23.2 Notable Patterns

- Standard SGM580 School User gate in the CL controller with program type 'SCH' and a
  hardcoded minimum level (1); PRGNM matches the program's own name ('SST957') -- no
  PRGNM quirk.
- Two-parameter return contract: batch number + 2-character status ('OK' / 'KA'); the
  controller branches on the status.
- Per-row authority filtering via SGM527 with silent skips.
- Best-effort name resolution on the listing path vs strict validation on the search
  fields.
- Date values carried in two representations (screen day/month/year vs stored
  year/month/day), converted with DAT507.

### 23.3 Missing Documentation

- SXMSDHL3, SXMSDD, SGMEXM, SGMEXML1 file definitions not staged; key definitions and
  full layouts inferred from usage only.
- SST958, SST895, SXM505, SXM542, MBRGET, ADDMBR, ZAPMBR sources not staged; SMS content,
  search layout, detail layout, and member lifecycle cannot be confirmed.
- The work-file definitions (WRKLBL, WRKLBLL1, WRKFIL) are not staged.
- SST957CL declares variables &MSGSRC, &MSGTYP, &REFSRC, &MSGTX1, &MSGTX2 that are only
  passed through to SST958/SST895; &SCH is passed to both but never set in the CLP;
  &INNBR, &USRLVL, &STRNUM, &SPELVL receive SGM580 outputs.

### 23.4 Commented-out / Removed Code

- **No functional code is commented out in the staged source.** All handlers (Cmd01,
  Cmd02, change reload, roll-up, Sel processing, Accept) are fully active.
- **Unused declarations:** the KEYFDS key list (TBLNAM/TBLVAL, lines 67-69) is defined
  but never used by any chain in the staged source -- residue of an earlier edit or copy.
- **Unused error messages:** ERR,4 ("Reporting Time must not be blank."), ERR,5
  ("Reporting Time must not be >= 60 minutes."), and ERR,7 ("No Records available for
  select, please check.") are assigned nowhere in this program. ERR,4/ERR,5 reference
  reporting-time rules that belong to a related maintenance program (Unable to determine
  from source code); ERR,7 suggests an earlier "no records" message was removed.
- **Unused counter:** WCNT is incremented for 'X' rows (line 245) but never read.
- **Unassigned viewer parameters:** WRTIME, FRDTE, TODTE are passed to SXM542 (lines
  234-236) but never assigned in the program.
- **Duplicate END label in SST957CL.CLP:** the staged controller contains two labels named
  END (lines 53 and 59). A duplicate label would normally be a compile error; the staged
  copy may contain a transcription artifact. Verify the cleanup path against the live
  system.
- **Sequence-area residue:** several lines carry stray characters in the leading
  sequence-number area (columns 1-5, e.g. lines 21, 23, 26-31, 46, 151, 364). In OPM
  fixed-format RPG the sequence area is ignored; a line is a comment only when column 7
  holds a star or dash. These markers have no effect on behaviour and should be cleaned up
  in any modernisation.
- **Shared indicator:** the change-detection indicator (CHANGE(02)) is the same indicator
  as Cmd02 (KB). After a Cmd02 search the reload path fires automatically; this works but
  couples two mechanisms.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| SXMSDHL3 | Read (IF) | Not found | Primary listing; definition not staged |
| SXMSDD | Read (IF) | Not found | Candidate counting; definition not staged |
| SGMEXM | Read (IF) | Not found | Exam master; definition not staged |
| SGMEXML1 | Read (IF) | Not found | Exam code lookup; definition not staged |
| TBLSTR | Read (IF) | Available | Staged in _SUBPROGRAMS\TBLSTR.pf |
| MENUPRF | Read (IF) | Available | Staged in _SUBPROGRAMS\MENUPRF.pf |
| MENUCTL | Read (IF) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |
| WRKLBL / WRKLBLL1 / WRKFIL | Controller work files | Not found | Multi-member work files; definitions not staged |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication | Available (SCSRC) |
| SST957 | This module | This module |
| SXM505 | Exam code search (Cmd02) | Not found |
| SXM542 | Schedule detail viewer (Sel = I) | Not found |
| SGM527 | School authority check | Available (SCSRC, README SAVED) |
| SGM525 | Date validation | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range date check | Available (staged in _SUBPROGRAMS\DAT506.rpg) |
| DATE10 | Current date with century | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| MBRGET | Work-file member name | Not found |
| ADDMBR | Add work-file member | Not found |
| ADDLFMBR | Add logical work-file member | Available (staged in _SUBPROGRAMS per README) |
| SST958 | Batch SMS sending | Not found |
| SST895 | Follow-on after SST958 | Not found |
| ZAPMBR | Zero work-file member | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST957FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in SST957) | -- |

No printer file is referenced by the staged sources; the SMS chain's output (if any)
belongs to SST958/SST895 (Not found).

### A.5 Summary

10 database/work files (3 available: TBLSTR, MENUPRF, MENUCTL; 7 not found: SXMSDHL3,
SXMSDD, SGMEXM, SGMEXML1, WRKLBL, WRKLBLL1, WRKFIL). 15 programs in the call map (8
available, 7 not found: SXM505, SXM542, MBRGET, ADDMBR, SST958, SST895, ZAPMBR).
1 display file (staged). No printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| SST957CL.CLP | 59 | 01_SOURCE_FILE\SST957_To_Remind_Exam_Schedule\SST957CL.CLP |
| SST957.RPG | 377 | 01_SOURCE_FILE\SST957_To_Remind_Exam_Schedule\SST957.RPG |
| SST957FM.DSPF | 115 | 01_SOURCE_FILE\SST957_To_Remind_Exam_Schedule\SST957FM.DSPF |
| MENUPRF.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf |
| TBLSTR.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| DAT506.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg |

Full text of every file is in the staged source folder; line references in this document
point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 SST957CL (8 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth (type 'SCH', MINLVL=1, PRGNM='SST957') | Available (SCSRC) |
| SST957 | Main screen program (parms: batch number, status) | This module |
| MBRGET | Work-file member name | Not found |
| ADDMBR | Add member to WRKLBL / WRKFIL | Not found |
| ADDLFMBR | Add member to WRKLBLL1 logical | Available (staged in _SUBPROGRAMS per README) |
| SST958 | Batch SMS sending (parm: batch + message vars) | Not found |
| SST895 | Follow-on (only if SST958 = 'OK') | Not found |
| ZAPMBR | Zero the three work members (cleanup) | Not found |

### D.2 SST957 (7 active external calls)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| DATE10 | Current date with century for header | 48 | Available (CTLSRC) |
| DAT507 | Date format conversion | 51 (header date), 117 (period), 310 (row date) | Available (CTLSRC) |
| SXM505 | Exam code search (Cmd02) | 92 | Not found |
| SGM525 | Period date validation | 125 | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range check (writes own message) | 135 | Available (staged in _SUBPROGRAMS\DAT506.rpg) |
| SGM527 | Centre authority (filter + per row) | 185 (filter), 320 (per row) | Available (SCSRC, README SAVED) |
| SXM542 | Schedule detail viewer (Sel = I) | 232 | Not found |

### D.3 Summary Statistics

- Total CALL sites in SST957: 8 (DATE10, DAT507 x3, SXM505, SGM525, DAT506, SGM527 x2,
  SXM542); 7 distinct programs.
- Total CALL sites in SST957CL: 8.
- Total database files opened by SST957: 7 (all read-only).
- Total subroutines: 2 (NEWOPT, LDSFLE).
- Error messages assigned: 6 of 15 declared.

---

*End of SST957 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: SST957CL.CLP, SST957.RPG, SST957FM.DSPF plus staged reference layouts*
*Document standard: Business View v2 | December 2026*