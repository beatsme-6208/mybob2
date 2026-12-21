# SPM871 -- School Credit Note Creation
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

**School Credit Note Creation** (menu S632) allows a school administration user to
create a customer credit note against an existing school debit note, reversing the
value of the invoice lines on that debit note that have been voided afterwards. The
user enters the debit note number (typed, searched via SPM868, or browsed with the
roll keys); the system validates the debit note, checks the user's authority for the
debit note's school, and on Accept lists the voided invoice lines with amounts,
student and course unit. The user may add comments and then confirms; the confirmed
credit note (auto-numbered as highest existing + 1) is written and printed via
program SPM870CL, and the screen reports "Credit Note created and printed."

No amounts are keyed by the user: the credit note is built entirely from the void
amounts and void GST found on the invoice void records of the debit note's detail
lines. A debit note with no voided invoice lines cannot be credited.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM871CL.CLP | 31 | Controller: auth gate, call to main program |
| SPM871.RPG | 458 | Main program: entry screen, validation, void line list, confirm, print call |
| SPM871FM.DSPF | 208 | Display file: SCRN1 (entry), SCRN3/SCRN4 (void line list subfile), SCRN5 (confirm), SCRN6/SCRN7 (comment subfile), SCRN8 (comment screen backboard) |

### 1.2 Scope

In scope: the controller auth gate, entry screen and all its validations (debit note
entry, existence, cross-school authority), the voided-line list build, the comment
step, confirmation (header/detail writes), the print call, and the draft-abandon
cleanup.
Out of scope / not traceable: the internal behaviour of SPM870CL (credit note print,
not staged) and SPM868 beyond its staged interface (debit note search, method 'M'),
the maintenance of the credit note detail lookup file SPMCNDL1, and the physical file
definitions of all permanent files -- "Unable to determine from source code."

## 2. Program Overview

### 2.1 SPM871CL (CLP, controller)

1. Retrieves the signed-in user profile (RTVUSRPRF).
2. Declares the auth parameters: minimum level 1 (MINLVL initialised to 1), program
   name 'SPM871', cancel code (2 chars), school number (3 digits), special level
   (1 digit), internal user number (5 digits, initialised 0), user level (1 digit).
3. Calls SGM580 with PARM('SCH', user profile, MINLVL, internal user number, user
   level, 'SPM871', cancel code, school number, special level). If the cancel code
   is not 'OK', the controller jumps to END and ends without any message.
4. Calls SPM871 with no parameters.
5. ENDPGM.

No work-file setup, no cleanup, no secondary calls: the controller is a pure auth
gate plus call.

### 2.2 SPM871 (RPG, main program)

A fixed-format OPM display program. It:

- loads control values (menu user preference by user profile, menu control record,
  system date with century via DAT508, day-month-year date via DAT507);
- runs the entry screen loop (SCRN1): debit note number entry, search (Cmd 02 via
  SPM868), rollup/rolldown browse, existence and cross-school validation (SGM527);
- on Cmd 07 (Accept) runs the comment-screen initialisation (subroutine COMMT) and
  the voided-line list build (subroutine LDSFLE), and stops with error 04 if the
  void total is not positive;
- runs the confirmation screen loop (SCRN5 over the SCRN3/SCRN4 subfile): Cmd 01
  (End, with draft cleanup), Cmd 02 (Comment, subroutine DSPCMT), Cmd 08 (Confirm);
- on confirmation writes the credit note header (subroutine CRTCNH) and detail
  lines (subroutine CRTCND) and calls SPM870CL with the new credit note number,
  shows the success message and returns to the entry screen.

Subroutines: INITS2 (initialise list-line working fields), LDSFLE (build void line
list), CRTCND (write one credit note detail line), CRTCNH (create the credit note
header with the next number), COMMT (prepare the comment subfile), DSPCMT (comment
entry screen and save).

### 2.3 SPM871FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Entry: "Create Credit Note -", debit note number (blocking), error line. Keys: Cmd 01 Return, Cmd 02 Search Debit Note #, Cmd 07 Accept; rollup/rolldown |
| SCRN3 | Subfile control (overlay, 12 rows / 11 per page): debit note #, batch #, customer #, customer name, debit note amount, number of students (voided lines), invoice void amount. Keys: Cmd 01 End, Cmd 08 Confirm (when void total greater than zero), Cmd 02 Comment (when void total greater than zero), "Roll Keys to Page" |
| SCRN4 | Subfile: line no, student #, student name, course unit, invoice #, item year-month, void amount (line credit amount) |
| SCRN5 | Confirm backboard: Cmd 01 End / Cmd 08 Confirm / Cmd 02 Comment hints |
| SCRN7 | Comment subfile (15 rows / 14 per page): comment line number, comment text (max 75 chars, letter check); Cmd 02 adds a line (CHANGE 02) |
| SCRN6 | Comment subfile control: Cmd 01, Cmd 07 |
| SCRN8 | Comment screen backboard: error line, Cmd 01 Return, Cmd 07 Accept |

Note: the display file record formats carry 1991 origin timestamps (user VINCENT,
REL R03M00) re-saved in June 2005 (user TAYLH, REL V5R2M0) -- the file was evidently
copied from a 1991 base application (see section 23.4).

## 3. Functional Specification

### 3.1 Entry Screen (SCRN1)

The screen shows the system date/time banner, the title "Create Credit Note -", the
debit note number field (the only editable field), and the error line.

Sequence per screen entry:

