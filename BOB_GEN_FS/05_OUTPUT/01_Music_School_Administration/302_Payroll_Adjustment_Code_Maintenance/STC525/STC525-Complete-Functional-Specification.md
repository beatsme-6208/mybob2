# STC525 -- Payroll Adjustment Code Maint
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 12.3 |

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

The Payroll Adjustment Code Maint module (STC525) maintains the payroll adjustment
codes used by the payroll functions of the Music School Administration System. An
adjustment code is a 2-character code with a 40-character description, stored in the
Payroll Adjustment Code table (STCRSN).

The module is a single green-screen entry/browse screen. It validates an entered code
against the table and shows the description, but delegates every actual save to a
separate maintenance program (STC529). The add flow (Cmd09) clears the code and hands
control to STC529 in add mode; the search flow (Cmd02, program STC527) immediately
re-saves a picked code as an update. Browsing uses the roll keys with wrap-around, and
a batch print (STC528) is available via Cmd05.

The module targets the OPM (Open Production Library) compilation environment on IBM i
(AS/400) and uses classic fixed-format RPG III with command-key driven processing.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| STC525CL.CLP | CL controller (auth and launch) | 01_SOURCE_FILE\STC525_Payroll_Adjustment_Code_Maintenance\STC525CL.CLP |
| STC525.RPG | Main RPG program | 01_SOURCE_FILE\STC525_Payroll_Adjustment_Code_Maintenance\STC525.RPG |
| STC525FM.DSPF | Display file (SCRN1) | 01_SOURCE_FILE\STC525_Payroll_Adjustment_Code_Maintenance\STC525FM.DSPF |
| MENUCTL.pf | System Control layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |

### 1.2 Scope

**In scope:** everything done by STC525CL and STC525 with the staged sources,
including the code check, the delegation of saves to STC529, the search handoff to
STC527, the batch print submission, and the browse behaviour.

**Out of scope (source not staged, marked Not found in Appendix A):** the save
processor STC529, the search program STC527, the print program STC528, and the
physical file definition of STCRSN itself.

---

## 2. Program Overview

### 2.1 STC525CL -- CL Controller

The controller performs the entry security check and launches the main program:

1. Retrieves the current IBM i user profile (RTVUSRPRF).
2. Calls the shared School User authentication program SGM580 with minimum access
   level 1 and the program name 'STC525'.
3. If the check returns anything other than 'OK', the program ends immediately and
   silently (no message).
4. If authorised, it calls STC525 passing the internal school user number.

Called programs: SGM580, STC525.

### 2.2 STC525 -- Payroll Adjustment Code Maintenance RPG

A fixed-format OPM RPG program (133 lines staged). Main characteristics:

- Opens the work-station display file STC525FM and the database files MENUCTL (system
  header) and STCRSN (adjustment codes, read-only, keyed).
- Accepts one parameter: the internal school user number (5 digits).
- Initialises the adjustment code to blank; the add flag is blanked at the start of
  every loop pass.
- Reads the system control record (centred system name, screen footer).
- Gets the current date with century (DATE10) for the screen header.
- Enters a main loop (EXFMT on SCRN1) routing on the command keys.
- Contains a compile-time error message table with 15 elements; 2 messages are
  assigned (see Section 17).
- Header note (24 Sept 2008): a record-status field (STCSTS) was added to STCRSN; this
  staged program version does not reference it.

### 2.3 STC525FM -- Display File

One record format: SCRN1 (24 rows x 80 columns).

- Command keys declared: Cmd01, Cmd02, Cmd03 (declared, unhandled), Cmd05, Cmd07,
  Cmd09; KEEP; ROLLUP(88) / ROLLDOWN(89).
- Header: program name 'STC525' (row 2), centred system name from System Control (row
  1), title "Maintain Payroll Adjustment Code" (row 2), current date and time (rows
  1-2), screen footer from System Control (row 21).
- Input field: Adjustment Code (row 10, 2 characters, blanks).
- Output fields: Description (row 10, 40 chars, blue, starts at column 39), error
  message (row 19, 60 chars, red).
- On-screen labels: 'Cmd 01 = Return' (22,2), 'Cmd 02 = Adj Code Srch' (22,29),
  'Cmd 05 = Print' (22,63), 'Cmd 07 = Accept' (23,2, red), 'Cmd 09 = Add Record'
  (23,29, red), 'Roll keys To Page' (23,63, green).
