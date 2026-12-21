# School Credit Note Creation
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S632 | Primary Program: SPM871 | Controller: SPM871CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **School Credit Note
Creation** module (menu S632). The module lets a school administration user create a
customer credit note against an existing school debit note, but only for the invoice
lines on that debit note that have been voided (cancelled) afterwards. The system
lists the voided invoice lines automatically, the user reviews them (and may add
comments), confirms, and the confirmed credit note is printed.

The content is derived strictly from the staged source:

- `SPM871CL.CLP` (controller, 31 lines)
- `SPM871.RPG` (main program, 458 lines)
- `SPM871FM.DSPF` (display file, 6 record formats: SCRN1, SCRN3, SCRN4, SCRN5, SCRN6, SCRN7, SCRN8)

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

**School Credit Note Creation** is an invoicing correction module of the Music School
Administration System. Its purpose is to issue a customer credit note that reverses
the value of invoice lines that were voided after a school debit note had already been
created.

Typical flow:

1. The user enters (or searches) the debit note number of the debit note to be
   credited.
2. The system validates the debit note, checks the user's authority for the debit
   note's school, and, on Accept, scans the debit note's detail lines.
3. Only detail lines that (a) have a matching credit-note-detail lookup record and
   (b) have a matching invoice void record with a non-zero void amount are listed on
   the confirmation screen, together with the void amount, void GST, student, course
   unit and invoice number.
4. The user may add free-text comments (up to 15 lines), then presses Confirm.
5. On confirmation the system auto-assigns the next credit note number, writes the
   credit note header and detail lines, and calls the credit note print program
   (SPM870CL). The screen reports "Credit Note created and printed."

Key characteristics:

- The credit note amount is never keyed by the user; it is derived entirely from the
  voided invoice lines (void amount plus void GST per line).
- A debit note with no voided invoice lines cannot be credited (hard error).
- Credit note numbers are assigned sequentially as (highest existing credit note
  number + 1).
- If the user abandons a draft (header created but not confirmed and still in
  "Waiting" status), the draft header and comments are deleted.

## 2. How to Access This Module

- Menu S632 "School Credit Note Creation" calls controller program **SPM871CL**.
- The controller retrieves the signed-on user profile and runs the standard
  school-user authorisation check (program SGM580, group 'SCH', minimum access level
  1, program name 'SPM871'). The exact parameter list is: group 'SCH', user profile,
  minimum level 1, internal user number (returned), user level (returned), program
  name 'SPM871', cancel code (returned), school number (returned), special level
  (returned). If the returned cancel code is not 'OK', the controller ends
  immediately without any message.
- The controller then calls program **SPM871** with no parameters. SPM871 presents
  the entry screen, performs all validation, builds the voided-line list, and on
  confirmation writes the credit note and calls the print program.
- No temporary work files are created by the controller (unlike the SMS family
  modules); the module works directly against the permanent debit note and credit
  note files.

## 3. User Stories

Full stories with acceptance criteria are in `SPM871-User-Stories.md`.

- US-001 | Be authorised as a school user before the module runs
- US-002 | Pick the debit note by number, search, or roll keys
- US-003 | Be blocked from a debit note of a school I am not authorised for
- US-004 | See exactly which invoice lines were voided on the debit note
- US-005 | Be told when the debit note has no voided invoices
- US-006 | Add comments to the credit note before confirming
- US-007 | Confirm the credit note and have it printed
- US-008 | Abandon a draft without leaving a stray record behind

## 4. Business Rules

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

## 5. Process Flow

### 5.1 Narrative