1. Cmd 01 (Return): end the program.
2. Cmd 02 (Search Debit Note #): open program SPM868 in method 'M' mode; if a debit
   note is found its number is returned and filled into the debit note number field;
   the screen is redisplayed.
3. Rollup (key 88): position on the current debit note (or the first, if the current
   value is not on file), then read the next debit note; the found number fills the
   field. Rolldown (key 89) does the same to the previous debit note.
4. Debit note number validation: must not be zero (error 01); must exist in the
   debit note header file (error 02).
5. Cross-school authority: SGM527 is called with the user's internal number and the
   debit note's school code; a result other than 'Y' gives error 05.
6. Cmd 07 (Accept) is required to proceed; any other key returns to the entry
   screen.
7. On acceptance: the comment subfile is prepared (COMMT), the void line list is
   built (LDSFLE), and if the void total is not positive the error 04 is shown and
   the user returns to the entry screen.

### 3.2 Void Line List Build (subroutine LDSFLE)

For the accepted debit note the program:

1. Reads the debit note header: customer number, batch number, and the debit note
   total amount (net plus GST).
2. Resolves the customer name: the customer's business name when present, otherwise
   the full name assembled by ARR004 from the customer's first, last and maiden
   names.
3. Walks every detail line of the debit note (in sequence order). For each line it
   resolves the student name (student master, via ARR004) and the course unit
   code/name (course master to course unit master; blank when a lookup fails).
4. Eligibility test per line: a credit note detail lookup record must exist for the
   debit note number + line sequence (SPMCNDL1), and the invoice void record for the
   line's invoice number + invoice sequence (SPMIVD) must exist with a non-zero void
   amount.
5. For each eligible line it records: line start date, student, course unit, invoice
   number, item year-month, void amount (net), void GST, and the line credit amount
   (void amount + void GST); it increments the voided-line count and accumulates the
   void total, the net void total and the GST void total.
6. Lists each eligible line on the subfile (up to the subfile size, then paged).

### 3.3 Confirmation Screen (SCRN5 over SCRN3/SCRN4)

Shows the debit note #, batch #, customer # and name, the debit note amount, the
count of voided lines, the invoice void amount, and the void line subfile.

- Cmd 01 (End): if the credit note header was already created (because comments were
  entered) and its status is still 'W' (waiting), the header and all its comment
  records are deleted; the program returns to the entry screen with all working
  fields cleared.
- Cmd 02 (Comment): opens the comment entry screen (section 3.4); returns to the
  confirmation screen afterwards.
- Cmd 08 (Confirm, shown only when the void total is greater than zero):
  1. For every listed line whose credit amount is non-zero, write a credit note
     detail line (creating the header first if it does not exist yet, BR-013/014).
  2. Run the status step described in BR-015 (as written, it updates the header to
     'C' only when the header is not found at that point).
  3. Call SPM870CL with the new credit note number (print).
  4. Show "Credit Note created and printed.", clear the credit note number and
     return to the entry screen.
- Any other key: return to the confirmation screen. If Cmd 08 is pressed but no
  detail line is written (all amounts zero), the print step is skipped and the
  program ends.

### 3.4 Comment Entry (subroutine DSPCMT, SCRN6/SCRN7/SCRN8)

Cmd 02 on the confirmation screen displays the comment screen: up to 15 comment
lines, Cmd 02 adds a new blank line. On leaving the screen (Cmd 01 or Cmd 07):

1. If the credit note already has comment records, they are deleted.
2. For each non-blank comment line, a comment record is written (comment number +
   line number + text); the first non-blank line also creates the credit note
   header if it does not exist yet (status 'W', BR-015).
3. Control returns to the confirmation screen.

### 3.5 Draft Cleanup And Exit

- Cmd 01 on the entry screen ends the program; nothing has been created.
- Cmd 01 on the confirmation screen deletes a still-'W' draft header and its
  comments (section 3.3) and offers a fresh entry.
- After a successful confirmation the program never deletes the credit note; it
  only returns to the entry screen for a new debit note.

## 4. Logical Application Structure

```
Menu S632
  +-- SPM871CL (controller)
      +-- SGM580 ............ school user authority gate ('SCH', level 1, 'SPM871')
      +-- SPM871 ............ main program
            +-- MENUPRF/MENUCTL ..... control values at start-up
            +-- DAT508, DAT507 ...... system date (century) and DMY format
            +-- SPM868 .............. debit note search (Cmd 02, method 'M')
            +-- SGM527 .............. cross-school authority check
            +-- ARR004 ................ full-name assembly (customer, student)
            +-- SPMDNH, SPMDND ..... debit note header/detail (read)
            +-- SPMCNDL1, SPMIVD ... creditable-line lookup + invoice void (read)
            +-- ARCUST, SSTMST, SGMCLS, SGMCCU ...... name lookups (read)
            +-- SPMCNH, SPMCND, SPMCNM ...... credit note header/detail/comment (write)
            +-- SPM870CL .............. credit note print (with the new credit note #)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The controller gates the user through the 'SCH' level-1 school authority check and
runs the main program. On the entry screen the user types, searches (SPM868 method
'M') or rolls to a debit note number. The number must be present, must exist, and
the user must pass the SGM527 cross-school check for the debit note's school. On
Cmd 07 (Accept) the program scans the debit note's detail lines and lists those
that have both a credit note detail lookup record and a non-zero invoice void
record, with the void amount, void GST, student name and course unit per line. If
the void total is not positive, the module stops with error 04. Otherwise the
confirmation screen shows the list with the customer, batch, debit note amount,
voided-line count and void total. The user may enter comments (Cmd 02; this
creates the draft header in 'W' status), end with Cmd 01 (a still-'W' draft header
and its comments are deleted), or press Cmd 08 (Confirm). Confirmation writes the
credit note detail lines (non-zero credit amount only) and the header (auto-number
highest + 1), calls the print program with the credit note number, shows the
success message and returns to the entry screen.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S632 School Credit Note Creation] --> B[Controller SPM871CL]
    B --> C[SGM580 school user auth, group SCH, level 1, program SPM871]
    C --> D{Auth cancel code OK}
    D -- no --> Z[Program ends, module not run]
    D -- yes --> E[Run SPM871 main program]
    E --> F[Screen 1: enter or search debit note number]
    F --> G{Cmd 01 Return}
    G -- yes --> H[End program]
    G -- no --> I{Debit note number entered}
    I -- no --> F
    I -- yes --> J{Debit note exists}
    J -- no --> F
    J -- yes --> K{User authorised for debit note school, SGM527}
    K -- no --> F
    K -- yes --> L{Cmd 07 Accept}
    L -- no --> F
    L -- yes --> M[Scan debit note lines, list voided invoice lines]
    M --> N{Void total greater than zero}
    N -- no --> F
    N -- yes --> O[Screen 2: confirm screen with void line list]
    O --> P{Cmd 01 End}
    P -- yes --> Q[If draft header still in status W, delete header and comments, back to Screen 1]
    Q --> F
    O --> R{Cmd 02 Comment}
    R -- yes --> S[Comment entry screen, save comments, return to Screen 2]
    S --> O
    O --> T{Cmd 08 Confirm, shown when void total greater than zero}
    T -- no --> O
    T -- yes --> U[Write credit note header and detail lines]
    U --> V[Call SPM870CL to print the credit note]
    V --> W[Show Credit Note created and printed, back to Screen 1]
    W --> F
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Auth check returns 'OK' | SGM580 cancel code | controller ends silently |
| D2 | Debit note number non-zero | user/search input | error 01, re-enter |
| D3 | Debit note exists | debit note header chain | error 02, re-enter |
| D4 | User authorised for the debit note's school | SGM527 result 'Y' | error 05, re-enter |
| D5 | Cmd 07 Accept pressed | command key | re-enter |
| D6 | Void total greater than zero | accumulated void amounts | error 04, re-enter |
| D7 | Cmd 01 End on confirmation | command key | draft cleanup (if header 'W'), back to entry |
| D8 | Cmd 02 Comment | command key | comment entry screen |
| D9 | Cmd 08 Confirm (only visible when void total greater than zero) | command key + void total flag | re-enter |
| D10 | Credit note header already created | header-created flag | create header (next number) before first detail |
| D11 | Listed line credit amount non-zero | line amount | no detail line written for the line |
| D12 | Header found at the confirm status step | header chain | as written: set status 'C' and update (dormant on the normal path; see BR-015) |
| D13 | Comment line non-blank | comment subfile | line not stored |
| D14 | Comments already exist for the credit note | comment flag | old comment records deleted before new ones |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 not 'OK' | Ended (module not run, no message) |
| Authorising | SGM580 'OK' | Entry screen |
| Entry screen | Cmd 01 Return | Ended (nothing created) |
| Entry screen | validation failure (01/02/05) | Entry screen (error shown) |
| Entry screen | Accept + no voided lines (04) | Entry screen (error shown) |
| Entry screen | Accept + void total greater than zero | Confirmation screen |
| Confirmation screen | Cmd 02 Comment | Comment screen (draft header 'W' created on first comment) |
| Comment screen | Cmd 01 / Cmd 07 | Confirmation screen (comments saved) |
| Confirmation screen | Cmd 01 End, draft header 'W' | Entry screen (draft header + comments deleted) |
| Confirmation screen | Cmd 01 End, no draft header | Entry screen (nothing deleted) |
| Confirmation screen | Cmd 08 Confirm | Credit note written, printed; entry screen |
| Credit note draft | header created via comment step | 'W' (waiting) |
| Credit note draft | header created at detail write (no comment) | 'C' (confirmed) |
| Credit note draft | confirm status step, header not found (as written) | 'C' (updated) -- see BR-015 |

## 8. Business Rules

(Embedded in full from `SPM871-Business-Rules-Wiki.md`.)

### BR-001: School User Authentication Required
Before any module processing, the controller checks the signed-in user profile
against the school user authority table using the 'SCH' group at minimum access
level 1 for program name 'SPM871'. If the returned cancel code is not 'OK', the
controller ends immediately and the module never runs (no on-screen message).
Source: SPM871CL.CLP lines 20-23.

### BR-002: Debit Note Number Is Mandatory
The debit note number field is the only required input. If it is zero/blank when the
user tries to proceed, the error "Debit Note # must be entered." is shown and the
user stays on the entry screen.
Source: SPM871.RPG lines 125-129; SPM871FM.DSPF SCRN1 (blocking field).

### BR-003: Debit Note Must Exist
The entered debit note number must resolve to a debit note header record. If it
cannot be found, the error "Debit Note # is not valid." is shown and the user stays
on the entry screen.
Source: SPM871.RPG lines 130-135 (chain to debit note header file SPMDNH).

### BR-004: Cross-School Authorisation Check On The Debit Note
Once the debit note is found, the system checks the user's authority for the school
that owns the debit note (program SGM527, passed the user's internal number and the
debit note's school code). If the check does not return 'Y', the error "You are not
authorised to access this debit note." is shown and the debit note cannot be used.
Source: SPM871.RPG lines 138-148.

### BR-005: Debit Note Search Via SPM868 (Method M)
Cmd 02 on the entry screen opens the debit note enquiry/search program SPM868 in
method 'M' mode. If a debit note is found, its number is returned and filled into
the debit note number field; the user then re-enters the screen for validation and
acceptance.
Source: SPM871.RPG lines 86-94; SPM868.RPG line 99 (method 'M' branch).

### BR-006: Rollup/Rolldown Browsing Of Debit Notes
The rollup and rolldown keys browse existing debit note header records in sequence
order: rollup positions to the next higher debit note number, rolldown to the next
lower one, and the found number is loaded into the debit note number field for
validation and acceptance.
Source: SPM871.RPG lines 97-121; SPM871FM.DSPF ROLLUP(88)/ROLLDOWN(89).

### BR-007: Accept Is Required To Proceed
Even after a valid, authorised debit note has been entered, the user must press
Cmd 07 (Accept) on the entry screen for processing to continue; any other key
returns to the entry screen.
Source: SPM871.RPG lines 151-155.

### BR-008: Only Voided Invoice Lines Are Creditable
The voided-line list is built by scanning every detail line of the debit note. A
detail line is included only if BOTH of the following hold:
- a credit note detail lookup record exists for that debit note line (lookup file
  SPMCNDL1, keyed by debit note number + line sequence); and
- the matching invoice void record (file SPMIVD, keyed by invoice number + invoice
  sequence) exists and carries a non-zero void amount.
Lines failing either test are silently excluded from the list and from the credit
note.
Source: SPM871.RPG subroutine LDSFLE, lines 276-325.

### BR-009: No Voided Lines, No Credit Note
If the total of the voided-line amounts is zero or less (i.e. no qualifying voided
invoice line was found), the error "There is no invoice voided for this debit note."
is shown and the user is returned to the entry screen. A credit note can never be
created for an empty or negative void total.
Source: SPM871.RPG lines 156-160.

### BR-010: Line Amount And Totals Are Derived From Void Amounts
Each listed line shows the void amount (net), the void GST, and the line credit
amount, which equals void amount plus void GST. The header totals shown on the
confirmation screen are: debit note amount (debit note total including GST), number
of voided lines, and invoice void amount (sum of all line credit amounts). The
credit note's total amount and total GST equal the sums of the line void amounts and
line void GST respectively. Nothing is keyed by the user.
Source: SPM871.RPG subroutine LDSFLE lines 306-316 and subroutine CRTCND/CRTCNH
lines 334-342, 357-358.

### BR-011: Customer Name Resolution (Business Name First)
The customer name shown on the confirmation screen is resolved from the customer
master: if the customer has a business name, it is used; otherwise the customer's
first, last and maiden names are assembled into a full name by the name-assembly
utility ARR004.
Source: SPM871.RPG subroutine LDSFLE lines 250-263.

### BR-012: Student And Course Unit Names Are Displayed Per Line
For each listed line the system displays the student name (from the student master,
assembled via ARR004 from the student's first, last and other names) and the course
unit code/name (via the course master to the course unit master). If a lookup fails,
the corresponding field is shown blank.
Source: SPM871.RPG subroutine LDSFLE lines 278-295.

### BR-013: Credit Note Number Is Auto-Assigned As Highest Plus One
When the credit note header is created, the system scans the credit note header file
from the end and assigns the next credit note number as (highest existing credit
note number + 1); if no credit note exists yet, number 1 is assigned. The number is
not user-selectable.
Source: SPM871.RPG subroutine CRTCNH lines 346-353.

### BR-014: Credit Note Header Content Is Copied From The Debit Note
The credit note header records: the credit note number (BR-013), the school code of
the debit note, the related debit note number, the customer number of the debit note,
the total void amount and total void GST (BR-010), the currency code/description and
the currency rate copied from the debit note header, a print flag initialised to
zero, the system date and time, and the user's internal number as creator.
Source: SPM871.RPG subroutine CRTCNH lines 346-370.

### BR-015: Credit Note Status Lifecycle
The credit note header carries a status code: 'W' (waiting) or 'C' (confirmed).
- A header created because the user entered comments (before any detail lines exist)
  is written with status 'W'.
- A header created while the detail lines are being written (no comment step) is
  written with status 'C'.
- On confirmation the code contains a step that sets status 'C' and updates the
  header, but as written it executes only if the header is NOT found at that step
  (SPM871.RPG lines 210-216); on the normal path the header is present, so a
  comment-created header may remain 'W' after printing. See Technical Observations
  (Known Gaps) -- the intent is unconfirmed from source.
Source: SPM871.RPG lines 362-363 (creation) and lines 210-216 (confirm step).

### BR-016: Comments Are Optional And Replace Previous Comments
From the confirmation screen the user may open the comment entry screen and type up
to 15 comment lines (Cmd 02 adds a new line; blank lines are ignored). Entering a
comment creates the credit note header first (if not yet created, with status 'W'
per BR-015) and stores one comment record per non-blank line. If the user re-opens
comment entry for a credit note that already has comments, the old comment records
are deleted first and replaced by the new lines.
Source: SPM871.RPG subroutine DSPCMT lines 397-433; subroutine COMMT lines 374-393.

### BR-017: Abandoning A Draft Deletes The Unconfirmed Header And Comments
If, after the header (and possibly comments) has been created, the user presses
Cmd 01 (End) on the confirmation screen instead of confirming, the system deletes
the credit note header -- but only if its status is still 'W' -- together with all
its comment records, and returns to the entry screen. A header that has left 'W'
status is not touched.
Source: SPM871.RPG lines 169-188.

### BR-018: Confirmation Writes Details, Prints, And Reports Success
On Cmd 08 (Confirm, shown only when the void total is greater than zero) the system:
1. writes one credit note detail line for every listed line whose credit amount is
   non-zero (each detail records the related debit note number, the debit line
   sequence, the void amount and the void GST), creating the header first if needed
   (BR-013/BR-014);
2. calls the credit note print program SPM870CL with the new credit note number;
3. shows the message "Credit Note created and printed." and returns to the entry
   screen for another credit note.
The internal behaviour of SPM870CL is "Unable to determine from source code."
(not staged).
Source: SPM871.RPG lines 198-223.

### BR-019: Zero-Amount Lines Are Excluded From The Credit Note
During confirmation, a listed line with a zero credit amount does not produce a
credit note detail line. If no listed line qualifies (no detail written), the print
step and the success message are skipped and the program ends.
Source: SPM871.RPG lines 200-208, 209-223.

### BR-020: User Number And Date Handling At Start-Up
At start-up the program chains the menu user preference file with the signed-on
user profile: if found, the user's internal number is taken from that record; if
not found, the internal number is zero. The system date is obtained with century
via DAT508 and re-formatted to day-month-year via DAT507; the day-month-year form
is stamped on the credit note as its creation date.
Source: SPM871.RPG lines 41-60.

## 9. User Stories

(Embedded in full from `SPM871-User-Stories.md`.)

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can create credit notes.
Acceptance criteria:
- The controller obtains the signed-on user profile and calls the school authority
  check (SGM580, group 'SCH', minimum level 1, program name 'SPM871') with the full
  parameter list (user profile, internal user number, user level, program name,
  cancel code, school number, special level).
- If the returned cancel code is not 'OK', the controller ends immediately and no
  screen is shown.
- On success, my internal user number and school number are available to the program
  and the entry screen is displayed.

### US-002 | Pick the debit note by number, search, or roll keys
As a **school administration user**, I want to enter, search or browse to the debit
note number, so that I can target the correct debit note quickly.
Acceptance criteria:
- The debit note number field is the only required input; a zero/blank value is
  rejected with "Debit Note # must be entered."
- A number that does not exist is rejected with "Debit Note # is not valid."
- Cmd 02 opens the debit note search program SPM868 (method 'M'); a found number is
  filled into the field for validation and acceptance.
- The rollup and rolldown keys browse existing debit note numbers in sequence order
  and load the found number into the field.
- After validation, Cmd 07 (Accept) is required to proceed; any other key returns to
  the entry screen.

### US-003 | Be blocked from a debit note of a school I am not authorised for
As a **school administration user**, I want my access restricted to debit notes of
schools I am authorised for, so that I cannot credit another school's debit notes.
Acceptance criteria:
- For every valid debit note, the system runs the cross-school authority check
  (SGM527) with my internal user number and the debit note's school code.
- If I am not authorised, the error "You are not authorised to access this debit
  note." is shown and the debit note cannot be used.
- If I am authorised, processing continues to the acceptance step.

### US-004 | See exactly which invoice lines were voided on the debit note
As a **school administration user**, I want a system-built list of the debit note's
voided invoice lines with amounts, so that I can verify what the credit note will
reverse before confirming.
Acceptance criteria:
- On Accept, the system scans all detail lines of the debit note.
- A line is listed only if it has a matching credit-note-detail lookup record AND a
  matching invoice void record with a non-zero void amount.
- Each listed line shows: line number, student number, student name, course unit,
  invoice number, item year-month, and the line credit amount (void amount plus void
  GST).
- The confirmation screen header shows: debit note number, batch number, customer
  number, customer name (business name, or the assembled full name when no business
  name exists), debit note amount (total including GST), number of voided lines, and
  the invoice void amount (sum of line credit amounts).
- Line amounts and totals are computed by the system; the user cannot edit them.

### US-005 | Be told when the debit note has no voided invoices
As a **school administration user**, I want a clear error when nothing on the debit
note has been voided, so that I do not attempt an empty credit note.
Acceptance criteria:
- If the total of the voided-line amounts is zero or less, the error "There is no
  invoice voided for this debit note." is shown and the user is returned to the entry
  screen.
- The Confirm key is shown only when the void total is greater than zero.

### US-006 | Add comments to the credit note before confirming
As a **school administration user**, I want to attach free-text comments to the
credit note, so that the reason for the credit is recorded on the document.
Acceptance criteria:
- Cmd 02 (Comment) on the confirmation screen opens the comment entry screen with up
  to 15 comment lines; Cmd 02 there adds a new line; blank lines are ignored.
- The first non-blank comment causes the credit note header to be created first (in
  "waiting" status) before the comments are stored, one record per line.
- Re-opening comment entry for a credit note that already has comments deletes the
  old comment records and replaces them with the new lines.
- Leaving the comment screen (Cmd 01 or Cmd 07) saves the comments and returns to
  the confirmation screen.

### US-007 | Confirm the credit note and have it printed
As a **school administration user**, I want one Confirm action to create and print
the credit note, so that correction of the debit note is a single controlled step.
Acceptance criteria:
- Cmd 08 (Confirm, shown only when the void total is greater than zero) writes the
  credit note header (auto-numbered as the highest existing credit note number plus
  one) and one detail line per listed line whose credit amount is non-zero.
- Each detail line records the related debit note number, the debit line sequence,
  the void amount and the void GST.
- The header records the school code, related debit note number, customer number,
  total void amount, total void GST, the currency description and rate copied from
  the debit note, the system date and time, and my user number as creator.
- After the detail lines are written, the print program SPM870CL is called with the
  new credit note number (its internal behaviour is "Unable to determine from source
  code." -- program not staged).
- The screen shows "Credit Note created and printed." and returns to the entry
  screen so another credit note can be created in the same session.
- Lines with a zero credit amount produce no detail line; if no line qualifies, the
  print step and success message are skipped and the program ends.

### US-008 | Abandon a draft without leaving a stray record behind
As a **school administration user**, I want to leave the confirmation screen without
confirming, and have any draft cleaned up, so that I do not leave unfinished credit
notes in the system.
Acceptance criteria:
- Cmd 01 (End) on the confirmation screen returns to the entry screen with all
  working totals and subfiles cleared for a new debit note.
- If a credit note header was already created (because I had entered comments) and
  its status is still "waiting" ('W'), the header and all its comment records are
  deleted.
- A header that is no longer in "waiting" status is not deleted by this action.
- Cmd 01 (Return) on the entry screen ends the program with nothing created.

## 9A. Embedded ERD (Business View)

(Full content of `SPM871-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Debit Note Header | SPMDNH | Debit note number | The debit note being credited (read; school, customer, batch, totals, currency) |
| Debit Note Detail | SPMDND | Debit note number + line sequence | Lines of the debit note (read; student, course, invoice) |
| Credit Note Detail Lookup | SPMCNDL1 | Debit note number + line sequence | Marks debit note lines that are creditable (read) |
| Invoice Void | SPMIVD | Invoice number + invoice sequence | Void amount and void GST per invoice line (read) |
| Customer | ARCUST | Customer number | Customer name resolution (read) |
| Student | SSTMST | Student number | Student name per line (read) |
| Course Master | SGMCLS | Course line | Course to course unit mapping (read) |
| Course Unit | SGMCCU | Course unit | Course unit code/name shown per line (read) |
| Credit Note Header | SPMCNH | Credit note number | Created: credit note master (status W/C) |
| Credit Note Detail | SPMCND | Credit note number + line sequence | Created: one line per voided debit note line |
| Credit Note Comment | SPMCNM | Credit note number + comment sequence | Created: free-text comment lines |
| Menu User Preference | MENUPRF | User profile | Internal user number for the signed-on profile (read) |
| Menu Control | MENUCTL | Control key 1 | Control record (read) |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CUSTOMER ||--o{ DEBIT_NOTE_HEADER : "billed on"
    DEBIT_NOTE_HEADER ||--o{ DEBIT_NOTE_DETAIL : "has lines"
    DEBIT_NOTE_DETAIL }o--o| STUDENT : "for student"
    DEBIT_NOTE_DETAIL }o--o| COURSE_MASTER : "course of"
    COURSE_MASTER }o--|| COURSE_UNIT : "unit of"
    DEBIT_NOTE_DETAIL ||--o| CREDIT_NOTE_DETAIL_LOOKUP : "marked creditable by"
    DEBIT_NOTE_DETAIL ||--o| INVOICE_VOID : "voided via"
    DEBIT_NOTE_HEADER ||--o| CREDIT_NOTE_HEADER : "credited by"
    CREDIT_NOTE_HEADER ||--o{ CREDIT_NOTE_DETAIL : "has lines"
    CREDIT_NOTE_HEADER ||--o{ CREDIT_NOTE_COMMENT : "commented with"
    CREDIT_NOTE_DETAIL }o--|| DEBIT_NOTE_DETAIL : "covers line"
    CREDIT_NOTE_HEADER }o--|| CUSTOMER : "for customer"

    DEBIT_NOTE_HEADER {
        string DebitNoteNumber
        string SchoolCode
        string CustomerNumber
        string BatchNumber
        amount DebitNoteAmount
        amount DebitNoteGST
        string CurrencyDescription
        amount CurrencyRate
    }
    DEBIT_NOTE_DETAIL {
        string DebitNoteNumber
        string LineSequence
        string StudentNumber
        string CourseLine
        string InvoiceNumber
        string InvoiceSequence
        date LineStartDate
    }
    CREDIT_NOTE_DETAIL_LOOKUP {
        string DebitNoteNumber
        string LineSequence
    }
    INVOICE_VOID {
        string InvoiceNumber
        string InvoiceSequence
        amount VoidAmount
        amount VoidGST
        string ItemYearMonth
    }
    CUSTOMER {
        string CustomerNumber
        string BusinessName
        string FirstName
        string LastName
        string MaidenName
    }
    STUDENT {
        string StudentNumber
        string FirstName
        string LastName
        string OtherName
    }
    COURSE_MASTER {
        string CourseLine
        string CourseUnit
    }
    COURSE_UNIT {
        string CourseUnit
        string CourseUnitName
    }
    CREDIT_NOTE_HEADER {
        string CreditNoteNumber
        string SchoolCode
        string RelatedDebitNoteNumber
        string CustomerNumber
        amount TotalAmount
        amount TotalGST
        string CurrencyDescription
        amount CurrencyRate
        string PrintFlag
        string Status
        date CreationDate
        time CreationTime
        string CreatedByUser
    }
    CREDIT_NOTE_DETAIL {
        string CreditNoteNumber
        string LineSequence
        string RelatedDebitNoteNumber
        string DebitLineSequence
        amount Amount
        amount GST
    }
    CREDIT_NOTE_COMMENT {
        string CreditNoteNumber
        string CommentSequence
        string CommentText
    }
