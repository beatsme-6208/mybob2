# Re-print School Debit Note
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S636 | Primary Program: SPM876 | Controller: SPM876CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Re-print School
Debit Note** module (menu S636). The module lets an authorised school user locate a
previously created school debit note, review its summary (school, customer, batch,
student count, status, re-print count and amounts), and re-print the debit note. On
confirmation the system stamps the header with the re-print date, time and user,
increments the re-print count, and hands the debit note number to the print program
(SPM869CL), then confirms on screen that the debit note has been printed.

The content is derived strictly from the staged source:

- `SPM876CL.CLP` (controller, 27 lines)
- `SPM876.RPG` (main program, 297 lines)
- `SPM876FM.DSPF` (display file, 3 record formats: SCRN1, SCRN2, SCRN3)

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

**Re-print School Debit Note** is a re-print module of the Music School Administration
System. School debit notes are created by the separate debit note creation module
(S631, program SPM865). When a debit note needs to be re-issued (for example because
the original was lost or mis-filed), the school administration user:

1. Enters the debit note number, or uses Cmd 02 to search for it with the School
   Debit Note Enquiry program (SPM868, called in mode 'M').
2. Reviews the debit note shown on screen: the summary (school code and name,
   customer number and name, batch number, number of students, debit note status,
   current re-print count, and the debit note total amounts) and the detail lines
   in the subfile (with the per-line invoice year/month, outstanding and void
   amounts).
3. Optionally opens the related credit note with Cmd 03 (view program SPM875).
4. Confirms the re-print with Cmd 08. The debit note status must be 'C'; the
   re-print count is incremented, the header is stamped with the current date, time
   and the acting user, the print program (SPM869CL) is called with the debit note
   number, and the confirmation message "Debit Note printed." is shown.
5. Returns with Cmd 01 to end the session without re-printing.

State of the staged source: the per-line debit note detail display is active. The
detail lines are read, totalled and written to the subfile, and the per-line invoice
lookup (year/month reference, outstanding amount, void amount) fills the invoice
columns. When the first line is found the detail-loaded flag is set, which displays
the subfile and the Cmd 03 / Cmd 08 command keys. See BR-007 and BR-012.

## 2. How to Access This Module

- Menu S636 "Re-print School Debit Note" calls controller program **SPM876CL**. The
  menu CSV row (636, Re-print School Debit Note, SPM876CL, no parameter, staged) does
  not name a specific calling menu or option number.
- The controller first runs the standard school-user authorisation check (program
  SGM580, group 'SCH', minimum access level 1). Note: the program name passed to
  SGM580 is **'SPM865'** -- the debit note creation program name -- not 'SPM876'.
  If the check does not return 'OK', the controller ends without running the module.
- The controller then calls program **SPM876** with no parameters. The main program
  re-derives the acting user's number from the menu user file (MENUPRF) by the
  signed-in user ID, loads the menu control value and the screen date, and presents
  the single-screen enquiry/re-print loop.

## 3. User Stories

Full stories with acceptance criteria are in `SPM876-User-Stories.md`.

- US-001 | Be authorised as a school user before the module runs
- US-002 | Have my user identity applied automatically to any re-print
- US-003 | Locate a debit note by number or by searching
- US-004 | Be told when a debit note number is missing or does not exist
- US-005 | Only see debit notes I am authorised for (cross-school check)
- US-006 | See the debit note summary (school, customer, batch, status, counts, totals)
- US-007 | View the related credit note for the debit note
- US-008 | Re-print only a debit note in the required status
- US-009 | Confirm a re-print and see that it was printed
- US-010 | Leave the module without re-printing anything

## 4. Business Rules

### BR-001: School User Authentication Required
Before any module processing, the controller checks the signed-in user profile
against the school user authority table using the 'SCH' group at minimum access
level 1. The program name passed to the check is 'SPM865' (the debit note creation
program), not 'SPM876'. If the check does not return 'OK', the controller exits
immediately and the module never runs.
Source: SPM876CL.CLP lines 4-19 (DCL MINLVL 1, PRGNM 'SPM865'; RTVUSRPRF; CALL SGM580
'SCH' ... ; IF CANCOD NE 'OK' GOTO END).