- Field-highlight indicator: 21 on Adjustment Code (reverse-video plus protection).

---

## 3. Functional Specification

### 3.1 STC525CL -- User Authentication and Program Launch

When the user selects the module from the menu, the controller retrieves the IBM i
user profile and calls SGM580 (School User check, minimum level 1, program name
'STC525'). If the returned code is not 'OK', the program ends without any message.
Otherwise STC525 is launched with the internal school user number.

Business effect: only registered school users at level 1 or higher ever see the
screen; everyone else is returned to the menu silently.

### 3.2 STC525 -- Mainline Initialisation (before the loop)

Before the screen first appears, the program:

1. Clears the Adjustment Code.
2. Reads the system control record for the screen header text.
3. Calls DATE10 to obtain the current date with century and time for the header.
4. Enters the main loop (tag START).

At the top of every loop pass, the add flag is set to blank and the error message is
cleared.

### 3.3 STC525 -- SCRN1 Command Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (Return) | Exit | Ends the program normally. |
| Cmd02 (Adj Code Srch) | Search | Opens the search program STC527 with the code field. Cancel clears the description; a picked code is passed to STC529 immediately as an update (Section 3.5). |
| Cmd03 | Declared in the screen file | No handler in the program; has no effect. |
| Cmd05 (Print) | Batch listing | Submits the listing program STC528 to batch via SBMPGM, then returns to the entry screen. |
| Cmd07 (Accept) | Check and save | Runs the validation (Section 3.4); on success passes the code to STC529 as a non-add (update) call. |
| Cmd09 (Add Record) | New code | Blanks the code, sets the add flag to 'A', and calls STC529 in add mode (Section 3.6). |
| Roll-Up / Roll-Down | Browse | Pages through adjustment codes with wrap-around (Section 3.7). |
| Enter (no key) | Check only | Runs the same validation as Cmd07 but returns to the entry screen without calling the save program. |

### 3.4 STC525 -- Enter / Cmd07 Validation

The following checks run in order. Any failure shows the corresponding message on row
19, highlights the code field, and returns to the entry screen.

1. **Adjustment Code not blank** -- else "Adjustment Code cannot be blank !".
2. **Adjustment Code exists** -- the code is looked up in the Payroll Adjustment Code
   table (STCRSN). If found, the description is displayed. If not found, the
   description is cleared and "Adjustment Code not exist, please check !" is shown.

After both checks pass: if plain Enter was pressed, the program returns to the entry
screen (nothing is saved). If Cmd07 was pressed, processing continues to the save.

### 3.5 STC525 -- Cmd07 Accept and Cmd02 Search-Pick Save

The save point (tag ADDREC) is reached in two ways:

- **Cmd07 (Accept):** after the validation chain of Section 3.4 passes.
- **Cmd02 (Adj Code Srch):** when the search program STC527 returns a non-blank code.
  (If the search returns blank -- user cancelled -- the description is cleared and the
  screen continues without a save.)

At the save point the program calls STC529 with: the Adjustment Code, the internal
school user number, and the add flag (blank on both of these paths -- the add flag is
blanked at the top of each loop and neither path sets it to 'A'). After the call
returns, the program returns to the entry screen. The actual effect of STC529 on these
calls is Unable to determine from source code (STC529 not staged).

### 3.6 STC525 -- Cmd09 Add

Pressing Cmd09 (Add Record):

1. Sets the add flag to 'A'.
2. Blanks the Adjustment Code field.
3. Jumps to the save point and calls STC529 with the blank code, the user number, and
   the 'A' flag.

This screen never collects the new code or description; the actual new-code entry
happens inside STC529 (Unable to determine from source code -- STC529 not staged).
After the call, the program returns to the entry screen.

### 3.7 STC525 -- Roll-Key Browse

- **Roll-Up (forward):** positions at the first adjustment code and reads forward.
- **Roll-Down (backward):** positions at the last adjustment code and reads backward.
- If the sequence runs past the end (forward) or the beginning (backward), the list
  wraps: the program repositions to the start (SETLL at the lowest value) or the end
  (SETGT at the highest value) and reads again, so browsing never dead-ends.
- For each record found, the screen shows the 2-character code and its description.

---

## 4. Logical Application Structure

