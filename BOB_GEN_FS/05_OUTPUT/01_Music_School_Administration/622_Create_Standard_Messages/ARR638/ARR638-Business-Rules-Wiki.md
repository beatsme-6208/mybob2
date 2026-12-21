# Create Standard Messages
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S622 | Primary Program: ARR638 | Controller: ARR638CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Create Standard Messages**
module (menu S622). The module lets an authorised user maintain the standard letter
messages used by the Credit & Collections area: each letter is identified by a letter
number and carries a delinquency level plus a set of standard message text lines. The
user can search for, or be assigned, a letter number, view and edit its standard text
lines, change the delinquency level, print the letter, delete the letter, or run the
module in a read-only inquiry mode.

Note on naming: the module table (source of truth for this batch) lists the menu name
"Create Standard Messages". The staged program source describes itself as
"Credit & Collections Letter Text Entry" (the on-screen green title). The program ID was
verified as ARR638 / ARR638CL from the staged CLP, RPG header and display file; the
documents therefore use the menu name as the title and document the source behaviour.

The content is derived strictly from the staged source:

- `ARR638CL.CLP` (controller, 25 lines)
- `ARR638.RPG` (main program, 289 lines)
- `ARR638FM.DSPF` (display file, 4 record formats: SCRN4 command screen, SCRN1 subfile
  control, SCRN2 subfile lines, SCRN3 error/control base screen)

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

## 1. System Overview

**Create Standard Messages** is a maintenance module of the Music School Administration
System in the Credit & Collections area. The standard message letters are the fixed
wording blocks (per delinquency level) that the collections letter printing uses. In
this module the user:

1. Opens the command screen, which shows the starting letter number supplied by the
   menu (if any).
2. Selects a letter: types the letter number, searches letter numbers (Cmd 03, via
   program ARR639), or assigns the next available letter number (Cmd 09, via program
   ARR640).
3. The letter's standard message text lines are loaded into an on-screen subfile,
   together with the letter's delinquency level.
4. The user edits the text lines and/or the delinquency level, then presses Cmd 07
   (Accept). Every on-screen line is written back to the letter text file: existing
   lines are updated, new lines are added, and the delinquency level on screen is saved
   onto the letter's records.
5. The user can also print the letter (Cmd 05, via program ARR641) or delete the whole
   letter (Cmd 24, removes every text line of the letter without a confirmation prompt).

The module can be started in two modes: entry mode (the normal mode) and inquiry mode.
Inquiry mode is selected by the menu passing the protection flag; in inquiry mode the
text lines are locked for editing, no write-back happens on acceptance, and the user
starts directly on the letter text screen (the command screen is bypassed).

## 2. How to Access This Module

- Menu S622 "Create Standard Messages" calls controller program **ARR638CL**.
- The controller declares a starting letter number (5 digits) and a protection flag
  (single character, default 'N' = entry mode), and passes both to program **ARR638**.
  There is no authorisation program call (no SGM580, no GETUSR) anywhere in the staged
  entry path; access is enforced by the calling menu and by IBM i object authority.
- Program ARR638 reads the menu control record once at start-up (screen titles and
  command-line text), then presents the command screen (or, in inquiry mode, goes
  straight to the letter text screen).
- The only file updated by this module is the letter text file (ARCLTR); the menu
  control file is read-only.

## 3. User Stories

Full stories with acceptance criteria are in `ARR638-User-Stories.md`.

- US-001 | Start the module from the menu with a starting letter number
- US-002 | Use the module in read-only inquiry mode
- US-003 | Find a letter by number or by searching
- US-004 | Assign the next available letter number
- US-005 | See the standard message text of a letter
- US-006 | Edit the standard message text lines
- US-007 | Change the letter's delinquency level
- US-008 | Accept the changes and save them to the letter text file
- US-009 | Print the letter
- US-010 | Delete a letter completely
- US-011 | Get on-screen help
- US-012 | Return at any point without saving

## 4. Business Rules

### BR-001: No Built-In Authentication In The Staged Entry Path
The controller does not call any authorisation program (no SGM580, no GETUSR). It simply
declares the starting letter number and the protection flag and calls the main program
ARR638 with them. Access to the module is therefore enforced by the calling menu and by
IBM i object authority on the programs and files.
Source: ARR638CL.CLP lines 19-24 (whole CLP: PGM, two DCLs, one CALL, ENDPGM).

