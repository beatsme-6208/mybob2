# Create Standard Messages
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Create Standard Messages** module
(menu S622, program ARR638 / controller ARR638CL). The module maintains the standard
credit & collections letter messages: each letter number holds a delinquency level and
a set of standard message text lines. Every story is traceable to the staged source
(`ARR638CL.CLP`, `ARR638.RPG`, `ARR638FM.DSPF`). Acceptance criteria are written to be
testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S622 -- Create Standard Messages |
| Primary Program | ARR638 |
| Controller | ARR638CL |
| Menu | S622 Create Standard Messages |
| Access Level | No built-in auth in the staged entry path; access enforced by the calling menu and IBM i object authority. Protection flag selects entry vs read-only inquiry mode |
| Source Files | ARR638CL.CLP (25L), ARR638.RPG (289L), ARR638FM.DSPF (134L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry and Run Mode | US-001, US-002 |
| Epic 2: Finding and Choosing the Letter | US-003, US-004 |
| Epic 3: Viewing and Editing the Standard Message | US-005, US-006, US-007 |
| Epic 4: Saving, Printing and Deleting | US-008, US-009, US-010 |
| Epic 5: Support and Exit | US-011, US-012 |

## How to Access This Module

Menu S622 "Create Standard Messages" runs controller ARR638CL. The menu passes a
starting letter number (5 digits) and a protection flag (default 'N'). The controller
performs no authorisation check and starts program ARR638. In entry mode the user sees
the command screen (green-screen title: 'ARR638' / 'Credit & Collections Letter Text -
Entry') with the date/time, the letter number field and the key hints (Cmd 01 Return,
Cmd 03 Search Letter Numbers, Cmd 09 assign next letter number, Cmd 05 Print Letter).
In inquiry mode the user goes straight to the letter text screen with the lines locked.

## Epic 1: Entry and Run Mode

### US-001 | Start the module from the menu with a starting letter number
As a **credit and collections administration user**, I want to start the module from
the menu with a starting letter number supplied to me, so that I can go straight to the
letter I need.
Acceptance criteria:
- The menu passes the starting letter number and the protection flag to the controller;
  the controller passes both on to the program.
- The command screen opens showing the date, the time, the screen titles and the
  letter number field.
- If no letter number is supplied, the letter number field starts blank and I can type
  or search a number.
- The controller performs no authority check; my access is controlled by the calling
  menu and system object authority.
Business rules covered: BR-001, BR-003, BR-012.

### US-002 | Use the module in read-only inquiry mode
As a **credit and collections administration user**, I want to open the module in
inquiry mode, so that I can look at a standard message without any risk of changing it.
Acceptance criteria:
- When the menu passes the protection flag 'Y', the module starts directly on the
  letter text screen (the command screen is bypassed).
- The text lines are displayed locked; the "Cmd 07 = Accept" key hint is not shown.
- No write-back to the letter text file happens, even if Cmd 07 is pressed.
Business rules covered: BR-002, BR-008.

## Epic 2: Finding and Choosing the Letter

### US-003 | Find a letter by number or by searching
As a **credit and collections administration user**, I want to type a letter number or
search the available letter numbers, so that I can open the correct standard message.
Acceptance criteria:
- I can type a letter number on the command screen.
- Cmd 03 opens the letter number search (program ARR639); when a number is returned the
  selection continues with that number.
- A blank letter number returns me to the command screen without an error.
- A letter number that does not exist produces "Letter Number is not valid." and I stay
  on the command screen.
- The search program's own behaviour is "Unable to determine from source code." (ARR639
  not staged).
Business rules covered: BR-003, BR-004, BR-005.

### US-004 | Assign the next available letter number
As a **credit and collections administration user**, I want to have the system assign
the next letter number when I create a new standard message, so that I do not pick a
number that is already in use.
Acceptance criteria:
- Cmd 09 on the command screen calls the next-letter-number program (ARR640) and fills
  the letter number field.
