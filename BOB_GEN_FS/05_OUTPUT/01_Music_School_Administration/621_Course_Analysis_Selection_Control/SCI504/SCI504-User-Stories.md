# Course Analysis Selection Control
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Course Analysis Selection Control**
module (menu S621, program SCI504; RPG only, no CLP). Every story is traceable to the
staged source (`SCI504.RPG`, `SCI504FM.DSPF`). Acceptance criteria are written to be
testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S621 -- Course Analysis Selection Control |
| Primary Program | SCI504 |
| Controller | None (RPG runs directly, no CLP staged) |
| Menu | S621 Course Analysis Selection Control |
| Access Level | Menu / IBM i object authority only -- no program-level auth gate in the staged entry point |
| Source Files | SCI504.RPG (226L), SCI504FM.DSPF (133L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access, Entry and Code Selection | US-001, US-002, US-003, US-004 |
| Epic 2: Maintaining Selection Control Records | US-005, US-006, US-007 |
| Epic 3: Deleting and Navigating | US-008, US-009 |

## How to Access This Module

Menu S621 "Course Analysis Selection Control" runs program SCI504 directly. There is no
controller and no program-level authorisation call in the staged source; access is
enforced by the calling menu and by IBM i object authority. On start-up the user sees
the entry screen with the date/time banner, the header texts loaded from the menu
control record, and a field for the selection control code.

## Epic 1: Access, Entry and Code Selection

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

## Epic 2: Maintaining Selection Control Records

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

## Epic 3: Deleting and Navigating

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

## Known Gaps and Business Risks

- The code search program SCI505 and the batch print program SCI506 are not staged;
  their screens, behaviour and printed layout cannot be verified ("Unable to
  determine from source code.").
- The file definitions for the selection control master (SCISEL) and the selection
  control usage file (SCICTL) are not staged; keys, field lengths and audit fields are
  "Unable to determine from source code."
- There is no authorization gate and no evidence of an audit trail in the staged
  source; any user with object authority can change the table.
- The meaning of the percentage flag, access level and access control to the inquiry
  programs that consume the table is "Unable to determine from source code." for this
  module.

## Considerations for Modernisation

- Add a program-level authorisation gate (the SGM580/GETUSR pattern of sibling
  CLP-wrapped modules) and audit who changed a code and when.
- Give the two mandatory description fields distinct error messages.
- Validate the code type against a controlled list.
- Replace the full-file deletion scan with a keyed check.