```

### 9A.3 Entity Definitions

Field meanings are documented from call-site usage in the staged RPG; physical file
definitions (DDS) are not staged for these files.

#### 9A.3.1 Debit Note Header (SPMDNH)

| Field | Type | Business meaning |
|---|---|---|
| Debit note number | Numeric | Debit note (key); also the browse key for rollup/rolldown |
| School code | Char | School that owns the debit note (used for the SGM527 check) |
| Customer number | Numeric | Customer billed by this debit note |
| Batch number | Numeric | Batch displayed on the confirmation screen |
| Debit note amount | Amount | Net amount of the debit note |
| Debit note GST | Amount | GST on the debit note; amount + GST is shown as the debit note amount |
| Currency description | Char | Currency text copied to the credit note header |
| Currency rate | Amount | Currency rate copied to the credit note header |

#### 9A.3.2 Debit Note Detail (SPMDND)

| Field | Type | Business meaning |
|---|---|---|
| Debit note number + line sequence | Numeric | Detail line (key) |
| Student number | Numeric | Student the line belongs to |
| Course line | Char | Course key into the course master |
| Invoice number + invoice sequence | Numeric | Invoice the line was raised from (key into the invoice void file) |
| Line start date | Date | Start date shown on the list line |

#### 9A.3.3 Credit Note Detail Lookup (SPMCNDL1)

| Field | Type | Business meaning |
|---|---|---|
| Debit note number + line sequence | Numeric | Key; presence of a record marks the debit note line as creditable |

#### 9A.3.4 Invoice Void (SPMIVD)

| Field | Type | Business meaning |
|---|---|---|
| Invoice number + invoice sequence | Numeric | Key (matched from the debit note detail line) |
| Void amount | Amount | Net voided amount; non-zero required for the line to be listed |
| Void GST | Amount | GST portion of the void; added to the void amount for the line credit amount |
| Item year-month | Numeric | Item year-month shown on the list line |

#### 9A.3.5 Customer (ARCUST)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric | Customer (key) |
| Business name | Char | Used as the customer name when present |
| First / Last / Maiden name | Char | Assembled into the full name by ARR004 when no business name exists |

#### 9A.3.6 Student (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Student (key) |
| First / Last / Other name | Char | Assembled into the student name by ARR004 for display |

#### 9A.3.7 Course Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| Course line | Char | Course (key, matched from the debit note detail line) |
| Course unit | Char | Course unit code (key into the course unit file) |

#### 9A.3.8 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| Course unit | Char | Course unit (key) |
| Course unit name | Char | Course unit code/name shown on the list line |

#### 9A.3.9 Credit Note Header (SPMCNH) -- created

| Field | Type | Business meaning |
|---|---|---|
| Credit note number | Numeric | Auto-assigned as highest existing + 1 (key) |
| School code | Char | Copied from the debit note header |
| Related debit note number | Numeric | The debit note being credited |
| Customer number | Numeric | Copied from the debit note header |
| Total amount | Amount | Sum of the line void amounts |
| Total GST | Amount | Sum of the line void GST |
| Currency description | Char | Copied from the debit note header |
| Currency rate | Amount | Copied from the debit note header |
| Print flag | Numeric | Initialised to zero at creation |
| Status | Char | 'W' (waiting) or 'C' (confirmed); see BR-015 |
| Creation date | Date | System date (day-month-year form) at creation |
| Creation time | Time | System time at creation |
| Created by user | Numeric | The user's internal number |

#### 9A.3.10 Credit Note Detail (SPMCND) -- created

| Field | Type | Business meaning |
|---|---|---|
| Credit note number + line sequence | Numeric | Detail line (key); sequence increments per line |
| Related debit note number | Numeric | Debit note the line came from |
| Debit line sequence | Numeric | Sequence of the covered debit note detail line |
| Amount | Amount | Void amount of the covered line |
| GST | Amount | Void GST of the covered line |

#### 9A.3.11 Credit Note Comment (SPMCNM) -- created

| Field | Type | Business meaning |
|---|---|---|
| Credit note number + comment sequence | Numeric | Comment record (key); sequence taken from the comment line number |
| Comment text | Char | The entered comment line (up to 75 characters per the display file) |

#### 9A.3.12 Menu User Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User profile | Char | Signed-on user profile (key) |
| Internal user number | Numeric | Taken into the user number when the profile is found; zero when not found |

#### 9A.3.13 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key); chained at start-up |

### 9A.4 Relationship Descriptions

- **CUSTOMER -- DEBIT_NOTE_HEADER:** a customer has many debit notes; the debit note
  header carries the customer number and the totals, school, batch and currency that
  the credit note copies.
- **DEBIT_NOTE_HEADER -- DEBIT_NOTE_DETAIL:** a debit note has many detail lines, each
  identifying a student, a course line and the invoice it was raised from.
- **DEBIT_NOTE_DETAIL -- STUDENT / COURSE_MASTER -- COURSE_UNIT:** each line resolves
  its student name (student master, via ARR004) and its course unit code/name (course
  master to course unit master); failures leave the fields blank.
- **DEBIT_NOTE_DETAIL -- CREDIT_NOTE_DETAIL_LOOKUP:** the lookup file, keyed by debit
  note number + line sequence, marks which debit note lines are creditable.
- **DEBIT_NOTE_DETAIL -- INVOICE_VOID:** each line's invoice number + invoice
  sequence is chained to the invoice void file; only lines with a void record and a
  non-zero void amount are listed and credited.
- **DEBIT_NOTE_HEADER -- CREDIT_NOTE_HEADER:** a debit note is credited by at most
  one credit note in this module (one credit note per run; the header records the
  related debit note number).
- **CREDIT_NOTE_HEADER -- CREDIT_NOTE_DETAIL -- DEBIT_NOTE_DETAIL:** each credit note
  detail line covers exactly one debit note detail line and carries its void amount
  and void GST back to the credit note.
- **CREDIT_NOTE_HEADER -- CREDIT_NOTE_COMMENT:** a credit note may carry zero or more
  comment lines; re-entering comments replaces the existing set.

### 9A.5 Key Design Notes

- Writes are limited to the three credit note files (header, detail, comment); all
  debit note, invoice, customer, student and course files are read-only.
- The credit note detail lookup file (SPMCNDL1) is the eligibility gate together with
  the invoice void file; its maintenance program is not staged, so the rule that
  creates lookup records is "Unable to determine from source code."
- The voided-line list is a derived, in-session subfile (display file SCRN4), not a
  stored entity.
- The credit note header and detail use the same numeric key style; detail sequences
  restart at 1 per credit note and increment per line.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Debit note number must not be zero/blank | 01 |
| V02 | Debit note number must exist in the debit note header file | 02 |
| V03 | User must be authorised for the debit note's school (SGM527) | 05 |
| V04 | Total of voided invoice lines must be greater than zero | 04 |
| V05 | Cmd 07 (Accept) required on the entry screen to proceed | (no message) |
| V06 | Cmd 08 (Confirm) available only when the void total is greater than zero | (key not shown) |

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Debit note reference | Entry screen | The debit note to be credited (number only) |
| Voided line list | In-session subfile (SCRN4) | System-built list of creditable lines with amounts |
| Credit note draft | SPMCNH (+ SPMCNM) | Header created at comment step, status 'W', deletable |
| Credit note (confirmed) | SPMCNH + SPMCND (+ SPMCNM) | Auto-numbered credit note handed to the printer |
| Print request | SPM870CL call | Credit note number passed to the print program |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SPM871FM | Display | read/write | All six screens (section 14) |
| MENUPRF | Disk | read (chain by user profile) | Internal user number at start-up |
| MENUCTL | Disk | read (chain control key 1) | Control record |
| SPMDNH | Disk | read (chain, setll, read, readp) | Debit note header; validation and browse |
| SPMDND | Disk | read (setll, read) | Debit note detail lines |
| SPMCNDL1 | Disk | read (chain by debit note key) | Creditable-line eligibility lookup |
| SPMIVD | Disk | read (chain by invoice key) | Void amount/GST per invoice line |
| ARCUST | Disk | read (chain) | Customer business name / name parts |
| SSTMST | Disk | read (chain) | Student name parts |
| SGMCLS | Disk | read (chain) | Course to course unit |
| SGMCCU | Disk | read (chain) | Course unit name |
| SPMCNH | Disk | update/write (write, chain, readp, update, delete) | Credit note header |
| SPMCND | Disk | output (write) | Credit note detail lines |
| SPMCNM | Disk | update (write, setll, read, delete) | Credit note comments |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters the debit note number on SCRN1; Cmd 02 (SPM868) and the
   roll keys feed the number; the user presses Cmd 07 (Accept), optionally Cmd 02
   (Comment) on SCRN5, then Cmd 08 (Confirm).
2. **Validation:** debit note existence (SPMDNH), cross-school authority (SGM527),
   void total gate (derived).
3. **Derivation:** debit note header -> customer name (ARCUST + ARR004), batch,
   totals; debit note detail lines -> student name (SSTMST + ARR004), course unit
   (SGMCLS -> SGMCCU), eligibility (SPMCNDL1), void amounts (SPMIVD) -> SCRN4
   subfile rows and the void totals.
4. **Credit note build:** next credit note number (SPMCNH read-from-end scan) ->
   header (SPMCNH) with school, debit note reference, customer, totals, currency,
   date/time/user -> detail lines (SPMCND) for non-zero-amount listed lines ->
   comments (SPMCNM) from the comment step.
5. **Output:** SPM870CL called with the credit note number (print; behaviour
   "Unable to determine from source code."); success message 03 on screen; program
   returns to the entry screen.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry screen

| Field (business) | Behaviour |
|---|---|
| Date / Time banner | System date (YMD display form) and time (display only) |
| Title | "Create Credit Note -" |
| Debit note # | Editable, blocking (EDTCDE Z); the only required input |
| Cmd 02 = Search Debit Note # | Opens SPM868 (method 'M') and fills the field |
| Cmd 07 = Accept | Validates and proceeds to the confirmation screen |
| Cmd 01 = Return | Ends the program |
| Error line | Messages 01/02/04/05 (section 10) |
| Keys | Cmd01, Cmd02, Cmd07, rollup, rolldown |

### 14.2 SCRN3/SCRN4 -- Confirmation screen with void line list

| Field (business) | Behaviour |
|---|---|
| Debit note # / Batch # / Customer # | Display from the debit note header |
| Customer name | Display (business name or assembled full name) |
| Debit note amount | Display (net + GST of the debit note) |
| No. of students | Display (count of voided lines) |
| Invoice void amount | Display (sum of line credit amounts) |
| Void line rows (subfile, 11 per page) | Line no, student #, student name, course unit, invoice #, item year-month, void amount (line credit amount) -- all display |
| Cmd 08 = Confirm | Shown only when the void total is greater than zero; writes and prints |
| Cmd 02 = Comment | Shown only when the void total is greater than zero; comment entry |
| Cmd 01 = End | Draft cleanup (BR-017), back to entry |
| Keys | Cmd01, Cmd02 (cond.), Cmd08 (cond.), "Roll Keys to Page" |

### 14.3 SCRN5 -- Confirm backboard

Shows the Return / Confirm / Comment hints and the "Roll Keys to Page" notice behind
the confirmation subfile.

### 14.4 SCRN6/SCRN7/SCRN8 -- Comment entry

| Field (business) | Behaviour |
|---|---|
| Comment rows (subfile, 14 per page) | Line number (display), comment text (editable, max 75 chars, letters allowed) |
| Cmd 02 | Adds a new blank comment line |
| Cmd 01 / Cmd 07 | Saves the comments (replacing any previous set) and returns to the confirmation screen |
| Error line (SCRN8) | Display on the comment backboard |

## 15. Reports

The staged program itself uses no printer file; printing is delegated to program
SPM870CL (not staged) which receives the new credit note number. The credit note
layout, form and printer selection are "Unable to determine from source code."
The display file carries the PRINT keyword, but no print routine is invoked in the
staged SPM871 source other than the SPM870CL call.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SPM871CL | School user authority check ('SCH', level 1, PRGNM 'SPM871') | Available (CTLSRC) |
| 2 | SPM871 | SPM871CL | Main program (no parameters) | Available (staged) |
| 3 | SPM868 | SPM871 | Debit note search (Cmd 02, method 'M', returns debit note number) | Available (staged) |
| 4 | SGM527 | SPM871 | Cross-school authority check (user # vs debit note school) | Available (_SUBPROGRAMS) |
| 5 | DAT508 | SPM871 | System date with century | Available (_SUBPROGRAMS) |
| 6 | DAT507 | SPM871 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| 7 | ARR004 | SPM871 | Full-name assembly (customer, student names) | Available (_SUBPROGRAMS) |
| 8 | SPM870CL | SPM871 | Credit note print (called with the new credit note number) | Not found |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SPM871FM | SCRN1, SCRN3 (SFLCTL), SCRN4 (SFL), SCRN5, SCRN6 (SFLCTL), SCRN7 (SFL), SCRN8 | SPM871 |

## 17. Error Handling

- All validation failures (01, 02, 04, 05) raise a numbered message on the error
  line and return the user to the entry screen; no data is created at that stage and
  nothing is lost on re-entry.
- The success message 03 ("Credit Note created and printed.") is shown
  unconditionally after the SPM870CL call returns; there is no check of the print
  result in the staged source.
- Draft cleanup on Cmd 01 (End) is guarded by the header status ('W' only), so a
  confirmed or externally altered header can never be deleted by this module.
- The SGM580 auth failure path in the controller is a silent exit (no message, no
  logging visible in the staged controller).
- No error handling is visible around the SPM870CL call; failure behaviour is
  "Unable to determine from source code."

## 18. Security

- Entry gate: SGM580 with group 'SCH', minimum level 1, PRGNM 'SPM871' (the
  controller calls the main program's name; no program-name mismatch). Full PARM
  list: 'SCH', signed-on user profile (RTVUSRPRF), 1, internal user number
  (in/out), user level (out), 'SPM871', cancel code (out, 2 chars), school number
  (out, 3 digits), special level (out, 1 digit). A non-'OK' cancel code ends the
  program silently.
- School scope: SGM527 cross-school check on every debit note used (user's internal
  number vs the debit note's school code); failure shows error 05.
- Audit: the credit note header records the creating user's internal number, the
  creation date and time.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S632 School Credit Note Creation] --> L2[Level 2: SPM871CL controller]
    L2 --> L3a[SGM580 auth gate]
    L2 --> L3b[SPM871 main program]
    L3b --> L4a[SPM868 debit note search]
    L3b --> L4b[SGM527 cross-school authority]
    L3b --> L4c[DAT508 system date with century]
    L3b --> L4d[DAT507 date format conversion]
    L3b --> L4e[ARR004 name assembly]
    L3b --> L4f[SPM870CL credit note print]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S632 | 1 |
| 2 | SPM871CL | 1 |
| 3 | SGM580, SPM871 | 2 |
| 4 | SPM868, SGM527, DAT508, DAT507, ARR004, SPM870CL | 6 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be rendered separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S632] --> CLP[SPM871CL controller]
    CLP --> A1[SGM580 auth]
    CLP --> P[SPM871 main program]
    P --> B1[SPM868 debit note search]
    P --> B2[SGM527 cross-school authority]
    P --> B3[DAT508 system date]
    P --> B4[DAT507 date convert]
    P --> B5[ARR004 name assembly]
    P --> B6[SPM870CL print]
    P --> F1[SPM871FM display file]
    P --> F2[MENUPRF, MENUCTL control files]
    P --> F3[SPMDNH, SPMDND debit note files]
    P --> F4[SPMCNDL1, SPMIVD eligibility and void files]
    P --> F5[ARCUST, SSTMST, SGMCLS, SGMCCU name lookups]
    P --> F6[SPMCNH, SPMCND, SPMCNM credit note files]
```

