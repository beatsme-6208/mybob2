# STC531 -- Teacher MOE Registration Maint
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 12.6 |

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

The Teacher MOE Registration Maint module (STC531) maintains records that register a
teacher's MOE (Ministry of Education) course registration for a school and a course,
effective from a given date. Each registration is identified by a 4-part combination:
teacher, school, course, and MOE effective date.

The module is a single green-screen entry screen. It performs all validation in-module
on the accept path, but delegates every actual save to a separate maintenance program
(STC532). Browsing is done with the roll keys with wrap-around at both ends. A batch
print of the registrations is available (STC534). Two search functions are shown on the
screen: Cmd03 opens the MOE registration search (STC533) and, on a pick, re-saves the
record immediately as an update; Cmd04 opens the teacher search (STC501) and fills the
Teacher Number.

The module targets the OPM (Open Production Library) compilation environment on IBM i
(AS/400) and uses classic fixed-format RPG III with command-key driven processing.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| STC531CL.CLP | CL controller (auth and launch) | 01_SOURCE_FILE\STC531_Teacher_MOE_Registration_Maintenance\STC531CL.CLP |
| STC531.RPG | Main RPG program | 01_SOURCE_FILE\STC531_Teacher_MOE_Registration_Maintenance\STC531.RPG |
| STC531FM.DSPF | Display file (SCRN1) | 01_SOURCE_FILE\STC531_Teacher_MOE_Registration_Maintenance\STC531FM.DSPF |
| STCMST.pf | Teacher Master layout (reference) | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf |
| SGMCCT.pf / SGMCCTL1.lf | Course Master layout and short-name logical file (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| TBLSTR.pf | School Master layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf |
| MENUCTL.pf | System Control layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| SGM525.rpg | Date validation program (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |

### 1.2 Scope

**In scope:** everything done by STC531CL and STC531 with the staged sources, including
the validation chain, the delegation of saves to STC532, the batch print submission,
and the browse behaviour.

**Out of scope (source not staged, marked Not found in Appendix A):** the save
processor STC532, the MOE search program STC533 (called from the Cmd03 handler), the
print program STC534, and the physical file definition of STCMOE itself.

---

## 2. Program Overview

### 2.1 STC531CL -- CL Controller

The controller performs the entry security check and launches the main program:

1. Retrieves the current IBM i user profile (RTVUSRPRF).
2. Calls the shared School User authentication program SGM580 with minimum access
   level 1 and the program name 'STC531'.
3. If the check returns anything other than 'OK', the program ends immediately and
   silently (no message).
4. If authorised, it calls STC531 passing the internal school user number.

Called programs: SGM580, STC531.

### 2.2 STC531 -- Teacher MOE Registration Maintenance RPG

A fixed-format OPM RPG program (327 lines staged). Main characteristics:

- Opens the work-station display file STC531FM and the database files MENUCTL (system
  header), STCMOE (MOE registrations, read-only), STCMST (teacher master), SGMCCT
  (course master), SGMCCTL1 (course short-name logical, renamed CRSTBL), TBLSTR
  (school master). All database files are opened for input only.
- Accepts one parameter: the internal school user number (5 digits).
- Initialises all entry fields to blank/zero and sets the add flag to blank.
- Defines a 4-part key list (teacher, school, course, MOE date in YYYYMMDD) used for
  the existence check.
- Reads the system control record (centred system name, screen footer).
- Gets the current date with century (DATE10) for the screen header.
- Enters a main loop (EXFMT on SCRN1) routing on the command keys.
- Contains 4 subroutines: date conversion (CONDTE), teacher name retrieval (RTRTCH),
  course retrieval (RTRCRS), school name retrieval (RTRSTR).
- Contains a compile-time error message table with 15 elements; 9 messages are
  assigned (see Section 17).

### 2.3 STC531FM -- Display File

One record format: SCRN1 (24 rows x 80 columns).

- Command keys declared: Cmd01, Cmd02 (declared, unhandled), Cmd03, Cmd04, Cmd05,
  Cmd07, Cmd09; KEEP; ROLLUP(88) / ROLLDOWN(89).
- Header: program name 'STC531' (row 2), centred system name from System Control
  (row 1), title "Teacher MOE Registration Maintenance" (rows 2), current date and
  time (row 1), screen footer from System Control (row 21).
- Input fields: Teacher Number (row 7, 5-digit zero-decimal numeric, blanks),
  Course Short Name (row 9, 8 characters, blanks), Str/School Number (row 11,
  3-digit numeric, blanks), MOE Effective Date (row 13, 8-digit numeric displayed
  day/month/year, blanks).
- Output fields: Teacher Name (row 7, 40 chars, blue), Course Description (row 9,
  40 chars, pink), Course Number (row 10, 6-digit zero-edited, output only),
  School Name (row 11, 40 chars, blue), error message (row 19, 60 chars, red).
- On-screen labels: 'Cmd 01 = Return' (22,2), 'Cmd 03 = Srch Tchr MOE' (22,29),
  'Cmd 04 = Srch Tchr' (22,58), 'Cmd 05 = Print' (23,2), 'Cmd 07 = Accept' (23,29,
  red), 'Cmd 09 = Add' (23,58, red), 'Roll keys To Page' (24,58, green).
- Field-highlight indicators: 21 on Teacher Number, 22 on Course Short Name, 23 on
  Str/School Number, 24 on MOE Effective Date (all reverse-video plus protection).

---

## 3. Functional Specification

### 3.1 STC531CL -- User Authentication and Program Launch

When the user selects the module from the menu, the controller retrieves the IBM i
user profile and calls SGM580 (School User check, minimum level 1, program name
'STC531'). If the returned code is not 'OK', the program ends without any message.
Otherwise STC531 is launched with the internal school user number.

Business effect: only registered school users at level 1 or higher ever see the
screen; everyone else is returned to the menu silently.

### 3.2 STC531 -- Mainline Initialisation (before the loop)

Before the screen first appears, the program:

1. Clears the entry fields (Teacher Number, Course Short Name, Str/School Number set
   to zero/blank) and sets the add flag to blank.
2. Defines the 4-part lookup key for MOE registrations.
3. Reads the system control record for the screen header text.
4. Calls DATE10 to obtain the current date with century and time for the header.
5. Enters the main loop (tag START).

### 3.3 STC531 -- SCRN1 Command Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (Return) | Exit | Ends the program normally. |
| Cmd02 | Declared on the screen | No handler in the program; has no effect. |
| Cmd03 (Srch Tchr MOE) | MOE registration search | Opens STC533 passing the current teacher, school, course, and MOE date. On cancel: all entry fields and looked-up names are cleared and the entry screen re-displays. On pick: the add flag is blanked (update) and the entry is handed to STC532 immediately, with no in-module validation (Section 3.5). |
| Cmd04 (Srch Tchr) | Teacher search | Opens STC501 passing the Teacher Number. On pick: the Teacher Number is filled and the entry screen re-displays. On cancel (Teacher Number zero): processing falls through to the validation chain, which raises "Teacher Number cannot be zero !". |
| Cmd05 (Print) | Batch listing | Submits the listing program STC534 to batch via SBMPGM, then returns to the entry screen. |
| Cmd07 (Accept) | Validate and save | Runs the full validation chain (Section 3.4); on success passes the entry to STC532 as an update. |
| Cmd09 (Add) | New registration | Sets the add flag to 'A' and passes the entry to STC532 without any in-module validation. |
| Roll-Up / Roll-Down | Browse | Pages through MOE registrations with wrap-around (Section 3.6). |
| Enter (no key) | Validate only | Runs the same validation chain as Cmd07 but, after validation, simply returns to the entry screen without saving. |

Before every screen pass, the program blanks the teacher name if the teacher number
is zero, and clears the error message line.

### 3.4 STC531 -- Enter / Cmd07 Validation Chain

The following checks run in strict order. Any failure shows the corresponding message
on row 19, highlights the field at fault, and returns to the entry screen.

1. **Teacher Number not zero** -- else "Teacher Number cannot be zero !".
2. **Teacher exists** -- the Teacher Number is looked up in the Teacher Master. If not
   found: "Teacher Number not exist, please check !". If found, the teacher name is
   assembled from the three name parts by the shared name utility (SST508) and shown.
3. **Course Short Name not blank** -- else "Course Short Name cannot be blank !".
4. **Course Short Name exists** -- looked up in the Course Master via the short-name
   index. If found, the Course Number and Course Description are resolved and shown.
   If not found: "Course Short Name not exist, please check !".
5. **Str/School Number not zero** -- else "Str/School Number cannot be zero !".
6. **School exists** -- looked up in the School Master; if found the school name is
   shown. If not found: "Str/School Number not exist, please check !".
7. **MOE Effective Date not blank** -- else "MOE Effective Date cannot be blank !".
   If present, it is validated as a real calendar date by the shared date checker
   (SGM525); if invalid: "Invalid Date key in, please check !".
8. **Registration record exists** -- the MOE Effective Date is converted from
   day/month/year to year-month-day (DAT507), and the MOE registration is looked up by
   the full 4-part key (teacher + school + course + effective date). If not found:
   "Teacher MOE record not exist, please check !".

After all checks pass: if plain Enter was pressed, the program returns to the entry
screen (nothing is saved). If Cmd07 was pressed, processing continues to the save
(Section 3.5).

### 3.5 STC531 -- Save via Cmd09 (Add), Cmd07 (Accept), or Cmd03 Pick

The save point (tag ADDREC) is reached in three ways:

- **Cmd09 (Add):** the add flag is set to 'A' and the program jumps straight to the
  save. No validation of any kind is performed first.
- **Cmd07 (Accept):** after the full validation chain of Section 3.4 passes.
- **Cmd03 (Srch Tchr MOE) pick:** STC533 is called with the current teacher, school,
  course, and MOE date. If the search returns no record (cancel), the entry fields and
  the looked-up names are all cleared and the entry screen re-displays. If a record is
  picked, the add flag is blanked (update) and the program jumps straight to the save
  with no validation in this module.

At the save point the program calls STC532 with: the internal school user number, the
Teacher Number, the Str/School Number, the Course Number, the MOE Effective Date
(year-month-day numeric), and the add flag ('A' for add, blank for accept). After the
call returns, all entry and display fields are cleared and the program returns to the
entry screen.

This program never writes the MOE registration file itself -- every insert and update
happens inside STC532 (source not staged).

### 3.6 STC531 -- Roll-Key Browse

- **Roll-Up (forward):** positions at the first MOE record and reads forward.
- **Roll-Down (backward):** positions at the last MOE record and reads backward.
- If the sequence runs past the end (forward) or the beginning (backward), the list
  wraps: the program repositions to the start (SETLL at the lowest value) or the end
  (SETGT at the highest value) and reads again, so browsing never dead-ends.
- For each record found, the screen shows: Teacher Number, Course Number,
  Str/School Number, the MOE date converted from year-month-day to day/month/year
  (DAT507), the teacher name (SST508 via Teacher Master), the course description and
  short name (Course Master), and the school name (School Master).
- Missing references during browse are tolerated: the corresponding name field is
  left blank and no error is shown.

### 3.7 STC531 -- Subroutines

| Subroutine | Purpose |
|---|---|
| CONDTE | Converts the MOE date on the browsed record from year-month-day to day/month/year for display. |
| RTRTCH | Looks up the teacher by Teacher Number; if found, assembles the 40-character display name from the three name parts via SST508. |
| RTRCRS | Looks up the course by Course Number; if found, loads the description and short name; if not found, blanks both fields. |
| RTRSTR | Looks up the school by Str/School Number; if found, loads the school name; if not found, blanks it. |

---

## 4. Logical Application Structure

```
STC531CL (CL controller)
 |-- SGM580            School User authentication (MINLVL = 1)
 |-- STC531            Main program
      |-- SCRN1        Single entry/browse screen (STC531FM)
      |    |-- Cmd01   Exit
      |    |-- Cmd05   Batch print (SBMPGM -> STC534)
      |    |-- Cmd03   MOE search (STC533); pick -> save via STC532 as update
      |    |-- Cmd04   Teacher search (STC501); pick -> fill Teacher Number
      |    |-- Cmd09   Add flag = A -> save via STC532
      |    |-- Cmd07   Full validation chain -> save via STC532
      |    |-- Enter   Full validation chain, no save
      |    |-- Roll    Browse STCMOE with wrap-around
      |-- Validation references
      |    |-- STCMST  Teacher Master (existence, name via SST508)
      |    |-- SGMCCTL Course short-name lookup -> SGMCCT (number, description)
      |    |-- TBLSTR  School Master (existence, name)
      |    |-- SGM525  Calendar date check
      |-- Save
      |    |-- STC532  Add/update processor (not staged)
      |-- Utilities
      |    |-- DATE10  Current date with century
      |    |-- DAT507  Date format conversion
      |    |-- SBMPGM  Batch job submission
      |-- Subroutines
           |-- CONDTE, RTRTCH, RTRCRS, RTRSTR
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects "Teacher MOE Registration Maint" from the menu. STC531CL runs the
   SGM580 School User check (minimum level 1). On failure the program ends silently.
2. SCRN1 opens. The user may: exit (Cmd01); print (Cmd05, batch); add (Cmd09);
   accept (Cmd07); validate (Enter); search an MOE registration (Cmd03, STC533);
   search a teacher (Cmd04, STC501); browse (roll keys).
3. On Enter or Cmd07 the system validates, in order: teacher number present and
   existing; course short name present and existing; school number present and
   existing; MOE effective date present and a valid calendar date; and existence of
   the MOE registration for the full 4-part key. Any failure shows the specific
   message and returns to SCRN1.
4. If Cmd07 passed all checks, if Cmd09 was pressed, or if a Cmd03 search returned a
   picked record, STC532 is called to perform the actual add or update (Cmd03 pick and
   Cmd09 carry no in-module validation). The screen is cleared and SCRN1 is re-displayed.
5. Browsing loads records sequentially with wrap at both ends and best-effort name
   resolution.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Teacher MOE Registration Maint] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SCRN1: entry screen opens]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd05 Print --> G[Submit STC534 listing to batch via SBMPGM] --> D
    E -- Cmd09 Add --> H[Set add flag, call STC532 with entry fields] --> I[Clear screen fields, return to SCRN1]
    E -- Cmd03 Srch Tchr MOE --> J1[Open MOE search STC533] --> J2{Record picked?}
    J2 -- no --> J3[Clear all entry fields, return to SCRN1] --> D
    J2 -- yes --> H2[Clear add flag, call STC532 as update without validation] --> I
    E -- Cmd04 Srch Tchr --> J4[Open teacher search STC501] --> J5{Teacher picked?}
    J5 -- yes --> J6[Fill Teacher Number, return to SCRN1] --> D
    J5 -- no --> M
    E -- Roll keys --> K[Page through MOE records with wrap, refresh names and dates] --> D
    E -- Enter or Cmd07 --> L{Teacher Number not zero?}
    L -- no --> M[Error: Teacher Number cannot be zero] --> D
    L -- yes --> N{Teacher exists in Teacher Master?}
    N -- no --> O[Error: Teacher Number not exist] --> D
    N -- yes --> P{Course Short Name not blank and exists?}
    P -- no --> Q[Error: Course Short Name blank or not exist] --> D
    P -- yes --> R{School Number not zero and exists?}
    R -- no --> S[Error: School Number zero or not exist] --> D
    R -- yes --> T{MOE Effective Date present and valid?}
    T -- no --> U[Error: date blank or invalid] --> D
    T -- yes --> V{MOE record exists for teacher + school + course + date?}
    V -- no --> W[Error: Teacher MOE record not exist] --> D
    V -- yes --> X{Cmd07 pressed?}
    X -- no --> D
    X -- yes --> H
```

---

## 6. Decision Logic

### 6.1 Enter vs Cmd07

Both keys run the identical validation chain. The difference is the final step: plain
Enter returns to the entry screen without saving (the guard is "if Cmd07 is NOT
pressed, go back to start"); Cmd07 falls through to the save point.

### 6.2 Add vs Accept

- Cmd09 sets the add flag to 'A' and jumps directly to the save -- zero validation.
- Cmd07 requires the record to already exist (4-part key) and saves with a blank
  add flag -- effectively an update/re-save of an existing registration.
- Therefore creation is only possible via Cmd09; updating (re-saving) is only possible
  via Cmd07.

### 6.3 Browse Wrap Decision

The browse read sets a "no more records" flag. When it is set, the program repositions
to the opposite end of the file (lowest key for forward wrap, highest key for
backward wrap) and reads once more -- giving continuous wrap-around in both
directions.

### 6.4 Date Validity

The shared program SGM525 receives the 8-digit date and returns 'Y' if the date is
invalid (calendar check including month range, days per month, and leap year). A 'Y'
return aborts with the invalid-date message.

---

## 7. State Transitions

The module has one working flag (the add flag) and one screen.

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Entry blank | No record loaded; entry fields empty | Program start; after every save; after every validation failure | Any user action |
| Browsed record | A MOE record is loaded on screen | Roll key | Any user action |
| Add pending | Add flag = 'A' | Cmd09 pressed | Save via STC532 completes, fields cleared |
| Accept validated | All checks passed, Cmd07 held | Validation chain passes | Save via STC532 completes, fields cleared |
| Program ended | Return to menu | Cmd01; SGM580 failure in controller | -- |

Screen state note: after any failed validation the fields remain as entered so the
user can correct and retry; after a successful save all fields are cleared.

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki). Rule text in business language; the
evidence reference identifies the staged source location.

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL
controller retrieves the IBM i user profile and calls SGM580 before launching STC531.
If the check fails, the program ends silently with no message.

Source: STC531CL.CLP lines 20-29 (RTVUSRPRF, CALL SGM580, IF &CANCOD *NE 'OK' GOTO END, CALL STC531).

### BR-002: Access Level Minimum of 1 Required

The minimum access level required to use this module is 1, fixed in the controller
program. It cannot be changed without a source code change and recompile.

Source: STC531CL.CLP line 6 (DCL &MINLVL VALUE(1)).

### BR-003: Teacher Number Cannot Be Zero on Accept

When pressing Enter or Cmd07, the Teacher Number must not be zero; otherwise
"Teacher Number cannot be zero !" is shown and the field is highlighted.

Source: STC531.RPG lines 145-149.

### BR-004: Teacher Must Exist in the Teacher Master

The Teacher Number entered must exist in the Teacher Master. The teacher's name is
resolved from the three name parts concatenated by the shared name-assembly utility
(SST508) and displayed on the screen.

Source: STC531.RPG lines 151-165 (CHAIN STCMST, not found fails with the not-exist message; found calls SST508).

### BR-005: Course Short Name Cannot Be Blank on Accept

When pressing Enter or Cmd07, the Course Short Name must not be blank.

Source: STC531.RPG lines 169-173.

### BR-006: Course Short Name Must Exist and Drives Course Number Lookup

The Course Short Name must exist in the Course Master (looked up via the Course Short
Name index). The Course Number and Course Description are derived from the Course
Master; the user cannot enter a course number directly.

Source: STC531.RPG lines 175-186 (chain on short-name logical file; on found loads description and course number) and subroutine RTRCRS lines 284-290 (re-chain of Course Master by number).

### BR-007: Str/School Number Cannot Be Zero on Accept

When pressing Enter or Cmd07, the Str/School Number must not be zero.

Source: STC531.RPG lines 188-192.

### BR-008: School Must Exist in the School Master

The Str/School Number must exist in the School Master (Store Table). The school name
is displayed when found.

Source: STC531.RPG lines 194-202 (chain on School Master; not found fails with the not-exist message).

### BR-009: MOE Effective Date Cannot Be Blank on Accept

When pressing Enter or Cmd07, the MOE Effective Date must not be blank (zero).

Source: STC531.RPG lines 204-207.

### BR-010: MOE Effective Date Must Be a Valid Calendar Date

The MOE Effective Date (entered as day/month/year) is validated for calendar
correctness (valid month, valid day within the month including leap-year handling) by
the shared date-check program SGM525.

Source: STC531.RPG lines 212-220 (CALL SGM525 with date and flag; flag 'Y' fails with the invalid-date message). SGM525.rpg (staged) confirms the day/month/leap-year checks.

### BR-011: Accept (Cmd07) Requires the MOE Registration Record to Already Exist

On the Cmd07 path, after all reference checks pass, the system looks up the MOE
registration by the full 4-part key (Teacher Number, Str/School Number, Course Number,
MOE Effective Date in year-month-day). If the record is not found, the operation is
rejected. New records are therefore NOT created through Cmd07 -- they are created
through Cmd09 (Add) only.

Source: STC531.RPG lines 225-238 (DAT507 conversion, KLIST 4-part key, chain on MOE file, not found fails with the record-not-exist message).

### BR-012: Add (Cmd09) Performs No Field Validation in This Module

Pressing Cmd09 (Add) sets the add flag and passes the entry directly to the
maintenance program STC532. None of the reference-master or date validations is
executed before this call. Whatever validation applies to the add operation is
performed inside STC532: Unable to determine from source code (STC532 not staged).

Source: STC531.RPG lines 108-111 (Cmd09 handler: set add flag 'A', jump to save) and lines 244-252 (save calls STC532 with the raw entry).

### BR-013: Save Processing Is Delegated to STC532

This module never writes the MOE registration file itself. Both the add path (Cmd09)
and the accept path (Cmd07) call STC532, passing: the authenticated school user
internal number, the Teacher Number, the Str/School Number, the Course Number, the MOE
Effective Date (year-month-day numeric), and the add flag ('A' for add, blank for
accept). After the call, all screen fields are cleared and the module returns to the
entry screen.

Source: STC531.RPG lines 244-263 (save tag: call with six parameters; fields blanked; back to start).

### BR-014: Roll-Up and Roll-Down Browse Wraps at Both Ends

The Roll-Up and Roll-Down keys page through all MOE registration records
sequentially. Forward past the last record wraps to the first; backward past the first
wraps to the last. Each browsed record shows the teacher name, course details, school
name, and the MOE date converted from year-month-day to day/month/year.

Source: STC531.RPG lines 113-143 (SETLL at lowest value / SETGT at highest value wrap logic) and subroutine CONDTE lines 305-314 (date conversion).

### BR-015: Print (Cmd05) Submits the Listing Program to Batch

Pressing Cmd05 (Print) submits the MOE registration listing program STC534 to run in
the background via the shared batch submission utility (SBMPGM). The user is not
blocked while the report runs. The contents and layout of the listing are defined in
STC534: Unable to determine from source code (STC534 not staged).

Source: STC531.RPG lines 64-68 (Cmd05 handler: call SBMPGM with program name 'STC534').

### BR-016: MOE Registration Search (Cmd03) Immediately Re-Saves the Picked Record

Pressing Cmd03 (Srch Tchr MOE) opens the MOE registration search program STC533,
passing the current teacher, school, course, and MOE date fields. If the search
returns no record (cancel), the entry fields and the looked-up names are cleared and
the entry screen re-displays. If a record is picked, the add flag is blanked (update)
and the entry is handed to STC532 immediately -- with no validation in this module
before the call.

Source: STC531.RPG lines 73-94 (Cmd03 handler: CALL STC533 PARM TCHNUM, SCH#, CRSNUM, EFFDTX; cancel clears fields; found blanks add flag and jumps to the save point).

### BR-016A: Teacher Search (Cmd04) Fills the Teacher Number

Pressing Cmd04 (Srch Tchr) opens the teacher search program STC501 passing the
Teacher Number. If a teacher is picked (Teacher Number non-zero), the entry screen
re-displays with the Teacher Number filled, so the normal Enter/Cmd07 validation chain
can run. If the search is cancelled (Teacher Number still zero), processing falls
through to the validation chain, which raises "Teacher Number cannot be zero !".

Source: STC531.RPG lines 98-104 (Cmd04 handler: CALL STC501 PARM TCHNUM; if not zero, continue at start; otherwise fall through to validation).

### BR-017: Dates Stored as Year-Month-Day Numeric, Displayed as Day/Month/Year

The MOE Effective Date is stored as an 8-digit numeric in year-month-day order. The
screen shows and accepts day/month/year. Conversion is done by the shared date
formatting program (DAT507) on both the browse and the save paths.

Source: STC531.RPG lines 225-231 (day-month-year to year-month-day before lookup/save) and subroutine CONDTE lines 305-314 (year-month-day to day-month-year on browse).

### BR-018: Reference Names Are Best-Effort During Browse

When a record is reached by the roll keys, the teacher name, course details, and
school name are looked up, but if a reference record is missing the fields are simply
left blank -- no error is shown on the browse path.

Source: STC531.RPG subroutines RTRTCH (270-279), RTRCRS (284-290), RTRSTR (295-300) -- all leave blank fields when the lookup fails.

---

## 9. User Stories

Full stories (also in the User Stories document). Acceptance criteria are testable and
traceable to the staged source.

### US-001 | Secure Access to Teacher MOE Registration Maintenance

**As a** Teacher Administration user,
**I want to** be sure that only authorised staff can open the Teacher MOE Registration
Maintenance module,
**so that** MOE registration data is protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users, then only users with a School User
  account and access level 1 or higher are allowed in. Everyone else is turned away
  before the screen is shown.
- Given an authorised user passes the access check, then the entry screen (SCRN1)
  opens and the user can proceed.
- Given an unauthorised user attempts to open the module, then the screen never
  appears and the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001, BR-002

---

### US-002 | Browse MOE Registration Records

**As a** Teacher Administration user,
**I want to** page through all MOE registration records using the roll keys,
**so that** I can review registrations and note down the details for a teacher,
school, and course.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I press the Roll-Up key on the entry screen: the next MOE registration is
  loaded and the screen shows the teacher number and name, the course number, short
  name, and description, the school number and name, and the MOE effective date in
  day/month/year format.
- Given I press the Roll-Down key: the previous record is loaded the same way.
- Given I roll past the last record forward: the list wraps around to the first
  record.
- Given I roll past the first record backward: the list wraps around to the last
  record.
- Given a reference record (teacher, course, or school) cannot be found while
  browsing: the corresponding name field is left blank and no error is shown.
- Given I press the Return key (Cmd01) at any time: the module closes and I return to
  the menu.

**Business Rules Covered:** BR-014, BR-018

---

### US-006 | Search an MOE Registration or a Teacher

**As a** Teacher Administration user,
**I want to** look up an MOE registration or a teacher from a search screen instead of
remembering the numbers,
**so that** I can quickly load a record and continue working on it.

**Priority:** P1 -- Should Have | **Confidence:** Medium (search program STC533 not
available in staging; STC501 is staged)

**Acceptance Criteria**

- Given I press Cmd03 (Srch Tchr MOE): the MOE registration search program (STC533)
  opens, pre-filled with the teacher, school, course, and MOE date currently on the
  entry screen.
- Given I pick an MOE registration in the search: the add flag is cleared and the
  picked record is handed to the maintenance program (STC532) immediately as an update
  -- no further confirmation and no field validation is performed in this module before
  the save.
- Given I cancel the MOE search without picking anything: all entry fields and the
  looked-up names are cleared and I return to the empty entry screen.
- Given I press Cmd04 (Srch Tchr): the teacher search program (STC501) opens.
- Given I pick a teacher in the search: the Teacher Number on the entry screen is
  filled and the entry screen re-displays; I then complete the other fields and use
  Enter or Cmd07 as normal.
- Given I cancel the teacher search without picking anything: the "Teacher Number
  cannot be zero !" validation error is shown on the entry screen.

**Business Rules Covered:** BR-016, BR-016A

**Note for Business Owners:** picking a record in the Cmd03 search saves it right
away. The search layout and search criteria of STC533 are Unable to determine from
source code (STC533 not staged).

---

### US-003 | Add a New MOE Registration

**As a** Teacher Administration user,
**I want to** register a teacher's MOE course registration for a school and a course
with an effective date,
**so that** the registration is recorded in the system.

**Priority:** P0 -- Must Have | **Confidence:** Medium (behaviour of the save program
STC532 not available in staging)

**Acceptance Criteria**

- Given I press Cmd09 (Add) on the entry screen: the entry is passed to the
  maintenance program (STC532) with an "add" flag together with the teacher number,
  school number, course number, MOE effective date, and my user identity.
- Given the add completes: all screen fields are cleared and I return to the entry
  screen to enter the next registration.
- Given I press Cmd09 without filling in the fields: the module performs no validation
  itself; whatever checking happens is done inside the maintenance program (STC532),
  whose source is not available: Unable to determine from source code.

**Business Rules Covered:** BR-012, BR-013

**Important Note for Business Owners:** the Add path is the only way to create a new
registration, and it is the path with the least checking in this module.

---

### US-004 | Accept an Existing MOE Registration With Full Validation

**As a** Teacher Administration user,
**I want to** accept a MOE registration entry with the system checking every field
against the master data,
**so that** only complete and correct registrations are saved.

**Priority:** P0 -- Must Have | **Confidence:** High (for the checks performed in this
module); Medium (for the final save, delegated to STC532)

**Acceptance Criteria**

- Given I enter a valid teacher, course short name, school, and MOE effective date for
  a registration that already exists, when I press Cmd07 (Accept): the system checks,
  in order, that the teacher number is not zero and exists; the course short name is
  not blank and exists; the school number is not zero and exists; the MOE effective
  date is present and is a valid calendar date; and that the MOE registration record
  exists for the teacher + school + course + effective date combination.
- Given any check fails: the specific error message is shown and I stay on the entry
  screen to correct the entry.
- Given the MOE registration record does not exist for my combination: the system
  shows "Teacher MOE record not exist, please check !" -- I cannot create a new record
  with Cmd07; I must use Cmd09 (Add).
- Given all checks pass and I press Cmd07: the entry is passed to the maintenance
  program (STC532) as an update, the screen is cleared, and I return to the entry
  screen.
- Given I press plain Enter instead of Cmd07: the same validations run (so I can see
  the resolved names), but nothing is saved.

**Business Rules Covered:** BR-003 to BR-011, BR-013, BR-017

---

### US-005 | Print the MOE Registration Listing

**As a** Teacher Administration user or Manager,
**I want to** produce a printed listing of the MOE registrations,
**so that** management can review the registrations on paper.

**Priority:** P2 -- Nice to Have | **Confidence:** Low (listing program STC534 not
staged)

**Acceptance Criteria**

- Given I press Cmd05 (Print) on the entry screen: the system submits the listing
  program (STC534) to run as a background batch job.
- Given the job is submitted: I do not have to wait for it to finish and I return to
  the entry screen immediately.
- Given the report runs: its contents and layout are defined in the listing program
  (STC534): Unable to determine from source code (STC534 not staged).

**Business Rules Covered:** BR-015

**Note for Business Owners:** the print function depends on the shared batch
submission utility (SBMPGM) and the listing program STC534. If either is unavailable
in the target environment, the print function will not work.

---

## 10. Validation Rules

| ID | Field or Condition (Enter or Cmd07) | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | Teacher Number | Must not be zero | "Teacher Number cannot be zero !" |
| V-002 | Teacher Number | Must exist in Teacher Master (STCMST) | "Teacher Number not exist, please check !" |
| V-003 | Course Short Name | Must not be blank | "Course Short Name cannot be blank !" |
| V-004 | Course Short Name | Must exist in Course Master (via short-name index SGMCCTL) | "Course Short Name not exist, please check !" |
| V-005 | Str/School Number | Must not be zero | "Str/School Number cannot be zero !" |
| V-006 | Str/School Number | Must exist in School Master (TBLSTR) | "Str/School Number not exist, please check !" |
| V-007 | MOE Effective Date | Must not be blank | "MOE Effective Date cannot be blank !" |
| V-008 | MOE Effective Date | Must be a valid calendar date (SGM525) | "Invalid Date key in, please check !" |
| V-009 | MOE registration (Cmd07) | Record must exist for teacher + school + course + effective date | "Teacher MOE record not exist, please check !" |

Note: the Cmd09 (Add) path performs none of the above validations in this module
(BR-012).

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| MOE Registration Entry | The screen data: teacher, school, course (by short name), and MOE effective date, plus the add flag. | Created on the screen; handed to STC532 on save; cleared afterwards. |
| MOE Registration Record | A stored registration in the MOE registration file, addressed by the 4-part key. | Browsed with the roll keys; existence-checked on Cmd07; written only by STC532. |
| Teacher Reference | Teacher number + resolved display name from the Teacher Master. | Resolved on validation and browse. |
| Course Reference | Course short name + resolved course number and description from the Course Master. | Resolved on validation and browse. |
| School Reference | Str/School Number + resolved school name from the School Master. | Resolved on validation and browse. |
| Batch Print Request | A submission of the listing program STC534 to the background job queue. | Created on Cmd05; the module does not track its outcome. |

---

## 12. Database Analysis

### 12.1 STCMOE -- Teacher MOE Registration

Opened read-only (IF). No physical file definition is staged: the full layout is
Unable to determine from source code. Fields provable from program usage: Teacher
Number (STCNUM), Course Number (STMCRS), Str/School Number (STRNUM), MOE date
(STMSDT, year-month-day, converted for display), plus the 4th key date field used in
the KLIST (program variable EFDTE1, 8 digits). The 4-part key order per the KLIST:
Teacher Number, Str/School Number, Course Number, MOE date.

### 12.2 STCMST -- Teacher Master

Opened read-only. Keyed by Teacher Number (STCNUM). Fields used: the three name parts
(STFNAM 12, STLNAM 16, STONAM 16) passed to SST508 for display-name assembly. Full
layout staged at 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf (33
fields, including address, contact, and audit fields, none used by this module).

### 12.3 SGMCCT -- Course Master

Opened read-only. Keyed by Course Number (SGCNUM). Fields used: Course Description
(SGCDSC 40) and Course Short Name (SGCSNM 8).

### 12.4 SGMCCTL1 -- Course Short Name Logical File

Unique logical file over SGMCCT keyed by SGCSNM (Character 8); opened renamed as
CRSTBL. Used to validate the entered Course Short Name and obtain the Course Number.

### 12.5 TBLSTR -- School Master (JDA Store Table)

Opened read-only. Keyed by Store Number (STRNUM, 3-digit). Fields used: Store Name
(STRNAM 30) for display.

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MOE_REGISTRATION {
        numeric TeacherNumber FK
        numeric SchoolNumber FK
        numeric CourseNumber FK
        numeric MOEEffectiveDate
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleLastName
        string OtherName
    }
    COURSE_MASTER {
        numeric CourseNumber PK
        string CourseShortName
        string CourseDescription
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    TEACHER_MOE_REGISTRATION }o--|| TEACHER_MASTER : "registered by teacher"
    TEACHER_MOE_REGISTRATION }o--|| SCHOOL_MASTER : "registered at school"
    TEACHER_MOE_REGISTRATION }o--|| COURSE_MASTER : "registered for course"
    SYSTEM_CONTROL ||--o{ TEACHER_MOE_REGISTRATION : "screen header for"
```

(The short-name lookup SGMCCTL is a logical view over the Course Master and is
documented in the ERD document; it is not drawn as a separate physical entity.)

---

## 13. Data Flow

```
User entry (SCRN1)
  |  Teacher Number, Course Short Name, School Number, MOE Effective Date
  v
STC531 validation chain
  |-- read: Teacher Master (name)
  |-- read: Course Master via short name (course number, description)
  |-- read: School Master (school name)
  |-- call: SGM525 (date validity)
  |-- call: DAT507 (day-month-year to year-month-day)
  |-- read: MOE registration file (existence check, 4-part key)
  v
STC532 (save processor, not staged)
  |  receives: user number, teacher, school, course, date, add flag
  v
MOE registration file (insert or update inside STC532)

Roll keys --> sequential read of MOE registration file --> display fields
Cmd05 --> SBMPGM --> background job running STC534 (listing, not staged)
```

All data leaving the module to STC532 is the raw screen entry; STC531 holds no
intermediate storage.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Teacher MOE Registration Maintenance (STC531FM, record format: SCRN1)

24 x 80 work-station screen.

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,18 | Centred system name | Output (System Control) | System branding in header |
| 1,71 | Current date (yellow, zero-edited) | Output (DATE10) | Today's date with century |
| 2,71 | Current time (yellow) | Output | Current time |
| 2,2 | Title "Teacher MOE Registration Maintenance" | Text | Screen purpose |
| 7,31 | Teacher Number | Input, 5-digit numeric, zero-edited | The teacher to register (zero = no teacher) |
| 7,37 | Teacher Name | Output, 40 chars, blue | Resolved from Teacher Master via SST508 |
| 9,31 | Course Short Name | Input, 8 chars | Course identifier entered by the user |
| 9,40 | Course Description | Output, 40 chars, pink | Resolved from Course Master |
| 10,31 | Course Number | Output, 6-digit numeric, zero-edited | Resolved from Course Short Name |
| 11,31 | Str/School Number | Input, 3-digit numeric, zero-edited | The school (zero = no school) |
| 11,35 | School Name | Output, 40 chars, blue | Resolved from School Master |
| 13,31 | MOE Effective Date | Input, 8-digit numeric shown day/month/year | From when the registration applies |
| 19,13 | Error message | Output, 60 chars, red | Validation failure text |
| 21,2 | Screen footer (System Control) | Output | Standard footer |
| 22,2 | "Cmd 01 = Return" | Label | Exit |
| 22,29 | "Cmd 03 = Srch Tchr MOE" | Label | Disabled in source |
| 22,58 | "Cmd 04 = Srch Tchr" | Label | Disabled in source |
| 23,2 | "Cmd 05 = Print" | Label | Batch listing |
| 23,29 | "Cmd 07 = Accept" (red) | Label | Validate and save (update) |
| 23,58 | "Cmd 09 = Add" (red) | Label | Create registration (no in-module checks) |
| 24,58 | "Roll keys To Page" (green) | Label | Browse help |

Field highlighting on error: Teacher Number (indicator 21), Course Short Name
(indicator 22), Str/School Number (indicator 23), MOE Effective Date (indicator 24) --
reverse video with protection, so the user cannot edit the highlighted field until the
field is corrected.

Command keys active: Cmd01, Cmd03, Cmd04, Cmd05, Cmd07, Cmd09 (Cmd02 declared in the
DDS but not handled by the program).

---

## 15. Reports

| Report | Trigger | Delivery | Contents |
|---|---|---|---|
| MOE Registration Listing | Cmd05 on SCRN1 | Background batch job via SBMPGM (program STC534) | Unable to determine from source code (STC534 not staged) |

The module does not wait for or confirm completion of the report; the user returns to
the entry screen immediately after submission.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC531CL | School User authentication gate (minimum level 1) | Available (SCSRC) |
| STC531 | STC531CL | Main program launch with user number | This module |
| SBMPGM | STC531 (Cmd05) | Submit listing program to batch | Available (CTLSRC) |
| STC534 | STC531 (via SBMPGM, Cmd05) | MOE registration listing | Not found |
| STC533 | STC531 (Cmd03) | MOE registration search popup | Not found |
| STC501 | STC531 (Cmd04) | Teacher search popup | Available (SCSRC, staged in _SUBPROGRAMS) |
| SST508 | STC531 | Concatenate the three teacher name parts into a 40-character display name | Available (SCSRC, staged in _SUBPROGRAMS; staged copy is a stub, interface per README) |
| SGM525 | STC531 | Calendar date validation (date in, valid-flag out) | Available (staged in _SUBPROGRAMS; library not recorded) |
| DATE10 | STC531 | Current date with century | Available (CTLSRC) |
| DAT507 | STC531 | Date format conversion (day-month-year to year-month-day and back) | Available (CTLSRC) |
| STC532 | STC531 (save) | Add/update processor for MOE registrations | Not found |

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| STC531FM | SCRN1 | Entry, browse, validation, and save screen |

---

## 17. Error Handling

Errors are handled with a compile-time message table (15 elements, 60 characters each)
and four field-highlight indicators (21-24). No errors are raised to the operating
system; all failures are shown on screen and the user corrects and retries.

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "Teacher Number cannot be zero !" | Teacher Number zero on Enter/Cmd07 | Teacher Number |
| ERR,2 | "Course Short Name cannot be blank !" | Course Short Name blank on Enter/Cmd07 | Course Short Name |
| ERR,3 | "Str/School Number cannot be zero !" | Str/School Number zero on Enter/Cmd07 | Str/School Number |
| ERR,4 | "Teacher Number not exist, please check !" | Teacher not found in Teacher Master | Teacher Number |
| ERR,5 | "Course Short Name not exist, please check !" | Short name not found in Course Master | Course Short Name |
| ERR,6 | "Str/School Number not exist, please check !" | School not found in School Master | Str/School Number |
| ERR,7 | "Teacher MOE record not exist, please check !" | Cmd07: no MOE record for the 4-part key | Teacher Number |
| ERR,8 | "MOE Effective Date cannot be blank !" | MOE Effective Date blank on Enter/Cmd07 | MOE Effective Date |
| ERR,9 | "Invalid Date key in, please check !" | SGM525 flags the MOE Effective Date as invalid | MOE Effective Date |

Messages ERR,10 through ERR,15 are declared but never assigned in the staged source.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from STC531CL with minimum level 1 |
| Access level | Hardcoded as 1 in STC531CL (fixed value) |
| User identity | Internal school user number passed to STC531 and on to STC532 with every save |
| Write authority | No direct writes in this module; STC532 performs all file updates |
| Delete | No delete function in this module |
| Failure behaviour | Unauthorised access ends the program silently (no message) |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC531CL]
    CLP --> SGM580[SGM580 School User check]
    CLP --> MAIN[STC531 main program]
    MAIN --> SBMPGM[SBMPGM batch submission]
    MAIN --> STC534[STC534 listing, not staged]
    SBMPGM -. submits .-> STC534
    MAIN --> STC532[STC532 save processor, not staged]
    MAIN --> SST508[SST508 name assembly]
    MAIN --> SGM525[SGM525 date check]
    MAIN --> DATE10[DATE10 current date]
    MAIN --> DAT507[DAT507 date conversion]
    STC532 --> STCMOE[(STCMOE MOE registrations)]
    MAIN -->|read| STCMOE
    MAIN -->|read| STCMST[(STCMST Teacher Master)]
    MAIN -->|read| SGMCCT[(SGMCCT Course Master)]
    MAIN -->|read| SGMCCTL[(SGMCCTL short-name lookup)]
    MAIN -->|read| TBLSTR[(TBLSTR School Master)]
    MAIN -->|read| MENUCTL[(MENUCTL System Control)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | STC531CL | 1 |
| 2 | SGM580, STC531 | 2 |
| 3 | SBMPGM, STC532, SST508, SGM525, DATE10, DAT507 | 3 |
| 4 | STC534 (via batch submission) | 4 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[STC531FM screen file] --> RPG[STC531]
    CLP[STC531CL] --> RPG
    CLP --> SGM580[SGM580]
    RPG --> STCMOE[STCMOE]
    RPG --> STCMST[STCMST]
    RPG --> SGMCCT[SGMCCT]
    RPG --> SGMCCTL[SGMCCTL]
    RPG --> TBLSTR[TBLSTR]
    RPG --> MENUCTL[MENUCTL]
    RPG --> STC532[STC532 not staged]
    RPG --> STC534[STC534 not staged]
    RPG --> STC533[STC533 not staged]
    RPG --> STC501[STC501]
    RPG --> UTILS[DATE10, DAT507, SGM525, SST508, SBMPGM]
```

Dependencies not available in staging are STC532, STC533, and STC534 (marked Not
found). STC501 (teacher search) is staged in _SUBPROGRAMS.

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III. The
  program references database files and other programs by simple name without library
  qualification, consistent with OPM binding.
- **Screen processing:** classic work-station display file with EXFMT-driven main
  loop and command-key routing (no separate screen record per action).
- **Data access:** direct keyed reads (chain) for validation; sequential read with
  manual repositioning for the roll-key browse. No write operations in this program.
- **Error model:** screen-level message table with field highlighting; no message
  file or job-log errors.
- **Sharing:** date handling (DATE10, DAT507, SGM525), name assembly (SST508), batch
  submission (SBMPGM), and authentication (SGM580) are shared utility programs used
  across the application.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including validation chain |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 12.6 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Low overall: one screen, one loop, four short subroutines, no nested transaction
  handling.
- The validation chain is a flat sequence of nine checks; the roll-key browse is the
  longest block (~30 lines per direction due to the wrap logic).
- Control flow is tag/goto based (START, ADDREC, END), typical of OPM RPG III.

### 23.2 Notable Patterns

- Standard SGM580 School User gate in the CL controller with a hardcoded minimum
  level (1) and the program name passed for menu-control checks.
- 4-part KLIST key built in code (not a file key reference) for the MOE existence
  check.
- Date values carried in two variables: day-month-year for the screen (EFFDTE) and
  year-month-day numeric for storage/lookup (EFFDTX), converted with DAT507.
- Best-effort lookups on browse (missing reference blanks the field, no error)
  contrast with strict lookups on validation (missing reference is an error).

### 23.3 Missing Documentation

- STCMOE physical file definition not staged; key definitions inferred from the KLIST.
- STC532, STC533, STC534 sources not staged; save, search, and print behaviour cannot
  be confirmed.
- STC531CL declares variables &FLAG, &INCNTR, &NAME, &CMD that are never used --
  leftovers of a copy-pasted controller template.
- Cmd02 is declared in the display file but has no handler and no on-screen label.

### 23.4 Commented-out / Removed Code

- **No functional code is commented out in the staged source.** Every statement that
  executes at runtime is present, and the Cmd03 (lines 73-94) and Cmd04 (lines 98-104)
  search handlers are fully active.
- **Sequence-area residue, lines 73-94 and 98-104:** some lines in these two blocks
  carry a dash or a vertical-bar character in the leading sequence-number area (columns
  1-5). In OPM fixed-format RPG the sequence-number area is ignored by the compiler;
  a line is a comment only when column 7 holds a star (or dash). Column 7 is blank on
  every line of both blocks, so all of them compile and execute. The markers are
  residue of an earlier edit (the blocks were likely disabled and later re-activated
  without tidying the sequence area). They have no effect on behaviour and should be
  cleaned up in any modernisation.
- **Line 91 (MOVEL *BLANK ADDFLG 1):** this statement blanks the add flag in the
  "record picked" branch of the Cmd03 handler. It is active, intentional, and correct:
  a pick from the MOE search is saved as an update, not an add.
- **Standard comment lines:** the genuine comment lines in the file use the normal
  column-7 star (e.g., the banner lines above each handler, line 79 inside the Cmd03
  block, and the section dividers at lines 105-107). No business logic is hidden in
  comments.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| STCMOE | Read (IF) | Not found | Primary entity; file definition not staged |
| STCMST | Read (IF) | Available | Staged at SST930_Print_Student_IU_Transaction\STCMST.pf |
| SGMCCT | Read (IF) | Available | Staged in _SUBPROGRAMS\SGMCCT.pf |
| SGMCCTL1 | Read (IF) | Available | Staged in _SUBPROGRAMS\SGMCCTL1.lf (logical over SGMCCT) |
| TBLSTR | Read (IF) | Available | Staged in _SUBPROGRAMS\TBLSTR.pf |
| MENUCTL | Read (IF) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication | Available (SCSRC) |
| STC531 | This module | This module |
| STC532 | Save processor | Not found |
| STC533 | MOE search (Cmd03) | Not found |
| STC534 | Batch listing (Cmd05) | Not found |
| STC501 | Teacher search (Cmd04) | Available (SCSRC, staged in _SUBPROGRAMS) |
| SST508 | Name assembly | Available (SCSRC, staged in _SUBPROGRAMS; staged copy is a stub) |
| SGM525 | Date validation | Available (staged in _SUBPROGRAMS; library not recorded) |
| DATE10 | Current date with century | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| SBMPGM | Batch submission | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC531FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in STC531) | -- |

The print path submits STC534 to batch; any printer file used is inside STC534 (Not
found).

### A.5 Summary

6 database files (5 available, 1 not found: STCMOE definition). 11 programs in the
call map (8 available, 3 not found: STC532, STC533, STC534). 1 display file (staged).
No printer files referenced directly.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| STC531CL.CLP | 31 | 01_SOURCE_FILE\STC531_Teacher_MOE_Registration_Maintenance\STC531CL.CLP |
| STC531.RPG | 327 | 01_SOURCE_FILE\STC531_Teacher_MOE_Registration_Maintenance\STC531.RPG |
| STC531FM.DSPF | 89 | 01_SOURCE_FILE\STC531_Teacher_MOE_Registration_Maintenance\STC531FM.DSPF |
| STCMST.pf (reference) | staged | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf |
| SGMCCT.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCT.pf |
| SGMCCTL1.lf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCTL1.lf |
| TBLSTR.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| SGM525.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |

Full text of every file is in the staged source folder; line references in this
document point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S301_S350_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 STC531CL (2 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth (MINLVL=1, PRGNM='STC531') | Available (SCSRC) |
| STC531 | Main program (parm: internal user number) | This module |

### D.2 STC531 (10 active external calls, 8 distinct programs)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| DATE10 | Current date with century for header | 46 | Available (CTLSRC) |
| SBMPGM | Batch submit (Cmd05, target STC534) | 65 | Available (CTLSRC) |
| STC533 | MOE search (Cmd03) | 74 | Not found |
| STC501 | Teacher search (Cmd04) | 99 | Available (SCSRC, staged in _SUBPROGRAMS) |
| SST508 | Teacher display-name assembly | 154 (validation), 273 (browse) | Available (SCSRC, staged in _SUBPROGRAMS) |
| SGM525 | Calendar date validation (Cmd07/Enter) | 213 | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion | 225 (save path), 307 (browse) | Available (CTLSRC) |
| STC532 | Save (Cmd09 add / Cmd07 accept / Cmd03 pick) | 246 | Not found |

### D.3 Summary Statistics

- Total CALL sites in STC531: 10 (all active; 8 distinct programs).
- Total database files opened: 6 (all read-only).
- Total subroutines: 4 (CONDTE, RTRTCH, RTRCRS, RTRSTR).
- Error messages assigned: 9 of 15 declared.

---

*End of STC531 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: STC531CL.CLP, STC531.RPG, STC531FM.DSPF plus staged reference layouts*
*Document standard: Business View v2 | December 2026*