```
STC525CL (CL controller)
 |-- SGM580            School User authentication (MINLVL = 1)
 |-- STC525            Main program
      |-- SCRN1        Single entry/browse screen (STC525FM)
      |    |-- Cmd01   Exit
      |    |-- Cmd02   Search (STC527); picked code -> save via STC529
      |    |-- Cmd05   Batch print (SBMPGM -> STC528)
      |    |-- Cmd07   Code check -> save via STC529 (update flag)
      |    |-- Cmd09   Add flag = A, code blanked -> save via STC529 (add mode)
      |    |-- Enter   Code check, no save
      |    |-- Roll    Browse STCRSN with wrap-around
      |-- Check
      |    |-- STCRSN  Payroll Adjustment Code table (existence, description)
      |-- Save
      |    |-- STC529  Add/update processor (not staged)
      |-- Utilities
           |-- DATE10  Current date with century
           |-- SBMPGM  Batch job submission
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects "Payroll Adjustment Code Maint" from the menu. STC525CL runs the
   SGM580 School User check (minimum level 1). On failure the program ends silently.
2. SCRN1 opens. The user may: exit (Cmd01); print (Cmd05, batch); add (Cmd09); search
   (Cmd02); check (Enter) or check-and-save (Cmd07); browse (roll keys).
3. On Enter/Cmd07 the system validates that the code is present and exists, showing
   the description when it does. Cmd07 additionally calls STC529 to re-save the code
   as an update.
4. Cmd09 clears the code and hands control to STC529 in add mode. Cmd02 opens STC527;
   a picked code is passed to STC529 as an update immediately.
5. Browsing loads records sequentially with wrap at both ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Payroll Adjustment Code Maint] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SCRN1: entry screen opens]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd05 Print --> G[Submit STC528 listing to batch via SBMPGM] --> D
    E -- Cmd09 Add Record --> H[Blank the code, set add flag, call STC529 in add mode] --> I[Return to SCRN1]
    E -- Cmd02 Adj Code Srch --> J[Open search program STC527]
    J -- user cancels --> K[Clear description, stay on SCRN1] --> D
    J -- user picks a code --> L[Call STC529 with picked code, add flag blank, as update] --> D
    E -- Roll keys --> M[Page through adjustment codes with wrap, show code and description] --> D
    E -- Enter or Cmd07 --> N{Adjustment Code not blank?}
    N -- no --> O[Error: Adjustment Code cannot be blank] --> D
    N -- yes --> P{Code exists in Payroll Adjustment Code table?}
    P -- no --> Q[Error: Adjustment Code not exist] --> D
    P -- yes --> R[Show description] --> S{Cmd07 pressed?}
    S -- no --> D
    S -- yes --> T[Call STC529 with code, user, add flag blank, as update] --> D
```

---

## 6. Decision Logic

### 6.1 Enter vs Cmd07

Both keys run the identical check sequence. The difference is the final step: plain
Enter returns to the entry screen without saving (the guard is "if Cmd07 is NOT
pressed, go back to start"); Cmd07 falls through to the save point.

### 6.2 Save Mode Is Chosen by the Add Flag

- Cmd09 sets the add flag to 'A' before the save call: STC529 runs in add mode with a
  blank code.
- Cmd07 and Cmd02 save with a blank add flag: STC529 runs in non-add (update) mode
  with the validated or search-picked code.
- The add flag is reset to blank at the top of every screen pass, so it can only ever
  carry 'A' from a fresh Cmd09 press.

### 6.3 Search Fill Decision

The search program STC527 returns the code field either blank (cancelled) or filled
(picked). Blank clears the description and continues; non-blank jumps to the save
point -- a picked code is therefore re-saved immediately without any confirmation on
this screen.

### 6.4 Browse Wrap Decision

The browse read sets a "no more records" flag. When it is set, the program repositions
to the opposite end of the file (lowest value for forward wrap, highest value for
backward wrap) and reads once more -- giving continuous wrap-around in both
directions.

---

## 7. State Transitions

The module has one working flag (the add flag) and one screen.

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Entry blank | Code field empty; no description | Program start; after a cancelled search; after each save | Any user action |
| Code entered | A code is on the screen | User typing | Validation result |
| Browsed record | An adjustment code is loaded on screen | Roll key | Any user action |
| Add mode | Add flag = 'A', code blanked | Cmd09 pressed | Save via STC529 completes |
| Program ended | Return to menu | Cmd01; SGM580 failure in controller | -- |

Screen state note: after any failed check the code remains as entered so the user can
correct and retry; the description is cleared only when the code is not found or the
search is cancelled.

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki). Rule text in business language; the
evidence reference identifies the staged source location.

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL
controller retrieves the IBM i user profile and calls SGM580 before launching STC525.
If the check fails, the program ends silently with no message.