### BR-002: Two Run Modes -- Entry And Inquiry -- Selected By The Protection Flag
The menu passes a one-character protection flag with the starting letter number. The
controller defaults it to 'N' when the caller does not supply it. When the flag is 'Y'
the program runs in inquiry mode: the subfile lines are displayed locked, the "Cmd 07 =
Accept" hint is suppressed, no write-back to the letter text file ever happens, and the
user starts directly on the letter text screen (the command screen is bypassed). When
the flag is 'N' (or anything else) the program runs in normal entry mode starting on
the command screen. The source comment states the purpose: "If protect = 'Y' then this
program is used as an inquiry".
Source: ARR638CL.CLP line 21 (default 'N'); ARR638.RPG lines 30 and 41-44; ARR638FM.DSPF
lines 15-18 (locked/underline attributes on indicator 18) and line 82 (Accept hint
suppressed in inquiry mode).

### BR-003: The Command Screen Drives Letter Selection
The command screen (green title "ARR638 / Credit & Collections Letter Text - Entry")
shows the system date and time, the screen titles from the menu control record, an
editable letter number field, an error line and the key hints: Cmd 01 = Return,
Cmd 03 = Search Letter Numbers, Cmd 09 to assign next letter number, Cmd 05 = Print
Letter. Cmd 01 ends the module. Cmd 03 calls the letter number search program (ARR639)
which returns a letter number, then the selection continues. Cmd 09 calls the
next-letter-number program (ARR640) and then verifies the number against the letter
text file. Cmd 05 prints the letter for the current letter number (ARR641). The Help
key opens the on-screen help viewer.
Source: ARR638.RPG lines 46-94; ARR638FM.DSPF SCRN4 lines 91-134.

### BR-004: A Blank Letter Number Returns To The Command Screen Silently
If the letter number is blank on the command screen, the user is simply returned to the
command screen with no error message. No lookup is attempted.
Source: ARR638.RPG line 77 (blank-letter check before the lookup).

### BR-005: The Letter Number Must Exist In The Letter Text File
A non-blank letter number must resolve to a record in the letter text file. If it does
not, the error "Letter Number is not valid." is shown on the command screen and the user
re-enters.
Source: ARR638.RPG lines 79-83 (lookup with not-found branch to error 1); ARR638.RPG
lines 286-287 (message text).

### BR-006: Only A Fixed Set Of Delinquency Levels Is Allowed
The letter's delinquency level must be one of the fixed values defined in the source:
0, 30, 45, 60, 75, 90, 105, 120, 135, 150, 165, 180, 195, 210, 225, 240, 265, 270, 285,
300, 315, 330, 345, 360 (24 values). Any other value produces the error "Delinquency
Level is not valid." The check runs twice: once when the letter is loaded (so a letter
holding an invalid level is flagged immediately) and again before acceptance (so an
invalid level entered or retained on screen blocks Cmd 07). Note the list jumps from 240
to 265; 255 is not an allowed value in the source.
Source: ARR638.RPG lines 133-160 (pre-acceptance check) and 183-209 (load-time check);
lines 286-288 (message text).

### BR-007: The Standard Text Lines Are Loaded Into A Subfile In Sequence Order
On a valid letter number, the program reads all text lines of that letter from the
letter text file in line-sequence order and builds the on-screen subfile (15 lines per
subfile, 14 per page). Each line shows its (hidden) sequence position and its message
text. The letter number is displayed on the screen read-only.
Source: ARR638.RPG subroutine FILIN (lines 173-240); ARR638FM.DSPF lines 24-25
(SFLSIZ 15 / SFLPAG 14) and lines 12-13 (sequence hidden, text 65 characters).

### BR-008: On Accept, Every On-Screen Line Is Written Back To The Letter
When the user presses Cmd 07 (Accept) on the letter text screen in entry mode, the
program walks every on-screen subfile line and writes it back to the letter text file:
if a line already exists for that letter and sequence it is updated (its text and the
delinquency level on screen are saved); if the line is new it is added. Thus the
accepted screen content becomes the complete standard text of the letter, and the
delinquency level shown on the screen is saved onto every line's record. In inquiry mode
the write-back never runs.
Source: ARR638.RPG lines 166 (accept triggers the write-back only when not locked) and
subroutine FILOUT (lines 256-284: per-line lookup, update-or-add).