## 21. Logical Architecture

- **Presentation:** 5250 display screens (SCRN1 entry; SCRN3/4 confirmation overlay
  with 11-row subfile; SCRN5 backboard; SCRN6/7 comment subfile; SCRN8 backboard).
- **Business logic:** single OPM RPG program (SPM871) implementing validation, void
  line list build, name lookups, credit note numbering, header/detail/comment writes
  and the print hand-off.
- **Control/orchestration:** OPM CL controller (SPM871CL) owning only the
  SGM580 authorisation gate; no work-file lifecycle.
- **Data:** read-only master data (debit note, invoice void, lookup, customer,
  student, course) plus the three credit note files as the write targets.
- **External:** printing performed by SPM870CL (not staged).

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- 458-line fixed-format OPM RPG with a GOTO/TAG main loop (START, SCR01, SCR02,
  SCR03/ENDSC3 tags) plus 6 subroutines; control flow is indicator-heavy.
- The confirm path interleaves subfile chaining, header creation, detail writing,
  the status step and the print call in a short block (lines 198-223) with no
  transactional guard or print-result check.

### 23.2 Notable Patterns

- Shared SGM580 + SGM527 auth pair (entry gate + per-record school scope) as used
  across the SPM school billing family.
- Credit note numbering by read-from-end scan (highest + 1) -- a shared pattern with
  the sibling debit note creation module.
