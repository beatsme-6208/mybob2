# Re-print School Credit Note
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S637 | Primary Program: SPM877 | Controller: SPM877CL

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

**Re-print School Credit Note** (menu S637) allows a school administration user to find
a previously created school credit note, review its header and the original debit note
line detail it reverses, view any comment on the note, and confirm a re-print of the
note. A school credit note reverses amounts previously charged on school debit notes.

The controller (SPM877CL) gates the signed-in user through the standard school-user
authorisation check (SGM580, group 'SCH', minimum level 1; the program name passed is
'SPM865' as coded) and then runs the main display program (SPM877). The main program
validates the selected note (must exist; user must be authorised for the note's school
via SGM527), builds the header and line-detail display, and -- only when the note
status is 'C' -- confirms the re-print: it increments the note's re-print count, stamps
the note with the update date, time and user, saves the header, and calls the credit
note print program (SPM870CL). The success message "Credit Note printed." is shown and
the screen refreshes with the incremented count.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM877CL.CLP | 27 | Controller: authorisation gate, call to main program |
| SPM877.RPG | 289 | Main program: search, validation, detail display, re-print confirmation |
| SPM877FM.DSPF | 119 | Display file: SCRN1 (control/header), SCRN2 (line subfile), SCRN3 (command hints) |

### 1.2 Scope

In scope: the controller call chain, the entry screen and all of its validations, the
line-detail build, the re-print status gate, the re-print stamp and the hand-off to the
print program.
Out of scope / not traceable: the internal behaviour of SPM870CL (credit note print),
SPM874 (comment display) and SPM872 (Credit Note Enquiry, staged under S634 but its
internal selection behaviour not re-documented here) -- "Unable to determine from
source code." where stated.

## 2. Program Overview

### 2.1 SPM877CL (CLP, controller)

1. Declares variables: minimum level 1, internal user number (0), store number, special
   level, user profile (10), program name 'SPM865' (as coded), user level, cancel code
   (2).
2. Retrieves the signed-in user profile (RTVUSRPRF).
3. Calls SGM580 with nine parameters: group 'SCH', the user profile, minimum level 1,
   the internal user number, the user level (returned), the program name 'SPM865', the
   cancel code (returned), the store number (returned) and the special level
   (returned).
4. If the returned cancel code is not 'OK', jumps to END and ends without running the
   module.
5. Calls program SPM877 (no parameters) and ends.

No work-file or member setup is performed by this controller.

### 2.2 SPM877 (RPG, main program)

A fixed-format OPM display program. It:

- loads the menu user preference for the signed-in user (deriving the internal user
  number) and chains the menu control record 1 (displayed on screen);
- obtains the system date with century (DAT508) and converts it to the internal date
  format (DAT507, DMY to YMD);
- runs the entry screen loop (SCRN1) with all input validation (sections 3, 6, 10);
- on a valid note, refreshes the header and builds the line-detail subfile (subroutine
  NEWOPT / LDSFLE);
- on Cmd 08 with status 'C', re-chains the header, increments the re-print count,
  stamps update date/time and user, updates the header, calls SPM870CL with the credit
  note number, shows the printed message, and refreshes the screen.

Subroutines: NEWOPT (refresh header data and rebuild the line list), LDSFLE (build the
line-detail subfile), INIT (initialise header fields), INITS2 (initialise line fields).

### 2.3 SPM877FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Subfile control: title, date/time banner, credit note number (input), status, customer number/name, store number/name, re-print count, credit note total; keys Cmd 01 (Return), Cmd 02 (Search, sets change indicator), Cmd 03 (Comment), Cmd 08 (Confirm Re-print) |
| SCRN2 | Subfile (SFLSIZ 6 / SFLPAG 5, KEEP, OVERLAY): line sequence, student number, student name, invoice number, debit note number, item year-month, item amount, credit amount; second line: class number and course unit name |
| SCRN3 | Command hint block (Return / Search / Comment / Toggle / Confirm Re-print / Roll) and the red error line (message location 24) |

## 3. Functional Specification

### 3.1 Entry Screen (SCRN1)

The screen (green-screen title: 'Re-print School Credit Note') shows the system
date and time banner, the menu control number, an input field for the credit note
number, display fields for note status, customer number and name, store number and
name, re-print count and credit note total amount, the line-detail subfile, and the
command hints at the bottom.

Sequence per screen entry:

1. Cmd 01 (Return): end the module.
2. Cmd 02 (Search Credit Note#): open the Credit Note Enquiry (SPM872) in selection
   mode (flag 'M') with the current number. If the enquiry returns zero, stay on the
   entry screen with the previous number. Otherwise load the returned number and
   refresh the header and line list.
3. Cmd 03 (Comment): open program SPM874 with the current credit note number to view
   the note comment, then return to the entry screen.
4. Credit note number validation: if the number is zero, show "Credit Note # must be
   entered." and re-enter.
5. Credit note existence: the number must resolve to a credit note header record,
   otherwise "Credit Note # is not valid." is shown and the detail is cleared.
6. Cross-school authority: the user's authority for the note's school is checked
   (SGM527 with the internal user number and the note's school code). If the result is
   not 'Y', "You are not authorised to view this credit note." is shown.
7. On a valid, authorised note: the header and line list are (re)built (section 3.2)
   and the screen is displayed.
8. Cmd 08 (Confirm Re-print): the note status must be 'C', otherwise "Credit Note's
   status is not 'C', not allow to reprint." and nothing is printed. If 'C', the
   re-print is confirmed (section 3.3).

### 3.2 Header and Line-Detail Build (subroutines NEWOPT / LDSFLE)

Header (NEWOPT): for the selected note the program copies the store code, re-print
count, customer number and status; resolves the store name (store master); and
resolves the customer name -- the business name when present, otherwise the name
formatted from surname, first and middle name (ARR004). The subfile is cleared and
rebuilt.

Line list (LDSFLE): for each line of the selected credit note, in sequence, the
program:

- looks up the original debit note line by debit note number and line sequence, and
  where found copies the invoice number, the student number, and the item amount
  (line amount plus GST);
- resolves the student name from the student master (surname, first, middle via
  ARR004) and, where the student is not found, leaves the name blank;
- resolves the class's course unit name (class master then course unit) and leaves it
  blank where either lookup fails;
- looks up the invoice detail by invoice number and sequence for the item year-month;
- copies the credit line sequence, debit note number and credit amount (with GST);
- adds the line credit amount (with GST) to the running total.

Rows are written to the subfile; the total is displayed as the Credit Note Total Amt.

### 3.3 Re-print Confirmation (Cmd 08)

For a status-'C' note:

1. The header is re-chained (to pick up the latest record).
2. The re-print count is increased by 1.
3. The note is stamped with the system date, the system time and the internal user
   number.
4. The header record is updated.
5. Program SPM870CL is called with the credit note number to print the note.
6. The message "Credit Note printed." is displayed, the change indicator is set, and
   control returns to the start of the screen loop, which rebuilds the header and line
   list (so the incremented re-print count is shown).

The behaviour inside SPM870CL (printer, form, what is printed) is "Unable to determine
from source code." (not staged).

## 4. Logical Application Structure

```
Menu S637
  +-- SPM877CL (controller)
      +-- SGM580 ............ school user authority gate (PRGNM 'SPM865')
      +-- SPM877 ............ main program
            +-- DAT508 .............. system date with century
            +-- DAT507 .............. date format conversion (DMY to YMD)
            +-- SPM872 .............. Credit Note Enquiry (Cmd 02 search, flag 'M')
            +-- SPM874 .............. note comment display (Cmd 03)
            +-- SGM527 .............. cross-school authority check
            +-- ARR004 .............. name formatting (customer, student)
            +-- SPM870CL ............ credit note print (Cmd 08, status 'C')
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school authority check
and then runs the main program with no further setup. The main program loads the menu
user preference and menu control, obtains the system date, and displays the entry
screen. The user enters a credit note number or searches for one (Cmd 02 via SPM872);
the system validates the number (present, exists) and re-checks the user's authority
for the note's school (SGM527). Once valid, the header and the line-detail subfile are
built: the header shows the customer, store, status, re-print count and total, and the
line list shows, for each credit note line, the original debit note line (student,
class/course unit, invoice, debit note, item year-month, item amount with GST, credit
amount with GST). The user may view the note comment (Cmd 03) and toggle the line list
(Cmd 06). On Cmd 08, if the status is not 'C' the re-print is blocked with an error;
if the status is 'C', the re-print count is incremented, the note is stamped with the
date, time and user, the header is saved, SPM870CL is called to print, the success
message is shown, and the screen refreshes. Cmd 01 ends the module with no effect
unless a re-print was confirmed.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S637 Re-print School Credit Note] --> B[Controller SPM877CL]
    B --> C[SGM580 school user auth, level 1, program SPM865 as coded]
    C --> D{Auth OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[Run SPM877, load menu user pref and menu control, get system date]
    E --> F[Screen 1: enter or search credit note number]
    F --> G{Cmd 01 Return}
    G -- yes --> K[End module, no change unless re-print confirmed]
    G -- no --> H{Cmd 02 Search}
    H -- yes --> I[Open Credit Note Enquiry SPM872, flag M]
    I --> J{A note returned}
    J -- no --> F
    J -- yes --> V
    H -- no --> L{Credit note number present}
    L -- no --> E1[Error 01: must be entered] --> F
    L -- yes --> M{Note exists}
    M -- no --> E2[Error 02: not valid] --> F
    M -- yes --> N{Authorised for note school, SGM527}
    N -- no --> E3[Error 03: not authorised] --> F
    N -- yes --> V[Build header and line-detail subfile]
    V --> W[Screen shows header, total and line list]
    W --> X{Cmd 03 Comment}
    X -- yes --> Y[View comment SPM874] --> W
    X -- no --> P{Cmd 08 Confirm Re-print}
    P -- no --> F
    P -- yes --> Q{Note status is C}
    Q -- no --> E4[Error 04: status not C, no reprint] --> F
    Q -- yes --> R[Increment re-print count, stamp date time user, save header]
    R --> S[Call SPM870CL to print the note]
    S --> T[Show Credit Note printed, refresh screen]
    T --> F
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Auth check returns 'OK' | SGM580 cancel code | controller ends (module not run) |
| D2 | Cmd 01 Return pressed | command key | exit module |
| D3 | Cmd 02 search returns a non-zero note | SPM872 result | stay on entry screen with previous number |
| D4 | Credit note number present (non-zero) | user/search input | error 01, re-enter |
| D5 | Credit note exists | credit note header lookup | error 02, detail cleared |
| D6 | User authorised for the note's school | SGM527 result 'Y' | error 03, re-enter |
| D7 | Note status is 'C' (on Cmd 08) | note status field | error 04, nothing printed |
| D8 | Screen refresh indicator set (after Cmd 02 / after re-print) | change indicator | rebuild header and line list |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 not 'OK' | Ended (module not run) |
| Authorising | SGM580 'OK' | Entry screen |
| Entry screen | Cmd 01 Return | Ended (no change unless re-print confirmed) |
| Entry screen | any validation failure | Entry screen (error shown) |
| Entry screen | Cmd 02 returns a note | Entry screen (note loaded, detail built) |
| Entry screen | Cmd 03 | Comment view, back to Entry screen |
| Entry screen | Cmd 06 | Line list toggled off, back to Entry screen |
| Entry screen | Cmd 08 with status not 'C' | Entry screen (error 04) |
| Entry screen | Cmd 08 with status 'C' | Re-print confirmed, printed, Entry screen refreshed |

## 8. Business Rules

(Embedded in full from `SPM877-Business-Rules-Wiki.md`.)

### BR-001: School User Authentication Required (Program Name 'SPM865')
Before any module processing, the controller obtains the signed-in user profile and
calls the school user authority check (SGM580) with the following parameter list:
group 'SCH', the user profile, minimum level 1, internal user number (initialised to
zero), user level (returned), program name, cancel code (returned), store number
(returned) and special level (returned). The program name value is 'SPM865' (School
Debit Note Creation), not 'SPM877' -- this is as coded in the controller and the intent
is not documented in source. If the returned cancel code is not 'OK', the controller
ends immediately and no screen is shown.
Source: SPM877CL.CLP lines 4-19.

### BR-002: No Per-Session Workspace; Single-File Update
The controller performs no work-file or member setup: it calls the main program
directly after authorisation. The module's only write to any file is the re-print stamp
(re-print count, update date, update time, user) on the credit note header record when
a re-print is confirmed.
Source: SPM877CL.CLP lines 22-27; SPM877.RPG file description for SPMCNH (update access).

### BR-003: Credit Note Number Is Mandatory
If no credit note number has been entered or selected (the number is zero), the module
shows the error "Credit Note # must be entered." and returns to the entry screen.
Source: SPM877.RPG (credit note number = zero branch, error message 01).

### BR-004: The Credit Note Must Exist
The entered credit note number must resolve to a record in the school credit note
header file. If it cannot be found, the module shows "Credit Note # is not valid." and
clears the detail before returning to the entry screen.
Source: SPM877.RPG (credit note header lookup, error message 02).

### BR-005: Cross-School Authorisation Is Checked Against The Note's School
For every credit note selected, the user's authority for the school that owns the note
is checked (program SGM527) using the user's internal user number and the credit note's
school code. The check must return 'Y'. If it does not, the module shows "You are not
authorised to view this credit note." and the note cannot be viewed or re-printed.
The internal user number used is derived from the signed-in user's menu user
preference record; the coding of that derivation is irregular (both the found and
not-found branches end up with zero/default -- see Known Gaps), so in practice the
check may run with a zero user number.
Source: SPM877.RPG (menu user preference lookup and SGM527 call, error message 03).

### BR-006: Only Credit Notes In Status 'C' May Be Re-printed
When the user confirms the re-print, the credit note status must be 'C'. Any other
status produces the error "Credit Note's status is not 'C', not allow to reprint." and
nothing is printed. The business meaning of status 'C' is not defined in this module's
source (Unable to determine from source code -- status table not staged).
Source: SPM877.RPG (re-print confirmation branch, error message 04).

### BR-007: The Re-print Count Is Incremented And The Note Is Stamped Before Printing
On a confirmed re-print, before the print program is called, the system:
- increases the note's re-print count by 1;
- stamps the note with the current system date;
- stamps the note with the current system time;
- stamps the note with the internal user number that performed the re-print.
The header record is then saved.
Source: SPM877.RPG (re-print confirmation update block).

### BR-008: Printing Is Delegated To The Credit Note Print Program
After the header update, the module calls program SPM870CL with the credit note number
so the credit note is printed. The print program's own behaviour (printer, form layout,
what is printed) is "Unable to determine from source code." (SPM870CL is not staged).
When the print call returns, the message "Credit Note printed." is displayed, and the
screen is refreshed so the re-print count shown is the incremented value.
Source: SPM877.RPG (print call, error message 05).

### BR-009: Cmd 02 Opens The Credit Note Enquiry To Pick A Note
The Search Credit Note key (Cmd 02) opens program SPM872 (Credit Note Enquiry, menu
S634) in a selection mode identified by the mode flag 'M' (as coded; the flag's exact
meaning is "Unable to determine from source code."). The search starts with the current
credit note number passed in. If the enquiry returns zero (nothing selected), the user
is returned to the entry screen with the previous number. Otherwise the returned number
loads that note: the header and line detail are rebuilt and the screen is refreshed.
Source: SPM877.RPG (Cmd 02 block calling SPM872).

### BR-010: Cmd 03 Shows The Comment On The Credit Note
The Comment key (Cmd 03) opens program SPM874 with the current credit note number to
display any comment recorded on the note. SPM874 is not staged; its display behaviour
is "Unable to determine from source code." After viewing, control returns to the entry
screen.
Source: SPM877.RPG (Cmd 03 block calling SPM874).

### BR-011: The Line List Shows The Original Debit Note Line For Each Credit Note Line
For every line of the selected credit note, the program looks up the original debit
note line (keyed by the debit note number and sequence carried on the credit note
line) and displays: line sequence, student number, student name, class number, course
unit name, invoice number, debit note number, item year-month, item amount (line amount
plus GST) and credit amount (credit amount plus GST). If the original debit note line
cannot be found, the row is still written without the debit-side details; if the
student, class, course unit or invoice detail cannot be found, the corresponding
display values are left blank.
Source: SPM877.RPG (line list build subroutine).

### BR-012: The Credit Note Total Is The Sum Of The Line Credit Amounts
The "Credit Note Total Amt" shown on the screen is the running total of each line's
credit amount including GST (line credit amount plus the line GST amount).
Source: SPM877.RPG (total accumulation in the line list build subroutine).

### BR-013: The Customer Is Displayed By Number And Resolved Name
The header displays the credit note's customer number and the customer's name. The
name is the customer's business name when one is recorded; otherwise the name is built
from the customer's surname, first name and middle name (formatted by utility program
ARR004).
Source: SPM877.RPG (customer lookup and name build in the data refresh subroutine).

### BR-014: The Store Is Displayed By Number And Resolved Name
The header displays the credit note's store (school) code and the store name resolved
from the store master file.
Source: SPM877.RPG (store lookup in the data refresh subroutine).

### BR-015: Screen Data Is Rebuilt On Every New Selection
After a Cmd 02 search loads a note, and after every confirmed re-print, the header
values and the line list are rebuilt from the files, so the display always reflects the
current file contents (including the incremented re-print count after printing).
Source: SPM877.RPG (data refresh subroutine invoked after search and after re-print).

### BR-016: Cmd 06 Toggles The Line List
The Toggle key (Cmd 06) removes the line-detail rows from the display (display file
subfile drop). The rows are rebuilt the next time the note detail is refreshed (after a
Cmd 02 search or a confirmed re-print).
Source: SPM877FM.DSPF (subfile drop on Cmd 06); SPM877.RPG (refresh on Cmd 02 / re-print).

### BR-017: Returning Exits Without Any Change
Cmd 01 (Return) on the entry screen ends the module. No file is changed unless a
re-print was confirmed. There is no other data-changing action in the module.
Source: SPM877.RPG (Cmd 01 exit branch).

### BR-018: The Screen Shows The System Date And Menu Control Number
The screen banner shows the system date (obtained with the century-inclusive date
utility and converted to the internal date format) and the time. The menu control
number held in the menu control file is displayed in the top line of the screen.
Source: SPM877.RPG (date utilities DAT508/DAT507; menu control chain); SPM877FM.DSPF.

## 9. User Stories

(Embedded in full from `SPM877-User-Stories.md`.)

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can view and re-print school
credit notes.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I sign on and select the menu option, when the controller runs, it obtains my
  user profile and calls the school authority check (SGM580, group 'SCH', minimum
  level 1, program name 'SPM865' as coded).
- Then, if the check does not return 'OK', the controller ends immediately and no
  screen is shown.
- Then, on success, the module screen appears.
Business rules covered: BR-001.
Notes for Business Owners: the program name used in the check is 'SPM865' (School
Debit Note Creation), not 'SPM877'. Access to this module therefore follows the access
record for SPM865; confirm with the business owner whether this is intended.

### US-002 | Find a credit note by entering or searching its number
As a **school administration user**, I want to enter a credit note number or pick one
through the Credit Note Enquiry, so that I can reach the note I need to re-print
quickly.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given the entry screen, when I enter a credit note number and confirm, that note is
  loaded.
- Given the entry screen, when I press Cmd 02 (Search Credit Note#), the Credit Note
  Enquiry (SPM872) opens in a selection mode (mode flag 'M' as coded).
- Then, if the enquiry returns a credit note number, the note's header and line detail
  are loaded and shown.
- Then, if the enquiry returns nothing, I stay on the entry screen with my previous
  number.
Business rules covered: BR-009.
User interface: 'Re-print School Credit Note' entry screen (green-screen title:
'Re-print School Credit Note'), key entry mode, Credit Note# field; action key
Cmd 02 = Search Credit Note#.

### US-003 | Be told when a credit note is invalid or outside my authority
As a **school administration user**, I want a clear message when the note I entered
does not exist or is not in a school I may access, so that I never view or re-print a
note I should not touch.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given no credit note number is entered, when I confirm, the message "Credit Note #
  must be entered." is shown.
- Given a credit note number that does not exist, when I confirm, the message
  "Credit Note # is not valid." is shown.
- Given a valid credit note owned by a school I am not authorised for, when I confirm,
  the message "You are not authorised to view this credit note." is shown and the note
  is not displayed or printed.
Business rules covered: BR-003, BR-004, BR-005.

### US-004 | View the comment on the credit note
As a **school administration user**, I want to view any comment recorded on the
selected credit note, so that I can check the background before re-printing.
Priority: P1 | Confidence: Medium
Acceptance criteria:
- Given a loaded credit note, when I press Cmd 03 (Comment), program SPM874 opens with
  the note number and the comment is shown.
- Then, when I finish viewing, I return to the entry screen with the same note.
Business rules covered: BR-010.
Notes for Business Owners: SPM874 is not staged; the exact comment display is
"Unable to determine from source code."

### US-005 | See the credit note header details
As a **school administration user**, I want to see the customer, store, status,
re-print count and total of the selected credit note, so that I can confirm it is the
right note before re-printing.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given a valid note, when it is loaded, the screen shows: credit note number, status,
  customer number and customer name (business name, or the formatted personal name
  when no business name exists), store number and store name, re-print count and the
  credit note total amount.
- Then, the values always reflect the current file contents: the header is rebuilt
  after a search and after each confirmed re-print.
Business rules covered: BR-012, BR-013, BR-014, BR-015.
User interface: 'Re-print School Credit Note' entry screen (green-screen title:
'Re-print School Credit Note'), display-only header fields.

### US-006 | See the original debit note line detail and the total
As a **school administration user**, I want the line list showing what the credit note
reverses -- student, class, invoice, debit note, item year-month, item amount and
credit amount -- so that I can verify the note before another copy goes out.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given a loaded note, when the screen refreshes, each credit note line appears with:
  line sequence, student number and name, class number and course unit name, invoice
  number, debit note number, item year-month, item amount (with GST) and credit amount
  (with GST).
- Then, the Credit Note Total Amt equals the sum of the line credit amounts including
  GST.
- Then, if the original debit note line for a credit line is missing, the row is still
  shown without the debit-side details; if a student, class, course unit or invoice
  lookup fails, that part of the row is blank.
Business rules covered: BR-011, BR-012.
User interface: 'Re-print School Credit Note' entry screen (green-screen title:
'Re-print School Credit Note'), subfile of up to 6 displayed rows with roll keys to
page.

### US-007 | Be blocked from re-printing a credit note that is not in status 'C'
As a **school administration user**, I want re-printing blocked unless the note's
status is 'C', so that incomplete or closed notes are never re-issued in error.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given a loaded note whose status is not 'C', when I press Cmd 08 (Confirm
  Re-print), the message "Credit Note's status is not 'C', not allow to reprint." is
  shown and nothing is printed and the re-print count is unchanged.
- Given a loaded note whose status is 'C', when I press Cmd 08, the re-print proceeds.
Business rules covered: BR-006.
Notes for Business Owners: the business meaning of status 'C' is not defined in this
module's source (Unable to determine from source code).

### US-008 | Confirm the re-print and have it recorded on the note
As a **school administration user**, I want one Confirm action to print the note and
record who re-printed it and when, so that every paper copy is accounted for.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given a status-'C' note, when I press Cmd 08 (Confirm Re-print): the re-print count
  is increased by 1; the note is stamped with today's date, the current time and my
  user number; the header is saved; and the credit note print program (SPM870CL) is
  called with the note number.
- Then, when printing returns, the message "Credit Note printed." is shown and the
  screen refreshes with the incremented re-print count.
Business rules covered: BR-007, BR-008.
Notes for Business Owners: SPM870CL is not staged; the printed output itself is
"Unable to determine from source code." There is no limit on the re-print count.

### US-009 | Toggle the line-detail list on and off
As a **school administration user**, I want to hide and restore the line list, so that
I can see the header clearly or focus on the lines.
Priority: P2 | Confidence: Medium
Acceptance criteria:
- Given the line list on screen, when I press Cmd 06 (Toggle), the line rows are
  removed from the display.
- Then, when the note detail is next refreshed (after a Cmd 02 search or a confirmed
  re-print), the rows are rebuilt and shown again.
Business rules covered: BR-016.

### US-010 | Return out of the module without changing anything
As a **school administration user**, I want to leave the module at any point without
side effects, so that a mistaken entry cannot cause a print.
Priority: P1 | Confidence: High
Acceptance criteria:
- Given any point in the module, when I press Cmd 01 (Return), the module ends.
- Then, no file is changed unless a re-print was previously confirmed in this session.
Business rules covered: BR-017.

## 9A. Embedded ERD (Business View)

(Full content of `SPM877-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Credit Note Header | SPMCNH | Credit note number | The note being reviewed/re-printed; status 'C' gates re-print; re-print stamp is the module's only write |
| Credit Note Line | SPMCND | Credit note number + line sequence | Lines of the note; source of debit note reference, invoice reference, credit amount and GST |
| Debit Note Line | SPMDND | Debit note number + sequence | Original debit note line reversed by a credit line; student, amount, GST, class for display |
| Invoice Detail | SPMIVD | Invoice number + sequence | Item year-month shown in the line list |
| Customer | ARCUST | Customer number | Credited customer; business name or personal name for the header |
| Store Master | TBLSTR | Store (school) code | Store name for the header |
| Student Master | SSTMST | Student number | Student name in the line list |
| Class Master | SGMCLS | Class number | Class in the line list; carries the course unit |
| Course Unit | SGMCCU | Course unit number | Course unit name in the line list |
| Menu User Preference | MENUPRF | User ID | Carries the internal user number used in the school authority check |
| Menu Control | MENUCTL | Control key 1 | Control number displayed on the screen |
| Line Detail List | (in-session subfile) | -- | Derived, not stored: the displayed line list for the selected note |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STORE_MASTER ||--o{ CREDIT_NOTE_HEADER : "issues notes for"
    CREDIT_NOTE_HEADER }o--o| CUSTOMER : "credits"
    CREDIT_NOTE_HEADER ||--o{ CREDIT_NOTE_LINE : "comprises"
    CREDIT_NOTE_LINE }o--o| DEBIT_NOTE_LINE : "reverses"
    CREDIT_NOTE_LINE }o--o| INVOICE_DETAIL : "references"
    DEBIT_NOTE_LINE }o--o| STUDENT_MASTER : "billed to"
    DEBIT_NOTE_LINE }o--o| CLASS_MASTER : "charged in"
    DEBIT_NOTE_LINE }o--o| INVOICE_DETAIL : "invoiced as"
    CLASS_MASTER }o--o| COURSE_UNIT : "runs course unit"

    CREDIT_NOTE_HEADER {
        number CreditNoteNumber
        number StoreCode
        number CustomerNumber
        char Status
        number RePrintCount
        date UpdateDate
        time UpdateTime
        number UpdatedByUserNumber
    }
    CREDIT_NOTE_LINE {
        number CreditNoteNumber
        number LineSequence
        number DebitNoteNumber
        number DebitLineSequence
        number InvoiceNumber
        number InvoiceSequence
        number CreditAmount
        number GstAmount
    }
    DEBIT_NOTE_LINE {
        number DebitNoteNumber
        number DebitLineSequence
        number InvoiceNumber
        number InvoiceSequence
        number StudentNumber
        number LineAmount
        number GstAmount
        number ClassNumber
    }
    INVOICE_DETAIL {
        number InvoiceNumber
        number InvoiceSequence
        number ItemYearMonth
    }
    CUSTOMER {
        number CustomerNumber
        char BusinessName
        char Surname
        char FirstName
        char MiddleName
    }
    STORE_MASTER {
        number StoreCode
        char StoreName
    }
    STUDENT_MASTER {
        number StudentNumber
        char Surname
        char FirstName
        char MiddleName
    }
    CLASS_MASTER {
        number ClassNumber
        number CourseUnitNumber
    }
    COURSE_UNIT {
        number CourseUnitNumber
        char CourseUnitName
    }
    MENU_USER_PREFERENCE {
        char UserId
        number MenuUserNumber
    }
    MENU_CONTROL {
        char ControlKey
        number ControlNumber
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Credit Note Header (SPMCNH)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Credit note number | SPCNUM | Key of the note; the number entered/searched by the user |
| Store (school) code | SPCSTR | School that owns the note; used in the authority check and store display |
| Customer number | SPCCSM | Credited customer; resolved to a name for display |
| Status | SPCSTS | Note status; only 'C' may be re-printed |
| Re-print count | SPCRPT | Number of times the note has been (re-)printed; incremented on each confirmed re-print |
| Update date | SPCUDT | Date of the last update (set on re-print) |
| Update time | SPCUTI | Time of the last update (set on re-print) |
| Updated-by user number | SPCUID | Internal user number of the last update (set on re-print) |

#### 9A.3.2 Credit Note Line (SPMCND)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Credit note number | SPCNUM | Parent note (key part 1) |
| Line sequence | SPCNSQ | Sequence of the line within the note (key part 2); shown as Seq |
| Debit note number | SPCDNM | Debit note reversed by this line; key to the debit note line |
| Debit line sequence | SPCDNS | Debit line sequence; key to the debit note line |
| Invoice number | SPDINV | Invoice the original charge was raised on; key to invoice detail |
| Invoice sequence | SPDISQ | Invoice line sequence; key to invoice detail |
| Credit amount | SPCAMT | Credit amount for this line (shown with GST) |
| GST amount | SPCGST | GST on the credit amount |

#### 9A.3.3 Debit Note Line (SPMDND)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Debit note number | SPDNUM (key part 1) | Original debit note |
| Debit line sequence | (key part 2) | Line within the debit note |
| Invoice number | SPDINV | Invoice of the original charge |
| Invoice sequence | SPDISQ | Invoice line of the original charge |
| Student number | SPDSTN | Student the charge was for; resolved to a name |
| Line amount | SPDAMT | Original line amount (shown with GST) |
| GST amount | SPDGST | GST on the original line amount |
| Class number | SPDCLN | Class the charge was for; resolved to a course unit |

#### 9A.3.4 Invoice Detail (SPMIVD)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Invoice number | SIDINV (key part 1) | Invoice |
| Invoice sequence | (key part 2) | Invoice line |
| Item year-month | SIDYMN | Year-month of the invoiced item (shown as ItemYM) |

#### 9A.3.5 Customer (ARCUST)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Customer number | CSNUMB (key) | Customer credited by the note |
| Business name | CSBUSN | Used for display when present |
| Surname / first / middle name | CSLAST / CSFRST / CSMAID | Formatted into the display name when no business name exists |

#### 9A.3.6 Store Master (TBLSTR)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Store (school) code | STRNUM (key) | Store/school of the note |
| Store name | STRNAM | Displayed next to the store code |

#### 9A.3.7 Student Master (SSTMST)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Student number | SSNUMB (key) | Student of the original charge |
| Surname / first / middle name | SSLNAM / SSFNAM / SSONAM | Formatted into the student name shown in the line list |

#### 9A.3.8 Class Master (SGMCLS)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Class number | SCLNUM (key) | Class of the original charge |
| Course unit number | SGUNUM | Resolved to the course unit name |

#### 9A.3.9 Course Unit (SGMCCU)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Course unit number | SGUNUM (key) | Course unit of the class |
| Course unit name | SGUSNM | Displayed in the line list |

#### 9A.3.10 Menu User Preference (MENUPRF)

| Field (business) | Physical field | Meaning |
|---|---|---|
| User ID | (key) | Signed-in user |
| Menu user number | MENUSR | Internal user number carried into the authority check |

#### 9A.3.11 Menu Control (MENUCTL)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Control key | (key = 1) | System control record |
| Control number | CTLCTR | Displayed in the top line of the screen |

### 9A.4 Relationship Descriptions

- **STORE_MASTER -- CREDIT_NOTE_HEADER:** a store (school) issues many credit notes;
  the store code on the note drives the cross-school authority check and the store name
  display.
- **CREDIT_NOTE_HEADER -- CUSTOMER:** a note credits one customer; the customer number
  is resolved to a business or personal name for the header.
- **CREDIT_NOTE_HEADER -- CREDIT_NOTE_LINE:** a note has one or more lines, each
  carrying the debit note reference, the invoice reference and the credit amount with
  GST.
- **CREDIT_NOTE_LINE -- DEBIT_NOTE_LINE:** each credit line points to the original
  debit note line it reverses (debit note number + sequence); the debit line supplies
  the student, class, amount and GST for display.
- **DEBIT_NOTE_LINE -- STUDENT_MASTER:** the debit line's student number resolves to
  the student name shown in the list.
- **DEBIT_NOTE_LINE -- CLASS_MASTER -- COURSE_UNIT:** the debit line's class number
  resolves to the class, and the class's course unit resolves to the course unit name
  shown in the list.
- **CREDIT_NOTE_LINE / DEBIT_NOTE_LINE -- INVOICE_DETAIL:** the invoice number and
  sequence resolve to the item year-month shown in the list.
- **MENU_USER_PREFERENCE:** supplies the internal user number used in the SGM527
  cross-school authority check.
- **MENU_CONTROL:** supplies the control number displayed on the screen.

### 9A.5 Key Design Notes

- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The module is read-only against every entity except CREDIT_NOTE_HEADER, where the
  re-print stamp (count, date, time, user) is written on a confirmed re-print of a
  status-'C' note.
- The Line Detail List is a derived, in-session subfile (display file SCRN2), not a
  stored entity.
- Several lookup relationships are best-effort: when the debit line, student, class,
  course unit or invoice detail cannot be found, the row is still displayed with the
  missing part blank.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Credit note number must not be blank/zero after entry or search | 01 |
| V02 | Credit note must exist in the credit note header file | 02 |
| V03 | User must be authorised for the school that owns the note (SGM527) | 03 |
| V04 | Note status must be 'C' to re-print (Cmd 08) | 04 |

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Credit note header | SPMCNH | The note: status, customer, store, re-print count, update stamp |
| Credit note line | SPMCND | Lines with debit note and invoice references, credit amount, GST |
| Debit note line (displayed) | SPMDND | The original charge reversed by each credit line |
| Line detail list | in-session subfile (SCRN2) | The displayed, paged list of note lines |
| Re-print action | Cmd 08 on a status-'C' note | Increment stamp + call SPM870CL |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SPM877FM | Display | read/write | SCRN1 header/control, SCRN2 line subfile, SCRN3 command hints |
| MENUPRF | Disk | read (chain by user ID) | Internal user number for the SGM527 check |
| MENUCTL | Disk | read (chain 1) | Menu control number displayed on the screen |
| TBLSTR | Disk | read (chain) | Store name for the header |
| ARCUST | Disk | read (chain) | Customer business/personal name for the header |
| SPMCNH | Disk | update (chain) | Credit note header; the only file written (re-print stamp) |
| SPMCND | Disk | read (setll/read by note) | Credit note lines driving the subfile |
| SPMDND | Disk | read (chain) | Original debit note line per credit line |
| SPMIVD | Disk | read (chain) | Item year-month per line |
| SSTMST | Disk | read (chain) | Student name per line |
| SGMCLS | Disk | read (chain) | Class -> course unit per line |
| SGMCCU | Disk | read (chain) | Course unit name per line |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters the credit note number on SCRN1; Cmd 02 (SPM872) feeds a
   selected note number; Cmd 03 (SPM874) and Cmd 06 act on the loaded note.
2. **Derivation:** credit note header -> store name + customer name + status + re-print
   count; credit note lines -> debit note line detail -> student name, class/course
   unit, invoice item year-month; totals accumulated from line credit amounts.
3. **Validation:** number present, note exists, cross-school authority (SGM527), status
   'C' gate on re-print.
4. **Update (only on confirmed re-print):** re-print count +1, update date/time/user
   stamped, header saved.
5. **Output:** credit note number passed to SPM870CL for printing; success message
   shown; screen refreshed.

## 14. User Interface Analysis

### 14.1 Entry screen (SCRN1 + SCRN2 subfile + SCRN3 hints)

(green-screen title: 'Re-print School Credit Note')

| Field (business) | Behaviour |
|---|---|
| Date / Time banner | System date and time (display only) |
| Menu control number | Display (from menu control record 1) |
| Credit Note# | Input; Cmd 02 search opens Credit Note Enquiry |
| Status | Display; must be 'C' to re-print |
| Customer #.. / customer name | Display; business name or formatted personal name |
| Store #..... / store name | Display; resolved from store master |
| Re-print Count | Display; increments on each confirmed re-print |
| Credit Note Total Amt | Display; sum of line credit amounts (with GST), shown in red |
| Line list (subfile, 6 rows / 5 per page) | Seq, Student# (name), Invoice#, D/N No, Item YM, Item Amt (with GST), Credit Amt (with GST, red); second line: Class# and course unit name |
| Error line | Validation messages (section 10), shown in red |
| Keys | Cmd 01 Return, Cmd 02 Search Credit Note#, Cmd 03 Comment, Cmd 06 Toggle (line list), Cmd 08 Confirm Re-print, Roll keys to page |

## 15. Reports

No printer file is used by the staged SPM877 program itself; the actual credit note
print is performed by the called program SPM870CL (not staged -- "Unable to determine
from source code."). The display file carries the PRINT keyword, but no print routine
is invoked in the staged source.

## 16. External Interfaces

### 16.1 Program Calls

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SPM877CL | School user authority check ('SCH', level 1, PRGNM 'SPM865' as coded) | Available (CTLSRC) |
| 2 | SPM877 | SPM877CL | Main program (no parameters) | Available (staged) |
| 3 | DAT508 | SPM877 | System date with century | Available (staged sub-program) |
| 4 | DAT507 | SPM877 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| 5 | SPM872 | SPM877 | Credit Note Enquiry -- Cmd 02 search (flag 'M') | Available (SCSRC; staged for S634) |
| 6 | SPM874 | SPM877 | Note comment display -- Cmd 03 | Not found |
| 7 | SGM527 | SPM877 | Cross-school authority check (user, note school, Y/N) | Available (staged sub-program) |
| 8 | ARR004 | SPM877 | Name formatting (customer, student) | Available (staged sub-program) |
| 9 | SPM870CL | SPM877 | Credit note print -- Cmd 08 (status 'C') | Not found |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SPM877FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 | SPM877 |

## 17. Error Handling

- Validation failures raise numbered messages 01-04 on the red error line (message
  location 24) and return the user to the entry screen; no data is changed on a failed
  entry. Message 05 is a success notice after a confirmed re-print.
- The controller has no error handling beyond the SGM580 cancel-code check; any
  non-'OK' result ends the run before the module starts.
- The re-print is the only update in the module; it occurs only after the status-'C'
  gate passes, so a failed gate cannot partially modify the note.

## 18. Security

- Entry gate: SGM580 ('SCH', minimum level 1, PRGNM 'SPM865' as coded -- the program
  name passed is the School Debit Note Creation name, not SPM877; see BR-001). A
  failed check ends the run at once; on success the store number and user level are
  returned to the controller (not further used there).
- School scope: SGM527 cross-school check against the note's school code on every
  selected note; must return 'Y'.
- The only writable data is the re-print stamp on a status-'C' note.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S637 Re-print School Credit Note] --> L2[Level 2: SPM877CL controller]
    L2 --> L3a[SGM580 auth gate, PRGNM SPM865 as coded]
    L2 --> L3b[SPM877 main program]
    L3b --> L4a[DAT508 system date with century]
    L3b --> L4b[DAT507 date convert]
    L3b --> L4c[SPM872 credit note search, Cmd 02]
    L3b --> L4d[SPM874 comment display, Cmd 03]
    L3b --> L4e[SGM527 cross-school authority]
    L3b --> L4f[ARR004 name formatting]
    L3b --> L4g[SPM870CL credit note print, Cmd 08]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S637 | 1 |
| 2 | SPM877CL | 1 |
| 3 | SGM580, SPM877 | 2 |
| 4 | DAT508, DAT507, SPM872, SPM874, SGM527, ARR004, SPM870CL | 7 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S637] --> CLP[SPM877CL controller]
    CLP --> A1[SGM580 auth]
    CLP --> P[SPM877 main program]
    P --> B1[SPM872 credit note search]
    P --> B2[SPM874 comment display]
    P --> B3[SGM527 cross-school authority]
    P --> B4[DAT508 system date]
    P --> B5[DAT507 date convert]
    P --> B6[ARR004 name formatting]
    P --> B7[SPM870CL credit note print]
    P --> F1[SPM877FM display file]
    P --> F2[SPMCNH credit note header, updated]
    P --> F3[SPMCND / SPMDND / SPMIVD line detail]
    P --> F4[ARCUST / SSTMST / SGMCLS / SGMCCU names]
    P --> F5[TBLSTR / MENUCTL / MENUPRF lookups]