The controller gates the user through the 'SCH' level-1 authority check and runs the
main program. The user enters the debit note number (typed, via the SPM868 search,
or by rollup/rolldown). The number must be present, must exist, and the user must be
authorised for the debit note's school. On Cmd 07 (Accept) the program scans the
debit note detail lines and lists the lines that have both a credit-note-detail
lookup record and a non-zero invoice void record. If the void total is not positive,
the module stops with the "no invoice voided" error. Otherwise the confirmation
screen shows the void line list with the customer, debit note total, student count
and void total. The user may add comments (which creates the draft header in 'W'
status), end with Cmd 01 (draft header and comments deleted if still 'W'), or press
Cmd 08 (Confirm). Confirmation writes the detail lines (non-zero amount only),
calls the print program with the new credit note number, shows the success message
and returns to the entry screen.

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

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Debit note number must not be zero/blank | 01 |
| V02 | Debit note number must exist in the debit note header file | 02 |
| V03 | User must be authorised for the debit note's school (SGM527) | 05 |
| V04 | Total of voided invoice lines must be greater than zero | 04 |
| V05 | Cmd 07 (Accept) required on the entry screen to proceed | (no message) |
| V06 | Cmd 08 (Confirm) available only when the void total is greater than zero | (key not shown) |

## 7. Data Entities

Business entity names and their roles in this module (physical file names in
parentheses; full definitions in `SPM871-ERD.md`):

| Business Entity | Physical File | Role |
|---|---|---|
| Debit Note Header | SPMDNH | The debit note being credited (school, customer, batch, totals, currency) |
| Debit Note Detail | SPMDND | Lines of the debit note (student, course, invoice) |
| Credit Note Detail Lookup | SPMCNDL1 | Marks debit note lines that are creditable (debit note number + line seq) |
| Invoice Void | SPMIVD | Void amount and void GST per invoice line |
| Customer | ARCUST | Customer name resolution (business name or full name) |
| Student | SSTMST | Student name per line |
| Course Master | SGMCLS | Course to course unit mapping |
| Course Unit | SGMCCU | Course unit code/name shown per line |
| Credit Note Header | SPMCNH | Created: credit note with number, school, customer, totals, status |
| Credit Note Detail | SPMCND | Created: one line per voided debit note line |
| Credit Note Comment | SPMCNM | Created: free-text comment lines |
| Menu User Preference | MENUPRF | Internal user number for the signed-on profile |
| Menu Control | MENUCTL | Control record (control key 1) |

## 8. External Interfaces

### 8.1 Programs Called

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SPM871CL | School user authority check ('SCH', level 1, 'SPM871') | Available (CTLSRC) |
| 2 | SPM871 | SPM871CL | Main program (no parameters) | Available (staged) |
| 3 | SPM868 | SPM871 | Debit note search (Cmd 02, method 'M') | Available (staged) |
| 4 | SGM527 | SPM871 | Cross-school authority check (user vs debit note school) | Available (_SUBPROGRAMS) |
| 5 | DAT508 | SPM871 | System date with century | Available (_SUBPROGRAMS) |
| 6 | DAT507 | SPM871 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| 7 | ARR004 | SPM871 | Full-name assembly (customer and student names) | Available (_SUBPROGRAMS) |
| 8 | SPM870CL | SPM871 | Credit note print (called with the new credit note number) | Not found |

### 8.2 Files

| File | Access | Use |
|---|---|---|
| SPM871FM | Display | All six screens (section 14 of the FS) |
| MENUPRF | Read (chain) | Internal user number for the signed-on profile |
| MENUCTL | Read (chain, control key 1) | Control record |
| SPMDNH | Read (chain, setll/read) | Debit note header and browse |
| SPMDND | Read (setll/read) | Debit note detail lines |
| SPMCNDL1 | Read (chain) | Creditable-line lookup (debit note number + line seq) |
| SPMIVD | Read (chain) | Invoice void amount/GST (invoice number + invoice seq) |
| ARCUST | Read (chain) | Customer business name / name parts |
| SSTMST | Read (chain) | Student name parts |
| SGMCLS | Read (chain) | Course to course unit |
| SGMCCU | Read (chain) | Course unit name |
| SPMCNH | Update (write, update, delete, chain, readp) | Credit note header |
| SPMCND | Output (write) | Credit note detail lines |
| SPMCNM | Update (write, delete, setll/read) | Credit note comments |

## 9. Security and Authorization

