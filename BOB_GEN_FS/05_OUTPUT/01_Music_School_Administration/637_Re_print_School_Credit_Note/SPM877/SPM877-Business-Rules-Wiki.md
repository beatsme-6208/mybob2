# Re-print School Credit Note
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S637 | Primary Program: SPM877 | Controller: SPM877CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Re-print School Credit
Note** module (menu S637). The module lets a school administration user find a previously
created school credit note, review its header and the original debit note line detail it
reverses, and confirm a re-print of the credit note. On confirmation the system increments
the note's re-print count, stamps the update date/time and user, and hands the note to the
credit note print program to produce a paper copy.

The content is derived strictly from the staged source:

- `SPM877CL.CLP` (controller, 27 lines)
- `SPM877.RPG` (main program, 289 lines)
- `SPM877FM.DSPF` (display file, 3 record formats: SCRN1 control, SCRN2 subfile, SCRN3 command hints)

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Security and Authorization
8. Data Entities
9. Error Messages
10. External Interfaces
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

**Re-print School Credit Note** is an enquiry-and-reprint module of the Music School
Administration System. A school credit note is created by the School Credit Note Creation
module (S632) to reverse amounts previously charged to a customer on school debit notes.
When the customer (or the school) needs another paper copy, the school administration
user:

1. Enters the credit note number, or uses the search key to pick a note through the
   Credit Note Enquiry screen.
2. Reviews the note header: customer number and name, store number and name, note status,
   re-print count, and the total credit amount.
3. Reviews the line list: for each credit note line, the original debit note line is
   shown with the student number and name, class number and course unit name, invoice
   number, debit note number, item year-month, the item amount (with GST) and the credit
   amount (with GST).
4. Views the comment on the note if one exists (Cmd 03).
5. Confirms the re-print (Cmd 08). Only a credit note whose status is 'C' may be
   re-printed. The system increments the re-print count, stamps the note with the update
   date, update time and the user number, and calls the credit note print program.
   The confirmation message "Credit Note printed." is shown and the screen refreshes.

The module is read-only apart from the re-print stamp on the credit note header; it
performs no credit note creation, cancellation or amount changes.

### Programs

| Program | Type | Purpose |
|---|---|---|
| SPM877CL | CL controller | School user authorisation gate; calls the main program |
| SPM877 | RPG display program | Credit note search, validation, detail display, re-print confirmation |
| SPM877FM | DDS display file | Entry screen with note header, line-detail subfile and command hints |

## 2. How to Access This Module

- Menu S637 "Re-print School Credit Note" calls controller program **SPM877CL**.
- The controller obtains the signed-in user profile and calls the standard school-user
  authorisation check (program SGM580) with group 'SCH', minimum access level 1, and
  program name 'SPM865'. (As coded, the program name passed is 'SPM865' -- the School
  Debit Note Creation program name -- not 'SPM877'; see BR-001 and Known Gaps.) If the
  check does not return 'OK', the controller ends without running the module.
- On success the controller calls program **SPM877**, which presents the entry screen
  (green-screen title: 'Re-print School Credit Note'), performs all validation, displays
  the note detail, and on re-print confirmation updates the note header and calls the
  print program. No per-session work files or temporary members are created by the
  controller for this module.

## 3. User Stories

Full stories with acceptance criteria are in `SPM877-User-Stories.md`.

- US-001 | Be authorised as a school user before the module runs
- US-002 | Find a credit note by entering or searching its number
- US-003 | Be told when a credit note is invalid or outside my authority
- US-004 | View the comment on the credit note
- US-005 | See the credit note header details
- US-006 | See the original debit note line detail and the total
- US-007 | Be blocked from re-printing a credit note that is not in status 'C'
- US-008 | Confirm the re-print and have it recorded on the note
- US-009 | Toggle the line-detail list on and off
- US-010 | Return out of the module without changing anything

## 4. Business Rules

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

## 5. Process Flow

1. The menu calls the controller SPM877CL.
2. The controller obtains the signed-in user profile and calls SGM580 (group 'SCH',
   minimum level 1, program name 'SPM865'). If the result is not 'OK', the controller
   ends and the module never runs.
3. The controller calls SPM877, which loads the menu user preference and menu control
   record, obtains the system date, and displays the entry screen.
4. The user enters a credit note number, or presses Cmd 02 to open the Credit Note
   Enquiry (SPM872) and select one; a returned non-zero number loads the note.
5. On every screen entry the module validates: the number is present (else error 01),
   the note exists (else error 02), and the user is authorised for the note's school
   (SGM527, else error 03).
6. Once valid, the screen shows the note header (customer, store, status, re-print
   count, total) and the line-detail subfile built from the credit note lines with the
   original debit note line detail.
7. Cmd 03 opens the note comment (SPM874); Cmd 06 toggles the line list off/on; roll
   keys page the list.
8. Cmd 08 (Confirm Re-print): if the note status is not 'C', error 04 is shown and
   nothing is printed. If the status is 'C', the re-print count is incremented, the
   note is stamped with the update date, time and user, the header is saved, and
   SPM870CL is called with the credit note number to print the note.
9. On return from the print call, "Credit Note printed." is shown and the screen is
   refreshed (re-print count now shows the incremented value).
10. Cmd 01 (Return) at any point ends the module with no further effect.

## 6. Validation Rules

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V01 | Credit note number must not be blank/zero | Credit note number | "Credit Note # must be entered." -- re-enter |
| V02 | Credit note must exist in the credit note header file | Credit note number | "Credit Note # is not valid." -- detail cleared, re-enter |
| V03 | User must be authorised for the school that owns the note | User internal number + note school code (SGM527) | "You are not authorised to view this credit note." -- re-enter |
| V04 | Note status must be 'C' to re-print | Note status | "Credit Note's status is not 'C', not allow to reprint." -- nothing printed |