Source: STC525CL.CLP lines 20-29 (RTVUSRPRF, CALL SGM580, IF &CANCOD *NE 'OK' GOTO END, CALL STC525).

### BR-002: Access Level Minimum of 1 Required

The minimum access level required to use this module is 1, fixed in the controller
program. It cannot be changed without a source code change and recompile.

Source: STC525CL.CLP line 6 (DCL &MINLVL VALUE(1)).

### BR-003: Adjustment Code Cannot Be Blank on Check or Accept

When pressing Enter or Cmd07, the Adjustment Code must not be blank; otherwise
"Adjustment Code cannot be blank !" is shown and the field is highlighted.

Source: STC525.RPG lines 97-101.

### BR-004: Adjustment Code Must Exist in the Adjustment Code Table

The Adjustment Code entered must exist in the Payroll Adjustment Code table (STCRSN).
When found, the description is displayed; when not found, the description is cleared
and "Adjustment Code not exist, please check !" is shown.

Source: STC525.RPG lines 103-110 (chain on STCRSN; found loads the description; not found blanks it and fails with ERR,2).

### BR-005: Accept (Cmd07) Passes the Code to the Save Program as a Non-Add

After the code has been validated, pressing Cmd07 (Accept) hands the code to the
maintenance program STC529 together with the user identity and a blank add flag -- as
an update/re-save of the existing code. Plain Enter performs the same checks but
returns to the screen without calling the save program. The effect of STC529 on this
call is Unable to determine from source code (STC529 not staged).

Source: STC525.RPG lines 112-121 (NKG guard; ADDREC calls STC529 with code, user number, add flag) and line 38 (add flag blanked at top of loop).

### BR-006: Add (Cmd09) Clears the Code and Launches the Save Program in Add Mode

Pressing Cmd09 (Add Record) blanks the Adjustment Code field, sets the add flag to
'A', and immediately calls STC529 with the blank code and the add flag. The actual
new-code entry happens inside STC529: Unable to determine from source code (STC529 not
staged).

Source: STC525.RPG lines 69-73 (Cmd09 handler) and lines 116-121 (save call).

### BR-007: Search (Cmd02) Fills the Code and Immediately Saves as a Non-Add

Pressing Cmd02 (Adj Code Srch) opens the search program STC527. A cancelled search
(blank return) clears the description and continues. A picked code jumps straight to
the save point and calls STC529 with the code and a blank add flag -- the picked code
is re-saved as an update without further user action.

Source: STC525.RPG lines 56-65 (Cmd02 handler: call STC527; blank clears description; else jump to save).

### BR-008: Roll-Up and Roll-Down Browse Wraps at Both Ends

The Roll-Up and Roll-Down keys page through all adjustment codes sequentially.
Forward past the last record wraps to the first; backward past the first wraps to the
last. Each browsed record shows the code and its description.

Source: STC525.RPG lines 75-95 (SETLL / SETGT wrap logic; loads code and description).

### BR-009: Print (Cmd05) Submits the Listing Program to Batch

Pressing Cmd05 (Print) submits the adjustment code listing program STC528 to run in
the background via the shared batch submission utility (SBMPGM). The user is not
blocked while the report runs. The contents and layout of the listing are defined in
STC528: Unable to determine from source code (STC528 not staged).

Source: STC525.RPG lines 49-53 (Cmd05 handler: call SBMPGM with program name 'STC528').

### BR-010: The 2008 Status-Field Change Is Not Reflected in This Program

The program header notes that on 24 Sept 2008 a record-status field (STCSTS) was
added to the Payroll Adjustment Code table. This staged version of STC525 does not
read, display, or check that status field anywhere: there is no active/inactive filter
on browse, no status check on Enter/Cmd07, and no status shown on the screen. Whether
the status field is enforced by the save program (STC529) is Unable to determine from
source code (STC529 not staged).

Source: STC525.RPG lines 7-10 (header note); no reference to STCSTS in the program body or the screen file.

### BR-011: Cmd03 Is Declared on the Screen But Has No Function