- The assigned number is then verified against the letter text file; if the lookup
  fails, I am returned to the command screen (the source marks this branch "NOT USED
  YET").
- How the next number is computed is "Unable to determine from source code." (ARR640 not
  staged).
Business rules covered: BR-014.

## Epic 3: Viewing and Editing the Standard Message

### US-005 | See the standard message text of a letter
As a **credit and collections administration user**, I want to see all the standard
text lines of a letter together with its delinquency level, so that I know exactly what
wording collections letters carry.
Acceptance criteria:
- Once a valid letter number is selected, all of its text lines are displayed in
  sequence order in a subfile (14 lines per page, roll keys to page).
- The letter number is shown on screen (read-only) and the delinquency level is shown
  next to the "Delinquency Level:" label.
- If the letter's delinquency level is not one of the allowed values, the error
  "Delinquency Level is not valid." is shown.
Business rules covered: BR-006, BR-007.

### US-006 | Edit the standard message text lines
As a **credit and collections administration user**, I want to edit the standard text
lines on screen, so that the wording of collections letters can be updated.
Acceptance criteria:
- Each text line is an editable field (65 characters) in entry mode.
- In inquiry mode the same lines are locked and cannot be edited.
- My edits are not saved until I press Cmd 07 (Accept).
- Note: the display file also carries a CHECK(LC) attribute on the text field whose
  exact effect on input is "Unable to determine from source code."
Business rules covered: BR-002, BR-006, BR-007.

### US-007 | Change the letter's delinquency level
As a **credit and collections administration user**, I want to change the delinquency
level shown for the letter, so that the standard message can be reassigned to another
ageing level.
Acceptance criteria:
- The delinquency level field is editable on the letter text screen.
- The level must be one of: 0, 30, 45, 60, 75, 90, 105, 120, 135, 150, 165, 180, 195,
  210, 225, 240, 265, 270, 285, 300, 315, 330, 345, 360.
- Any other value produces "Delinquency Level is not valid." and acceptance is blocked.
- Note: 255 is not an allowed value in the source (the list jumps from 240 to 265).
Business rules covered: BR-006.

## Epic 4: Saving, Printing and Deleting

### US-008 | Accept the changes and save them to the letter text file
As a **credit and collections administration user**, I want one Accept action to save
the complete standard message, so that the screen content becomes the official text of
the letter.
Acceptance criteria:
- Cmd 07 (Accept) on the letter text screen, after the delinquency level passes
  validation, writes every on-screen line back to the letter text file.
- Existing lines are updated; lines that are new are added.
- The delinquency level shown on screen is saved onto the letter's records.
- In inquiry mode no write-back happens.
- After acceptance the command screen reappears with the same letter number, ready for
  the next letter.
Business rules covered: BR-006, BR-008.

### US-009 | Print the letter
As a **credit and collections administration user**, I want to print the current letter
from the command screen, so that I have a hard copy of the standard message.
Acceptance criteria:
- Cmd 05 on the command screen calls the print program (ARR641) with the current letter
  number.
- After printing, the confirmation "Your letter has been printed." is shown.
- What the printed layout contains is "Unable to determine from source code." (ARR641
  not staged).
Business rules covered: BR-010.

### US-010 | Delete a letter completely
As a **credit and collections administration user**, I want to delete a letter that is
no longer needed, so that obsolete standard messages do not remain in the file.
Acceptance criteria:
- Cmd 24 on the letter text screen deletes every text line belonging to the current
  letter number.
- The deletion is immediate; the source contains no confirmation prompt.
- After deletion the command screen reappears; the deleted letter number will now fail
  the "Letter Number is not valid." check.
Business rules covered: BR-009.

## Epic 5: Support and Exit

### US-011 | Get on-screen help
As a **credit and collections administration user**, I want to get help while on the
command screen, so that I understand the available commands.
Acceptance criteria:
- The Help key on the command screen opens the on-screen help viewer (HELPCL).
- Note: the help source name passed is 'ARR368' (not 'ARR638'), so the help content
  shown comes from whatever is registered under ARR368; the reason is "Unable to
  determine from source code."
Business rules covered: BR-011.

### US-012 | Return at any point without saving
As a **credit and collections administration user**, I want to leave the module at any
point without saving, so that incomplete edits are not written to the file.
Acceptance criteria:
- Cmd 01 (Return) on the command screen ends the module; nothing is written.
- Cmd 01 (Return) on the letter text screen goes back to the command screen without
  writing anything.
- No data is written unless Cmd 07 (Accept) is pressed in entry mode.
Business rules covered: BR-003, BR-008.

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No built-in authentication | The staged entry path contains no SGM580/GETUSR check; access relies on the calling menu and IBM i object authority | US-001 |
| Delete without confirmation | Cmd 24 destroys all text lines of a letter immediately; there is no undo or confirmation in the source | US-010 |
| Missing companion programs | ARR639 (search), ARR640 (next number), ARR641 (print) and HELPCL (help) are not staged; their internals are "Unable to determine from source code." | US-003, US-004, US-009, US-011 |
| Fixed delinquency level list | Only the 24 fixed values are accepted; 255 is not among them (list jumps 240 to 265); changing the list requires a program change | US-007 |
| Help source mismatch | Help shows content registered under 'ARR368', not ARR638 | US-011 |
| No change audit | No change user or change date is written onto the letter records, so the last change cannot be traced from the file | US-008 |

## Considerations for Modernisation

1. Add an explicit authority check at entry, consistent with the SGM580 pattern used by
   most modules in this system.
2. Require confirmation (or soft delete with versioning) before deleting a whole
   letter.
3. Make the delinquency level list a maintained table instead of a hardcoded 24-value
   list, and decide explicitly whether 255 days should be valid.
4. Fix the help source name to ARR638 and provide module-specific help text.
5. Record who changed a standard message and when (audit fields or audit log).
6. Unify the naming: the module table says "Create Standard Messages" while the screen
   says "Credit & Collections Letter Text - Entry".
