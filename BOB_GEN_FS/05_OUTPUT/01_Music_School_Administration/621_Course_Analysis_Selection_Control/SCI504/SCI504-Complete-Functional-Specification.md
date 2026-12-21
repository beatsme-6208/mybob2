# Course Analysis Selection Control
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.2) |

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

**Course Analysis Selection Control** (menu S621) allows a school administration user
to maintain the selection control code table used by the income/enrolment analysis
inquiry programs. The user enters, pages (roll keys) or searches (Cmd 03) a 3-digit
selection control code; the system opens an edit screen holding either the stored
record or the defaults for a new code (access control 1, access level 1, blank
descriptions, code type and percentage flag). The user maintains the selection
description, short description, code type, percentage flag (Y/N), access level (1-9)
and access control (1-9), and accepts (Cmd 07) to write a new record or update the
existing one.

A code can be deleted (Cmd 24) only if the record exists and is not referenced in any
of the six code slots of any inquiry control record in the selection control usage
file. Cmd 05 prints the selection code listing by submitting the print program SCI506
as a batch job and ends the module.

The module has **no CLP and no program-level authorisation gate** (no SGM580/GETUSR
call in the staged entry point); access is enforced by the calling menu and by IBM i
object authority.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SCI504.RPG | 226 | Main program: entry screen, edit screen, validation, delete guard, batch print hand-off |
| SCI504FM.DSPF | 133 | Display file: SCRN1 (entry), SCRN2 (edit) |

### 1.2 Scope

In scope: the entry and edit screens, all validations, add/update/delete of selection
control records, the referential deletion guard, the batch print submission, and the
menu-control header load.
Out of scope / not traceable: the internal behaviour of SCI505 (code search) and
SCI506 (batch print listing) -- "Unable to determine from source code." (not staged);
the file layouts of SCISEL/SCICTL beyond the fields referenced in the staged source.

## 2. Program Overview

### 2.1 Entry Point (No CLP)

Menu S621 calls program SCI504 (RPG) directly. There is no CLP wrapper staged for
this module, and the staged entry point contains no authorisation call (SGM580,
GETUSR or any equivalent). Access is enforced by the calling menu and by IBM i object
authority on the program and the files it opens. No authorization logic was found
inside the RPG itself.

### 2.2 SCI504 (RPG, main program)

A fixed-format OPM display program, created 27/11/2001 (title changed 24/02/2004). It:

- obtains the system date with the century inclusive (DATE10);
- opens the menu control file, chains the control record with control key '1' (which
  supplies the centre control text and the full-width control screen text shown on
  both screens), and closes the file;
- runs the entry screen loop (SCRN1): code required check, roll-down/roll-up browsing
  of the code table, code search (SCI505), print (SBMPGM -> SCI506), and new-vs-
  existing code resolution;
- runs the edit screen loop (SCRN2): load defaults or stored values, field validation,
  delete with referential guard, and write/update on acceptance.

Control flow is tag-based (GOTO/TAG): the entry screen is TAG START, the edit screen
is TAG02, and the end of program is tagged END. There are no subroutines; the
deletion guard is an inline sequential scan loop.

### 2.3 SCI504FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Entry: selection control code (3-digit, blankable, highlighted on code error); header (title "Income/Enrolment Selection Control", date, time, centre control text, control screen text); error line. Keys: Cmd01 Return, Cmd03 Code Search, Cmd05 Print File, roll-down, roll-up (Cmd09 is defined in the display file but not processed in the staged RPG) |
| SCRN2 | Edit: code (output only), access control (1-9), selection description, short description, code type, percentage flag (Y/N), access level (1-9); error line. Keys: Cmd01 Return, Cmd07 Accept, Cmd24 Delete (shown in red) |

## 3. Functional Specification

### 3.1 Entry Screen (SCRN1)

The screen shows the screen ID, the title "Income/Enrolment Selection Control", the
centre control text (line 1), the date and time (top right), the full-width control
screen text (line 22), the command hints (Cmd 01 = Return, Cmd 03 = Code Search,
Cmd 05 = Print File, Roll Keys Active), and the selection control code entry field.
The error line is at the bottom.

Sequence per screen pass:

1. Cmd01 (Return): end the program; nothing is changed.
2. Roll-down: position the selection control master from the current code in
   increasing code order (from an empty code: the first code) and load the found code
   into the entry field; re-display the entry screen.
3. Roll-up: position the selection control master from the current code in decreasing
   code order (from an empty code: the last code) and load the found code; re-display
   the entry screen.
4. Cmd05 (Print File): set the print program name to SCI506, hand it to the batch
   start driver SBMPGM (submitted as a separate batch job), then end the program.
5. Cmd03 (Code Search): pass the current code to the code search program SCI505; if a
   non-zero code is returned it is loaded into the entry field, if zero is returned
   (cancelled) the entry is re-displayed with the code still empty.