The screen file declares a Cmd03 (F3) key, but the program contains no handler for it
and no on-screen label. Pressing Cmd03 has no effect.

Source: STC525FM.DSPF line 15 (CF03 declared); no KC handler in STC525.RPG.

---

## 9. User Stories

Full stories (also in the User Stories document). Acceptance criteria are testable and
traceable to the staged source.

### US-001 | Secure Access to Payroll Adjustment Code Maintenance

**As a** Teacher Administration user,
**I want to** be sure that only authorised staff can open the Payroll Adjustment Code
Maintenance module,
**so that** the payroll adjustment code list is protected from unauthorised changes.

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

### US-002 | Browse Adjustment Codes

**As a** Teacher Administration user,
**I want to** page through all payroll adjustment codes using the roll keys,
**so that** I can review the code list and find the code I need.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I press the Roll-Up key on the entry screen: the next adjustment code is
  loaded and the screen shows the 2-character code with its description.
- Given I press the Roll-Down key: the previous code is loaded the same way.
- Given I roll past the last code forward: the list wraps around to the first code.
- Given I roll past the first code backward: the list wraps around to the last code.
- Given I press the Return key (Cmd01) at any time: the module closes and I return to
  the menu.

**Business Rules Covered:** BR-008

---

### US-003 | Check and Accept an Existing Adjustment Code

**As a** Teacher Administration user,
**I want to** enter an adjustment code and have the system show me its description and
check it,
**so that** I can confirm the code is valid before payroll uses it.

**Priority:** P0 -- Must Have | **Confidence:** High (for the checks in this module);
Medium (for the Cmd07 save, delegated to STC529)

**Acceptance Criteria**

- Given I enter a 2-character adjustment code and press Enter: the system checks that
  the code is not blank and that it exists in the adjustment code table; when it
  exists, the description is displayed next to the code and nothing is saved.
- Given the code is blank: the system shows "Adjustment Code cannot be blank !" and
  highlights the code field.
- Given the code does not exist: the system shows "Adjustment Code not exist, please
  check !", clears the description, and highlights the code field.
- Given I press Cmd07 (Accept) with a valid code: after the same checks, the code is
  passed to the maintenance program (STC529) with a non-add (update) flag and my user
  identity. The exact effect of that update is defined in STC529: Unable to determine
  from source code (STC529 not staged).

**Business Rules Covered:** BR-003, BR-004, BR-005

---

### US-004 | Add a New Adjustment Code

**As a** Teacher Administration user,
**I want to** add a new payroll adjustment code with a description,
**so that** payroll can apply the new adjustment type.

**Priority:** P0 -- Must Have | **Confidence:** Low (the actual new-code entry happens
in STC529, which is not staged)

**Acceptance Criteria**

- Given I press Cmd09 (Add Record) on the entry screen: the code field on this screen
  is cleared and the maintenance program (STC529) is called immediately in add mode
  with a blank code and my user identity.
- Given STC529 runs: the new code and description are collected and saved there -- the
  layout of that entry, its validation, and its save are defined in STC529: Unable to
  determine from source code (STC529 not staged).
- Given the add flow completes: control returns to the entry screen (SCRN1).

**Business Rules Covered:** BR-006

**Important Note for Business Owners:** this screen does not ask for the new code or
description itself; the add is finished inside the maintenance program.

---

### US-005 | Search for an Adjustment Code

**As a** Teacher Administration user,
**I want to** pick an adjustment code from a search screen,
**so that** I do not have to remember or roll to the exact code.

**Priority:** P2 -- Nice to Have | **Confidence:** Low (search program STC527 not
staged)

**Acceptance Criteria**

- Given I press Cmd02 (Adj Code Srch) on the entry screen: the search program (STC527)
  opens. Its layout and search criteria are defined in STC527: Unable to determine
  from source code (STC527 not staged).
- Given I cancel the search: the description on the main screen is cleared and I stay
  on the entry screen.
- Given I pick a code from the search: the code is passed to the maintenance program
  (STC529) immediately as an update (re-save) together with my user identity -- there
  is no separate confirm step on this screen. What the save changes: Unable to
  determine from source code (STC529 not staged).

**Business Rules Covered:** BR-007

**Note for Business Owners:** a successful search is not just a fill-in -- it triggers
the save call right away.

---

### US-006 | Print the Adjustment Code Listing