- Draft-lifecycle pattern: header created early (at the comment step) in 'W' status
  with guarded deletion on abandon ('W' only).
- Subfile-based derived list (void lines) built in a dedicated subroutine (LDSFLE)
  and reused unmodified by the confirm loop via subfile chaining.

### 23.3 Missing Documentation

- SPM870CL: not staged -- print layout, printer selection and any header print-flag
  update are "Unable to determine from source code."
- SPMCNDL1 maintenance: the program that creates credit note detail lookup records is
  not staged; the eligibility business rule behind the lookup is unconfirmed.
- Physical file definitions (DDS) are not staged for any permanent file; field
  meanings are documented from call-site usage only.
- The business purpose of the MENUCTL control record chained at start-up is not
  evident from the staged source (the chained control values are not visibly used
  beyond the screen banners).

### 23.4 Commented-out / removed code (Modification History)

No commented-out source statements (column 7 dash) were found in the staged
SPM871.RPG, SPM871CL.CLP or SPM871FM.DSPF.

| Item | Detail |
|---|---|
| SPM871.RPG header | Created by Tay Lai Hoon Janice, 10/06/2005, "Yamaha Req: Create School Credit Note"; no dated change lines follow |
| SPM871CL.CLP header | No change history present |
| SPM871FM.DSPF | Record formats carry 1991 origin timestamps (VINCENT, REL R03M00, 5728-PW1) re-saved 10-30/06/2005 (TAYLH, REL V5R2M0): the display file was evidently copied from a 1991 base application for this 2005 module; residual screen text "Create Customer Credit Note -" on the confirmation screen reflects that origin |

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SPM871FM | Display file (staged) | Available |
| MENUPRF | Menu user preference | Available (CTLSRC) |
| MENUCTL | Menu control | Available (CTLSRC) |
| SPMDNH | Debit note header | Not found (no staged DDS; used read-only) |
| SPMDND | Debit note detail | Not found (no staged DDS; used read-only) |
| SPMCNDL1 | Credit note detail lookup | Not found (no staged DDS; used read-only) |
| SPMIVD | Invoice void | Not found (no staged DDS; used read-only) |
| ARCUST | Customer master | Not found (no staged DDS; used read-only) |
| SSTMST | Student master | Not found (no staged DDS; used read-only) |
| SGMCLS | Course master | Not found (no staged DDS; used read-only) |
| SGMCCU | Course unit master | Not found (no staged DDS; used read-only) |
| SPMCNH | Credit note header | Not found (no staged DDS; write target) |
| SPMCND | Credit note detail | Not found (no staged DDS; write target) |
| SPMCNM | Credit note comment | Not found (no staged DDS; write target) |