```

## 21. Logical Architecture

- **Presentation:** single 5250 display screen with a header area, a paged line-detail
  subfile (6 rows / 5 per page) and a command-hint block.
- **Business logic:** single OPM RPG program (SPM877) implementing search, validation,
  cross-school authority, detail build and the re-print stamp/print hand-off.
- **Control/orchestration:** OPM CL controller (SPM877CL) owning authorisation only;
  no per-session work files for this module.
- **Data:** read-only master and line data, with the credit note header as the only
  updated file (re-print stamp).
- **External:** printing performed by SPM870CL (not staged); search via SPM872 and
  comment view via SPM874 (SPM874 not staged).

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- 289-line fixed-format OPM RPG with a GOTO/TAG main loop (START/SCR01/END tags) and
  four subroutines (NEWOPT, LDSFLE, INIT, INITS2).
- The controller is minimal (27 lines): authority gate and a single call; no work-file
  lifecycle.
- The line-detail build interleaves five lookups (debit line, student, class, course
  unit, invoice detail) with best-effort blanks where a lookup misses.

### 23.2 Notable Patterns

- The controller passes program name 'SPM865' to SGM580, not 'SPM877' -- consistent
  with the documented SGM664CL-style PRGNM quirk; the SPM877 family appears to be
  copied from the debit-note side (the RPG header comment also reads "Credit Note
  Enquiry").
- The re-print confirmation re-chains the header immediately before updating, so the
  stamp is applied to the latest record.
- The DSPF sets a change indicator on Cmd 02 (CHANGE(02)); the RPG reacts to that
  indicator by rebuilding the header and line list.
- Cmd 06 is implemented at the display-file level (subfile drop) with no RPG command
  handling; rows are restored on the next detail refresh.
- The display file carries the PRINT keyword but no print routine is invoked in the
  staged program.

### 23.3 Missing Documentation

- SPM874 (comment display) and SPM870CL (credit note print) are not staged; their
  behaviour is "Unable to determine from source code."
- The business meaning of credit note status 'C' is not documented in source.
- The mode flag 'M' passed to SPM872 is not documented in this module's source.

### 23.4 Modification History (commented-out code)

No commented-out code (column 7 '-') was found in the staged SPM877CL.CLP,
SPM877.RPG or SPM877FM.DSPF. A full audit of SPM877.RPG (289 lines) found zero
column-7 '-' lines and 63 genuine column-7 '*' comment lines (the header banner,
section labels and the error-message table header); none of them replaces or
disables active logic.

The '|' characters in column 4 of SPM877.RPG lines 246-249 and 251 sit in the
sequence-number area (columns 1-5), not in column 7, and are change markers from
a legacy editor: with column 7 blank, those lines are ACTIVE code, not comments.
An earlier draft of this document read those markers as comment-out and described
the subfile write block as inactive; that reading was wrong and is corrected here
(same reconciliation as S615/S616 and S635/SPM882).

| Lines | Marker area | Note |
|---|---|---|
| 246-249, 251 | sequence-number area (column 4), not column 7 | Vertical-bar change markers; the indicator-51 line, the row-counter increment, the subfile write, the line-field re-initialisation and the loop end are all executable |
| The 63 column-7 '*' lines | comment (column 7 '*') | Genuine comments only: header banner, section labels, error-message table header; no commented-out executable code |

Active behaviour of the line-list loop (LDSFLE, lines 210-255): the loop reads
the credit note's line records (SPMCND) and its stop condition is the 55
end-of-read indicator (DOW at line 212, ENDDO at line 251), so the loop
processes every line of the note. In each iteration, line 246 (N51 SETON 51)
sets indicator 51 on when it is off, so indicator 51 is latched on for the rest
of the build once the first line is processed. Indicator 51 is not part of the
loop condition; its role is display-file signalling -- SPM877FM displays the
subfile only while indicator 50 is off and 51 is on (SFLDSP), activates the
Cmd 03 (Comment) and Cmd 08 (Confirm Re-print) keys and their hint lines under
51, and shows the "Roll Keys to Page" hint under 51. If a note has no line
records, indicator 51 stays off and the subfile is not displayed. The subfile
holds up to 6 rows with 5 shown per page (SFLSIZ 0006 / SFLPAG 0005); how rows
beyond the 6-row subfile are handled at display time is "Unable to determine
from source code." (no subfile-full indicator is stated in the staged DDS and
the RPG never tests one). The Credit Note Total Amt is accumulated over every
line of the note regardless of the subfile size. The comment area of line 246
carries the fragment "Rec exist", a stale remnant of an earlier version of the
line.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SPM877FM | Display file (staged) | Available (staged) |
| SPMCNH | Credit note header (updated) | Available (SCSRC family, read/update) |
| SPMCND | Credit note line | Available (SCSRC family, read-only) |
| SPMDND | Debit note line | Available (SCSRC family, read-only) |
| SPMIVD | Invoice detail | Available (SCSRC family, read-only) |
| ARCUST | Customer master | Available (SCSRC family, read-only) |
| SSTMST | Student master | Available (SCSRC family, read-only) |
| SGMCLS | Class master | Available (SCSRC family, read-only) |
| SGMCCU | Course unit | Available (SCSRC family, read-only) |
| TBLSTR | Store/school master | Available (shared utility per batch spec 10.5) |
| MENUCTL | Menu control | Available (CTLSRC) |
| MENUPRF | Menu user preference | Available (CTLSRC) |

(Physical file definitions are not staged in this folder; availability marks reflect
the program family and staged staging. File layouts are documented only where fields
are referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (CTLSRC) |
| SPM877 | Available (staged) |
| DAT508 | Available (staged sub-program) |
| DAT507 | Available (CTLSRC) |
| SPM872 | Available (SCSRC; staged for S634) |
| SPM874 | Not found |
| SGM527 | Available (staged sub-program) |
| ARR004 | Available (staged sub-program) |
| SPM870CL | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM877FM | Available (staged) |

### A.4 Printer Files

None used by the staged program (print performed by SPM870CL, not staged).

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 9 external program calls: 7 Available (SGM580, SPM877, DAT508, DAT507, SPM872,
  SGM527, ARR004) and 2 Not found (SPM874, SPM870CL).
- 1 display file staged; 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM877CL.CLP | 27 | 01_SOURCE_FILE/SPM877CL_Reprint_School_Credit_Note/SPM877CL.CLP |
| SPM877.RPG | 289 | 01_SOURCE_FILE/SPM877CL_Reprint_School_Credit_Note/SPM877.RPG |
| SPM877FM.DSPF | 119 | 01_SOURCE_FILE/SPM877CL_Reprint_School_Credit_Note/SPM877FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SPM877CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, 'SPM865' as coded) | CTLSRC (confirmed available) |
| SPM877 | Main program (no parameters) | This module folder |

### D.2 SPM877 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date with century | _SUBPROGRAMS (DAT508.rpg) |
| DAT507 | DMY/YMD date conversions | CTLSRC (confirmed available) |
| SPM872 | Credit Note Enquiry -- Cmd 02 search (flag 'M') | 01_SOURCE_FILE/SPM872CL_Credit_Note_Enquiry (S634) |
| SPM874 | Note comment display -- Cmd 03 | Not found |
| SGM527 | Cross-school authority check | _SUBPROGRAMS (SGM527.rpg) |
| ARR004 | Name formatting (customer, student) | _SUBPROGRAMS (ARR004.rpg) |
| SPM870CL | Credit note print -- Cmd 08 (status 'C') | Not found |