**As a** Teacher Administration user or Manager,
**I want to** produce a printed listing of the payroll adjustment codes,
**so that** payroll and management can review the code list on paper.

**Priority:** P2 -- Nice to Have | **Confidence:** Low (listing program STC528 not
staged)

**Acceptance Criteria**

- Given I press Cmd05 (Print) on the entry screen: the system submits the listing
  program (STC528) to run as a background batch job.
- Given the job is submitted: I do not have to wait for it to finish and I return to
  the entry screen immediately.
- Given the report runs: its contents and layout are defined in the listing program
  (STC528): Unable to determine from source code (STC528 not staged).

**Business Rules Covered:** BR-009

**Note for Business Owners:** the print function depends on the shared batch
submission utility (SBMPGM) and the listing program STC528.

---

## 10. Validation Rules

| ID | Field or Condition (Enter or Cmd07) | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | Adjustment Code | Must not be blank | "Adjustment Code cannot be blank !" |
| V-002 | Adjustment Code | Must exist in Payroll Adjustment Code table (STCRSN) | "Adjustment Code not exist, please check !" |

Note: neither the add path (Cmd09) nor the search path (Cmd02) runs these checks in
this module -- the code passed to STC529 on those paths is a blank code (add) or a
search-selected code (search).

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Adjustment Code Entry | The screen data: the 2-character code, the resolved description, and the add flag. | Created on the screen; handed to STC529 on save; cleared afterwards. |
| Adjustment Code Record | A stored record in the Payroll Adjustment Code table, addressed by the 2-character code. | Browsed with the roll keys; existence-checked on Enter/Cmd07; written only by STC529. |
| Search Selection | The code picked in the STC527 search screen (or a cancellation). | Returned to STC525; a pick triggers the save call; a cancel clears the description. |
| Batch Print Request | A submission of the listing program STC528 to the background job queue. | Created on Cmd05; the module does not track its outcome. |

---

## 12. Database Analysis

### 12.1 STCRSN -- Payroll Adjustment Code

Opened read-only (IF, keyed). No physical file definition is staged: the full layout
is Unable to determine from source code. Fields provable from program usage:
Adjustment Code (STARSC, Character 2, chain key) and Description (STARDS, Character
40). The 2008 header note adds a record-status field (STCSTS); its length and values
are not provable from staged source.

### 12.2 MENUCTL -- System Control

Opened read-only. Single control record (chain on key 1). Fields used: centred system
name (CTLCTR) for the header and screen title (CTLSCR) for the footer. Full layout
staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf.