## 7. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Enter the module | SGM580 school user check, group 'SCH', minimum level 1, program name 'SPM865' | Controller exits on any non-'OK' result |
| View / re-print a note | SGM527 user-school authority check against the note's school code | Must return 'Y' (error 03 otherwise) |
| Update the note header | Only the re-print stamp (count, date, time, user) on a status-'C' note | No other fields are writable |
| All other data access | Calling menu and IBM i object authority | -- |

Risk note: the authorisation gate runs with program name 'SPM865' rather than 'SPM877'
(see BR-001). Whether this is an intentional sharing of the debit-note-creation access
right or a carry-over from the copied source is not documented; it should be confirmed
with the business owner.

## 8. Data Entities

| Entity (business term) | Description | Rule in this module |
|---|---|---|
| Credit Note Header | The school credit note: number, school, customer, status, re-print count, update stamp | Must exist; status 'C' gates re-print; stamp is the module's only write |
| Credit Note Line | One line of the credit note: sequence, debit note reference, invoice reference, credit amount, GST | Drives the line list; source of the total |
| Debit Note Line | The original debit note line reversed by the credit line: invoice, student, amount, GST, class | Looked up per credit line for display only |
| Customer | The credited customer: business name or personal name parts | Name resolution for the header |
| Store Master | Store/school code and name | Store name for the header |
| Student Master | Student number and name parts | Student name in the line list |
| Class Master | Class number and course unit | Class row in the line list |
| Course Unit | Course unit number and name | Course unit name in the line list |
| Invoice Detail | Invoice number/sequence and item year-month | Item year-month in the line list |
| Menu User Preference | Per-user menu control record carrying the internal user number | Source of the user number used in the SGM527 check |
| Menu Control | System control record 1 | Control number displayed on the screen |

## 9. Error Messages

| # | Message (verbatim from source) | When Shown |
|---|---|---|
| 01 | Credit Note # must be entered. | No credit note number entered or selected |
| 02 | Credit Note # is not valid. | Entered number not found in the credit note header file |
| 03 | You are not authorised to view this credit note. | User failed the school authority check (SGM527) for the note's school |
| 04 | Credit Note's status is not 'C', not allow to reprint. | Cmd 08 pressed on a note whose status is not 'C' |
| 05 | Credit Note printed. | Successful re-print confirmation (information, not an error) |

## 10. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority gate (controller) | Available (CTLSRC) |
| SPM877 | Main program (staged) | Available (staged) |
| SPM872 | Credit Note Enquiry -- Cmd 02 selection (menu S634) | Available (SCSRC; staged for S634) |
| SPM874 | Note comment display -- Cmd 03 | Not found |
| SPM870CL | Credit note print program -- Cmd 08 | Not found |
| SGM527 | User school authority check | Available (staged sub-program) |
| DAT508 | System date with century | Available (staged sub-program) |
| DAT507 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| ARR004 | Name formatting (customer and student names) | Available (staged sub-program) |
| SPMCNH | Credit note header (updated) | Available (SCSRC family) |
| SPMCND | Credit note line | Available (SCSRC family) |
| SPMDND | Debit note line | Available (SCSRC family) |
| SPMIVD | Invoice detail | Available (SCSRC family) |
| ARCUST | Customer master | Available (SCSRC family) |
| SSTMST | Student master | Available (SCSRC family) |
| SGMCLS | Class master | Available (SCSRC family) |
| SGMCCU | Course unit | Available (SCSRC family) |
| TBLSTR | Store/school master | Available (shared utility per batch spec 10.5) |
| MENUCTL | Menu control | Available (CTLSRC) |
| MENUPRF | Menu user preference | Available (CTLSRC) |

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| Print program not staged | SPM870CL (the actual credit note print) is not in the staged source. What is printed, on which printer and in which layout, is "Unable to determine from source code." | US-008 |
| Comment program not staged | SPM874 (Cmd 03 comment view) is not staged; its display is "Unable to determine from source code." | US-004 |
| Authorisation program name 'SPM865' | The controller authenticates with program name 'SPM865' (School Debit Note Creation), not 'SPM877'. Users may gain (or be denied) this module's access according to their SPM865 access rights. Whether this is intentional is not documented. | US-001 |
| Irregular user number derivation | The internal user number taken from the menu user preference is coded so that both the record-found and record-not-found branches end up with zero/default. The SGM527 school check may therefore run with a zero user number; the effective security scope is uncertain. | US-003 |
| Status 'C' meaning | The meaning of credit note status 'C' (the only status that may be re-printed) is not defined in this module's source. | US-007 |
| Unbounded re-print count | The re-print count increments on every confirmed re-print with no limit or additional approval; the count and last stamp are the only audit of re-prints. | US-008 |
| Search mode flag 'M' | The flag value 'M' passed to the Credit Note Enquiry (SPM872) is not documented in this module's source. | US-002 |

## 12. Considerations for Modernisation

1. Correct or document the authorisation program name in the controller ('SPM865' vs
   'SPM877') and move the access decision to a single, per-menu source of truth.
2. Fix or confirm the menu-user-preference derivation so the cross-school check runs
   with the real internal user number.
3. Define and enforce the credit note status lifecycle (including what 'C' means) in a
   status table rather than a hard-coded character test.
4. Add a dedicated re-print audit trail (who, when, which copy number) beyond the
   header stamp, and consider a limit or approval for repeated re-prints.
5. Replace the paper re-print with electronic delivery (PDF / email) re-using SPM870CL
   or its successor.
6. Consolidate the green-screen search (SPM872) and comment (SPM874) calls into the
   main screen to reduce context switches.