6. Code required: if the code is zero/blank, the message "Please enter value for
   code." is shown and the code field is highlighted; re-enter.
7. Code resolution: chain the selection control master on the code -- a missing code
   opens the edit screen with the new-record defaults (BR-006); a found code opens it
   with the stored values (BR-007).

### 3.2 Edit Screen (SCRN2)

Shows the code (output only, pink), the access control value, the selection
description, the short description, the code type, the percentage flag, the access
level, and the error line. The screen keeps entered data when leaving (KEEP) and
highlights the invalid field after each validation error.

Sequence per screen pass:

1. Cmd01 (Return): clear the code and return to the entry screen; nothing is saved.
2. Cmd24 (Delete): the deletion path of section 3.3.
3. Validation (section 10, V02-V06): access control 1-9, access level 1-9, non-blank
   selection description, non-blank short description, percentage flag Y/N. Any
   failure shows the corresponding message, highlights the field, and re-displays the
   edit screen.
4. With all validations passing: if Cmd07 was not pressed, the edit screen is simply
   re-displayed (review without saving); nothing is written until Cmd07.
5. Cmd07 (Accept): re-chain the code table; if the record does not exist, write a new
   selection control record (the code, access control, descriptions, code type,
   percentage flag and access level as edited); if it exists, update it in place.
   Then clear the code and return to the entry screen.

### 3.3 Deletion Path (Cmd 24)

1. Re-chain the selection control master on the displayed code. If the record does not
   exist, show "Record does not exist, deletion not allowed." and stay on the edit
   screen.
2. If it exists, scan the entire selection control usage file from the first record.
   Each usage record holds up to six selection code slots; if the code appears in any
   slot of any record, show "Record in SCICTL contains this code, deletion not
   allowed." and return to the entry screen.
3. If the record exists and is not referenced, delete it, show "Record is deleted.",
   clear the code, and return to the entry screen.

### 3.4 Print Path (Cmd 05)

The print program name is set to SCI506 and passed to the batch start driver SBMPGM,
which submits SCI506 as a batch job. The module ends immediately after the submission.
The printed listing layout is "Unable to determine from source code." (SCI506 not
staged).

## 4. Logical Application Structure