### 12.3 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    PAYROLL_ADJUSTMENT_CODE {
        string AdjustmentCode PK
        string AdjustmentDescription
        string RecordStatus
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SYSTEM_CONTROL ||--o{ PAYROLL_ADJUSTMENT_CODE : "screen header for"
```

(The adjustment code is a standalone reference table in this module; the only
relationship shown is the screen-header dependency on System Control.)

---

## 13. Data Flow

```
User entry (SCRN1)
  |  Adjustment Code
  v
STC525 check
  |-- read: Payroll Adjustment Code table (existence, description)
  v
STC529 (save processor, not staged)
  |  receives: adjustment code, user number, add flag
  |  (Cmd09: blank code + add flag 'A'; Cmd07/Cmd02: code + blank flag)
  v
Payroll Adjustment Code table (insert or update inside STC529)

Cmd02 --> STC527 (search, not staged) --> picked code --> STC529 (update)
Roll keys --> sequential read of Payroll Adjustment Code table --> display fields
Cmd05 --> SBMPGM --> background job running STC528 (listing, not staged)
```

All data leaving the module to STC529 is the raw screen entry (or a blank code for
adds); STC525 holds no intermediate storage.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Maintain Payroll Adjustment Code (STC525FM, record format: SCRN1)

24 x 80 work-station screen.

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,18 | Centred system name | Output (System Control) | System branding in header |
| 1,71 | Current date (yellow, zero-edited) | Output (DATE10) | Today's date with century |
| 2,71 | Current time (yellow) | Output | Current time |
| 2,18 | Title "Maintain Payroll Adjustment Code" | Text | Screen purpose |
| 10,36 | Adjustment Code | Input, 2 characters | The code to check/save/add (blank = no code) |
| 10,39 | Description | Output, 40 chars, blue | Resolved from the adjustment code table |
| 19,11 | Error message | Output, 60 chars, red | Check failure text |
| 21,2 | Screen footer (System Control) | Output | Standard footer |
| 22,2 | "Cmd 01 = Return" | Label | Exit |
| 22,29 | "Cmd 02 = Adj Code Srch" | Label | Code search |
| 22,63 | "Cmd 05 = Print" | Label | Batch listing |
| 23,2 | "Cmd 07 = Accept" (red) | Label | Check and save (update) |
| 23,29 | "Cmd 09 = Add Record" (red) | Label | New code (entry in STC529) |
| 23,63 | "Roll keys To Page" (green) | Label | Browse help |

Field highlighting on error: Adjustment Code (indicator 21) -- reverse video with
protection, so the user cannot edit the highlighted field until the code is corrected.

Command keys active: Cmd01, Cmd02, Cmd05, Cmd07, Cmd09 (Cmd03 and Cmd02-adjacent
keys: Cmd03 declared in the DDS but not handled by the program).

---

## 15. Reports

| Report | Trigger | Delivery | Contents |
|---|---|---|---|
| Adjustment Code Listing | Cmd05 on SCRN1 | Background batch job via SBMPGM (program STC528) | Unable to determine from source code (STC528 not staged) |

The module does not wait for or confirm completion of the report; the user returns to
the entry screen immediately after submission.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC525CL | School User authentication gate (minimum level 1) | Available (SCSRC) |
| STC525 | STC525CL | Main program launch with user number | This module |
| SBMPGM | STC525 (Cmd05) | Submit listing program to batch | Available (CTLSRC) |
| STC528 | STC525 (via SBMPGM, Cmd05) | Adjustment code listing | Not found |
| STC527 | STC525 (Cmd02) | Adjustment code search popup | Not found |
| STC529 | STC525 (save) | Add/update processor for adjustment codes | Not found |
| DATE10 | STC525 | Current date with century | Available (CTLSRC) |

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| STC525FM | SCRN1 | Entry, browse, check, and save screen |

---

## 17. Error Handling

Errors are handled with a compile-time message table (15 elements, 60 characters each)
and one field-highlight indicator (21). No errors are raised to the operating system;
all failures are shown on screen and the user corrects and retries.

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "Adjustment Code cannot be blank !" | Adjustment Code blank on Enter/Cmd07 | Adjustment Code |
| ERR,2 | "Adjustment Code not exist, please check !" | Code not found in STCRSN on Enter/Cmd07 | Adjustment Code |

Messages ERR,3 through ERR,15 are declared but never assigned in the staged source.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from STC525CL with minimum level 1 |
| Access level | Hardcoded as 1 in STC525CL (fixed value) |
| User identity | Internal school user number passed to STC525 and on to STC529 with every save |
| Write authority | No direct writes in this module; STC529 performs all file updates |
| Delete | No delete function in this module |
| Failure behaviour | Unauthorised access ends the program silently (no message) |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC525CL]
    CLP --> SGM580[SGM580 School User check]
    CLP --> MAIN[STC525 main program]
    MAIN --> SBMPGM[SBMPGM batch submission]
    MAIN --> STC528[STC528 listing, not staged]
    SBMPGM -. submits .-> STC528
    MAIN --> STC529[STC529 save processor, not staged]
    MAIN --> STC527[STC527 search, not staged]
    MAIN --> DATE10[DATE10 current date]
    STC529 --> STCRSN[(STCRSN adjustment codes)]
    MAIN -->|read| STCRSN
    MAIN -->|read| MENUCTL[(MENUCTL System Control)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | STC525CL | 1 |
| 2 | SGM580, STC525 | 2 |
| 3 | SBMPGM, STC529, STC527, DATE10 | 3 |
| 4 | STC528 (via batch submission) | 4 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[STC525FM screen file] --> RPG[STC525]
    CLP[STC525CL] --> RPG
    CLP --> SGM580[SGM580]
    RPG --> STCRSN[STCRSN]
    RPG --> MENUCTL[MENUCTL]
    RPG --> STC529[STC529 not staged]
    RPG --> STC527[STC527 not staged]
    RPG --> STC528[STC528 not staged]
    RPG --> UTILS[DATE10, SBMPGM]
```

Dependencies not available in staging are STC527, STC528, and STC529 (marked Not
found).

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III. The
  program references database files and other programs by simple name without library
  qualification, consistent with OPM binding.
- **Screen processing:** classic work-station display file with EXFMT-driven main
  loop and command-key routing.
- **Data access:** direct keyed read (chain) for the code check; sequential read with
  manual repositioning for the roll-key browse. No write operations in this program.
- **Error model:** screen-level message table with field highlighting; no message
  file or job-log errors.
- **Sharing:** date handling (DATE10), batch submission (SBMPGM), and authentication
  (SGM580) are shared utility programs used across the application.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including check and save paths |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 12.3 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Very low: one screen, one loop, no subroutines, 133 staged lines.
- The main loop is a flat sequence of command-key handlers followed by the check
  chain.
- Control flow is tag/goto based (START, ADDREC, END), typical of OPM RPG III.

### 23.2 Notable Patterns

- Standard SGM580 School User gate in the CL controller with a hardcoded minimum
  level (1) and the program name passed for menu-control checks.
- The add flag is blanked at the top of every loop pass, so it only ever carries 'A'
  from a fresh Cmd09 press -- a defensive pattern against a stale add flag.
- Save delegation with a single processor (STC529) used for add, update, and
  search-pick paths, discriminated by the add flag.
- The description output field (column 39) overlaps the right edge of the code input
  field (columns 36-37) by 2 columns in the screen layout.

### 23.3 Missing Documentation

- STCRSN physical file definition not staged; key definitions and the 2008 status
  field (length, values) are inferred from the header note and program usage only.
- STC527, STC528, STC529 sources not staged; search, print, and save behaviour cannot
  be confirmed.
- STC525CL declares variables &FLAG, &INCNTR, &NAME, &CMD that are never used --
  leftovers of a copy-pasted controller template.

### 23.4 Commented-out / Removed Code

- **Dead code after the save call, STC525.RPG lines 123-125:** a "if the code is not
  blank, go back to start" block sits immediately after the unconditional GOTO START
  of the save point. It is unreachable (dead code) and appears to be a leftover from
  an earlier layout of the save section. It has no runtime effect.
- No other commented-out or removed code blocks were found in the staged source.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| STCRSN | Read (IF, keyed) | Not found | Primary entity; file definition not staged |
| MENUCTL | Read (IF) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication | Available (SCSRC) |
| STC525 | This module | This module |
| STC527 | Adjustment code search | Not found |
| STC528 | Adjustment code listing | Not found |
| STC529 | Adjustment code save processor | Not found |
| DATE10 | Current date with century | Available (CTLSRC) |
| SBMPGM | Batch submission | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC525FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in STC525) | -- |