### BR-002: The Controller Passes Nothing To The Main Program; The User Is Re-derived
The controller calls the main program without parameters; the authorisation results
(internal user number, school number) obtained from SGM580 are not passed on. The
main program instead looks up the signed-in user ID in the menu user file (MENUPRF)
and takes the user number from that record (zero when the user has no menu user
record). This user number is used for the school-authority check and is stamped on
the debit note header when a re-print is confirmed.
Source: SPM876CL.CLP line 25 (CALL PGM(SPM876) with no PARM); SPM876.RPG lines 39-41
(QUSER CHAINMENUPRF; record found -> user number taken from the menu user record;
not found -> user number set to zero).

### BR-003: A Debit Note Number Must Be Entered
After every screen entry, the program requires a debit note number. If the debit
note field is zero/blank, the message "Debit Note # must be entered." is shown and
the debit note field is highlighted for re-entry.
Source: SPM876.RPG lines 88-91 (WPDNUM IFEQ *ZEROS -> error 01, SETON 20, GOTO SCR01); SPM876FM.DSPF lines 94-96 (field highlighted on error).

### BR-004: The Debit Note Must Exist
The entered debit note number must resolve to a debit note header record. If it
cannot be found, the message "Debit Note # is not valid." is shown and the user
returns to the screen to correct the number.
Source: SPM876.RPG lines 93-98 (CHAIN SPMDNH; not found -> error 02, GOTO SCR01).

### BR-005: The User Must Be Authorised For The Debit Note's School
For the found debit note, the program checks the acting user's authority for the
school that owns the debit note (school code taken from the debit note header). If
the user is not authorised, the message "You are not authorised to view this debit
note." is shown. The check is re-run on every screen pass, not only when the debit
note changes.
Source: SPM876.RPG lines 101-111 (CALL SGM527 with user number, debit note school code, returns Y-OK/N-Err; result NE 'Y' -> error 03).

### BR-006: The Debit Note Summary Is Displayed On Screen
When a valid, authorised debit note is loaded, the screen shows: batch number,
customer number and customer name (the customer's business name where present,
otherwise the customer's name built from the name parts via the name-build utility
ARR004), school code and school name (school master), number of students on the
debit note, current re-print count, debit note status, the detail lines listed in
the subfile, and the debit note totals (total amount accumulated from the lines;
outstanding and void amounts from the per-line invoice lookups).
Source: SPM876.RPG subroutine NEWOPT (lines 163-199): header field copies, CHAIN TBLSTR -> school name, CHAIN ARCUST -> business name or ARR004 name build; subroutine LDSFLE (lines 203-254) for the subfile rows and totals; SPM876FM.DSPF SCRN1 and SCRN2 fields.

### BR-007: Detail Lines Are Read, Totalled And Displayed On The Subfile
For each debit note detail line the program reads the student number (with the
student's name built via ARR004), the class number (with the course unit name looked
up through the class master and course unit master), the invoice number/sequence,
the destination flag, and the item amount plus GST. The item amount plus GST is
accumulated into the on-screen debit note total. Per line the program chains the
invoice detail file (SPMIVD) by invoice number and sequence; when the invoice line
is found, the row's year/month reference, the outstanding amount (balance plus GST)
and the void amount (void plus GST) are filled, and these are added to the on-screen
outstanding and void totals (a line without a matching invoice line adds zero). The
detail-loaded flag is set when the first line is found, the row counter increments,
and the row is written to the subfile, which is then displayed. Note on the staged
source: the lines covering the invoice lookup, the flag, the row write and the loop
close (L235-L250) carry a column-4 '|' change marker in the sequence-number area
(columns 1-5) with column 7 blank, so they are active code, not commented-out code.
Source: SPM876.RPG subroutine LDSFLE (lines 203-254): line fields 208-233, totals
231-233, SPMIVD lookup 235-244, outstanding/void totals 242-243, detail-loaded flag
(SETON 51) 245, row counter/write/reset 246-248, loop close (ENDDO) 250.

### BR-008: The Debit Note Can Be Searched Via Debit Note Enquiry (Mode 'M')
Cmd 02 opens the School Debit Note Enquiry program (SPM868) in mode 'M', starting
from a zero debit note number. If the enquiry returns a zero (no selection), the
screen is simply redisplayed with the previous value; otherwise the selected debit
note number is loaded and its summary is refreshed.
Source: SPM876.RPG lines 73-83 (KB -> CALL SPM868 PARM debit note number, 'M'; zero -> GOTO SCR01; else load number, EXSR NEWOPT).

