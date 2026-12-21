# SPM876 -- Re-print School Debit Note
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

**Re-print School Debit Note** (menu S636) allows an authorised school user to locate
a previously created school debit note, review its summary (school, customer, batch,
student count, status, re-print count and totals) and its detail lines listed in the
on-screen subfile (with the per-line invoice year/month, outstanding and void
amounts), and re-print it. On confirmation
(Cmd 08) the system verifies the debit note status is 'C' ("Created", the status
written by the debit note creation program SPM865, module S631), increments the
re-print count, stamps the header with the current date, time and acting user, saves
the header, and calls the debit note print program (SPM869CL) with the debit note
number; the confirmation message "Debit Note printed." is then shown.

The controller (SPM876CL) gates the user through the standard school-authority check
(SGM580, group 'SCH', minimum level 1) and then calls the main program with no
parameters. Notably, the program name passed to SGM580 is 'SPM865' (the debit note
creation program), not 'SPM876'. A per-line detail subfile is active: the detail lines are read, totalled and written
to the subfile, and the per-line invoice lookup fills the year/month, outstanding and
void columns. When the first line is found, a detail-loaded flag is set; it displays
the subfile and the Cmd 03 (View Credit Note) and Cmd 08 (Confirm Re-Print) command
keys.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM876CL.CLP | 27 | Controller: SGM580 auth gate, then call SPM876 |
| SPM876.RPG | 297 | Main program: single-screen enquiry/re-print loop (staged extract: F-specs, C-specs, message table; D-specs not staged) |
| SPM876FM.DSPF | 134 | Display file: SCRN1 (main screen / subfile control), SCRN2 (detail subfile), SCRN3 (exit control) |

### 1.2 Scope

In scope: the controller auth gate, the single-screen enquiry loop, all validations
(debit note presence, existence, school authority, status gate), the summary, totals
and detail subfile build, the confirmation update and print call, and the error
messages.
Out of scope / not traceable: the printing behaviour inside SPM869CL and the credit
note view behaviour inside SPM875 -- "Unable to determine from source code." (neither
program is staged).

## 2. Program Overview

### 2.1 SPM876CL (CLP, controller, 27 lines)

1. Declares variables: MINLVL (1 0, initialised to 1), INNBR (5 0, 0), STRNUM (3 0),
   SPELVL (1 0), ASUSR (10), PRGNM (8, initialised to **'SPM865'**), USRLVL (1 0),
   CANCOD (2).
2. Retrieves the signed-in user profile (RTVUSRPRF RTNUSRPRF).
3. Calls SGM580 with parameter list: 'SCH', user profile, MINLVL, INNBR (returned),
   USRLVL (returned), PRGNM, CANCOD (returned), STRNUM (returned), SPELVL (returned).
   If CANCOD is not 'OK' the program jumps to END and terminates -- the module never
   runs.
4. Calls SPM876 with no parameters (the SGM580 results are not passed on).
5. END: ENDPG.

### 2.2 SPM876 (RPG, main program, 297-line staged extract)

A fixed-format OPM display program. File specifications:

| File | Access | Use |
|---|---|---|
| SPM876FM | Workstation (KINFDS; subfile record on SCRN2) | Main screen, detail subfile, exit control |
| MENUCTL | Disk, use current | Menu control reference (key 1) |
| MENUPRF | Disk (keyed) | Acting user number from signed-in user ID |
| TBLSTR | Disk (keyed) | School name |
| ARCUST | Disk (keyed) | Customer business name / name parts |
| SSTMST | Disk (keyed) | Student name parts |
| SGMCLS | Disk (keyed) | Class -> course unit |
| SGMCCU | Disk (keyed) | Course unit name |
| SPMDNH | Disk, UPDATE (keyed) | Debit note header (updated on confirmation) |
| SPMDND | Disk (keyed) | Debit note detail lines |
| SPMIVD | Disk (keyed) | Invoice detail (per-line lookup: year/month reference, outstanding and void amounts) |

A key list KINV is defined over the invoice number and invoice sequence (used by the
per-line invoice lookup in subroutine LDSFLE).

Start-up sequence:

1. Chain MENUPRF by the signed-in user ID; on a found record the acting user number
   is taken from the record (MENUSR); when no record is found the user number is set
   to zero.
2. Open MENUCTL, chain control key 1 (menu control reference for display), close.
3. Call DAT508 to obtain the screen system date with century (SCDATE, displayed on
   the banner).
4. Call DAT507 (input format DMY, output format YMD) to derive the numeric system
   date used for the confirmation stamp.

Main loop (tag-based):

- START tag: take the current time (TTIME, with the afternoon indicator), run
  subroutine INIT (reset summary fields, clear subfile, mark subfile for clearing)
  and subroutine INITS2 (reset one detail row).
- SCR01 tag: write the exit control screen (SCRN3), accept the main screen (SCRN1),
  clear the error line and the field highlight.
- Cmd 01 (KA): exit.
- Cmd 02 (KB): zero the search field, call SPM868 (School Debit Note Enquiry) in
  mode 'M'; if it returns zero (no selection) redisplay; otherwise load the selected
  debit note number and refresh the summary (NEWOPT).
- Validation (every pass): debit note number must be non-zero (else error 01); the
  number must chain to a SPMDNH record (else error 02); the acting user must be
  authorised for the debit note's school via SGM527 (else error 03).
- Cmd 03 (KC): call SPM875 (view credit note) with the debit note number, then
  redisplay.
- Cmd 08 (KH): confirm re-print -- see section 3.4.
- After the command handlers, a change flag re-runs NEWOPT (reload summary) and
  redisplays.

Subroutines:

- **INIT** -- reset the summary fields (batch, customer, school, name, student count,
  status, re-print count, totals), reset the row counter, clear the subfile, mark the
  subfile for clearing, reset the detail-row fields.
