# Course Analysis Selection Control
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S621 | Primary Program: SCI504 (RPG only, no CLP)

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Course Analysis
Selection Control** module (menu S621). The module maintains the table of selection
control codes used by the income/enrolment analysis inquiry programs of the Music
School Administration System. The screen title reads "Income/Enrolment Selection
Control" and the program header reads "INCOME INQUIRY OPTIONS SELECTION CONTROL
MAINTENANCE" (title changed on 24/02/2004).

The content is derived strictly from the staged source:

- `SCI504.RPG` (main program, 226 lines; created 27/11/2001)
- `SCI504FM.DSPF` (display file, 2 record formats: SCRN1 entry, SCRN2 edit)

No CLP wrapper is staged for this module; the menu calls the RPG program directly.

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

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
13. Modification History

## 1. System Overview

**Course Analysis Selection Control** is a code-table maintenance module of the Music
School Administration System. It maintains **selection control codes**, the option
codes that configure the income/enrolment analysis inquiry programs.

Each selection control record holds:

- a 3-digit **selection control code** (the key),
- a **selection description** (free text, required),
- a **short description** (free text, required),
- a **code type** (free text),
- a **percentage flag** (Y or N),
- an **access level** (1 to 9),
- an **access control** value (1 to 9).

From this module the user can:

1. Enter, page (roll down / roll up) or search a selection control code.
2. Add a new code (system defaults are offered) or edit an existing code.
3. Delete a code, provided no inquiry control record references it.
4. Print the selection code listing as a batch job.

The code table is the only file this module updates. The selection control usage file
(inquiry control records, each holding up to six referenced selection codes) is read
only, and it acts as the sole referential guard on deletion.

## 2. How to Access This Module

- Menu S621 "Course Analysis Selection Control" calls program **SCI504** directly.
- No CLP wrapper is staged for this module, and no program-level authorisation call
  (SGM580 / GETUSR or equivalent) exists anywhere in the staged entry point. Access is
  enforced by the calling menu and by IBM i object authority on the program and the
  files it opens. No authorization logic was found inside the RPG itself.
- On start-up the program obtains the system date (via DATE10, century inclusive),
  loads the menu control record (control key '1') which supplies the two screen
  header texts, and displays the code entry screen (SCRN1).

## 3. User Stories

Full stories with acceptance criteria are in `SCI504-User-Stories.md`.

- US-001 | Access the module without a program-level auth gate
- US-002 | See the selection code entry screen
- US-003 | Enter, page or search the selection control code
- US-004 | Print the selection code listing as a batch job
- US-005 | Add a new selection control record
- US-006 | Edit an existing selection control record
- US-007 | Be validated on the record fields
- US-008 | Delete an unused selection control record
- US-009 | Move between screens without making changes

## 4. Business Rules

### BR-001: No Program-Level Authorisation Gate
There is no CLP for this module and no authorization call (SGM580, GETUSR or any
equivalent) in the staged entry point. The program opens its files and runs directly;
access to the module is enforced by the calling menu and by IBM i object authority on
the program and on the files. No user or school identity is used anywhere inside the
RPG.
Source: SCI504.RPG file control (lines 13-16) and full listing -- no auth call present.

### BR-002: Screen Header Texts Come From The Menu Control Record
On start-up the program opens the menu control file, chains the control record with
control key '1', and closes the file. That record supplies the two header texts shown
at the top of both screens (the centre control text on line 1 and the full-width
control screen text on line 22). The system date (century inclusive, via DATE10) is
shown at the top right of both screens.
Source: SCI504.RPG lines 22-27; SCI504FM.DSPF lines 19-32 and 60-70.

### BR-003: A Selection Control Code Must Be Entered Before Continuing
On the entry screen, if the user presses Enter with no code (zero/blank), the module
shows "Please enter value for code." and highlights the code field; the code is not
optional.
Source: SCI504.RPG lines 88-92; SCI504FM.DSPF line 39 (BLINK on the code field).

### BR-004: The Code Can Be Picked From The Code Search Program
Cmd 03 (Code Search) passes the current code to the code search program SCI505. If the
search returns a non-zero code, that code is loaded into the entry field; if the search
is cancelled (zero is returned), the entry is re-displayed with the code still zero and
the code-required message follows on the next pass. The internal behaviour of SCI505
is "Unable to determine from source code." (not staged).
Source: SCI504.RPG lines 79-85.

### BR-005: Roll-Down And Roll-Up Browse The Code Table In Code Order
The entry screen has roll keys active. Roll-down positions the selection control
master from the current code and presents the record at/after it (from an empty code
it presents the first code). Roll-up positions from the current code the other way and
presents the record at/before it (from an empty code it presents the last code). The
found code is loaded back into the entry field and the entry screen is re-displayed,
so the user can page through the existing codes and pick one.
Source: SCI504.RPG lines 41-68; SCI504FM.DSPF lines 13-14 (ROLLDOWN/ROLLUP), 35.