- **Entry gate:** SGM580 with group 'SCH', minimum access level 1, program name
  'SPM871' (the controller passes its called program's name; no program-name
  mismatch). Parameter list: 'SCH', signed-on user profile, 1, internal user number
  (in/out), user level (out), 'SPM871', cancel code (out), school number (out),
  special level (out). A non-'OK' cancel code ends the program silently (no
  on-screen message).
- **School scope:** SGM527 cross-school check for every debit note used: the user's
  internal number is tested against the school code recorded on the debit note
  header. Failure shows error 05.
- **Audit:** the credit note header records the creating user's internal number, the
  creation date and time.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 10. Error Messages

| # | Message text | Triggered when |
|---|---|---|
| 01 | Debit Note # must be entered. | Debit note number is zero/blank on the entry screen |
| 02 | Debit Note # is not valid. | Debit note number not found in the debit note header file |
| 03 | Credit Note created and printed. | Confirmation complete (success message) |
| 04 | There is no invoice voided for this debit note. | Void total of the debit note's lines is zero or less |
| 05 | You are not authorised to access this debit note. | SGM527 cross-school check failed |

All failures (01, 02, 04, 05) leave the user on the entry screen with the message on
the error line; no partially created data is left behind at that stage.

## 11. Known Gaps and Business Risks

- **SPM870CL (print program) is not staged.** The credit note layout, printer used,
  and whether the print flag on the header is updated by the printer are "Unable to
  determine from source code." The success message ("created and printed") is shown
  unconditionally after the print call returns, without a check of the print result.
- **Status-update branch on confirmation appears dormant.** As written, the step that
  sets the credit note status to 'C' executes only if the header is NOT found at the
  update point (SPM871.RPG lines 210-216). On the normal path the header exists, so
  a header created through the comment step (initial status 'W', BR-015/BR-016) may
  still read 'W' after confirmation and printing. Whether this is an inversion of the
  intended found/not-found branch cannot be confirmed from source.
- **Credit note numbering is a read-from-end scan** (highest + 1). Concurrent credit
  note creation by two users could in principle assign the same number; no locking
  is visible in the staged source.
- **Physical file definitions (DDS) are not staged** for SPMDNH, SPMDND, SPMIVD,
  SPMCND, SPMCNDL1, SPMCNH, SPMCNM, ARCUST, SSTMST, SGMCLS, SGMCCU; field meanings
  are documented from call-site usage only.
- The entry screen offers no debit-note-level summary (customer, total) before
  Accept; the user only sees the full picture on the confirmation screen.

## 12. Considerations for Modernisation

- Replace the read-from-end credit note numbering with a sequence or
  concurrency-safe allocation.
- Reconcile the credit note status lifecycle (BR-015): confirm the intended
  'W' to 'C' transition on confirmation and correct the found/not-found branch if it
  is an inversion.
- Check the print program's return status before showing "Credit Note created and
  printed." (SPM870CL not staged).
- The display file carries 1991 origin timestamps (see Modification History); the
  screen text "Create Customer Credit Note -" on the confirmation screen still says
  "Customer" although the menu is school-scoped.
- Menu user preference chaining falls back to internal user number zero when the
  profile is missing; downstream audit (creator field) would then record zero.

## 13. Modification History

Source header history (as staged):

| Item | Detail |
|---|---|
| SPM871.RPG header | Created by Tay Lai Hoon Janice, 10/06/2005. "Yamaha Req: Create School Credit Note." No dated change lines follow the header. |
| SPM871CL.CLP header | No change history present in the staged controller. |
| SPM871FM.DSPF timestamps | Original format timestamps from 15-17/05/1991 (user VINCENT, REL R03M00) are preserved inside the record formats, and the file was re-saved 10, 13, 16 and 30/06/2005 (user TAYLH, REL V5R2M0). The display file was evidently copied from a 1991 base application and re-stamped for this 2005 module. |

**Commented-out code:** no commented-out source statements (column 7 dash) were
found in the staged SPM871.RPG, SPM871CL.CLP or SPM871FM.DSPF; nothing to report.