(Physical file definitions are not staged in this folder; availability marks reflect
staged source. File layouts documented only where fields are referenced in the
staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (CTLSRC) |
| SPM871 | Available (staged) |
| SPM868 | Available (staged) |
| SGM527 | Available (_SUBPROGRAMS) |
| DAT508 | Available (_SUBPROGRAMS) |
| DAT507 | Available (CTLSRC) |
| ARR004 | Available (_SUBPROGRAMS) |
| SPM870CL | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM871FM | Available (staged) |

### A.4 Printer Files

None used directly by the staged program; printing delegated to SPM870CL (not
staged).

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 8 external program references: 7 Available (SGM580, SPM871, SPM868, SGM527, DAT508,
  DAT507, ARR004) and 1 Not found (SPM870CL).
- 1 display file staged; 0 printer files.
- 13 database files referenced; only the display file and the two CTL files are
  staged as definitions.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM871CL.CLP | 31 | 01_SOURCE_FILE/SPM871CL_School_Credit_Note_Creation/SPM871CL.CLP |
| SPM871.RPG | 458 | 01_SOURCE_FILE/SPM871CL_School_Credit_Note_Creation/SPM871.RPG |
| SPM871FM.DSPF | 208 | 01_SOURCE_FILE/SPM871CL_School_Credit_Note_Creation/SPM871FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SPM871CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, 'SPM871') | _SUBPROGRAMS (SGM580.rpg) |
| SPM871 | Main program (no parameters) | This module folder |

### D.2 SPM871 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| SPM868 | Debit note search (Cmd 02, method 'M', returns debit note number) | 01_SOURCE_FILE/SPM868_School_Debit_Note_Enquiry |
| SGM527 | Cross-school authority check (user # vs debit note school) | _SUBPROGRAMS (SGM527.rpg) |
| DAT508 | System date with century | _SUBPROGRAMS (DAT508.rpg) |
| DAT507 | DMY/YMD date conversion | _SUBPROGRAMS (DAT507.rpg) / CTLSRC |
| ARR004 | Full-name assembly (customer, student) | _SUBPROGRAMS (ARR004.rpg) |
| SPM870CL | Credit note print (with the new credit note number) | Not found |