### BR-009: The Related Credit Note Can Be Viewed (Cmd 03)
Cmd 03 opens the view program SPM875 with the current debit note number so the
related credit note can be viewed. SPM875 is not staged; its screen and selection
behaviour are "Unable to determine from source code."
Source: SPM876.RPG lines 115-121 (KC -> CALL SPM875 PARM WPDNUM); SPM875 not staged.

### BR-010: Re-print Is Allowed Only When The Debit Note Status Is 'C'
Cmd 08 (Confirm Re-Print) is only effective when the debit note status is 'C'; any
other status produces the message "Debit Note's status is not 'C', not allow to
reprint." In the staged source of the debit note creation program (SPM865, module
S631) the header is written with status 'C' = "Created" when a debit note is
created, so this gate allows re-printing of created debit notes; any other status a
header may carry after creation is not defined in this module's source.
Source: SPM876.RPG lines 123-127 (KH -> SPDSTS IFNE 'C' -> error 05); SPM865.RPG line 487 (MOVEL 'C' SPDSTS at creation, module S631).

### BR-011: On Confirmation The Header Is Stamped, The Count Increments, And The Print Program Is Called
When the re-print is confirmed on a 'C' debit note, the program re-reads the header
record, increments the re-print count by 1, stamps it with the current date, the
current time and the acting user's number, and saves the header. It then calls the
print program SPM869CL with the debit note number, shows the confirmation message
"Debit Note printed.", and resets the screen (summary re-loaded with the new
re-print count). The printing behaviour inside SPM869CL is "Unable to determine
from source code." (SPM869CL is not staged).
Source: SPM876.RPG lines 128-142 (re-CHAIN SPMDNH; ADD 1 re-print count; date/time/user stamp; UPDATR; CALL SPM869CL PARM debit note number; error 04 text "Debit Note printed."; SETON 02; GOTO START).

### BR-012: The Confirm/View Keys And The Detail Subfile Appear When A Debit Note With Lines Is Loaded
On the screen, the "Cmd 03 = View Credit Note" and "Cmd 08 = Confirm Re-Print"
command keys, the detail-line subfile display, and the SCRN3 command hints
(including "Cmd 06 = Toggle") are conditioned on a detail-loaded flag (indicator
51). The program sets this flag inside subroutine LDSFLE when a detail line is
found (the only SETON 51, RPG line 245) and clears it at the start of every screen
display (SETOF, RPG lines 197 and 274). The keys and the subfile are therefore
displayed for a debit note that has detail lines; before any debit note is loaded,
or for one without detail lines, they are not shown. The commands can also be
entered at the screen command line and are processed by the program (Cmd 03 and
Cmd 08 are handled in code).
Source: SPM876FM.DSPF lines 43, 44, 48, 51 (CF08/CF03/SFLDSP/SFLDROP conditioned on flag 51) and 129, 131, 133 (SCRN3 hints); SPM876.RPG line 245 (SETON 51, active), lines 197 and 274 (SETOF 51); RPG lines 115-121 and 123-142 (Cmd 03/Cmd 08 handling active).