The print path submits STC528 to batch; any printer file used is inside STC528 (Not
found).

### A.5 Summary

2 database files (1 available, 1 not found: STCRSN definition). 7 programs in the call
map (4 available, 3 not found: STC527, STC528, STC529). 1 display file (staged). No
printer files referenced directly.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| STC525CL.CLP | 31 | 01_SOURCE_FILE\STC525_Payroll_Adjustment_Code_Maintenance\STC525CL.CLP |
| STC525.RPG | 133 | 01_SOURCE_FILE\STC525_Payroll_Adjustment_Code_Maintenance\STC525.RPG |
| STC525FM.DSPF | 63 | 01_SOURCE_FILE\STC525_Payroll_Adjustment_Code_Maintenance\STC525FM.DSPF |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |

Full text of every file is in the staged source folder; line references in this
document point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S301_S350_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 STC525CL (2 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth (MINLVL=1, PRGNM='STC525') | Available (SCSRC) |
| STC525 | Main program (parm: internal user number) | This module |

### D.2 STC525 (4 external calls)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | Current date with century for header | Available (CTLSRC) |
| SBMPGM | Batch submit (Cmd05, target STC528) | Available (CTLSRC) |
| STC527 | Adjustment code search (Cmd02) | Not found |
| STC529 | Save (Cmd09 add mode / Cmd07 update / Cmd02 search-pick update) | Not found |

### D.3 Summary Statistics

- Total CALL sites in STC525: 4 (all active).
- Total database files opened: 2 (all read-only).
- Total subroutines: 0.
- Error messages assigned: 2 of 15 declared.

---

*End of STC525 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: STC525CL.CLP, STC525.RPG, STC525FM.DSPF plus staged reference layout MENUCTL.pf*
*Document standard: Business View v2 | December 2026*