```
Menu S621
  +-- SCI504 (RPG main program, runs directly, no CLP)
      +-- DATE10 .......... system date with century inclusive
      +-- SCI505 ............ selection code search (Cmd 03)
      +-- SBMPGM ............ batch start driver (Cmd 05)
          +-- SCI506 ............ selection code print program (batch job)
      Files:
      +-- SCI504FM .......... display file (SCRN1 entry, SCRN2 edit)
      +-- MENUCTL ........... menu control record key 1 (header texts)
      +-- SCICTL ............ selection control usage (deletion guard, read)
      +-- SCISEL ............ selection control master (read and update)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the RPG program directly; there is no controller and no program-level
authorisation gate. The program obtains the system date, loads the menu control
record (key '1') for the screen header texts, and displays the entry screen. The user
enters, pages or searches a selection control code; the code is mandatory. The code is
resolved against the selection control master: a missing code opens the edit screen
with the new-record defaults (access control 1, access level 1, blank fields); an
existing code opens it with the stored values. On the edit screen the user validates
and maintains the fields; Cmd07 writes a new record or updates the existing one.
Cmd24 deletes the record, provided it exists and is not referenced in any of the six
code slots of any inquiry control record in the usage file. Cmd05 submits the print
program SCI506 as a batch job and ends the module. Cmd01 returns between screens or
ends the program, without saving.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S621 Course Analysis Selection Control] --> B[Program SCI504 runs directly, no CLP, no program auth gate]
    B --> C[Get system date via DATE10, load menu control record key 1 for header texts]
    C --> D[Screen 1: enter selection control code]
    D --> E{Cmd 01 Return}
    E -- yes --> Z[End program]
    E -- no --> F{Roll down or roll up key}
    F -- yes --> G[Reposition code table in code order, load found code, back to screen 1]
    G --> D
    F -- no --> H{Cmd 05 Print File}
    H -- yes --> I[Batch start SCI506 print program via SBMPGM, then end program]
    H -- no --> J{Cmd 03 Code Search}
    J -- yes --> K[Call code search program SCI505 with current code]
    K --> L{Returned code not zero}
    L -- no --> D
    L -- yes --> D
    J -- no --> M{Code entered and not zero}
    M -- no --> N[Error: please enter value for code]
    N --> D
    M -- yes --> O{Code exists in selection control master}
    O -- no --> P[New record: default access control 1, access level 1, blank fields]
    O -- yes --> Q[Load stored values for editing]
    P --> R[Screen 2: edit the record]
    Q --> R
    R --> S{Cmd 01 Return}
    S -- yes --> D
    S -- no --> T{Cmd 24 Delete}
    T -- yes --> U{Record still exists}
    U -- no --> V[Error: record does not exist, deletion not allowed]
    V --> R
    U -- yes --> W{Code referenced in any of the six slots of any usage record}
    W -- yes --> X[Error: in use, deletion not allowed, back to screen 1]
    W -- no --> Y[Delete record, show deleted message, back to screen 1]
    T -- no --> AA{Access control 1 to 9, access level 1 to 9, descriptions present, percentage flag Y or N}
    AA -- no --> R
    AA -- yes --> AB{Cmd 07 Accept}
    AB -- no --> R
    AB -- yes --> AC{Record exists}
    AC -- no --> AD[Write new selection control record]
    AC -- yes --> AE[Update existing record]
    AD --> D
    AE --> D
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Cmd 01 Return on entry screen | command key | continue processing |
| D2 | Roll-down key pressed | key entry | continue processing (code table repositioned, code loaded, entry screen re-displayed) |
| D3 | Roll-up key pressed | key entry | continue processing (code table repositioned, code loaded, entry screen re-displayed) |
| D4 | Cmd 05 Print File | command key | continue processing (SCI506 submitted as batch job via SBMPGM, program ends) |
| D5 | Cmd 03 Code Search | command key | continue processing (SCI505 called; returned non-zero code loaded, zero re-displays entry) |
| D6 | Code entered and not zero | user input | error 01, re-enter |
| D7 | Code exists in the selection control master | code table chain | new-record defaults (access control 1, access level 1, blank fields); stored values loaded when found |
| D8 | Cmd 01 Return on edit screen | command key | continue processing |
| D9 | Cmd 24 Delete | command key | continue to validation/accept path |
| D10 | Record exists (delete) | code table re-chain | error 05, stay on edit screen |
| D11 | Code not referenced in any of the six slots of any usage record | full usage-file scan | error 07, back to entry screen; deleted with message 03 when free |
| D12 | Access control within 1 to 9 | user input | error 04, re-enter |
| D13 | Access level within 1 to 9 | user input | error 08, re-enter |
| D14 | Selection description not blank | user input | error 02, re-enter |
| D15 | Short description not blank | user input | error 02, re-enter |
| D16 | Percentage flag Y or N | user input | error 06, re-enter |
| D17 | Cmd 07 Accept | command key | edit screen re-displayed (no write) |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | menu selects S621 | Entry screen (system date loaded, menu control record loaded) |
| Entry screen | Cmd 01 Return | Ended (no changes) |
| Entry screen | Roll-down / roll-up | Entry screen (code loaded from code table) |
| Entry screen | Cmd 05 Print File | Print job submitted (SCI506 via SBMPGM), Ended |
| Entry screen | Cmd 03 Code Search | Entry screen (code loaded, or still empty) |
| Entry screen | Code zero/blank | Entry screen (error 01, code field highlighted) |
| Entry screen | Valid code, not in table | Edit screen (new-record defaults) |
| Entry screen | Valid code, in table | Edit screen (stored values loaded) |
| Edit screen | Cmd 01 Return | Entry screen (code cleared, nothing saved) |
| Edit screen | Delete, record not found | Edit screen (error 05) |
| Edit screen | Delete, code in use | Entry screen (error 07) |
| Edit screen | Delete, record exists and free | Entry screen (message 03 "Record is deleted.") |
| Edit screen | Validation failure | Edit screen (error, offending field highlighted) |
| Edit screen | Cmd 07 Accept | Entry screen (record written or updated, code cleared) |

## 8. Business Rules

(Embedded in full from `SCI504-Business-Rules-Wiki.md`.)

### BR-001: No Program-Level Authorisation Gate
There is no CLP for this module and no authorization call (SGM580, GETUSR or any
equivalent) in the staged entry point. The program opens its files and runs directly;
access to the module is enforced by the calling menu and by IBM i object authority on
the program and on the files. No user or school identity is used anywhere inside the
RPG.

### BR-002: Screen Header Texts Come From The Menu Control Record
On start-up the program opens the menu control file, chains the control record with
control key '1', and closes the file. That record supplies the two header texts shown
at the top of both screens (the centre control text on line 1 and the full-width
control screen text on line 22). The system date (century inclusive, via DATE10) is
shown at the top right of both screens.

### BR-003: A Selection Control Code Must Be Entered Before Continuing
On the entry screen, if the user presses Enter with no code (zero/blank), the module
shows "Please enter value for code." and highlights the code field; the code is not
optional.

### BR-004: The Code Can Be Picked From The Code Search Program
Cmd 03 (Code Search) passes the current code to the code search program SCI505. If the
search returns a non-zero code, that code is loaded into the entry field; if the search
is cancelled (zero is returned), the entry is re-displayed with the code still zero and
the code-required message follows on the next pass. The internal behaviour of SCI505
is "Unable to determine from source code." (not staged).

### BR-005: Roll-Down And Roll-Up Browse The Code Table In Code Order
The entry screen has roll keys active. Roll-down positions the selection control
master from the current code and presents the record at/after it (from an empty code
it presents the first code). Roll-up positions from the current code the other way and
presents the record at/before it (from an empty code it presents the last code). The
found code is loaded back into the entry field and the entry screen is re-displayed,
so the user can page through the existing codes and pick one.

### BR-006: A New Code Starts With Defaults
If the entered code is not found in the selection control master, the edit screen
opens with defaults: access control 1, access level 1, and blank selection
description, short description, code type and percentage flag. The user must then
complete the mandatory fields before accepting.

### BR-007: An Existing Code Loads Its Stored Values
If the entered code exists, the edit screen loads the stored description, short
description, code type, percentage flag, access control and access level for editing.
The code itself is displayed, not editable, on the edit screen.

### BR-008: Access Control And Access Level Must Be 1 To 9
The access control value and the access level value are each single digits that must
be greater than zero; anything at or below zero is rejected with "Please enter within
1 to 9 only !" (access control) or "Please enter within range 1 to 9." (access level).
The screen hints read "(1 to 9)" beside both fields.

### BR-009: Selection Description And Short Description Are Mandatory
Both the selection description and the short description must be non-blank; a blank
value is rejected with "Please enter description." (the same message text is used for
both fields) and the offending field is highlighted.

### BR-010: The Percentage Flag Must Be Y Or N
The percentage flag accepts only 'Y' or 'N'; any other value is rejected with
"Please enter Y or N only." and the field is highlighted.

### BR-011: Accept Creates Or Updates The Record
On Cmd 07 (Accept), after the validations pass, the program re-checks the code: if the
record does not exist it writes a new selection control record, otherwise it updates
the existing record in place. After acceptance the code field is cleared and the user
returns to the entry screen ready for the next code.

### BR-012: Deletion Requires The Record To Exist
Cmd 24 (Delete) first re-chains the selection control master on the displayed code. If
the record does not exist (it may have been deleted between screen 1 and screen 2),
the module shows "Record does not exist, deletion not allowed." and stays on the edit
screen.

### BR-013: Deletion Is Blocked When The Code Is Referenced By An Inquiry Control Record
Before deleting, the program scans the entire selection control usage file from the
beginning. Each usage record holds up to six selection code slots; if the code being
deleted appears in any slot of any record, the deletion is blocked with "Record in
SCICTL contains this code, deletion not allowed." and the user is returned to the
entry screen. (The message text names the physical file; the business meaning is the
selection control usage file used by the inquiry programs.)

### BR-014: A Successful Deletion Is Confirmed
When the record exists and is not referenced, the record is deleted from the selection
control master, the message "Record is deleted." is shown, the code field is cleared
and the user returns to the entry screen.

### BR-015: The Print Selection Runs As A Batch Job And Ends The Module
Cmd 05 (Print File) sets the print program name to SCI506 and hands it to the batch
start driver SBMPGM, which submits SCI506 as a separate batch job; the module then
ends immediately. The layout and content of the printed listing are "Unable to
determine from source code." (SCI506 is not staged).

### BR-016: Return Navigation
Cmd 01 (Return) on the entry screen ends the program with no changes. Cmd 01 (Return)
on the edit screen clears the code and returns to the entry screen without saving
anything.

## 9. User Stories

(Embedded in full from `SCI504-User-Stories.md`.)

### US-001 | Access the module without a program-level auth gate
As a **school administration user**, I want the module to run when I select it from the
menu, so that I can maintain the selection codes without an extra sign-in step.
Acceptance criteria:
- The menu calls program SCI504 directly; there is no CLP and no SGM580 / GETUSR or
  equivalent call in the staged entry point.
- If I do not have object authority to the program or its files, IBM i prevents the
  run; the program itself performs no user check.
- No user or school identity is used anywhere inside the program.

### US-002 | See the selection code entry screen
As a **school administration user**, I want to see the date, time and the standard
screen header, so that I am oriented before entering a code.
Acceptance criteria:
- The screen shows the system date (century inclusive) and the current time in the top
  right corner.
- The centre control text and the full-width control screen text are loaded from the
  menu control record (control key '1').
- The screen shows the command hints: Cmd 01 = Return, Cmd 03 = Code Search,
  Cmd 05 = Print File, and Roll Keys Active.
- The selection control code field is blanked (blinking) whenever a code error is
  shown.

### US-003 | Enter, page or search the selection control code
As a **school administration user**, I want to type, page or search the selection
control code, so that I can quickly pick the code I want to maintain.
Acceptance criteria:
- I can type a 3-digit code and press Enter to open the edit screen.
- Cmd 03 opens the code search program (SCI505); the chosen code is loaded into the
  entry field, and if I cancel the search the entry is re-displayed with the code
  still empty and the code-required message shown.
- Roll-down and roll-up page through the existing codes in code order: from an empty
  code, roll-down shows the first code and roll-up shows the last code; the found code
  is loaded into the entry field.
- If I press Enter with no code, the message "Please enter value for code." is shown
  and the code field is highlighted.

### US-004 | Print the selection code listing as a batch job
As a **school administration user**, I want to print the selection codes without
staying in the module, so that I can obtain a hard copy of the table.
Acceptance criteria:
- Cmd 05 (Print File) submits the print program SCI506 as a separate batch job via the
  batch start driver (SBMPGM).
- After the print job is submitted, the module ends immediately.
- The printed layout itself is outside the staged source ("Unable to determine from
  source code.").

### US-005 | Add a new selection control record
As a **school administration user**, I want to add a selection code that does not
exist yet, so that the inquiry programs can be configured with new options.
Acceptance criteria:
- Entering a code that is not in the selection control master opens the edit screen
  with defaults: access control 1, access level 1, and blank selection description,
  short description, code type and percentage flag.
- The code is shown (not editable) on the edit screen.
- After I complete the mandatory fields and press Cmd 07 (Accept), a new record is
  written and the entry screen is re-displayed with the code cleared.

### US-006 | Edit an existing selection control record
As a **school administration user**, I want to change the details of an existing
selection code, so that the inquiry configuration stays current.
Acceptance criteria:
- Entering an existing code opens the edit screen with the stored selection
  description, short description, code type, percentage flag, access control and
  access level loaded.
- After I change values and press Cmd 07 (Accept), the existing record is updated in
  place and the entry screen is re-displayed with the code cleared.

### US-007 | Be validated on the record fields
As a **school administration user**, I want invalid values rejected with a clear
message and the offending field highlighted, so that the code table never holds
incomplete or out-of-range data.
Acceptance criteria:
- Access control must be within 1 to 9; otherwise "Please enter within 1 to 9 only !"
  is shown and the field highlighted.
- Access level must be within 1 to 9; otherwise "Please enter within range 1 to 9."
  is shown and the field highlighted.
- Selection description must not be blank; otherwise "Please enter description." is
  shown and the field highlighted.
- Short description must not be blank; otherwise "Please enter description." is shown
  and the field highlighted.
- Percentage flag must be Y or N; otherwise "Please enter Y or N only." is shown and
  the field highlighted.
- The validations run on every pass of the edit screen; after any error I am kept on
  the edit screen and may continue editing.

### US-008 | Delete an unused selection control record
As a **school administration user**, I want to delete a selection code that is no
longer needed, so that the table does not accumulate dead codes.
Acceptance criteria:
- Cmd 24 (Delete) re-checks that the record still exists; if it does not, "Record does
  not exist, deletion not allowed." is shown and I stay on the edit screen.
- The program scans all inquiry control records in the selection control usage file;
  if the code appears in any of the six code slots of any record, "Record in SCICTL
  contains this code, deletion not allowed." is shown and I am returned to the entry
  screen.
- If the record exists and is not referenced, it is deleted and "Record is deleted."
  is shown; the code is cleared and I am returned to the entry screen.

### US-009 | Move between screens without making changes
As a **school administration user**, I want to move back and forth between the entry
and edit screens without saving, so that I can review a code without changing it.
Acceptance criteria:
- Cmd 01 (Return) on the edit screen returns to the entry screen; nothing is saved and
  the code is cleared.
- Cmd 01 (Return) on the entry screen ends the program; nothing is changed.
- Merely displaying the edit screen (Enter without Cmd 07 or Cmd 24) changes nothing;
  a record is only written or updated when Cmd 07 is pressed.

## 9A. Embedded ERD (Business View)

(Full content of `SCI504-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Selection Control | SCISEL | Selection code (3-digit) | The code table maintained by this module (add, edit, delete); only file updated |
| Selection Control Usage | SCICTL | Not keyed in this module (full sequential scan; related inquiry programs SCI500/SCI600 chain it on a user identifier) | Deletion guard: up to six selection code slots per record |
| Menu Control | MENUCTL | Control key ('1') | Supplies the two screen header texts |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SELECTION_USAGE ||--o{ SELECTION_CONTROL : "references via six code slots"

    SELECTION_CONTROL {
        string SelectionCode
        string SelectionDescription
        string ShortDescription
        string CodeType
        string PercentageFlag
        int AccessLevel
        int AccessControl
    }
    SELECTION_USAGE {
        string UsageRecordKey
        string ReferencedCode1
        string ReferencedCode2
        string ReferencedCode3
        string ReferencedCode4
        string ReferencedCode5
        string ReferencedCode6
    }
    MENU_CONTROL {
        string ControlKey
        string CentreControlText
        string ControlScreenText
    }
```

Note: MENU_CONTROL is a standalone lookup with no relationship to the other two
entities in this module.

### 9A.3 Entity Definitions

#### 9A.3.1 Selection Control (SCISEL)

| Field | Type | Business meaning |
|---|---|---|
| SCICOD | Numeric (3) | Selection control code (key) |
| SCIDSC | Char | Selection description (mandatory, non-blank) |
| SCID10 | Char | Short description (mandatory, non-blank) |
| SCITYP | Char | Code type (free text, not validated in this module) |
| SCIPER | Char (1) | Percentage flag; must be 'Y' or 'N' |
| SCILVL | Packed (1,0) | Access level; must be 1 to 9 (default 1 for new records) |
| SCIALW | Packed (1,0) | Access control; must be 1 to 9 (default 1 for new records) |

Field lengths of the character fields are defined by the file record, which is not
staged ("Unable to determine from source code."); the display file takes its lengths
from the file by reference.

#### 9A.3.2 Selection Control Usage (SCICTL)

| Field | Type | Business meaning |
|---|---|---|
| (record key) | Not traceable | Not keyed in this module; the related inquiry programs SCI500 and SCI600 (staged) chain this file on a user identifier |
| SCISL1 | Char | Selection code slot 1 (one of up to six referenced codes) |
| SCISL2 | Char | Selection code slot 2 |
| SCISL3 | Char | Selection code slot 3 |
| SCISL4 | Char | Selection code slot 4 |
| SCISL5 | Char | Selection code slot 5 |
| SCISL6 | Char | Selection code slot 6 |

Each record is an inquiry control record holding up to six selection codes. A code in
any slot of any record blocks deletion of that code.

#### 9A.3.3 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | Control record key; the module chains key '1' |
| CTLCTR | Char (40) | Centre control text shown at the top of both screens |
| CTLSCR | Char (78) | Full-width control screen text shown across line 22 of both screens |

### 9A.4 Relationship Descriptions

- **SELECTION_USAGE -- SELECTION_CONTROL:** each selection control usage (inquiry
  control) record references up to six selection codes through its six code slots. The
  reference is the only referential link in this module: the module scans the whole
  usage file before a delete and blocks the deletion if the code appears in any slot.
  No other integrity check is performed (for example, a new code can be written even
  if it is not referenced anywhere).
- **MENU_CONTROL:** standalone control record (key '1') that supplies the screen
  header texts; it has no data relationship to the selection code table.

### 9A.5 Key Design Notes

- This module is the single writer of the Selection Control table (the file is opened
  for update with additions allowed); everything else in the module is read-only.
- The Selection Control Usage file is read here only for the deletion guard, using a
  full sequential scan from the first record (SETLL low-value), stopping at the first
  referencing record.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The display file (SCI504FM) is a presentation object, not a business entity; it
  binds the two screens to the Selection Control fields by reference.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Selection control code must not be zero/blank on the entry screen | 01 "Please enter value for code." |
| V02 | Access control must be within 1 to 9 | 04 "Please enter within 1 to 9 only !" |
| V03 | Access level must be within 1 to 9 | 08 "Please enter within range 1 to 9." |
| V04 | Selection description must not be blank | 02 "Please enter description." |
| V05 | Short description must not be blank | 02 "Please enter description." |
| V06 | Percentage flag must be Y or N | 06 "Please enter Y or N only." |
| V07 | Deletion: the record must exist | 05 "Record does not exist, deletion not allowed." |
| V08 | Deletion: the code must not be referenced in any of the six code slots of any usage record | 07 "Record in SCICTL contains this code, deletion not allowed." |

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Selection control record | SCISEL | The maintained code with description, type, percentage flag, access level and access control |
| Inquiry control record (usage) | SCICTL | Up to six selection code references; the deletion guard |
| Menu control record (key '1') | MENUCTL | Screen header texts for both screens |
| Code entry | Entry screen (in-session) | The code being maintained |
| Batch print job | Submitted via SBMPGM to SCI506 | The selection code listing |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SCI504FM | Display | read/write | SCRN1 entry, SCRN2 edit |
| MENUCTL | Disk | read (open / chain / close) | Control record key '1' supplies the two screen header texts |
| SCICTL | Disk | read (setll + sequential read) | Deletion guard: full-file scan of the six code slots |
| SCISEL | Disk | update (chain, setll, read, readp, writer, updatr, delet) | Selection control master (add, edit, delete) |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters the selection control code on SCRN1; Cmd 03 (SCI505) and the
   roll keys also supply the code.
2. **Derivation:** system date via DATE10 (century inclusive); screen header texts
   from the menu control record (key '1').
3. **Validation:** code required on the entry screen; on the edit screen, access
   control 1-9, access level 1-9, both descriptions non-blank, percentage flag Y/N.
4. **Lookup:** chain of the selection control master resolves new vs existing; the
   delete guard scans the whole usage file for the code in its six slots.
5. **Output:** on Cmd 07 a new record is written or the existing record updated; on
   Cmd 24 (when free) the record is deleted; on Cmd 05 the batch job SCI506 is
   submitted via SBMPGM and the program ends.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry screen

| Field (business) | Behaviour |
|---|---|
| Screen ID "SCI504-1" and title | "Income/Enrolment Selection Control" (display only) |
| Date / Time banner | System date (century inclusive) and time (display only) |
| Centre control text (line 1) | From the menu control record key '1' |
| Control screen text (line 22, full width) | From the menu control record key '1' |
| Selection control code | Editable, 3-digit numeric, zero-filled; highlighted when the code-required error is shown; Cmd 03 search; roll keys page the table |
| Error line | Validation messages (section 10) |
| Keys | Cmd 01 Return, Cmd 03 Code Search, Cmd 05 Print File, roll-down / roll-up (Roll Keys Active). Cmd 09 is defined in the display file but not processed in the staged RPG |

### 14.2 SCRN2 -- Edit screen

| Field (business) | Behaviour |
|---|---|
| Code | Output only (pink), from the selection control record; not editable |
| Access control | Editable single digit, hint "(1 to 9)"; highlighted on range error |
| Selection description | Editable text; mandatory; input converted to lowercase as typed; highlighted on blank error |
| Short description | Editable text; mandatory; input converted to lowercase as typed; highlighted on blank error |
| Code type | Editable text; no validation in this module |
| Percentage flag | Editable single character, hint "(Y/N)"; must be Y or N; highlighted on error |
| Access level | Editable single digit, hint "(1 to 9)"; highlighted on range error |
| Error line | Validation messages (section 10) |
| Keys | Cmd 01 Return, Cmd 07 Accept (pink), Cmd 24 Delete (red) |

## 15. Reports

No printer file is used by the staged program. The only printing is the Cmd 05
selection, which submits the print program SCI506 as a batch job via SBMPGM; the
listing layout is "Unable to determine from source code." (SCI506 not staged). The
display file carries the PRINT keyword, but no print routine is invoked in the staged
RPG.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | DATE10 | SCI504 | System date with the century inclusive | Available (CTLSRC) |
| 2 | SCI505 | SCI504 | Selection code search (Cmd 03); receives the current code, returns the chosen code or zero | Not found |
| 3 | SBMPGM | SCI504 | Batch start driver: submits the print program as a batch job (Cmd 05) | Available (CTLSRC) |
| 4 | SCI506 | (batch job via SBMPGM) | Print the selection code listing | Not found |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SCI504FM | SCRN1 (entry), SCRN2 (edit) | SCI504 |

## 17. Error Handling

- All validation failures raise one of the eight numbered messages (section 10) on the
  error line, highlight the offending field, and return the user to the current screen
  (entry or edit); no data is lost on re-entry.
- The delete guard behaves asymmetrically: a missing record (error 05) keeps the user
  on the edit screen, while a code in use (error 07) returns the user to the entry
  screen.
- No writes occur until Cmd 07 (Accept) or a successful Cmd 24 (Delete); merely
  displaying the edit screen changes nothing.
- After a successful write, update or delete the code is cleared and the entry screen
  is re-displayed, ready for the next code.
- There is no error handling around the DATE10 or SBMPGM calls visible in the staged
  source; their failure modes are "Unable to determine from source code."

## 18. Security

- Entry: no CLP and no program-level authorisation call (SGM580/GETUSR or equivalent)
  in the staged entry point. Access is enforced by the calling menu and by IBM i
  object authority on program SCI504 and on the files it opens.
- No user or school identity is read or used anywhere in the program; no audit fields
  (created/updated user or date) are visible in the staged source.
- Data protection: the only safeguard is the referential deletion guard (BR-013) -- a
  code referenced by an inquiry control record cannot be deleted.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S621 Course Analysis Selection Control] --> L2[Level 2: SCI504 main program, no CLP]
    L2 --> L3a[DATE10 system date]
    L2 --> L3b[SCI505 code search, Cmd 03]
    L2 --> L3c[SBMPGM batch start, Cmd 05]
    L3c --> L4a[SCI506 print program, batch job]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S621 | 1 |
| 2 | SCI504 | 1 |
| 3 | DATE10, SCI505, SBMPGM | 3 |
| 4 | SCI506 (batch) | 1 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S621] --> P[SCI504 main program, no CLP]
    P --> A1[DATE10 system date]
    P --> A2[SCI505 code search]
    P --> A3[SBMPGM batch start]
    A3 --> A4[SCI506 batch print]
    P --> F1[SCI504FM display file]
    P --> F2[MENUCTL menu control]
    P --> F3[SCICTL usage file, deletion guard]
    P --> F4[SCISEL selection control master, read and update]
```

## 21. Logical Architecture

- **Presentation:** 5250 display screens (SCRN1 entry, SCRN2 edit), both bound to the
  selection control record by reference.
- **Business logic:** single fixed-format OPM RPG program (SCI504) implementing code
  resolution, validation, the referential delete guard, and the add/update/delete of
  the code table.
- **Control/orchestration:** none -- no CLP; the menu calls the program directly and
  the program owns the whole run.
- **Data:** SCISEL is the single updated file; SCICTL and MENUCTL are read-only.
- **External:** the selection code listing is produced by a separate batch job
  (SCI506) submitted through SBMPGM.

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- 226-line fixed-format OPM RPG with a single main loop built from GOTO/TAG (TAG
  START = entry screen, TAG02 = edit screen, tagged END); no subroutines.
- The deletion guard is an inline sequential scan loop over the usage file with an
  early exit on the first referencing record.
- Display file: two record formats; both screens share the date/time banner, the
  centre control text and the control screen text.

### 23.2 Notable Patterns

- Direct RPG entry from the menu with no CLP and no authorisation gate -- one of the
  no-CLP modules of this batch; access relies on menu and object authority.
- The menu control record (key '1') supplies the standard screen header texts -- a
  pattern shared by the maintenance programs of the system.
- Indicator-driven field highlighting: each screen clears its highlight set before
  every display, and each validation error sets the highlight for its field only.
- Code search contract: the called program receives the current code and returns the
  chosen code, or zero when cancelled.
- Batch print hand-off: the module submits the print program via SBMPGM and exits
  immediately rather than printing inline.
- Legacy "JW" (jump-to-subroutine-on-zero) markers appear on three control lines but
  no subroutine is named or defined; they have no observable effect.

### 23.3 Missing Documentation

- SCI505 (code search) and SCI506 (batch print) are not staged -- interfaces
  documented from the call sites only; the printed listing layout is unknown.
- File definitions (DDS) for SCISEL and SCICTL are not staged -- field lengths, keys
  and audit fields are "Unable to determine from source code."
- The meaning of the percentage flag, access level, access control and code type as
  consumed by the SCI inquiry family is not documented in this module's staged source.
- Cmd 09 is defined on the entry screen in the display file but not processed in the
  staged RPG; its purpose is "Unable to determine from source code."

### 23.4 Commented-out / removed code (Modification History)

| Item | Marker | What it is |
|---|---|---|
| Program creation | header 27/11/2001 | Created by LIM SWEE ANN; original note "INCOME INQUIRY OPTIONS SELECTION CONTROL MAINTENANCE" |
| Title change | header 240204 TAYLH | Change program title; DSPF titles now read "Income/Enrolment Selection Control" (DSPF save 2004-02-24 08:44:12, REL-V5R2M0) |
| Commented-out code | none | No commented-out code (column 7 '-') found in the staged RPG or DSPF |
| Cmd 09 on entry screen | DSPF line 11 (CF09) | Command key defined but not processed in the staged RPG (retired/unused key; purpose unknown) |

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SCI504FM | Display file (staged) | Available (staged) |
| SCISEL | Selection control master (read and update) | Not found (file definition not staged) |
| SCICTL | Selection control usage (read; deletion guard) | Not found (file definition not staged) |
| MENUCTL | Menu control (read; header texts) | Available (CTLSRC family, read-only use) |

(File layouts documented only where fields are referenced in the staged RPG and
display file.)

### A.2 Programs

| Program | Availability |
|---|---|
| SCI504 | Available (staged) |
| DATE10 | Available (CTLSRC) |
| SBMPGM | Available (CTLSRC) |
| SCI505 | Not found |
| SCI506 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SCI504FM | Available (staged) |

### A.4 Printer Files

None used by the staged program (printing is performed by the batch program SCI506,
which is not staged).

### A.5 Summary

- 2 staged files for this module (RPG, DSPF); no CLP.
- 4 external program calls: 2 Available (DATE10, SBMPGM) and 2 Not found (SCI505,
  SCI506).
- 1 display file staged; 0 printer files.
- 2 physical data files referenced (SCISEL, SCICTL) with no staged definitions.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SCI504.RPG | 226 | 01_SOURCE_FILE/SCI504_Course_Analysis_Selection_Control/SCI504.RPG |
| SCI504FM.DSPF | 133 | 01_SOURCE_FILE/SCI504_Course_Analysis_Selection_Control/SCI504FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SCI504 (main program; no CLP exists)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with the century inclusive | CTLSRC (confirmed available) |
| SCI505 | Selection code search (Cmd 03) | Not found |
| SBMPGM | Batch start driver (Cmd 05) | CTLSRC (confirmed available) |
| SCI506 | Selection code print program (submitted as batch job by SBMPGM) | Not found |