- **INITS2** -- reset one detail row (all row fields to zero/blank).
- **NEWOPT** -- run INIT, then for the current debit note number: chain SPMDNH (when
  found) and copy batch number, student count, school code, customer number and
  re-print count/status to the screen; look up the school name (TBLSTR); look up the
  customer name (ARCUST: business name when present, otherwise the name built from
  the customer's name parts via ARR004); then run LDSFLE.
- **LDSFLE** -- for the debit note, setll/read SPMDND lines; per line: copy the
  sequence and student number, build the student name (SSTMST name parts via ARR004),
  copy the class number and look up the course unit name (SGMCLS -> SGMCCU), copy the
  destination flag, invoice number/sequence, and the item amount plus GST; accumulate
  the item amount plus GST into the debit note total. Per line, chain SPMIVD by the
  invoice number and sequence (KINV): when the invoice line is found, fill the row's
  year/month reference, the outstanding amount (invoice balance plus GST) and the
  void amount (invoice void plus GST), and add these to the on-screen outstanding and
  void totals. The detail-loaded flag is set when a line is found (it displays the
  subfile and the Cmd 03 / Cmd 08 keys), the row counter increments, the row is
  written to the subfile (WRITESCRN2) and the row fields are reset for the next
  line. The routine ends by setting the subfile start position and saved row
  counter. Note: the lines covering this routine (L235-L250) carry a column-4 '|'
  change marker in the sequence-number area with column 7 blank; they are active
  code, not comments (see section 23.4).

Numbered message table (60-character messages): 01 "Debit Note # must be entered.",
02 "Debit Note # is not valid.", 03 "You are not authorised to view this debit
note.", 04 "Debit Note printed.", 05 "Debit Note's status is not 'C', not allow to
reprint."

### 2.3 SPM876FM (DSPF, display file, 134 lines)

| Record format | Purpose |
|---|---|
| SCRN1 | Main screen (SFLCTL over SCRN2): title "SPM876" / "Re-Print School Debit Note -", date/time banner, menu control reference, debit note # (change field), batch #, customer #/name, school code/name, status, re-print count, No. of students, debit note total / outstanding / void amounts. Keys: Cmd01 (End), Cmd02 (Search Debit Note), Cmd03 (View Credit Note, on detail-loaded flag), Cmd08 (Confirm Re-Print, on detail-loaded flag). Subfile control: clear on first pass, display on the detail-loaded flag, 5 rows / 4 pages, change-highlight on reload. The file also carries the PRINT keyword (not used by this program). |
| SCRN2 | Detail subfile (KEEP): rows with sequence, student #, student name, invoice #, invoice sequence, year/month ref, item amount, outstanding amount, status flag, class #, course unit, void amount; label rows "Class:" and "Void Amt:". Row fields are filled per line by subroutine LDSFLE; the subfile is displayed once the detail-loaded flag is set (at least one line found). |
| SCRN3 | Exit control screen: "Cmd 01 = End", "Cmd 02 = Search Debit Note", "Cmd 03 = View Credit Note" (detail-loaded flag), "Cmd 06 = Toggle" (detail-loaded flag), "Cmd 08 = Confirm Re-Print" (detail-loaded flag); 60-character error line (red). |

## 3. Functional Specification

### 3.1 Single-Screen Enquiry Loop (SCRN1 / SCRN3)

The module is one screen. The user enters (or searches) the debit note number and
presses Enter. After every screen entry the program re-validates: the number must be
present, the debit note must exist, and the user must be authorised for the debit
note's school. On success the summary is (re)loaded: batch number, customer number
and name, school code and name, student count, status, re-print count, and the totals
computed from the detail lines. Cmd 01 ends the session; Cmd 02 opens the debit note
search (SPM868 mode 'M'); Cmd 03 opens the credit note view (SPM875); Cmd 08
confirms the re-print.

### 3.2 Debit Note Load (subroutine NEWOPT)

For the current debit note number, NEWOPT resets the screen fields and, when the
header record is found, fills:

- batch number, student count, school code, customer number, re-print count, status
  from the debit note header;
- school name from the school master;
- customer name from the customer master: the business name when present, otherwise
  the name assembled from the customer's name parts by the shared name-build utility
  (ARR004);
- then reads the detail lines (LDSFLE), filling the subfile rows and building the
  totals.

### 3.3 Detail Line Read and Totals (subroutine LDSFLE)

The program positions on the debit note in the detail file and reads each line. Per
line it resolves the student name (student detail name parts via ARR004), the course
unit name (class master -> course unit master), and copies the destination flag,
invoice number/sequence, and the item amount plus the line GST into the subfile row;
the item amount plus GST is added to the on-screen debit note total. Per line the
program also chains the invoice detail file (SPMIVD) by invoice number and sequence:
when the invoice line is found, the row's year/month reference, the outstanding
amount (invoice balance plus its GST) and the void amount (invoice void plus its GST)
are filled, and these amounts are added to the on-screen outstanding and void totals
(a line without a matching invoice line adds zero to those totals). The detail-loaded
flag is set when the first line is found; this displays the subfile and the Cmd 03 /
Cmd 08 command keys. Each row is written to the subfile (5 rows per page) and the row
fields are reset for the next line. (See sections 23.4 and 9A.5.)

### 3.4 Re-print Confirmation (Cmd 08)

On Cmd 08 the program checks the loaded debit note status:

- If the status is not 'C': the message "Debit Note's status is not 'C', not allow
  to reprint." is shown and nothing else happens.
- If the status is 'C': the header record is re-read; when found, the re-print count
  is incremented by 1, the header is stamped with the current date, the current time
  and the acting user number, and the header is saved. The print program SPM869CL is
  then called with the debit note number. The message "Debit Note printed." is shown
  (message 04; a confirmation, not an error), a change flag is set, and the program
  returns to start-up (screen reset; the summary is reloaded with the new re-print
  count).

The printing behaviour inside SPM869CL is "Unable to determine from source code."
(SPM869CL is not staged). The confirmation message is shown after the print program
call returns; the module does not surface print failures.

## 4. Logical Application Structure

```
Menu S636
  +-- SPM876CL (controller)
      +-- SGM580 ............ school user authority gate ('SCH', level 1, PRGNM 'SPM865')
      +-- SPM876 ............ main program (called with no parameters)
            +-- MENUPRF ............... acting user number lookup
            +-- MENUCTL ............... menu control reference
            +-- DAT508, DAT507 ....... screen date handling
            +-- SPM868 ................ debit note search, mode 'M' (Cmd 02)
            +-- SPM875 ................ credit note view (Cmd 03)
            +-- SGM527 ................ school access authority check
            +-- ARR004 ................ name build (customer and student names)
            +-- SPM869CL .............. debit note print (Cmd 08, on status 'C')
            +-- TBLSTR, ARCUST, SSTMST, SGMCLS, SGMCCU .... lookups for summary/lines
            +-- SPMDNH ................. header (read + update on confirmation)
            +-- SPMDND .................. detail lines (read, totalled)
            +-- SPMIVD .................. per-line invoice lookup (year/month, outstanding, void)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school-authority
check (SGM580, 'SCH', level 1, program name 'SPM865'); only an authorised user
reaches the module. The main program resolves the acting user number from the menu
user file, loads the menu control reference and the screen date, and shows the single
enquiry screen. The user enters or searches (Cmd 02, SPM868 mode 'M') the debit note
number. On every screen entry the program validates the number (present, exists,
school-authorised via SGM527) and loads the debit note summary: school name,
customer name, batch, student count, status, re-print count, the detail lines listed
in the subfile (with the per-line invoice year/month, outstanding and void amounts),
and the totals accumulated from the detail lines and the per-line invoice balances. The related credit note can be viewed with Cmd 03
(SPM875). Cmd 08 confirms the re-print: only a debit note with status 'C'
("Created") qualifies; the header's re-print count is incremented, the header is
stamped with the date, time and acting user, the header is saved, the print program
(SPM869CL) is called with the debit note number, and "Debit Note printed." is shown
with the screen reset. Cmd 01 ends the session without any re-print and without any
header update.

### 5.2 Process Flow Diagram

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

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Auth check returns 'OK' | SGM580 cancel code (CLP) | controller ends (END), module not run |
| D2 | Search (Cmd 02) returned a non-zero debit note number | SPM868 returned value | redisplay screen with previous value |
| D3 | Debit note number non-zero | user/search input | error 01, field highlighted, re-enter |
| D4 | Debit note header record found | SPMDNH chain by number | error 02, re-enter |
| D5 | User authorised for the debit note's school | SGM527 returns 'Y' | error 03, re-enter |
| D6 | Debit note status is 'C' | SPMDNH status field | error 05, re-enter |
| D7 | Header record still found on re-read at confirmation | SPMDNH re-chain | no update, no print call (re-validated on next pass) |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 not 'OK' | Ended (no module run) |
| Authorising | SGM580 'OK' | Entry screen (no debit note loaded) |
| Entry screen | Cmd 01 End | Ended (no re-print, no update) |
| Entry screen | Cmd 02, no selection | Entry screen |
| Entry screen | Cmd 02, selection made | Entry screen (summary loaded) |
| Entry screen | validation failure (01/02/03) | Entry screen (error shown) |
| Entry screen (debit note loaded) | Cmd 03 | Credit note view (SPM875) -> Entry screen |
| Entry screen (debit note loaded) | Cmd 08, status not 'C' | Entry screen (error 05 shown) |
| Entry screen (debit note loaded) | Cmd 08, status 'C' | Re-printed (header stamped and saved, SPM869CL called, "Debit Note printed.", screen reset and reloaded) |

## 8. Business Rules

(Embedded in full from `SPM876-Business-Rules-Wiki.md`.)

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
Source: SPM876.RPG lines 88-91; SPM876FM.DSPF lines 94-96.

### BR-004: The Debit Note Must Exist
The entered debit note number must resolve to a debit note header record. If it
cannot be found, the message "Debit Note # is not valid." is shown and the user
returns to the screen to correct the number.
Source: SPM876.RPG lines 93-98 (CHAIN SPMDNH; not found -> error 02).

### BR-005: The User Must Be Authorised For The Debit Note's School
For the found debit note, the program checks the acting user's authority for the
school that owns the debit note (school code taken from the debit note header). If
the user is not authorised, the message "You are not authorised to view this debit
note." is shown. The check is re-run on every screen pass, not only when the debit
note changes.
Source: SPM876.RPG lines 101-111 (CALL SGM527 with user number, debit note school code; result NE 'Y' -> error 03).

### BR-006: The Debit Note Summary Is Displayed On Screen
When a valid, authorised debit note is loaded, the screen shows: batch number,
customer number and customer name (the customer's business name where present,
otherwise the customer's name built from the name parts via the name-build utility
ARR004), school code and school name (school master), number of students on the
debit note, current re-print count, debit note status, the detail lines listed in
the subfile, and the debit note totals (total amount accumulated from the lines;
outstanding and void amounts from the per-line invoice lookups).
Source: SPM876.RPG subroutine NEWOPT (lines 163-199) and LDSFLE (lines 203-254);
SPM876FM.DSPF SCRN1 and SCRN2 fields.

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
Source: SPM876.RPG lines 73-83.

### BR-009: The Related Credit Note Can Be Viewed (Cmd 03)
Cmd 03 opens the view program SPM875 with the current debit note number so the
related credit note can be viewed. SPM875 is not staged; its screen and selection
behaviour are "Unable to determine from source code."
Source: SPM876.RPG lines 115-121; SPM875 not staged.

### BR-010: Re-print Is Allowed Only When The Debit Note Status Is 'C'
Cmd 08 (Confirm Re-Print) is only effective when the debit note status is 'C'; any
other status produces the message "Debit Note's status is not 'C', not allow to
reprint." In the staged source of the debit note creation program (SPM865, module
S631) the header is written with status 'C' = "Created" when a debit note is
created, so this gate allows re-printing of created debit notes; any other status a
header may carry after creation is not defined in this module's source.
Source: SPM876.RPG lines 123-127; SPM865.RPG line 487 (MOVEL 'C' SPDSTS at creation, module S631).

### BR-011: On Confirmation The Header Is Stamped, The Count Increments, And The Print Program Is Called
When the re-print is confirmed on a 'C' debit note, the program re-reads the header
record, increments the re-print count by 1, stamps it with the current date, the
current time and the acting user's number, and saves the header. It then calls the
print program SPM869CL with the debit note number, shows the confirmation message
"Debit Note printed.", and resets the screen (summary re-loaded with the new
re-print count). The printing behaviour inside SPM869CL is "Unable to determine
from source code." (SPM869CL is not staged).
Source: SPM876.RPG lines 128-142.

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
Source: SPM876FM.DSPF lines 43, 44, 48, 51 (CF08/CF03/SFLDSP/SFLDROP conditioned
on flag 51) and 129, 131, 133 (SCRN3 hints); SPM876.RPG line 245 (SETON 51, active),
lines 197 and 274 (SETOF 51); RPG lines 115-121 and 123-142 (Cmd 03/Cmd 08 handling
active).

### BR-013: Returning Ends The Session Without Re-printing
Cmd 01 (End) at any time terminates the program without any re-print and without
any update to the debit note header.
Source: SPM876.RPG lines 70-71.

## 9. User Stories

(Embedded in full from `SPM876-User-Stories.md`.)

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can re-print school debit notes.
Priority: P0 | Confidence: High
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, group 'SCH', minimum level 1, program name 'SPM865' -- the debit
  note creation program name, as passed in the controller source).
- If the check does not return 'OK', the controller ends immediately and no screen
  is shown.
- Business Rules Covered: BR-001.
- Notes for Business Owners: access is effectively gated on the debit note creation
  program authorisation ('SPM865'), not on 'SPM876'; see Known Gaps.

### US-002 | Have my user identity applied automatically to any re-print
As a **school administration user**, I want the system to know who I am and to stamp
my user on the debit note when I re-print, so that there is an audit trail of who
re-printed what.
Priority: P1 | Confidence: High
Acceptance criteria:
- The system looks up my signed-in user ID in the menu user file and uses the
  resulting internal user number (zero when I have no menu user record).
- When a re-print is confirmed, my user number together with the current date and
  time is written to the debit note header.
- Business Rules Covered: BR-002, BR-011.

### US-003 | Locate a debit note by number or by searching
As a **school administration user**, I want to enter a debit note number directly or
open a search to find it, so that I can target the correct debit note quickly.
Priority: P0 | Confidence: High
Acceptance criteria:
- I can type the debit note number into the debit note field.
- Cmd 02 opens the School Debit Note Enquiry (SPM868) in search mode starting from
  zero; if I select a debit note there, its number is loaded here; if I return
  without selecting, the screen is redisplayed with my previous value.
- Business Rules Covered: BR-008.
- User Interface: main screen (green-screen title: 'Re-Print School Debit Note -'),
  Key Entry mode; fields visible: Date, Debit Note#, Batch #, Customer #/name,
  School code/name, status, re-print count, No. of students, total/outstanding/void
  amounts; action keys: Cmd 01 End, Cmd 02 Search Debit Note (plus Cmd 03/Cmd 08,
  see US-007/US-009).

### US-004 | Be told when a debit note number is missing or does not exist
As a **school administration user**, I want a clear message when the debit note
number is missing or invalid, so that I do not act on the wrong or no debit note.
Priority: P0 | Confidence: High
Acceptance criteria:
- If the debit note field is empty/zero when I press Enter, the message "Debit Note
  # must be entered." is shown and the debit note field is highlighted.
- If the number does not resolve to a debit note, the message "Debit Note # is not
  valid." is shown and I stay on the screen to correct it.
- Business Rules Covered: BR-003, BR-004.

### US-005 | Only see debit notes I am authorised for (cross-school check)
As a **school administration user**, I want debit notes from schools I am not
authorised for to be blocked, so that I cannot view or re-print another school's
debit notes.
Priority: P0 | Confidence: High
Acceptance criteria:
- For the loaded debit note, my school access authority is checked against the
  school that owns the debit note (program SGM527).
- If I am not authorised, the message "You are not authorised to view this debit
  note." is shown and the debit note cannot be used.
- The check is repeated on every screen pass, not only when the debit note changes.
- Business Rules Covered: BR-005.

### US-006 | See the debit note summary (school, customer, batch, status, counts, totals)
As a **school administration user**, I want the debit note summary displayed before
I decide to re-print, so that I can confirm it is the right document.
Priority: P0 | Confidence: High
Acceptance criteria:
- After a valid, authorised debit note is loaded, the screen shows: batch number,
  customer number and customer name (business name where present, otherwise the name
  built from the customer's name parts), school code and school name, number of
  students, debit note status, current re-print count, and the debit note total
  amount, outstanding amount and void amount.
- The per-line detail subfile is displayed once a debit note with detail lines is
  loaded (detail-loaded flag): each row shows the line sequence, student number and
  name, invoice number/sequence, year/month reference, item amount, outstanding
  amount, class and course unit, void amount and line status flag.
- The totals are accumulated from the detail lines (item amount plus GST per line
  into the debit note total; outstanding and void amounts from the per-line invoice
  lookups).
- Business Rules Covered: BR-006, BR-007.
- User Interface: main screen (green-screen title: 'Re-Print School Debit Note -'),
  Detail mode; the detail area on the screen shows line headers (Seq, Student
  #/Name, Invoice#/Seq, Item Amt, Class, O/S Amt, Void Amt, Sts) and the rows are
  populated for each detail line of the loaded debit note.

### US-007 | View the related credit note for the debit note
As a **school administration user**, I want to open the related credit note from the
same screen, so that I can compare the debit and credit documents before re-printing.
Priority: P1 | Confidence: Medium
Acceptance criteria:
- Cmd 03 opens the credit note view program (SPM875) with the current debit note
  number; when I return, the debit note screen is redisplayed.
- The internals of the credit note view are "Unable to determine from source
  code." (SPM875 is not staged).
- Business Rules Covered: BR-009, BR-012 (the Cmd 03 key is displayed once a debit
  note with detail lines is loaded; otherwise the command can be entered at the
  command line).

### US-008 | Re-print only a debit note in the required status
As a **school administration user**, I want re-printing to be refused for debit
notes that are not in the required status, so that only appropriate documents can be
re-issued.
Priority: P0 | Confidence: High
Acceptance criteria:
- Cmd 08 (Confirm Re-Print) on a debit note whose status is not 'C' produces the
  message "Debit Note's status is not 'C', not allow to reprint." and nothing is
  printed.
- No header update or print call occurs in that case.
- Business Rules Covered: BR-010.
- Notes for Business Owners: 'C' is the "Created" status written by the debit note
  creation program (SPM865, module S631); other post-creation statuses are not
  defined in this module's source.

### US-009 | Confirm a re-print and see that it was printed
As a **school administration user**, I want one Confirm action to re-issue the debit
note and give me a confirmation, so that re-printing is a single controlled step
with an audit trail.
Priority: P0 | Confidence: High
Acceptance criteria:
- Cmd 08 on a 'C' debit note increments the re-print count by 1, stamps the header
  with the current date, time and my user number, and saves the header.
- The print program (SPM869CL) is then called with the debit note number; its
  printing behaviour is "Unable to determine from source code." (SPM869CL is not
  staged).
- The confirmation message "Debit Note printed." is shown, and the screen resets
  with the summary re-loaded (new re-print count visible).
- Business Rules Covered: BR-011, BR-002.
- Notes for Business Owners: the "Debit Note printed." message is shown after the
  print program call returns; the module does not surface print failures.

### US-010 | Leave the module without re-printing anything
As a **school administration user**, I want to end the session at any point without
re-printing, so that a mistaken selection cannot be issued.
Priority: P1 | Confidence: High
Acceptance criteria:
- Cmd 01 (End) terminates the module without any re-print and without any update to
  the debit note header.
- Business Rules Covered: BR-013.

## 9A. Embedded ERD (Business View)

(Full content of `SPM876-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Debit Note Header | SPMDNH | Debit note number | The document being re-printed; status, counts, audit stamp (updated on confirmation) |
| Debit Note Line | SPMDND | Debit note number + line sequence | Per-line student, class, invoice reference, item amount and GST (read + totalled) |
| Invoice Line | SPMIVD | Invoice number + invoice sequence | Per-line lookup fills the year/month reference, outstanding and void amounts (subfile row and totals) |
| School Master | TBLSTR | School code | School name for the loaded debit note |
| Customer Master | ARCUST | Customer number | Customer business name / name parts for the loaded debit note |
| Student Detail | SSTMST | Student number | Student name parts per detail line |
| Class Master | SGMCLS | Class number | Class -> course unit per detail line |
| Course Unit Master | SGMCCU | Course unit | Course unit name per detail line |
| Menu User | MENUPRF | Signed-in user ID | Source of the acting internal user number (audit stamp) |
| Menu Control | MENUCTL | Control key | Control reference shown on the screen |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ DEBIT_NOTE_HEADER : "owns debit notes"
    CUSTOMER_MASTER ||--o{ DEBIT_NOTE_HEADER : "billed on"
    DEBIT_NOTE_HEADER ||--o{ DEBIT_NOTE_LINE : "has lines"
    DEBIT_NOTE_LINE }o--o| INVOICE_LINE : "charges against"
    DEBIT_NOTE_LINE }o--|| STUDENT_DETAIL : "for student"
    DEBIT_NOTE_LINE }o--|| CLASS_MASTER : "for class"
    CLASS_MASTER }o--|| COURSE_UNIT_MASTER : "belongs to"
    MENU_USER ||--o{ DEBIT_NOTE_HEADER : "stamps re-print on"

    SCHOOL_MASTER {
        string SchoolCode
        string SchoolName
    }
    CUSTOMER_MASTER {
        string CustomerNumber
        string BusinessName
        string Surname
        string FirstName
        string MiddleName
    }
    DEBIT_NOTE_HEADER {
        string DebitNoteNumber
        string BatchNumber
        string SchoolCode
        string CustomerNumber
        string StudentCount
        string Status
        string ReprintCount
        date UpdateDate
        time UpdateTime
        string UpdatedByUser
    }
    DEBIT_NOTE_LINE {
        string DebitNoteNumber
        string LineSequence
        string StudentNumber
        string ClassNumber
        string DestinationFlag
        string InvoiceNumber
        string InvoiceSequence
        decimal ItemAmount
        decimal GstAmount
    }
    INVOICE_LINE {
        string InvoiceNumber
        string InvoiceSequence
        string YearMonthRef
        decimal Balance
        decimal GstBalance
        decimal VoidAmount
        decimal GstVoidAmount
    }
    STUDENT_DETAIL {
        string StudentNumber
        string StudentSurname
        string StudentFirstName
        string StudentMiddleName
    }
    CLASS_MASTER {
        string ClassNumber
        string CourseUnit
    }
    COURSE_UNIT_MASTER {
        string CourseUnit
        string CourseUnitName
    }
    MENU_USER {
        string SignedInUserId
        string InternalUserNumber
    }
    MENU_CONTROL {
        string ControlKey
        string ControlReference
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Debit Note Header (SPMDNH)

| Field | Type | Business meaning |
|---|---|---|
| Debit note number (SPDNUM) | Numeric | The debit note being re-printed (key) |
| Batch number (SPDBCH) | Numeric | Billing batch the debit note belongs to (shown on screen) |
| School code (SPDSTR) | Numeric | School that owns the debit note; drives the SGM527 authority check and school name lookup |
| Customer number (SPDCSM) | Numeric | Customer the debit note is billed to; drives the customer name lookup |
| Student count (SPDCSN) | Numeric | Number of students on the debit note (shown as "No. of students") |
| Status (SPDSTS) | Char 1 | Debit note status; 'C' = "Created" (set by SPM865 at creation); only 'C' allows re-print |
| Reprint count (SPDRPT) | Numeric | Number of re-prints issued so far; incremented by 1 on confirmation |
| Update date (SPDUDT) | Date | Stamped with the current date on confirmation |
| Update time (SPDUTI) | Time | Stamped with the current time on confirmation |
| Updated-by user (SPDUID) | Numeric | Acting user number stamped on confirmation |

#### 9A.3.2 Debit Note Line (SPMDND)

| Field | Type | Business meaning |
|---|---|---|
| Debit note number (SPDNUM) | Numeric | Parent debit note (key, part 1) |
| Line sequence (SPDNSQ) | Numeric | Line sequence within the debit note (key, part 2) |
| Student number (SPDSTN) | Numeric | Student charged on the line; drives student name lookup |
| Class number (SPDCLN) | Numeric | Class the line relates to; drives course unit lookup |
| Destination flag (SPDDST) | Char 1 | Line destination/status flag (displayed in the "Sts" column) |
| Invoice number (SPDINV) | Numeric | Source invoice (key for the invoice line lookup) |
| Invoice sequence (SPDISQ) | Numeric | Source invoice line sequence (key for the invoice line lookup) |
| Item amount (SPDAMT) | Decimal | Line item amount |
| GST amount (SPDGST) | Decimal | GST on the line; added to the item amount in the running total |

#### 9A.3.3 Invoice Line (SPMIVD)

| Field | Type | Business meaning |
|---|---|---|
| Invoice number (SPDINV) | Numeric | Invoice (key, part 1) |
| Invoice sequence (SPDISQ) | Numeric | Invoice line (key, part 2) |
| Year/month reference (SIDYMN) | Numeric | Year/month the invoice belongs to; copied to the subfile row when the invoice line is found |
| Balance (SIDBAL) | Decimal | Invoice balance; added with its GST to the row's outstanding amount and to the on-screen outstanding total |
| GST balance (SIDBGS) | Decimal | GST on the invoice balance; added to the row's outstanding amount and the on-screen total |
| Void amount (SIDVOD) | Decimal | Void amount on the invoice; added with its GST to the row's void amount and to the on-screen void total |
| GST void amount (SIDVGS) | Decimal | GST on the void amount; added to the row's void amount and the on-screen total |

#### 9A.3.4 School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School code | Numeric | School (key) |
| School name (STRNAM) | Char | School name shown on the screen for the loaded debit note |

#### 9A.3.5 Customer Master (ARCUST)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric | Customer (key) |
| Business name (CSBUSN) | Char | Business name; used when present, otherwise the name parts are used |
| First name (CSFRST) | Char | Customer name part 1 (inferred from field name); passed to the name-build utility |
| Last name (CSLAST) | Char | Customer name part 2 (inferred from field name); passed to the name-build utility |
| Middle name (CSMAID) | Char | Customer name part 3 (inferred from field name); passed to the name-build utility |

#### 9A.3.6 Student Detail (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Student (key) |
| Student first name (SSFNAM) | Char | Student name part (inferred from field name); passed to the name-build utility |
| Student last name (SSLNAM) | Char | Student name part (inferred from field name); passed to the name-build utility |
| Student other name (SSONAM) | Char | Student name part (inferred from field name); passed to the name-build utility |

#### 9A.3.7 Class Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Class (key) |
| Course unit (SGUNUM) | Char | Course unit the class belongs to; drives the course unit name lookup |

#### 9A.3.8 Course Unit Master (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| Course unit (SGUNUM) | Char | Course unit (key) |
| Course unit name (SGUSNM) | Char | Course unit name shown in the subfile row (looked up per line) |

#### 9A.3.9 Menu User (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| Signed-in user ID | Char | IBM i user profile of the signed-in user (key for the lookup) |
| Internal user number (MENUSR) | Numeric/Char | Internal user number taken when the record is found; zero when not found |

#### 9A.3.10 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | Control record key (key) |
| Control reference (CTLCTR) | Char | Control reference value shown on the screen |

### 9A.4 Relationship Descriptions

- **SCHOOL_MASTER -- DEBIT_NOTE_HEADER:** a school owns many debit notes. The header's
  school code is used for the SGM527 authority check (a user must be authorised for
  this school) and for the school name shown on screen.
- **CUSTOMER_MASTER -- DEBIT_NOTE_HEADER:** a debit note is billed to one customer.
  The customer's business name is used when present; otherwise the customer's name
  parts are combined by the name-build utility (ARR004) into the displayed name.
- **DEBIT_NOTE_HEADER -- DEBIT_NOTE_LINE:** a debit note has one or more lines. The
  lines are read in sequence for the loaded debit note; each line's item amount plus
  GST is accumulated into the on-screen debit note total.
- **DEBIT_NOTE_LINE -- INVOICE_LINE:** each line references a source invoice line
  (invoice number + sequence). The lookup runs per line in the active code and fills
  the row's year/month reference, outstanding and void amounts (and adds them to the
  on-screen totals) when the invoice line is found; a line without a matching
  invoice line shows zero in those columns.
- **DEBIT_NOTE_LINE -- STUDENT_DETAIL:** each line charges one student; the student's
  name parts are combined into the displayed student name.
- **DEBIT_NOTE_LINE -- CLASS_MASTER -- COURSE_UNIT_MASTER:** each line relates to a
  class, which belongs to a course unit; the course unit name is looked up for the
  subfile row (per line).
- **MENU_USER -- DEBIT_NOTE_HEADER:** the acting user (resolved from the signed-in
  user ID) is stamped, together with the date and time, onto the debit note header
  each time a re-print is confirmed, giving a per-re-print audit trail.

### 9A.5 Key Design Notes

- The module updates exactly one entity: DEBIT_NOTE_HEADER (reprint count increment
  plus date/time/user audit stamp). All other entities are read-only.
- DEBIT_NOTE_LINE is read, totalled and displayed: each line is written to the
  on-screen subfile, and the subfile is shown once the detail-loaded flag is set
  (at least one line found).
- INVOICE_LINE is keyed (invoice number + sequence) and chained per line in the
  active code; it feeds the row's year/month, outstanding and void columns and the
  on-screen outstanding/void totals when the invoice line is found.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The displayed customer and student names are derived (via the name-build utility)
  rather than stored as single display fields on those files.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Debit note number must not be zero/blank after entry or search | 01 "Debit Note # must be entered." |
| V02 | Debit note must exist in the debit note header file | 02 "Debit Note # is not valid." |
| V03 | User must be authorised for the school owning the debit note (SGM527, every screen pass) | 03 "You are not authorised to view this debit note." |
| V04 | Re-print (Cmd 08) only allowed when debit note status is 'C' | 05 "Debit Note's status is not 'C', not allow to reprint." |

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Debit note (header + lines) | SPMDNH + SPMDND | The document being located, reviewed and re-printed |
| Re-print request | Cmd 08 on the main screen | Single action that stamps, counts and prints |
| Acting user identity | MENUPRF (from signed-in user ID) | Drives the school-authority check and the audit stamp |
| School | TBLSTR + debit note school code | Display name and authority scope |
| Customer | ARCUST | Display name (business name or built name) |
| Screen summary, totals and detail subfile | in-session | Header fields, totals accumulated from the detail lines and per-line invoice balances, and the subfile rows |
| Confirmation message | in-session (message 04) | "Debit Note printed." shown after the print call |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SPM876FM | Display (workstation) | read/write | SCRN1 main screen + subfile control, SCRN2 detail subfile, SCRN3 exit control |
| MENUPRF | Disk | read (chain by signed-in user ID) | Acting user number (zero when no record) |
| MENUCTL | Disk (use current) | read (chain key 1, open/close) | Menu control reference for display |
| TBLSTR | Disk | read (chain by school code) | School name for the loaded debit note |
| ARCUST | Disk | read (chain by customer number) | Customer business name / name parts |
| SSTMST | Disk | read (chain by student number) | Student name parts per detail line |
| SGMCLS | Disk | read (chain by class number) | Class -> course unit per detail line |
| SGMCCU | Disk | read (chain by course unit) | Course unit name per detail line |
| SPMDNH | Disk | read (chain) + update | Debit note header; stamped and saved on confirmation |
| SPMDND | Disk | read (setll/read by debit note number) | Detail lines; read, totalled and written to the subfile row by row |
| SPMIVD | Disk | keyed read (chain per line) | Invoice detail; per-line lookup for year/month reference, outstanding and void amounts |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters the debit note number on SCRN1; Cmd 02 (SPM868 mode 'M')
   feeds the searched debit note number; Cmd 03 (SPM875) and Cmd 08 act on it.
2. **Identity and control:** signed-in user ID -> MENUPRF -> acting user number;
   MENUCTL key 1 -> menu control reference; DAT508/DAT507 -> screen date and numeric
   system date.
3. **Validation:** debit note number presence; SPMDNH chain (existence); SGM527
   (user authorised for the debit note's school); status 'C' gate on confirmation.
4. **Summary and subfile build:** SPMDNH header fields -> screen; TBLSTR -> school
   name; ARCUST (+ ARR004) -> customer name; SPMDND lines (+ SSTMST/ARR004,
   SGMCLS/SGMCCU) -> subfile rows and total accumulation (item amount plus GST);
   SPMIVD per line -> row year/month, outstanding and void columns and the
   outstanding/void totals.
5. **Output (on confirmation):** SPMDNH update (re-print count +1, date/time/user
   stamp) -> SPM869CL called with the debit note number (print; behaviour "Unable to
   determine from source code.") -> "Debit Note printed." -> screen reset and
   reload.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Main screen (subfile control)

| Field (business) | Behaviour |
|---|---|
| Title | "SPM876" and "Re-Print School Debit Note -" (green-screen title: 'Re-Print School Debit Note -') |
| Date / Time banner | System date (DDMMYYYY display) and current time (display only) |
| Menu control reference | Menu control value (display only) |
| Debit Note # | Editable (change field); highlighted in the protected colour when error 01/02/03 is shown |
| Batch # | Display; from the loaded debit note |
| Customer # / Customer name | Display; name is the business name or the built name |
| School # / School name | Display; from the loaded debit note and the school master |
| Status | Display; single-character debit note status ('C' = Created) |
| Re-Print Count | Display; current count (increments on each confirmed re-print) |
| No. of students | Display; student count from the debit note |
| Debit Note Tot / O/S Amt / Void Amt | Display; debit note total accumulated from the detail lines (item amount + GST per line); outstanding and void totals accumulated from the per-line invoice lookups |
| Error line | Numbered messages 01-05 (red, bottom of screen) |
| Keys | Cmd 01 End and Cmd 02 Search Debit Note always; Cmd 03 View Credit Note and Cmd 08 Confirm Re-Print are conditioned on the detail-loaded flag, which is set when a detail line is found for the loaded debit note (BR-012) -- the commands also remain usable from the command line |

### 14.2 SCRN2 -- Detail subfile

| Field (business) | Behaviour |
|---|---|
| Seq | Line sequence (from the detail line) |
| Student # / Student name | From the detail line / student detail (name built via ARR004) |
| Invoice # / Invoice seq | From the detail line |
| Item Amt | Item amount plus the line GST |
| YM (year/month) | From the invoice line (SPMIVD lookup per line; zero when the invoice line is not found) |
| O/S Amt | Outstanding amount including GST, from the invoice line (zero when not found) |
| Class # / Course unit | From the detail line / class master / course unit master |
| Void Amt | Void amount including GST, from the invoice line (zero when not found) |
| Sts | Line destination flag |

One row is written per detail line (WRITESCRN2); the subfile is displayed once the
detail-loaded flag is set (at least one line found, BR-012). SCRN1 also carries the
header fields and the accumulated totals. The subfile shows 5 rows per page (4
pages).

### 14.3 SCRN3 -- Exit control screen

Shows the command hints: "Cmd 01 = End", "Cmd 02 = Search Debit Note",
"Cmd 03 = View Credit Note" (detail-loaded flag), "Cmd 06 = Toggle" (detail-loaded
flag), "Cmd 08 = Confirm Re-Print" (detail-loaded flag), plus the red error line.
Cmd 06 has no handler in the staged RPG (leftover, see section 23.4).

## 15. Reports

No printer file is referenced by the staged program; the module produces no printed
report itself. Printing is delegated to program SPM869CL (called with the debit note
number on confirmation); its layout and output are "Unable to determine from source
code." The display file carries the PRINT keyword (screen print), but no print path
uses it in the staged source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SPM876CL | School user authority check ('SCH', level 1, PRGNM 'SPM865') | Available (SCSRC) |
| 2 | SPM876 | SPM876CL | Main program (called with no parameters) | Available (SCSRC, staged) |
| 3 | SPM868 | SPM876 | Debit note number search, mode 'M' (Cmd 02) | Available (SCSRC, staged) |
| 4 | SPM875 | SPM876 | View related credit note (Cmd 03) | Not found |
| 5 | SGM527 | SPM876 | User school access authority check (debit note's school) | Available (SCSRC) |
| 6 | SPM869CL | SPM876 | Debit note print program (Cmd 08, on status 'C') | Not found |
| 7 | ARR004 | SPM876 | Build a name from name parts (customer and student) | Available (FASRC, staged in _SUBPROGRAMS) |
| 8 | DAT508 | SPM876 | Screen system date with century | Available (CTLSRC/MMSRC shared utility) |
| 9 | DAT507 | SPM876 | Date format conversion (YMD to DMY display) | Available (CTLSRC) |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SPM876FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 (exit control) | SPM876 |

## 17. Error Handling

- All validation failures raise a numbered message (01-05, section 10) on the red
  error line and return the user to the screen; the debit note field is highlighted
  while an entry error is displayed. No data is lost on re-entry.
- The controller has no error path other than the auth failure (immediate end).
- There is no error handling around the SPM869CL print call: the confirmation
  message "Debit Note printed." is shown unconditionally after the call returns.
  Print failure surfaces are "Unable to determine from source code." (SPM869CL not
  staged).
- On confirmation, if the header record cannot be re-read, no update and no print
  call occurs; the record is re-validated on the next screen pass.

## 18. Security

- Entry gate: SGM580 ('SCH', minimum level 1, PRGNM 'SPM865' -- the debit note
  creation program name, not this module's own name; documented verbatim, flagged in
  section 23.2). A failed check ends the controller at once; the module never runs.
- The controller's other SGM580 return values (internal user number, user level,
  school number, special level) are declared but unused; the main program re-derives
  the user number from MENUPRF.
- School scope: SGM527 re-check on every screen pass for the debit note's school;
  only 'Y' allows the debit note to be viewed or re-printed.
- Audit: each confirmed re-print stamps the header with date, time and the acting
  user number (updated-by fields), giving a per-re-print trail.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S636 Re-print School Debit Note] --> L2[Level 2: SPM876CL controller]
    L2 --> L3a[SGM580 auth gate]
    L2 --> L3b[SPM876 main program]
    L3b --> L4a[SPM868 debit note search, mode M]
    L3b --> L4b[SPM875 credit note view]
    L3b --> L4c[SGM527 school authority check]
    L3b --> L4d[SPM869CL debit note print]
    L3b --> L4e[ARR004 name build]
    L3b --> L4f[DAT508 screen date]
    L3b --> L4g[DAT507 date conversion]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S636 | 1 |
| 2 | SPM876CL | 1 |
| 3 | SGM580, SPM876 | 2 |
| 4 | SPM868, SPM875, SGM527, SPM869CL, ARR004, DAT508, DAT507 | 7 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S636] --> CLP[SPM876CL controller]
    CLP --> A1[SGM580 auth gate]
    CLP --> P[SPM876 main program]
    P --> B1[SPM868 debit note search, mode M]
    P --> B2[SPM875 credit note view]
    P --> B3[SGM527 school authority check]
    P --> B4[SPM869CL print, on confirmation]
    P --> B5[ARR004 name build]
    P --> B6[DAT508 screen date]
    P --> B7[DAT507 date conversion]
    P --> F1[SPM876FM display file]
    P --> F2[SPMDNH header, read + update]
    P --> F3[SPMDND detail, read + total]
    P --> F4[SPMIVD invoice, per-line lookup]
    P --> F5[MENUPRF, MENUCTL, TBLSTR, ARCUST, SSTMST, SGMCLS, SGMCCU read]
```

## 21. Logical Architecture

- **Presentation:** single 5250 screen (SCRN1 with a 5-row/4-page subfile definition
  SCRN2 and exit control SCRN3); 24-line display.
- **Business logic:** single OPM RPG program (SPM876) implementing the enquiry loop,
  validations, summary/totals build and the confirmation stamp + print call, in a
  tag-based (GOTO) structure with 4 subroutines.
- **Control/orchestration:** OPM CL controller (SPM876CL) owning only the SGM580
  authorisation gate and the call to the main program.
- **Data:** read-mostly master and transaction data; the only update is the debit
  note header (re-print count and audit stamp). Printing is delegated to SPM869CL
  (not staged).
- **External:** credit note viewing delegated to SPM875 (not staged); debit note
  searching delegated to SPM868 (staged, module S631 family).

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- 297-line staged extract (F-specs, C-specs, 5-message table; D-specs not staged).
  Control flow is a single GOTO/TAG loop (START/SCR01) plus 4 subroutines
  (INIT, INITS2, NEWOPT, LDSFLE).
- Validation, summary build and totals are compact; the confirmation block is a
  short linear sequence (re-chain, stamp, update, print call, message, reset).
- Structural note on the staged extract: lines 235-250 (the per-line SPMIVD lookup,
  the detail-loaded flag SETON, the row counter / subfile write / row reset, and the
  loop ENDDO) carry a column-4 '|' change marker in the sequence-number area
  (columns 1-5) with column 7 blank; they are active code, not commented-out code.
  The detail-line loop opened at DOW (line 207) therefore closes at ENDDO (line
  250), and the documented behaviour (rows read, totalled and displayed in the
  subfile) follows directly from the active code.

### 23.2 Notable Patterns

- **Auth program-name quirk:** the controller passes PRGNM 'SPM865' (debit note
  creation) to SGM580 instead of 'SPM876'; documented verbatim. Whether this is
  deliberate (re-printers are expected to be debit note creators) is "Unable to
  determine from source code."
- **No-parameter controller call + user re-derivation:** SGM580 results are dropped
  by the controller; the main program re-derives the user number from MENUPRF by the
  signed-in user ID (zero when no record).
- **Cross-school guard via SGM527** on the debit note's own school, re-run on every
  screen pass.
- **Audit stamping on re-print:** re-print count increment plus date/time/user stamp
  on the header (the "Re-Print Count" and "Debit Note printed." confirmation).
- **Column-4 change markers:** the staged source marks a group of C-spec lines
  (L235-L250) with a '|' character in column 4, inside the sequence-number area
  (columns 1-5), while column 7 is blank; per the fixed-format convention this is a
  change marker and the lines are active code, not comments (a line is a comment
  only when column 7 is '-' or '*').
- **Detail-loaded flag (indicator 51)** is set in active code (LDSFLE, line 245)
  when a detail line is found, which displays the Cmd 03/Cmd 08 keys and the
  subfile (BR-012); it is cleared on every screen display (lines 197 and 274).
- **Unconditional print confirmation:** "Debit Note printed." is shown after the
  SPM869CL call returns, without any status return.

### 23.3 Missing Documentation

- SPM875 (credit note view) and SPM869CL (print program): not staged -- interfaces
  documented from call sites only; internal behaviour "Unable to determine from
  source code."
- D-specs (field layouts) are not in the staged RPG extract; field sizes/types are
  inferred from C-spec usage and the display file.
- Business intent of the PRGNM 'SPM865' parameter: not documented in source.
- Status values other than 'C' that a debit note may carry after creation: not
  defined in this module's source.

### 23.4 Change-marked code and leftovers

The staged source has no commented-out detail code: lines 235-250 carry a
column-4 '|' change marker in the sequence-number area (columns 1-5) with column 7
blank, so they are active code.

| Lines (SPM876.RPG) | Marker | What the active code does |
|---|---|---|
| 235-241, 244 | column-4 change marker (active) | Per-line invoice lookup: chain SPMIVD by invoice number + sequence (KINV); when found, fill the row's year/month reference (SIDYMN), outstanding amount (SIDBAL + SIDBGS GST) and void amount (SIDVOD + SIDVGS GST) |
| 245 | column-4 change marker (active) | SETON of the detail-loaded flag (the flag that enables the Cmd 03 / Cmd 08 keys and the subfile display on screen) |
| 246-248 | column-4 change marker (active) | Row counter increment, subfile row write (WRITESCRN2), per-row reset (EXSR INITS2) |
| 250 | column-4 change marker (active) | ENDDO closing the detail-line loop opened at DOW (line 207) |
| DSPF (SCRN3) | (leftover) | "Cmd 06 = Toggle" hint: displayed under the detail-loaded flag but has no handler in the staged RPG; the SFLDROP(CF06) on SCRN1 references a command field that is not defined |

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SPM876FM | Display file (staged) | Available (SCSRC, staged) |
| SPMDNH | Debit note header (read + update) | Available (SCSRC family) |
| SPMDND | Debit note detail (read) | Available (SCSRC family) |
| SPMIVD | Invoice detail (keyed read per line) | Available (SCSRC family) |
| TBLSTR | School master (read) | Available (SCSRC family) |
| ARCUST | Customer master (read) | Available (SCSRC family) |
| SSTMST | Student detail (read) | Available (SCSRC family) |
| SGMCLS | Class master (read) | Available (SCSRC family) |
| SGMCCU | Course unit master (read) | Available (SCSRC family) |
| MENUPRF | Menu user (read) | Available (shared utility, CTLSRC/MMSRC) |
| MENUCTL | Menu control (read) | Available (CTLSRC) |

(Physical file definitions are not staged in this folder; availability marks reflect
the program family and shared-utility confirmation. File layouts documented only
where fields are referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (SCSRC) |
| SPM876 | Available (SCSRC, staged) |
| SPM868 | Available (SCSRC, staged) |
| SPM875 | Not found |
| SGM527 | Available (SCSRC) |
| SPM869CL | Not found |
| ARR004 | Available (FASRC, staged in _SUBPROGRAMS) |
| DAT508 | Available (CTLSRC/MMSRC shared utility) |
| DAT507 | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM876FM | Available (SCSRC, staged) |

### A.4 Printer Files

None used by the staged program (printing delegated to SPM869CL, not staged).

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 9 external program calls: 7 Available (SGM580, SPM876, SPM868, SGM527, ARR004,
  DAT508, DAT507) and 2 Not found (SPM875, SPM869CL).
- 1 display file staged; 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM876CL.CLP | 27 | 01_SOURCE_FILE/SPM876CL_Reprint_School_Debit_Note/SPM876CL.CLP |
| SPM876.RPG | 297 | 01_SOURCE_FILE/SPM876CL_Reprint_School_Debit_Note/SPM876.RPG |
| SPM876FM.DSPF | 134 | 01_SOURCE_FILE/SPM876CL_Reprint_School_Debit_Note/SPM876FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |
| 2.1 | December 2026 | Fix: column-7 comment misreading corrected -- the per-line subfile write, the SPMIVD invoice lookup (L235-L244) and the SETON 51 detail-loaded flag (L245) are active code (column-4 change marker, column 7 blank); the detail subfile, the invoice columns, and the Cmd 03/Cmd 08 keys are shown when a debit note with lines is loaded |

## Appendix D: Program Call Matrix

### D.1 SPM876CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, PRGNM 'SPM865') | _SUBPROGRAMS (SGM580.rpg) |
| SPM876 | Main program (no parameters) | This module folder |

### D.2 SPM876 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| SPM868 | Debit note number search, mode 'M' (Cmd 02) | 01_SOURCE_FILE/SPM868_School_Debit_Note_Enquiry |
| SPM875 | Credit note view (Cmd 03) | Not found |
| SGM527 | School access authority check | _SUBPROGRAMS (SGM527.rpg) |
| SPM869CL | Debit note print (Cmd 08, on status 'C') | Not found |
| ARR004 | Name build from name parts (customer, student) | _SUBPROGRAMS (ARR004.rpg, from BIBASSRC/FASRC) |
| DAT508 | Screen system date with century | CTLSRC/MMSRC (confirmed available, shared utility) |
| DAT507 | DMY/YMD date conversion | CTLSRC (confirmed available) |
