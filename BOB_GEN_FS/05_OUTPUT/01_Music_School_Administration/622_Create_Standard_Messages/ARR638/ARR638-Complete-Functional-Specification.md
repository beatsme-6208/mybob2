# ARR638 -- Create Standard Messages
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A.2 (and 12.2) |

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

**Create Standard Messages** (menu S622) lets an authorised user maintain the standard
letter messages of the Credit & Collections area. Each standard message letter is
identified by a letter number and consists of a delinquency level plus a set of standard
message text lines stored one line per record in the letter text file. The user opens a
command screen to enter, search (Cmd 03) or assign (Cmd 09) a letter number and to print
the letter (Cmd 05); the letter's text lines are then loaded into an on-screen subfile
where they can be edited, the delinquency level changed, and the result accepted
(Cmd 07), printed, or the whole letter deleted (Cmd 024). The module can also run in a
read-only inquiry mode selected by the menu (protection flag 'Y').

Naming note: the module table lists the menu name "Create Standard Messages"; the staged
program source describes itself as "Credit & Collections Letter Text Entry" (the
on-screen title). The program ID was verified as ARR638 / ARR638CL from the staged CLP
(CALL PGM(ARR638)), the RPG header (PROGRAM NAME : ARR638) and the display file (title
'ARR638'); this document therefore documents the verified ARR638 source under the menu
name.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| ARR638CL.CLP | 25 | Controller: declares starting letter number and protection flag, calls ARR638 (no auth) |
| ARR638.RPG | 289 | Main program: command screen, letter load, subfile edit, accept write-back, delete, print delegation, help |
| ARR638FM.DSPF | 134 | Display file: SCRN4 (command screen), SCRN1 (subfile control), SCRN2 (subfile lines), SCRN3 (error/control base screen) |

### 1.2 Scope

In scope: the controller pass-through, the command screen and all its commands, the
letter load and subfile build, the letter text screen (edit, accept, delete), the
delinquency level validation, the write-back rules, and the delegation of search,
next-number assignment, printing and help to companion programs.
Out of scope / not traceable: the internal behaviour of ARR639 (letter search), ARR640
(next letter number), ARR641 (print) and HELPCL (help viewer) -- "Unable to determine
from source code." (none is staged).

## 2. Program Overview

### 2.1 ARR638CL (CLP, controller)

1. Starts the program.
2. Declares a starting letter number variable (decimal, 5 digits) and a protection flag
   variable (1 character, default 'N').
3. Calls program ARR638 passing the letter number and the protection flag.
4. Ends.

There is no RTVUSRPRF, no SGM580, no GETUSR and no other logic in the controller. The
letter number and protection flag arrive from the calling menu as call parameters; the
'N' default applies when the caller does not supply the protection flag.

### 2.2 ARR638 (RPG, main program)

A fixed-format display program. It:

- accepts two entry parameters: the starting letter number and the protection flag;
- obtains the system date from DATE10 (dd/mm/yyyy display) -- the original in-place
  date initialisation was superseded by this call (change-marked in the source);
- runs the SETUP subroutine: sets the screen size, reads the single menu control record
  once (screen titles / command-line text), and clears the inquiry-mode and
  setup indicators;
- when the protection flag is 'Y' (inquiry mode) locks the subfile for read-only,
  bypasses the command screen and goes straight to loading the letter (source comment:
  "If protect = 'Y' then this program is used as an inquiry");