### BR-009: Cmd 24 Deletes The Whole Letter Without Confirmation
On the letter text screen, Cmd 24 (Delete) removes every text line belonging to the
current letter number from the letter text file, then returns to the command screen.
There is no confirmation prompt in the source; the deletion is immediate and complete
for that letter.
Source: ARR638.RPG lines 115-127 (set position on the letter, then delete each line in
sequence); ARR638FM.DSPF line 87 ("Cmd 24 = Delete" hint in red).

### BR-010: Printing The Letter Is Delegated To Program ARR641
Cmd 05 (Print Letter) on the command screen calls program ARR641 with the current letter
number. After the call returns, the confirmation message "Your letter has been printed."
is shown on the command screen. What ARR641 actually prints is "Unable to determine from
source code." (ARR641 is not staged).
Source: ARR638.RPG lines 86-94; line 289 (message text); no ARR641 source staged.

### BR-011: The Help Key Opens Help With Source Name 'ARR368'
Pressing the Help key on the command screen opens the on-screen help viewer (program
HELPCL) but passes the help source name 'ARR368' rather than 'ARR638'. The practical
effect is that the help content shown for this module comes from whatever help text is
registered under ARR368. The likely reason (copy from a sibling program) is "Unable to
determine from source code."; HELPCL itself is not staged.
Source: ARR638.RPG lines 59-64; ARR638FM.DSPF line 97 (HELP keyword).

### BR-012: Screen Titles And Command-Line Text Come From The Menu Control Record
At start-up the program opens the menu control file, reads the single control record
once, and closes it. The record's title and command-line values are displayed on the
screens (top title block and the command-line area of the letter text screen), so the
screen captions are centrally managed.
Source: ARR638.RPG subroutine SETUP (lines 243-252: open, chain once "Read once",
close); ARR638FM.DSPF lines 39 and 78 (title/control-line fields referenced from the
menu control file).

### BR-013: The System Date Is Displayed As DD/MM/YYYY
The system date shown on the screens is obtained from the shared date program DATE10
and displayed in dd/mm/yyyy format. This matches the change history note in the program
header ("10/10/1998 -- display dates in dd/mm/yyyy format").
Source: ARR638.RPG lines 33-34 (date program call; original in-place date initialisation
superseded, see Modification History); header lines 15-17; ARR638FM.DSPF lines 64-66
and 132-134 (date field with dd/mm/yyyy edit word).

### BR-014: Next Letter Number Assignment Is Followed By A Verification Lookup
Cmd 09 calls program ARR640 with the letter number field; ARR640 is expected to fill in
the next available letter number. The program then immediately tries to look the number
up in the letter text file and, if the lookup fails, returns to the command screen. The
source marks this branch "NOT USED YET", indicating the assigned number is normally not
yet present in the file at that point. The internal behaviour of ARR640 (how the next
number is computed) is "Unable to determine from source code." (ARR640 not staged).
Source: ARR638.RPG lines 67-75 (call, lookup, not-found branch with "NOT USED YET"
tail note).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S622 Create Standard Messages] --> B[Controller ARR638CL: starting letter number and protection flag]
    B --> C[Run ARR638: date, menu control titles]
    C --> D{Protection flag is inquiry mode}
    D -- yes --> P[Load the letter, lock the text lines for read-only]
    D -- no --> E[Command screen: enter, search or assign a letter number]
    E --> F{Cmd 01 Return}
    F -- yes --> Z[End the module]
    F -- no --> G{Cmd 03 Search Letter Numbers}
    G -- yes --> H[Call ARR639 search, returns a letter number, back to selection]
    H --> G
    G -- no --> I{Cmd 09 Assign Next Letter Number}
    I -- yes --> J[Call ARR640, verify number in letter file, back to command screen if not found]
    J --> G
    I -- no --> K{Cmd 05 Print Letter}
    K -- yes --> L[Call ARR641, show Your letter has been printed, back to command screen]
    L --> G
    K -- no --> M{Letter number blank}
    M -- yes --> E
    M -- no --> N{Letter exists in the letter text file}
    N -- no --> O[Show Letter Number is not valid, back to command screen]
    O --> E
    N -- yes --> P
    P --> Q{Delinquency level in the allowed set}
    Q -- no --> R[Show Delinquency Level is not valid, force subfile refresh]
    R --> S[Letter text screen: edit text lines and delinquency level]
    Q -- yes --> S
    S --> T{Cmd 01 Return}
    T -- yes --> E
    T -- no --> U{Cmd 24 Delete}
    U -- yes --> V[Delete every text line of this letter, no confirmation, back to command screen]
    U -- no --> W{Delinquency level in the allowed set}
    W -- no --> R
    W -- yes --> X{Cmd 07 Accept}
    X -- no --> S
    X -- yes --> Y{Inquiry mode}
    Y -- yes --> E
    Y -- no --> AA[Write all on-screen lines back: update existing, add new, save delinquency level, back to command screen]
    AA --> E