### BR-006: A New Code Starts With Defaults
If the entered code is not found in the selection control master, the edit screen
opens with defaults: access control 1, access level 1, and blank selection
description, short description, code type and percentage flag. The user must then
complete the mandatory fields before accepting.
Source: SCI504.RPG lines 94-103.

### BR-007: An Existing Code Loads Its Stored Values
If the entered code exists, the edit screen loads the stored description, short
description, code type, percentage flag, access control and access level for editing.
The code itself is displayed, not editable, on the edit screen.
Source: SCI504.RPG lines 104-112; SCI504FM.DSPF line 101 (code output-only on SCRN2).

### BR-008: Access Control And Access Level Must Be 1 To 9
The access control value and the access level value are each single digits that must
be greater than zero; anything at or below zero is rejected with "Please enter within
1 to 9 only !" (access control) or "Please enter within range 1 to 9." (access level).
The screen hints read "(1 to 9)" beside both fields.
Source: SCI504.RPG lines 164-174; SCI504FM.DSPF lines 84-88, 119, 125-129.

### BR-009: Selection Description And Short Description Are Mandatory
Both the selection description and the short description must be non-blank; a blank
value is rejected with "Please enter description." (the same message text is used for
both fields) and the offending field is highlighted.
Source: SCI504.RPG lines 176-186; message 02 at line 220.

### BR-010: The Percentage Flag Must Be Y Or N
The percentage flag accepts only 'Y' or 'N'; any other value is rejected with
"Please enter Y or N only." and the field is highlighted.
Source: SCI504.RPG lines 188-193; SCI504FM.DSPF line 121 ("(Y/N)" hint).

### BR-011: Accept Creates Or Updates The Record
On Cmd 07 (Accept), after the validations pass, the program re-checks the code: if the
record does not exist it writes a new selection control record, otherwise it updates
the existing record in place. After acceptance the code field is cleared and the user
returns to the entry screen ready for the next code.
Source: SCI504.RPG lines 197-211.

### BR-012: Deletion Requires The Record To Exist
Cmd 24 (Delete) first re-chains the selection control master on the displayed code. If
the record does not exist (it may have been deleted between screen 1 and screen 2),
the module shows "Record does not exist, deletion not allowed." and stays on the edit
screen.
Source: SCI504.RPG lines 127-132.

### BR-013: Deletion Is Blocked When The Code Is Referenced By An Inquiry Control Record
Before deleting, the program scans the entire selection control usage file from the
beginning. Each usage record holds up to six selection code slots; if the code being
deleted appears in any slot of any record, the deletion is blocked with "Record in
SCICTL contains this code, deletion not allowed." and the user is returned to the
entry screen. (The message text names the physical file; the business meaning is the
selection control usage file used by the inquiry programs.)
Source: SCI504.RPG lines 134-152; message 07 at line 225.

### BR-014: A Successful Deletion Is Confirmed
When the record exists and is not referenced, the record is deleted from the selection
control master, the message "Record is deleted." is shown, the code field is cleared
and the user returns to the entry screen.
Source: SCI504.RPG lines 153-158; message 03 at line 221.

### BR-015: The Print Selection Runs As A Batch Job And Ends The Module
Cmd 05 (Print File) sets the print program name to SCI506 and hands it to the batch
start driver SBMPGM, which submits SCI506 as a separate batch job; the module then
ends immediately. The layout and content of the printed listing are "Unable to
determine from source code." (SCI506 is not staged).
Source: SCI504.RPG lines 71-76; SCI504FM.DSPF line 41.

### BR-016: Return Navigation
Cmd 01 (Return) on the entry screen ends the program with no changes. Cmd 01 (Return)
on the edit screen clears the code and returns to the entry screen without saving
anything.
Source: SCI504.RPG lines 38-40 and 121-124.

## 5. Process Flow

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

## 6. Validation Rules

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

## 7. Data Entities

Business names; physical file names in parentheses:

- Selection Control (SCISEL) -- 3-digit selection code (key), selection description,
  short description, code type, percentage flag (Y/N), access level (1-9), access
  control (1-9). The only file this module updates.
- Selection Control Usage (SCICTL) -- inquiry control records, each with up to six
  selection code slots (slots 1-6). Read only here; full-file scan for the deletion
  guard. Also read by the related inquiry programs (SCI500 chains it on the user
  identifier; SCI600 does the same -- their staged sources confirm the file exists in
  the SCI family, but its file definition is not staged).