### BR-013: Returning Ends The Session Without Re-printing
Cmd 01 (End) at any time terminates the program without any re-print and without
any update to the debit note header.
Source: SPM876.RPG lines 70-71 (KA -> GOTO END; END tag sets LR and returns).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S636 Re-print School Debit Note] --> B[Controller SPM876CL]
    B --> C[SGM580 school user auth, group SCH, level 1, program name SPM865]
    C --> D{Auth OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[Call SPM876 with no parameters]
    E --> F[Load acting user number from menu user file, menu control value, screen date]
    F --> G[Screen: enter debit note number]
    G --> H{Cmd 01 End}
    H -- yes --> K[Exit, no re-print]
    H -- no --> I{Cmd 02 Search Debit Note}
    I -- yes --> J[SPM868 enquiry mode M]
    J --> L{Debit note selected}
    L -- no --> G
    L -- yes --> M[Load summary and continue]
    I -- no --> M
    M --> N{Debit note number entered}
    N -- no --> G1[Error 01: Debit Note # must be entered] --> G
    N -- yes --> O{Debit note exists}
    O -- no --> G2[Error 02: Debit Note # is not valid] --> G
    O -- yes --> P{User authorised for the debit note school, SGM527}
    P -- no --> G3[Error 03: not authorised to view this debit note] --> G
    P -- yes --> Q[Summary and detail subfile shown: school, customer, batch, status, reprint count, line rows, totals]
    Q --> R{Cmd 03 View Credit Note}
    R -- yes --> S[SPM875 view, then return to screen] --> G
    R -- no --> T{Cmd 08 Confirm Re-print}
    T -- no --> G
    T -- yes --> U{Status is C}
    U -- no --> G4[Error 05: status not C, not allow to reprint] --> G
    U -- yes --> V[Increment reprint count, stamp date time user, save header]
    V --> W[Call print program SPM869CL with debit note number]
    W --> X[Show: Debit Note printed. Reset and reload screen]
```

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Debit note number must not be zero/blank after entry or search | 01 "Debit Note # must be entered." |
| V02 | Debit note must exist in the debit note header file | 02 "Debit Note # is not valid." |
| V03 | User must be authorised for the school owning the debit note (SGM527, every screen pass) | 03 "You are not authorised to view this debit note." |
| V04 | Re-print (Cmd 08) only allowed when debit note status is 'C' | 05 "Debit Note's status is not 'C', not allow to reprint." |

## 7. Data Entities

Business names; physical file names in parentheses:

- Debit Note Header (SPMDNH) -- debit note number (key), batch number, school code,
  customer number, student count, status, re-print count, update date/time/user
  (updated on confirmation)
- Debit Note Detail (SPMDND) -- debit note number + sequence (key), student number,
  class number, destination flag, invoice number, invoice sequence, item amount, GST
  amount
- Invoice Detail (SPMIVD) -- invoice number + sequence (key), year/month reference,
  balance, GST balance, void amount, GST void amount (keyed read per line; fills the
  row's year/month, outstanding and void columns and the totals)
- School Master (TBLSTR) -- school code, school name
- Customer Master (ARCUST) -- customer number (key), business name, name parts
  (surname, first name, middle name)
- Student Detail (SSTMST) -- student number (key), student name parts
- Class Master (SGMCLS) -- class number (key), course unit
- Course Unit Master (SGMCCU) -- course unit (key), course unit name
- Menu User (MENUPRF) -- signed-in user ID (key), internal user number
- Menu Control (MENUCTL) -- control key, control reference shown on the screen

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SPM876CL | School user authority check ('SCH', level 1, PRGNM 'SPM865') | Available |
| SPM876 | SPM876CL | Main program (this module, called with no parameters) | Available (staged) |
| SPM868 | SPM876 | Debit note number search, mode 'M' (Cmd 02) | Available (staged) |
| SPM875 | SPM876 | View related credit note (Cmd 03) | Not found |
| SGM527 | SPM876 | User school access authority check (debit note's school) | Available |
| SPM869CL | SPM876 | Debit note print program (called on confirmation) | Not found |
| ARR004 | SPM876 | Build a name from name parts (customer and student names) | Available (FASRC, staged in _SUBPROGRAMS) |
| DAT508 | SPM876 | Get screen system date with century | Available (shared utility, CTLSRC/MMSRC) |
| DAT507 | SPM876 | Date format conversion (YMD to DMY display) | Available (CTLSRC) |

### Database Files Used

| File | Use in this module |
|---|---|
| SPM876FM | Display (SCRN1 main screen, SCRN2 detail subfile, SCRN3 exit control) |
| MENUPRF | Read (acting user number from signed-in user ID) |
| MENUCTL | Read (menu control reference shown on the screen) |
| TBLSTR | Read (school name for the loaded debit note) |
| ARCUST | Read (customer name / business name) |
| SSTMST | Read (student name per detail line) |
| SGMCLS | Read (class -> course unit per detail line) |
| SGMCCU | Read (course unit name per detail line) |
| SPMDNH | Read + update (debit note header; stamped on confirmation) |
| SPMDND | Read (debit note detail lines; read, totalled and written to the subfile row by row) |
| SPMIVD | Read (keyed, chain per line for year/month, outstanding and void amounts) |

## 9. Security and Authorization

- Entry authorisation: controller SPM876CL obtains the signed-in user profile
  (RTVUSRPRF) and calls SGM580 with group 'SCH', minimum access level 1 (MINLVL
  initialised to 1), and program name **'SPM865'** (the debit note creation program
  name, not this module's own name -- see BR-001). The returned cancel code must be
  'OK' or the controller ends at once. The other returned values (internal user
  number, user level, school number, special level) are declared but not used by the
  controller.
- School-level check: for the loaded debit note, program SGM527 is called with the
  acting user number and the debit note's school code; only 'Y' (authorised) allows
  the debit note to be viewed or re-printed. This implements the cross-school
  guard: a user authorised for one school cannot view or re-print another school's
  debit notes.
- Audit stamping: the acting user number is written to the debit note header's
  updated-by field together with the date and time on each confirmed re-print,
  providing a per-re-print audit trail on the header record.
- No further authorisation is visible in the staged source; access is otherwise
  enforced by the calling menu and IBM i object authority.

## 10. Error Messages

Messages as defined in the program (number, text, typical trigger):

| # | Text |
|---|---|
| 01 | Debit Note # must be entered. |
| 02 | Debit Note # is not valid. |
| 03 | You are not authorised to view this debit note. |
| 04 | Debit Note printed. (confirmation message shown after a successful re-print) |
| 05 | Debit Note's status is not 'C', not allow to reprint. |

## 11. Known Gaps and Business Risks

- **SPM869CL (debit note print program) is not staged.** What is actually printed,
  the layout, printer routing and failure handling are "Unable to determine from
  source code." The module only shows "Debit Note printed." after the call returns.
- **SPM875 (view credit note) is not staged.** Its screen and selection behaviour
  are "Unable to determine from source code."
- **Program-name quirk in the auth check.** The controller passes PRGNM 'SPM865' to
  SGM580, so access is gated on the debit note *creation* program authorisation,
  not on 'SPM876'. Whether this is deliberate (re-printers are expected to be debit
  note creators) is "Unable to determine from source code."; it is documented
  verbatim and flagged in the Functional Specification.
- **Invoice columns depend on the invoice detail file (SPMIVD).** The per-line
  year/month, outstanding and void columns are filled only when the invoice line
  (invoice number + sequence) is found in SPMIVD; a line without a matching invoice
  line shows zero in those columns and adds nothing to the outstanding/void totals
  (BR-007).
- **Status 'C' gate.** Re-print is restricted to status 'C' = "Created", the status
  written by the debit note creation program (SPM865, module S631). Statuses a debit
  note may carry after creation (e.g. after credit note or void handling) are not
  defined in this module's source.
- **No parameters from the controller.** The SGM580 results are not passed to the
  main program; the user number is re-derived from the menu user file. A signed-in
  user with no menu user record ends up with user number zero, which is then used
  in the SGM527 check and in the audit stamp.
- **The staged listing contains no D-specs** (field layouts); field sizes and types
  are inferred from the C-spec usage and the display file.
- **Cmd 06 "Toggle"** is shown on the exit control screen (conditioned on the
  detail-loaded flag) but has no handler in the staged RPG; it appears to be a
  leftover from the enquiry-style template.

## 12. Considerations for Modernisation

- Align the SGM580 program-name parameter with the module's own name (or make it
  explicit configuration) so that re-print access is not silently tied to the
  creation program's authorisation.
- Give the leftover 'Cmd 06 = Toggle' hint a handler or remove it (the display file
  conditions it on the detail-loaded flag and references a command field,
  SFLDROP(CF06), that is not defined on SCRN1).
- Surface the actual print outcome from the print program (SPM869CL) instead of an
  unconditional "Debit Note printed." confirmation.
- Pass the SGM580 results (user number, school) from the controller to the main
  program instead of re-deriving the user from the menu user file, so that the audit
  stamp always reflects the authorised identity.
- Replace the single status-code gate ('C') with a documented business state model
  shared with the debit note creation and re-print modules.
- The display file carries the PRINT keyword but no print path exists in this
  program; printing is delegated to SPM869CL. A modern build should make that
  delegation explicit and remove the unused screen print keyword.