```

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Letter number must not be blank on the command screen | none (silently returns to the command screen) |
| V02 | Letter number must exist in the letter text file | "Letter Number is not valid." |
| V03 | Delinquency level of the loaded letter must be one of the 24 allowed values | "Delinquency Level is not valid." (subfile refreshed) |
| V04 | Delinquency level must be one of the 24 allowed values before Cmd 07 | "Delinquency Level is not valid." (accept blocked, subfile refreshed) |

Allowed delinquency levels: 0, 30, 45, 60, 75, 90, 105, 120, 135, 150, 165, 180, 195,
210, 225, 240, 265, 270, 285, 300, 315, 330, 345, 360.

## 7. Data Entities

Business names; physical file names in parentheses:

- Letter Text (ARCLTR) -- the standard message letters: letter number, delinquency
  level, line sequence, message text line (one record per text line)
- Delinquency Level (fixed value set from the source validation list) -- the allowed
  ageing levels for a standard message letter (0 to 360 days, 24 fixed values)
- Menu Control (MENUCTL) -- control record supplying the screen title and
  command-line text

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| ARR638 | ARR638CL | Main program (this module) | Available (staged) |
| DATE10 | ARR638 | System date (dd/mm/yyyy display) | Available (CTLSRC) |
| ARR639 | ARR638 | Letter number search (Cmd 03) | Not found |
| ARR640 | ARR638 | Assign next letter number (Cmd 09) | Not found |
| ARR641 | ARR638 | Print the letter (Cmd 05) | Not found |
| HELPCL | ARR638 | On-screen help viewer (Help key, source name 'ARR368') | Not found |

### Database Files Used

| File | Use in this module |
|---|---|
| ARCLTR | Update (letter text lines read into the subfile; written back on Cmd 07; deleted on Cmd 24) |
| MENUCTL | Read (control record read once at start-up for screen titles and command-line text) |
| ARR638FM | Display (SCRN4 command screen, SCRN1/SCRN2 subfile, SCRN3 error/control base screen) |

## 9. Security and Authorization

- Entry authorisation: none in the staged entry path. The controller makes no SGM580 or
  GETUSR call and performs no date or user-profile checks; access is enforced by the
  calling menu and by IBM i object authority on ARR638CL / ARR638 / ARCLTR. This is
  different from the majority of CLP-wrapped modules in this system, which gate on
  SGM580.
- Read-only guard: the protection flag (passed by the menu, default 'N') switches the
  module into inquiry mode; in that mode the text lines are locked and no write-back is
  performed, so the letter text file cannot be modified from that entry.
- Destructive action: Cmd 24 deletes all lines of a letter with no confirmation; only
  the mode flag and object authority stand between a user and that deletion.
- No user-identifiable audit of the change is performed in the staged source (no
  change-user or change-date is written onto the letter records).

## 10. Error Messages

Messages as defined in the program error block (index, text, typical trigger):

| # | Text | When shown |
|---|---|---|
| 1 | Letter Number is not valid. | Command screen: the entered/searched letter number is not found in the letter text file |
| 2 | Delinquency Level is not valid. | Letter loaded with an invalid delinquency level, or before Cmd 07 when the delinquency level is not one of the 24 allowed values |
| 3 | Your letter has been printed. | Command screen: confirmation after the print call (Cmd 05) returns |

Technical note: the letter text file declares error indicators 1, 3 and 60 for file
errors; the program retrieves the three message texts above by index and displays them
on the on-screen error line.

## 11. Known Gaps and Business Risks

- **ARR639, ARR640, ARR641 and HELPCL are not staged.** Their internal behaviour (search
  logic, next-number computation, print layout, help text) is "Unable to determine from
  source code."; their roles are documented from the call sites and the on-screen hints.
- **No authentication in the staged entry path.** Unlike the SGM580-gated CLPs used
  across the system, ARR638CL performs no authority check. Whoever can run the menu
  option (subject to IBM i object authority) can edit, print and delete standard message
  letters. The intended compensating control is the calling menu's access control, which
  is not visible from the staged source.
- **Delete has no confirmation.** Cmd 24 removes every line of the selected letter
  immediately; a mistaken keypress destroys the standard message text for that letter
  number with no undo.
- **Menu name vs source title.** The module table lists "Create Standard Messages"; the
  staged source calls itself "Credit & Collections Letter Text Entry". The program ID
  (ARR638/ARR638CL) is confirmed; the business meaning is the same standard-message
  letter maintenance. The mapping is taken from the module table, not from the source.
- **Help source mismatch.** The Help key passes 'ARR368' as the help source instead of
  'ARR638'; users of this module see help content registered under ARR368. The reason is
  "Unable to determine from source code." (likely copy from a sibling program).
- **Delinquency level 255 is not in the allowed list.** The source list jumps from 240
  to 265. If a collections letter exists at 255 days it would be rejected by this
  module; whether that is intended is "Unable to determine from source code."
- **The assigned next number is normally not yet in the file.** The source marks the
  not-found branch after ARR640 "NOT USED YET"; the business meaning (does the user then
  type/edit the number, or is the branch simply a guard) is "Unable to determine from
  source code."
- **No change audit on the letter records.** The source does not write a change user or
  change date onto the letter text records, so who last changed a standard message
  cannot be determined from the file data itself.
- **Commented-out / change-marked code** (never silently ignored): see the
  Modification History table in the Functional Specification, section 23.4 -- the
  superseded date initialisation (replaced by the DATE10 call) and the change-tracking
  markers on the staged listing.

## 12. Considerations for Modernisation

1. Add an explicit authority gate consistent with the rest of the system (for example
   the standard school-user check) instead of relying on menu and object authority
   alone.
2. Add a confirmation prompt (and ideally soft delete or versioning) before the whole
   letter is deleted by Cmd 24.
3. Move the fixed delinquency level list (24 values, including the 240-to-265 gap) into
   a maintainable table so the allowed levels can change without a program change, and
   document whether 255 should be allowed.
4. Correct the help source name from 'ARR368' to 'ARR638' and register proper help text
   for this module.
5. Record change user and change date on the letter text records (or in an audit log)
   so standard message changes are auditable.
6. Replace the GOTO/tag screen loop and the indicator-driven mode switch with an
   explicit entry-mode / inquiry-mode service pattern, which would also make the
   "NOT USED YET" next-number branch testable.
7. Reconcile the module table name ("Create Standard Messages") with the on-screen
   title ("Credit & Collections Letter Text - Entry") so users and support staff use
   one name.

## Modification History

Change evidence found in the staged source (documented per project rule -- never
ignored):

| Location | Marker | What the source shows |
|---|---|---|
| ARR638.RPG header lines 7-8 | (header) | Original program: Stacey Robinson, 23 Feb 1991, "Credit & Collections Letter Text Entry" |
| ARR638.RPG header lines 11-13 | 8 May 1992, Michael Bailey | CR511 internationalize |
| ARR638.RPG header lines 15-17 | 10/10/1998, Chua Ee Shan | Display dates in dd/mm/yyyy format |
| ARR638.RPG lines 32 and 34 | 'ces--' change-tracking prefix | Superseded statements `Z-ADD0 SYSDAT` and `PARM 0 SYSDAT` (in-place date initialisation) replaced by the DATE10 call on line 33 -- consistent with the 10/10/1998 date-format change |
| ARR638.RPG line 73 | tail note "NOT USED YET" | Not-found branch after next-letter-number assignment marked as not yet used |
| ARR638FM lines 1-3 | %%TS / %%EC | Change-tracking timestamps: 24/02/1991 Robinson (REL-R02M00) and 11/03/1999 ChuaES (REL-V3R2M0) |
| ARR638FM line 90 | (embedded stamp) | Legacy stamp 13:24:04 QPGMR REL-R08M00 5714-UT1 inside the SCRN4 definition |
| ARR638.RPG lines 10-18 | (staging artifact) | Header comment lines with a corrupted spec character at column 6; comment content only, no code effect |

No column-7 hyphen commented-out C statements exist in the staged RPG (verified by
line-by-line column check); the only superseded statements are the two 'ces--'
change-marked lines above.