- Menu Control (MENUCTL) -- control record with control key '1'; supplies the two
  screen header texts (centre control text, control screen text).

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| DATE10 | SCI504 | Get the system date with the century inclusive | Available (CTLSRC) |
| SCI505 | SCI504 | Selection code search (Cmd 03); receives the current code, returns the chosen code | Not found |
| SBMPGM | SCI504 | Batch start driver: submit the print program as a batch job (Cmd 05) | Available (CTLSRC) |
| SCI506 | (batch job via SBMPGM) | Print the selection code listing; layout "Unable to determine from source code." | Not found |

### Database Files Used

| File | Use in this module |
|---|---|
| SCI504FM | Display (SCRN1 entry, SCRN2 edit) |
| MENUCTL | Read (chain control record key '1' for the screen header texts) |
| SCICTL | Read (sequential full-file scan of the six code slots for the deletion guard) |
| SCISEL | Update (chain, setll, read, readp, writer, updatr, delet) |

## 9. Security and Authorization

- No program-level authorisation: there is no CLP for this module and no SGM580 /
  GETUSR / equivalent call in the staged RPG entry point. Access is enforced by the
  calling menu and by IBM i object authority on the program SCI504 and on the files it
  opens.
- No user or school identity is read or used anywhere inside the program; the record
  carries no audit fields in the staged source (created/updated user and date are
  "Unable to determine from source code.").
- The only protection on the data is the referential deletion guard (BR-013): a code
  in use by an inquiry control record cannot be deleted.

## 10. Error Messages

Messages as defined in the program (number, text, typical trigger):

| # | Text |
|---|---|
| 01 | Please enter value for code. |
| 02 | Please enter description. |
| 03 | Record is deleted. |
| 04 | Please enter within 1 to 9 only ! |
| 05 | Record does not exist, deletion not allowed. |
| 06 | Please enter Y or N only. |
| 07 | Record in SCICTL contains this code, deletion not allowed. |
| 08 | Please enter within range 1 to 9. |

Notes:

- Message 02 is used for both mandatory description fields (V04 and V05); the
  highlighted field identifies which one failed.
- Message 04 (access control) and message 08 (access level) enforce the same 1-to-9
  range with two different texts.
- Message 07 names the physical file in the user-facing text.

## 11. Known Gaps and Business Risks

- **SCI505 (code search) and SCI506 (batch print) are not staged.** The search screen
  behaviour and the printed listing layout are "Unable to determine from source code."
- **File definitions for SCISEL and SCICTL are not staged.** Field names are taken
  from the RPG file specification and display file reference fields; field lengths,
  keys and audit fields are "Unable to determine from source code." The SCICTL key is
  not referenced by key in this module (only a full sequential scan); the related
  inquiry programs SCI500/SCI600 chain it on a user identifier.
- **No authorization and no audit trail in the staged source.** Any user with object
  authority can add, edit or delete codes; there is no evidence in source of a
  created/updated by or date stamp.
- **The deletion guard is a full-file scan** of the usage file at every delete
  attempt; it is correct but does not scale with the file size.
- **Message 02 is shared** by two different mandatory fields; the user must rely on
  the highlighted field to know which description is missing.
- **Code type is free text with no validation** beyond being present in the record;
  its allowed values are "Unable to determine from source code."
- **The business meaning of the percentage flag, access level and access control**
  (how the inquiry programs interpret them) is "Unable to determine from source
  code." for this module; they are stored attributes consumed by the SCI inquiry
  family.

## 12. Considerations for Modernisation

- Add a program-level authorisation gate (the SGM580/GETUSR pattern used by sibling
  CLP-wrapped modules) and record who changed a code and when.
- Replace the full-file deletion scan with a keyed lookup on the code slots, or a
  database constraint.
- Give the two description fields distinct error messages.
- Validate the code type against a controlled list instead of free text.
- Document the meaning and allowed values of the percentage flag, access level and
  access control in the inquiry programs that consume them.

## 13. Modification History

From the staged source:

| Date | Programmer | Change |
|---|---|---|
| 27/11/2001 | LIM SWEE ANN | Program created (header note: INCOME INQUIRY OPTIONS SELECTION CONTROL MAINTENANCE) |
| 24/02/2004 | TAYLH | Change program title (DSPF titles now read "Income/Enrolment Selection Control") |

- **No commented-out code** (column 7 '-') was found in the staged RPG or DSPF
  sources; nothing has been silently ignored.
- The display file defines command key 09 on the entry screen (CF09), but the staged
  RPG does not process a command 09; its purpose is "Unable to determine from source
  code." (apparently a retired/unused key).
- Legacy "JW" jump-to-subroutine-on-zero markers appear on three control lines
  (the new-record defaults and the stored-value load); no subroutine is named or
  defined, so they have no observable effect.