- runs the command screen loop (SCRN4): Cmd 01 end; Cmd 03 search letter numbers
  (ARR639 loop); Help key (HELPCL, source name 'ARR368'); Cmd 09 assign next letter
  number (ARR640) with a verification lookup marked "NOT USED YET"; blank letter number
  returns to the command screen; a found-or-not letter lookup ("Letter Number is not
  valid." when missing); Cmd 05 print (ARR641) with the "Your letter has been printed."
  confirmation;
- runs the FILIN subroutine to build the subfile from all text lines of the letter in
  sequence order, flagging an invalid delinquency level at load time;
- runs the letter text screen loop (SCRN1/SCRN2/SCRN3): Cmd 01 back; Cmd 24 delete all
  lines of the letter; delinquency level validation before accept; Cmd 07 (Accept)
  triggering the FILOUT write-back in entry mode only;
- runs the FILOUT subroutine to write every on-screen line back to the letter text file
  (update existing lines, add new lines, save the on-screen delinquency level).

Subroutines: SETUP (initialisation), FILIN (load letter lines into the subfile), FILOUT
(write subfile back to the letter text file).

### 2.3 ARR638FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN4 | Command screen: title, date/time, editable letter number, error line, key hints (Cmd 01, Cmd 03, Cmd 05, Cmd 09), Help key |
| SCRN2 | Subfile (SFLSIZ 15 / SFLPAG 14): hidden line sequence + 65-character text line; locked/underlined attributes in inquiry mode |
| SCRN1 | Subfile control (overlay): title, date/time, read-only letter number, editable delinquency level, subfile position, roll-up |
| SCRN3 | Base screen behind the subfile: error line (red), command-line text from menu control, key hints (Cmd 01, Cmd 07 -- hidden in inquiry mode, Roll Keys, Cmd 24 in red) |

## 3. Functional Specification

### 3.1 Command Screen (SCRN4)

The command screen (green-screen title: 'ARR638' / 'Credit & Collections Letter Text -
Entry') shows the system date (dd/mm/yyyy) and time, the screen titles from the menu
control record, the letter number field, an error line and the key hints:
"Cmd 01 = Return", "Cmd 03 = Search Letter Numbers", "Cmd 09 to assign next letter
number", "Cmd 05 = Print Letter".

Sequence per screen entry:

1. Cmd 01 (Return): end the module; nothing is written.
2. Cmd 03 (Search Letter Numbers): calls the search program ARR639 with the letter
   number; ARR639 returns a letter number into the field; the loop repeats until the
   user leaves Cmd 03, then continues with the selection steps below.
3. Help key: sets the help source name to 'ARR368' and calls the help viewer HELPCL
   (source name 'ARR368', not 'ARR638'), then returns to the command screen.
4. Cmd 09 (Assign Next Letter Number): calls ARR640 with the letter number field;
   ARR640 fills in the next number; the program then looks the number up in the letter
   text file and, if the lookup fails, returns to the command screen (the source marks
   this branch "NOT USED YET").
5. Cmd 05 (Print Letter): calls ARR641 with the current letter number; shows the
   confirmation "Your letter has been printed." on the error line; returns to the
   command screen.
6. Blank letter number: returns to the command screen silently (no error).
7. Letter lookup: the (non-blank) letter number must be found in the letter text file;
   otherwise "Letter Number is not valid." is shown and the user stays on the command
   screen.
8. On a found letter: the letter number is carried into the working letter number and
   the FILIN subroutine builds the subfile; the letter text screen opens.

### 3.2 Letter Load and Subfile Build (subroutine FILIN)

- The subfile counters are reset (line count, saved line count, holder count) and the
  subfile start position is zeroed; an empty subfile is displayed once, then normal
  subfile display is resumed.
- Delinquency level check on the loaded letter: if the letter's delinquency level is
  not one of the 24 allowed values (0, 30, 45, 60, 75, 90, 105, 120, 135, 150, 165,
  180, 195, 210, 225, 240, 265, 270, 285, 300, 315, 330, 345, 360), the error
  "Delinquency Level is not valid." is set and the subfile is forced to refresh on the
  next display.
- The letter text file is positioned on the letter number and read in sequence: each
  line's text is copied to the subfile row (with its hidden sequence number) and the row
  is written to the subfile; this continues until no more lines exist for the letter.
- The subfile start position is set to the first row and the line count is saved for
  the write-back loop.

### 3.3 Letter Text Screen (SCRN1 / SCRN2 / SCRN3)

The screen shows the title block, date/time, the read-only letter number, the editable
delinquency level field (labelled "Delinquency Level:"), the subfile of message text
lines (14 per page, roll keys to page), the error line and the key hints:
"Cmd 01 = Return", "Cmd 07 = Accept" (hidden in inquiry mode), "Roll Keys to Page" and
"Cmd 24 = Delete" (red).

- Cmd 01 (Return): back to the command screen; nothing is written.
- Cmd 24 (Delete): the letter text file is positioned on the letter number and every
  line belonging to the letter is deleted in sequence (the whole letter is removed);
  the command screen reappears. There is no confirmation prompt.
- Delinquency level validation (before accept): the on-screen delinquency level must be
  one of the 24 allowed values; otherwise "Delinquency Level is not valid." is shown
  and the subfile is forced to refresh (the user stays on the screen).
- Cmd 07 (Accept): when no other command key is pending, the FILOUT write-back runs --
  in entry mode only (inquiry mode skips it) -- and then the command screen reappears.

### 3.4 Accept Write-Back (subroutine FILOUT)

For every on-screen subfile row (1 to the line count built by FILIN):

- the row is read from the subfile by row number;
- the letter text file is looked up by letter number + line sequence:
  - if found: the line's text is replaced by the on-screen text, the on-screen
    delinquency level is saved onto the record, and the record is updated;
  - if not found: a new record is added with the letter number, the line sequence, the
    on-screen delinquency level and the on-screen text.

The accepted screen content therefore becomes the complete standard text of the letter.

### 3.5 Inquiry Mode (protection flag 'Y')

- The command screen is bypassed; the program goes straight to loading the letter and
  showing the letter text screen.
- The subfile rows display the locked/underline attributes and the "Cmd 07 = Accept"
  hint is suppressed.
- Cmd 07 (Accept) does not trigger the write-back; the letter text file is never
  modified from this entry.
- Cmd 01 from the letter text screen still returns to the command screen, from which
  Cmd 01 ends the module.

## 4. Logical Application Structure

```
Menu S622
  +-- ARR638CL (controller, parameter pass-through, no auth)
      +-- ARR638 ............ main program
          +-- DATE10 ........ system date (dd/mm/yyyy)
          +-- ARR639 ........ letter number search (Cmd 03)
          +-- ARR640 ........ assign next letter number (Cmd 09)
          +-- ARR641 ........ print letter (Cmd 05)
          +-- HELPCL ........ on-screen help (Help key, source name ARR368)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which passes the starting letter number and the
protection flag straight to the program. In entry mode the user sees the command
screen: they can type a letter number, search letter numbers (Cmd 03, ARR639), assign
the next number (Cmd 09, ARR640) or print the current letter (Cmd 05, ARR641). A blank
number returns to the command screen silently; a number not present in the letter text
file produces "Letter Number is not valid."; a found letter loads its text lines into
the subfile, flagging an invalid delinquency level at load time. On the letter text
screen the user edits the text lines and/or the delinquency level; an invalid
delinquency level blocks acceptance with "Delinquency Level is not valid."; Cmd 24
deletes every line of the letter without confirmation; Cmd 07 writes all on-screen lines
back to the letter text file (update or add) and saves the on-screen delinquency level,
then returns to the command screen for the next letter. In inquiry mode the user starts
directly on the locked letter text screen and no write-back ever happens.

### 5.2 Process Flow Diagram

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

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Protection flag = 'Y' (inquiry mode) | entry parameter (controller default 'N') | entry mode: command screen first, write-back enabled |
| D2 | Cmd 01 pressed on command screen | command key | continue selection |
| D3 | Cmd 03 pressed on command screen | command key + ARR639 | continue selection |
| D4 | Cmd 09 pressed, then assigned number found in letter file | command key + ARR640 + letter text file lookup | back to command screen ("NOT USED YET" branch) |
| D5 | Cmd 05 pressed on command screen | command key + ARR641 | continue selection |
| D6 | Letter number is not blank | letter number field | return to command screen silently |
| D7 | Letter number exists in letter text file | letter text file lookup | "Letter Number is not valid." |
| D8 | Loaded letter's delinquency level is in the 24-value allowed set | loaded letter record | "Delinquency Level is not valid." (subfile refresh) |
| D9 | Cmd 01 pressed on letter text screen | command key | continue |
| D10 | Cmd 24 pressed on letter text screen | command key | continue |
| D11 | On-screen delinquency level is in the 24-value allowed set | on-screen field | "Delinquency Level is not valid." (accept blocked, subfile refresh) |
| D12 | Cmd 07 (Accept) pressed on letter text screen | command key (fall-through check) | redisplay letter text screen |
| D13 | Not in inquiry mode | protection flag indicator | skip write-back, return to command screen |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Controller (parameter pass-through) |
| Controller | CALL ARR638 with flag 'N' | Command screen |
| Controller | CALL ARR638 with flag 'Y' | Letter text screen (inquiry, lines locked) |
| Command screen | Cmd 01 Return | Ended (nothing written) |
| Command screen | Cmd 03 | Letter search (ARR639) - back to Command screen |
| Command screen | Cmd 09 | Next-number assignment (ARR640) - back to Command screen |
| Command screen | Cmd 05 | Print (ARR641) + confirmation - back to Command screen |
| Command screen | blank letter number | Command screen |
| Command screen | letter not found | Command screen (error shown) |
| Command screen | letter found | Letter text screen (subfile built) |
| Letter text screen | invalid delinquency level | Letter text screen (error shown, subfile refresh) |
| Letter text screen | Cmd 01 Return | Command screen (nothing written) |
| Letter text screen | Cmd 24 Delete | Letter deleted - Command screen |
| Letter text screen | Cmd 07 Accept (entry mode) | Write-back done - Command screen |
| Letter text screen | Cmd 07 Accept (inquiry mode) | Command screen (no write) |
| Any | program end | Ended |

## 8. Business Rules

(Embedded in full from `ARR638-Business-Rules-Wiki.md`.)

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
Source: ARR638.RPG line 166 (accept triggers the write-back only when not locked) and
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

## 9. User Stories

(Embedded in full from `ARR638-User-Stories.md`.)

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

### US-002 | Use the module in read-only inquiry mode
As a **credit and collections administration user**, I want to open the module in
inquiry mode, so that I can look at a standard message without any risk of changing it.
Acceptance criteria:
- When the menu passes the protection flag 'Y', the module starts directly on the
  letter text screen (the command screen is bypassed).
- The text lines are displayed locked; the "Cmd 07 = Accept" key hint is not shown.
- No write-back to the letter text file happens, even if Cmd 07 is pressed.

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
- The search program's own behaviour is "Unable to determine from source code."
  (ARR639 not staged).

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

### US-006 | Edit the standard message text lines
As a **credit and collections administration user**, I want to edit the standard text
lines on screen, so that the wording of collections letters can be updated.
Acceptance criteria:
- Each text line is an editable field (65 characters) in entry mode.
- In inquiry mode the same lines are locked and cannot be edited.
- My edits are not saved until I press Cmd 07 (Accept).
- Note: the display file also carries a CHECK(LC) attribute on the text field whose
  exact effect on input is "Unable to determine from source code."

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

### US-009 | Print the letter
As a **credit and collections administration user**, I want to print the current letter
from the command screen, so that I have a hard copy of the standard message.
Acceptance criteria:
- Cmd 05 on the command screen calls the print program (ARR641) with the current letter
  number.
- After printing, the confirmation "Your letter has been printed." is shown.
- What the printed layout contains is "Unable to determine from source code." (ARR641
  not staged).

### US-010 | Delete a letter completely
As a **credit and collections administration user**, I want to delete a letter that is
no longer needed, so that obsolete standard messages do not remain in the file.
Acceptance criteria:
- Cmd 24 on the letter text screen deletes every text line belonging to the current
  letter number.
- The deletion is immediate; the source contains no confirmation prompt.
- After deletion the command screen reappears; the deleted letter number will now fail
  the "Letter Number is not valid." check.

### US-011 | Get on-screen help
As a **credit and collections administration user**, I want to get help while on the
command screen, so that I understand the available commands.
Acceptance criteria:
- The Help key on the command screen opens the on-screen help viewer (HELPCL).
- Note: the help source name passed is 'ARR368' (not 'ARR638'), so the help content
  shown comes from whatever is registered under ARR368; the reason is "Unable to
  determine from source code."

### US-012 | Return at any point without saving
As a **credit and collections administration user**, I want to leave the module at any
point without saving, so that incomplete edits are not written to the file.
Acceptance criteria:
- Cmd 01 (Return) on the command screen ends the module; nothing is written.
- Cmd 01 (Return) on the letter text screen goes back to the command screen without
  writing anything.
- No data is written unless Cmd 07 (Accept) is pressed in entry mode.

## 9A. Embedded ERD (Business View)

(Full content of `ARR638-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Letter Text | ARCLTR | Letter number + line sequence | The standard message letters of the Credit & Collections area; read into the subfile, written back on accept, deleted by Cmd 24 |
| Delinquency Level | (fixed value set defined in the program source, not a physical file) | Level value | The 24 allowed ageing levels (0-360) a standard message letter can carry |
| Menu Control | MENUCTL | Control key | Single control record supplying the screen title and command-line text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    DELINQUENCY_LEVEL ||--o{ LETTER_TEXT : "levels the standard messages"
    MENU_CONTROL ||--o{ LETTER_TEXT : "titles the screens for"

    LETTER_TEXT {
        number LetterNumber
        number DelinquencyLevel
        number LineSequence
        string MessageText
    }
    DELINQUENCY_LEVEL {
        number Level
    }
    MENU_CONTROL {
        string ControlKey
        string TitleText
        string CommandLineText
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Letter Text (ARCLTR)

The physical file holds one record per standard message text line. The program opens it
for update; the key is the letter number plus the line sequence.

| Field | Type | Business meaning |
|---|---|---|
| Letter number | Numeric (5 digits, per the controller parameter) | The standard message letter being maintained (key part 1) |
| Line sequence | Numeric (2 digits on screen) | Position of the text line within the letter (key part 2); lines are loaded and written back in this order |
| Delinquency level | Numeric | The ageing level the standard message belongs to; validated against the fixed 24-value list; the value on screen is saved onto every line at acceptance |
| Message text | Char (65 characters on screen) | One line of the standard message wording |

#### 9A.3.2 Delinquency Level (fixed value set, no physical file)

The allowed values are hardcoded in the program source: 0, 30, 45, 60, 75, 90, 105,
120, 135, 150, 165, 180, 195, 210, 225, 240, 265, 270, 285, 300, 315, 330, 345, 360.
(24 values; 255 is not included -- the list jumps from 240 to 265.)

| Field | Type | Business meaning |
|---|---|---|
| Level | Numeric (days) | Days of delinquency a standard message letter represents; only the 24 fixed values are accepted |

#### 9A.3.3 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | The single control record (key) |
| Title text | Char | Screen title block shown on the command screen and letter text screen |
| Command-line text | Char | Command-line area text shown on the letter text screen |

### 9A.4 Relationship Descriptions

- **DELINQUENCY_LEVEL -- LETTER_TEXT:** every letter text record carries a delinquency
  level; the module accepts only the 24 fixed values. A delinquency level may have zero
  or more letter text records (several letters can share the same level).
- **MENU_CONTROL -- LETTER_TEXT:** the menu control record is not a business parent of
  the letters; it is shown here because it is the only other entity the module reads.
  It supplies the screen title and command-line text for the screens on which the
  letter text records are maintained.
- **LETTER_TEXT is self-aggregated by letter number:** all lines sharing a letter number
  form one standard message letter; acceptance rewrites the whole set, and Cmd 24
  deletes the whole set. There is no separate letter header entity in the staged source;
  the letter number plus delinquency level on the lines is the complete header data.

### 9A.5 Key Design Notes

- The module writes only to the Letter Text entity (ARCLTR): update/add on Cmd 07
  accept, delete-all on Cmd 24. Menu Control is read-only (read once at start-up).
- There is no letter header record: the letter is fully described by its lines (letter
  number + delinquency level repeated per line + text). A letter exists if and only if
  at least one line exists.
- The on-screen subfile (15 lines, 14 per page) is a derived, in-session view of the
  Letter Text entity, not a stored entity.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The Delinquency Level entity is a logical entity defined by the validation list in
  the program source; it has no physical file of its own.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Letter number must not be blank on the command screen | none (silently returns to the command screen) |
| V02 | Letter number must exist in the letter text file | "Letter Number is not valid." |
| V03 | Delinquency level of the loaded letter must be one of the 24 allowed values | "Delinquency Level is not valid." (subfile refreshed) |
| V04 | Delinquency level must be one of the 24 allowed values before Cmd 07 | "Delinquency Level is not valid." (accept blocked, subfile refreshed) |

Allowed delinquency levels: 0, 30, 45, 60, 75, 90, 105, 120, 135, 150, 165, 180, 195,
210, 225, 240, 265, 270, 285, 300, 315, 330, 345, 360.

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Standard message letter | Letter text file (ARCLTR) | Letter number + delinquency level + its text lines |
| Message text line | Letter text file (ARCLTR) | One 65-character line of the standard wording, in sequence order |
| Delinquency level | Fixed 24-value list in source | Allowed ageing levels (0-360 days, 255 excluded) |
| Menu control record | MENUCTL | Screen titles and command-line text |
| On-screen subfile | in session | Derived view of the letter's lines, edited and written back on accept |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| ARR638FM | Display | read/write | SCRN4 command screen, SCRN1/SCRN2 subfile, SCRN3 error/control base screen |
| MENUCTL | Disk | read (open, chain once, close) | Screen title and command-line text (read once at start-up) |
| ARCLTR | Disk | update | Letter text lines: read into subfile (position + sequential read), written back on Cmd 07 (update/add), deleted on Cmd 24 |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** starting letter number and protection flag from the menu via the
   controller; letter number typed/searched/assigned on the command screen; text lines
   and delinquency level entered on the letter text screen.
2. **Derivation:** system date via DATE10 (dd/mm/yyyy); screen titles and command-line
   text via the menu control record (read once).
3. **Validation:** letter number existence; delinquency level against the fixed
   24-value list (on load and before accept).
4. **Read:** all text lines of the letter from ARCLTR in sequence order into the
   in-session subfile.
5. **Output:** on Cmd 07 (entry mode) the subfile lines are written back to ARCLTR
   (update existing, add new, delinquency level saved); Cmd 24 deletes all lines of the
   letter; Cmd 05 hands the letter number to ARR641 for printing (print layout:
   "Unable to determine from source code.").

## 14. User Interface Analysis

### 14.1 SCRN4 -- Command screen (green-screen title: 'ARR638' / 'Credit & Collections Letter Text - Entry')

| Field (business) | Behaviour |
|---|---|
| Date / Time banner | System date (dd/mm/yyyy) and time (display only) |
| Screen title | From the menu control record (display only) |
| Letter number | Editable (5 digits); Cmd 03 search; Cmd 09 assign next; Cmd 05 print; blank returns silently |
| Error line | Validation and confirmation messages (red) |
| Command hints | "Cmd 01 = Return", "Cmd 03 = Search Letter Numbers", "Cmd 09 to assign next letter number" (pink), "Cmd 05 = Print Letter" |
| Keys | Cmd 01 Return, Cmd 03 Search Letter Numbers, Cmd 05 Print Letter, Cmd 09 (next number), Help key |

### 14.2 SCRN1/SCRN2 -- Letter text screen (subfile, 15 lines, 14 per page)

| Field (business) | Behaviour |
|---|---|
| Title / date / time banner | Display |
| Letter number | Display only (read-only, highlighted colour) |
| Delinquency level | Editable; validated against the 24 allowed values (labelled "Delinquency Level:") |
| Letter text lines (subfile) | 65-character editable lines with a hidden line-sequence number; locked and underlined in inquiry mode; roll keys to page; 14 lines per page |

### 14.3 SCRN3 -- Base screen behind the subfile

| Field (business) | Behaviour |
|---|---|
| Error line | Validation messages (red) |
| Command-line text | From the menu control record (display only) |
| Key hints | "Cmd 01 = Return", "Cmd 07 = Accept" (hidden in inquiry mode), "Roll Keys to Page", "Cmd 24 = Delete" (red) |

## 15. Reports

No printer file is used by the staged program; the module produces no printed report of
its own. The display file carries the PRINT keyword, but no print format is defined in
the staged source and no print routine is invoked by ARR638. Letter printing is
delegated to program ARR641 (Cmd 05), whose layout is "Unable to determine from source
code." (not staged).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | ARR638 | ARR638CL | Main program (starting letter number + protection flag) | Available (staged) |
| 2 | DATE10 | ARR638 | System date for dd/mm/yyyy display | Available (CTLSRC) |
| 3 | ARR639 | ARR638 | Letter number search (Cmd 03) | Not found |
| 4 | ARR640 | ARR638 | Assign next letter number (Cmd 09) | Not found |
| 5 | ARR641 | ARR638 | Print the letter (Cmd 05) | Not found |
| 6 | HELPCL | ARR638 | On-screen help viewer (Help key; source name 'ARR368') | Not found |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| ARR638FM | SCRN4 (command screen), SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 (base) | ARR638 |

## 17. Error Handling

- All validation failures raise a numbered message (1-3, listed in section 10 of the
  wiki) on the error line and return the user to the current screen; no data is lost on
  re-entry and nothing is written on failure.
- The not-found branch after next-letter-number assignment (Cmd 09) is marked "NOT USED
  YET" in the source; its handling (return to command screen) is a guard, not a full
  error path.
- The letter text file declares file-error indicators 1, 3 and 60; the program handles
  lookup misses explicitly on the error line, while genuine file errors surface through
  the declared indicators at the message location (row 24).
- There is no error handling around the companion program calls (ARR639, ARR640,
  ARR641, HELPCL); their failure modes are "Unable to determine from source code."
  (programs not staged).
- Cmd 24 (delete) performs no pre-check beyond the letter already being loaded; the
  deletion is unconditional.

## 18. Security

- Entry gate: none in the staged entry path. The controller (ARR638CL) performs no
  SGM580, GETUSR or user-profile check; it is a pure parameter pass-through. Access is
  enforced by the calling menu and by IBM i object authority on the programs and the
  letter text file. This differs from the majority of CLP-wrapped modules in this
  system, which gate on SGM580.
- Read-only guard: the protection flag (menu-supplied, default 'N') switches the module
  into inquiry mode, where the lines are locked and no write-back runs.
- Destructive action: Cmd 24 deletes the whole letter with no confirmation prompt; only
  the mode flag and object authority guard against it.
- No change audit: the source writes no change user or change date onto the letter text
  records.
- Help content is served under source name 'ARR368' (see BR-011).

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S622 Create Standard Messages] --> L2[Level 2: ARR638CL controller]
    L2 --> L3[Level 3: ARR638 main program]
    L3 --> L4a[DATE10 system date]
    L3 --> L4b[ARR639 letter number search, Cmd 03]
    L3 --> L4c[ARR640 assign next letter number, Cmd 09]
    L3 --> L4d[ARR641 print letter, Cmd 05]
    L3 --> L4e[HELPCL on-screen help, Help key, source name ARR368]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S622 | 1 |
| 2 | ARR638CL | 1 |
| 3 | ARR638 | 1 |
| 4 | DATE10, ARR639, ARR640, ARR641, HELPCL | 5 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S622 Create Standard Messages] --> CLP[ARR638CL controller, no auth]
    CLP --> P[ARR638 main program]
    P --> B1[DATE10 system date]
    P --> B2[ARR639 letter search]
    P --> B3[ARR640 next letter number]
    P --> B4[ARR641 print letter]
    P --> B5[HELPCL on-screen help]
    P --> F1[ARR638FM display file]
    P --> F2[MENUCTL menu control file, read-only]
    P --> F3[ARCLTR letter text file, read and update]
```

## 21. Logical Architecture

- **Presentation:** 5250 display screens -- one command screen (SCRN4) and one letter
  text screen (SCRN1/SCRN2 subfile over the SCRN3 base screen).
- **Business logic:** a single fixed-format RPG program (ARR638, 289 lines) with three
  subroutines (SETUP, FILIN, FILOUT) implementing the screen loops, validation,
  subfile build and write-back.
- **Control/orchestration:** an OPM CL controller (ARR638CL) that is a pure parameter
  pass-through (letter number, protection flag); it owns no session resources.
- **Data:** one updated data file (ARCLTR, letter text) plus one read-only control file
  (MENUCTL); no work files or batch files.
- **External:** letter search, next-number assignment, printing and help are delegated
  to four companion programs (ARR639, ARR640, ARR641, HELPCL), none staged.

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- 289-line fixed-format program with a long single main loop (GOTO/TAG based: SCR4,
  HERE, START, CHKCOD, READER, ENDSFL, END, ENDOUT tags) plus 3 subroutines (SETUP,
  FILIN, FILOUT).
- The delinquency level validation is a 24-way chained inequality (IFNE/ANDNE chain)
  duplicated twice (load time and pre-accept) -- near-duplicate blocks.
- The controller is trivial (25 lines): two variable declarations and one CALL.

### 23.2 Notable Patterns

- Command-key conditions use the codebase's K+letter convention (KA = Cmd 01, KC =
  Cmd 03, KE = Cmd 05, KG/Cmd 07 via the NKG fall-through, KI = Cmd 09, KY = Cmd 24);
  acceptance is a fall-through (when Cmd 07 is pressed the write-back runs, otherwise
  the screen is redisplayed) rather than an explicit Cmd 07 branch.
- Indicator 18 is the inquiry/protected-mode flag: set when the protection flag is
  'Y', cleared at setup; it gates the subfile lock attributes, the "Cmd 07 = Accept"
  hint, and the write-back (N18 EXSR FILOUT).
- Indicator 20 forces a subfile refresh after a delinquency level error (SFLNXTCHG),
  and is cleared before each letter text screen display.
- Indicator 51 (zero-ignoring comparison flag) is cleared before the ARR640/ARR641
  calls and before the letter lookup and restored afterwards; its effect is that
  zero/blank letter numbers do not match a record in the lookup paths. The `N51`
  self-setting line inside FILIN is an opaque flag-management detail.
- Indicator 21 is cleared at setup; no other use is visible in the staged source
  (likely a leftover).
- Message texts are retrieved by index from the program error block (ERR,1 = "Letter
  Number is not valid.", ERR,2 = "Delinquency Level is not valid.", ERR,3 = "Your
  letter has been printed."); the file declares error indicators 1, 3 and 60.
- The help call passes source name 'ARR368' (copy from a sibling program, presumed).

### 23.3 Missing Documentation

- ARR639, ARR640, ARR641, HELPCL: not staged -- interfaces documented from call sites
  and on-screen hints only.
- ARCLTR physical file definition (DDS): not staged -- field names/types documented
  from program and display file usage only.
- The staged RPG listing contains no D-spec section; working fields (line counters,
  saved line counter, help source, message text/sequence work fields) are externally
  described or defined outside the staged area -- exact definitions "Unable to
  determine from source code."
- Business intent of the 255 gap in the delinquency level list and of the "NOT USED
  YET" branch after ARR640 is not documented in source.

### 23.4 Commented-out / removed code

| Lines | Change marker | What was removed / noted |
|---|---|---|
| ARR638.RPG 32 | 'ces--' change-tracking prefix | `Z-ADD0 SYSDAT` -- original in-place date initialisation, superseded by the DATE10 call (line 33) per the 10/10/1998 dd/mm/yyyy change |
| ARR638.RPG 34 | 'ces--' change-tracking prefix | `PARM 0 SYSDAT` -- original date parameter line, superseded by the DATE10 call |
| ARR638.RPG 73 | tail note "NOT USED YET" | Not-found branch after next-letter-number assignment marked as not yet used |
| ARR638.RPG 10-18 | (staging artifact) | Header comment lines with a corrupted spec character at column 6; comment content only, no code effect |
| ARR638FM 1-3 | %%TS / %%EC | Change-tracking stamps: 24/02/1991 Robinson (REL-R02M00) and 11/03/1999 ChuaES (REL-V3R2M0) |
| ARR638FM 90 | (embedded stamp) | Legacy stamp 13:24:04 QPGMR REL-R08M00 5714-UT1 inside the SCRN4 definition |
| (verified) | -- | No column-7 hyphen commented-out C statements exist in the staged RPG (line-by-line column check); the only superseded statements are the two 'ces--' change-marked lines above |

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| ARR638FM | Display file (staged) | Available |
| ARCLTR | Letter text file (read and update) | Available (SCSRC family, data file; DDS not staged) |
| MENUCTL | Menu control (read-only) | Available (CTLSRC) |

(Physical file definitions are not staged in this folder; availability marks reflect
the program family and staged staging. File layouts documented only where fields are
referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| ARR638CL | Available (staged) |
| ARR638 | Available (staged) |
| DATE10 | Available (CTLSRC) |
| ARR639 | Not found |
| ARR640 | Not found |
| ARR641 | Not found |
| HELPCL | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| ARR638FM | Available (staged) |

### A.4 Printer Files

None used by the staged program (printing delegated to ARR641, not staged).

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 4 external program calls beyond the main program: 1 Available (DATE10, CTLSRC) and
  3 Not found (ARR639, ARR640, ARR641), plus HELPCL Not found (help viewer).
- 1 display file staged; 0 printer files.
- 1 updated data file (ARCLTR, DDS not staged); 1 read-only control file (MENUCTL).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| ARR638CL.CLP | 25 | 01_SOURCE_FILE/ARR638CL_Create_Standard_Messages/ARR638CL.CLP |
| ARR638.RPG | 289 | 01_SOURCE_FILE/ARR638CL_Create_Standard_Messages/ARR638.RPG |
| ARR638FM.DSPF | 134 | 01_SOURCE_FILE/ARR638CL_Create_Standard_Messages/ARR638FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 ARR638CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| ARR638 | Main program (2 parameters: starting letter number, protection flag default 'N') | This module folder |

### D.2 ARR638 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date (dd/mm/yyyy display) | CTLSRC (confirmed available) |
| ARR639 | Letter number search (Cmd 03) | Not found |
| ARR640 | Assign next letter number (Cmd 09) | Not found |
| ARR641 | Print the letter (Cmd 05) | Not found |
| HELPCL | On-screen help viewer (Help key; source name 'ARR368') | Not found |
