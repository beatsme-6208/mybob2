# SPM863 -- Corporate Sponsor Student Class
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

**Corporate Sponsor Student Class** (menu S629) lets a school administration user
maintain corporate sponsor batches: groupings that tie a corporate customer to sponsored
student-class combinations. The user searches for or creates a sponsor batch, accepts
it into a paged sponsor student list (with school-authority checks at every level),
adds new sponsor student records (validated against the student master, the class
master, the user's school authority, the existence of an active student class record,
and a duplicate rule), views existing records read-only, and deletes records -- with
deletion blocked whenever a debit note line already exists for the same student and
class under the customer.

Every created record is stamped with the creation date, creation time and the creating
user's internal user number. The sponsor student master (SPMSPR) is the only file
updated by the module.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM863CL.CLP | 27 | Controller: SGM580 authorisation gate, call to SPM863 |
| SPM863.RPG | 680 | Main program: batch entry, new batch, sponsor list, record entry/delete |
| SPM863FM.DSPF | 269 | Display file: SCRN1 (batch entry), SCRN2 (new batch), SCRN3 (list control), SCRN4 (list subfile), SCRN5 (list hints), SCRN6 (sponsor record) |

### 1.2 Scope

In scope: the controller call chain, all six screens, all validations, the subfile
load rules, the per-row actions, the debit note delete guard, the record locks, and the
created-by audit stamp.
Out of scope / not traceable: the internal behaviour of SST501 (student search) and
SST604 (student class search/enquiry) -- both staged as 3-line placeholder stubs only,
"Unable to determine from source code." -- and of SPM864 (corporate batch enquiry,
documented under module S633).

## 2. Program Overview

### 2.1 SPM863CL (CLP, controller)

1. Declares variables: minimum level 1, internal number (zero), program name **'SPM865'**
   (as found in the staged source -- not 'SPM863'), user level, cancel code (2-char),
   school number (3-digit), special level.
2. Retrieves the signed-in user profile (RTVUSRPRF).
3. Calls SGM580 with PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM
   &SPELVL). If the returned cancel code is not 'OK', the program jumps to END and
   ends; the module never runs.
4. On 'OK', calls program SPM863 with no parameters and ends.

There is no post-processing, no temporary work files and no cleanup in this controller.

### 2.2 SPM863 (RPG, main program)

A fixed-format OPM display program. It:

- on start-up chains the menu user profile (internal user number, or zero), loads the
  menu control banner strings, fetches the system date via DAT508/DAT507 and the
  current time;
- runs the batch entry screen loop (SCRN1) with batch search (SPM864), new-batch
  creation (subroutine NEWBCH), roll-key stepping, and acceptance validation
  (existence + SGM527 school authority);
- loads the sponsor student list into subfile SCRN4 (subroutines NEWOPT and LDSFLE);
- runs the record screen loop (SCRN6): in new-record mode it validates student, class,
  school authority, active enrolment and duplicates, and writes SPMSPR records (Cmd 07);
  in existing-record mode it displays the record read-only (with created-by/date/time),
  offers Cmd 24 delete with the debit note guard, and releases the record lock on
  return;
- processes per-row selection codes ('X' select, 'M' student master, 'S' student class)
  on the list screen, then reloads the list.

Subroutines: GETNO (next batch number), NEWBCH (new batch: number, customer entry and
validation, then to the record screen), MTDREC (record screen: existing-record
display/delete and new-record validation/write), NEWOPT (load list header and subfile),
LDSFLE (load one page of the subfile), INITS2 (initialise record-screen fields).

### 2.3 SPM863FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Batch entry: sponsor batch # (editable), error line. Keys: Cmd01 Return, Cmd02 Search Sponsor Batch, Cmd07 Accept, Cmd09 Add Batch; ROLLUP(88)/ROLLDOWN(89) |
| SCRN2 | New batch: batch # (display), customer # (editable), customer name (display), error line. Keys: Cmd01 Return, Cmd03 Search Customer, Cmd07 Accept |
| SCRN3 | List control (subfile control, 14 rows / 13 displayed, overlay): batch #, customer #, customer name, column headings, error line. Keys: Cmd01, Cmd09 (Add Rec), CHANGE(02), roll keys |
| SCRN4 | List subfile row: Sel (X/M/S, error-checked), student #, student name, school, class #, course unit |
| SCRN5 | List hints record (written before the overlay): Cmd01 End, 'X' Select, 'M' Student Master, 'S' Student Class, Cmd09 Add Rec, roll keys |
| SCRN6 | Sponsor record: batch #, customer # + name (display), student # + name (new mode), class # + unit (new mode), created-by # + name, created date, created time (existing mode), error line. Keys: Cmd01 always; new mode: Cmd02 Search Student#, Cmd03 Search Student Class, Cmd07 Accept; existing mode: Cmd24 Delete |

## 3. Functional Specification

### 3.1 Batch Entry Screen (SCRN1)

The screen shows the system date and time banner, the menu control strings, the sponsor
batch number field, and the command hints. Sequence per screen entry:

1. Cmd01 (Return): end the program.
2. Cmd02 (Search Sponsor Batch): the corporate batch search (SPM864, maintenance flag
   'M') is called repeatedly until a non-zero batch number is returned; a cancelled
   search returns to this screen. When a number is returned: if the batch is found in
   the sponsor student master, the list is reloaded for it (subroutine NEWOPT) and the
   list screen is displayed; if not found, the list screen is displayed without
   reloading the list (acceptance later rejects the batch with error 12).
3. Roll keys (88/89): step to the next / previous existing sponsor batch, wrapping at
   the ends (section 3.5).
4. Cmd09 (Add Batch): the next batch number is assigned automatically (GETNO: highest
   + 1, or 1 if none); the customer screen (SCRN2) follows (section 3.2); after a valid
   customer is accepted, the record screen in new mode follows (section 3.4).
5. Cmd07 (Accept): the batch must be entered (error 11) and must exist (error 12); the
   class of the batch's sponsor record is resolved and the user's authority for that
   school is checked via SGM527 (error 14 when not authorised). On success the list is
   reloaded and the list screen is displayed; otherwise the user returns to this screen
   with the error.

### 3.2 New Batch Screen (SCRN2)

Shows the auto-assigned batch number (display only) and the customer number (editable).

1. Cmd01 (Return): back to the batch entry screen; nothing is created.
2. Cmd03 (Search Customer): the customer search (ARR830) is called repeatedly until a
   non-zero customer number is returned; a cancelled search returns to this screen.
3. Validation: the customer number must be entered (error 01) and must exist in the
   customer master (error 02). The customer name is displayed: the business name when
   present, otherwise the personal name built from the name parts (ARR004).
4. Cmd07 (Accept): proceeds to the record screen in new mode (section 3.4) to enter the
   first sponsored student and class for the new batch.

### 3.3 Sponsor Student List (SCRN5 + SCRN3 + SCRN4)

The hints record (SCRN5) is written first and the subfile control record (SCRN3,
overlay) is displayed over it. The header shows the batch number, customer number and
customer name; each row shows the student number, student name, school, class number
and course unit.

- Cmd01 (End): back to the batch entry screen.
- Cmd09 (Add Rec): opens the record screen in new mode for the displayed batch and
  customer (section 3.4, new-record mode).
- Row selection (processed row by row after screen entry, then the list is reloaded):
  - 'X' (Select): the user's authority for the row's school is checked (SGM527); if not
    authorised, error 14 is shown and the row is flagged; if authorised, the row's
    sponsor record is opened read-only (section 3.4, existing-record mode).
  - 'M' (Student Master): opens the student master enquiry (SST646) for the row's
    student (flag 'I').
  - 'S' (Student Class): opens the student class enquiry (SST604) for the row's student
    with class 0 and start date 0 (flag 'I').
  - any other value: cleared without a message.
- Roll keys: page the subfile.

### 3.4 Sponsor Student Record Screen (SCRN6)

Two modes, controlled by the "new record" indicator:

**New-record mode** (entered via Cmd 09 on the list screen, or after a new batch's
customer is accepted):

1. Cmd01 (Return): back to the list screen (the list is reloaded).
2. Cmd02 (Search Student): the student search (SST501) fills the student number; the
   student is validated against the student master and the full name is displayed
   (ARR004).
3. Cmd03 (Search Student Class): the student class search (SST604) is called for the
   student (class 0, start date 0, flag 'I'); the returned student and class fill the
   fields. The student must be entered (error 03) and exist (error 04) first.
4. Validation on every entry (and on Cmd 07): student entered (03) and exists (04);
   class entered/exists (06) with the course unit displayed; user authorised for the
   class school (SGM527, error 13); an active student class record exists for the
   student and class (error 09 -- active means end date zero/open-ended, or end date on
   or after the system date and different from the start date); no duplicate batch +
   customer + student + class record (error 10).
5. Cmd07 (Accept): when all validations pass, a sponsor student master record is
   written with the batch, customer, student, class, creation date (system date),
   creation time (current time) and created-by (internal user number). The entry fields
   are then cleared so a further student can be added to the same batch on the same
   screen.

**Existing-record mode** (entered by selecting a list row 'X'):

1. The row's sponsor record is located by batch + customer + student + class and
   locked. If it cannot be located, a "record in use" prompt (DEV500, error 05 text)
   offers to retry; the retry re-attempts the lookup.
2. The record is displayed read-only: customer number and name, student number and
   name, class number and course unit, and the created-by user name (resolved via the
   school user file), created date (converted for display) and created time.
3. Cmd24 (Delete): the customer's debit note headers and, per note, the debit note
   lines are scanned; if any line matches the record's student and class, deletion is
   blocked with error 08 and the screen is redisplayed. Otherwise the sponsor record is
   deleted and the list is reloaded.
4. Cmd01 (Return): the record lock is released and the user returns to the list.

### 3.5 List Load and Batch Stepping (subroutines NEWOPT / LDSFLE, roll keys)

- NEWOPT: re-resolves the batch's customer number and name (business name, else
  ARR004 personal name), positions the file at the batch, clears the subfile and loads
  it via LDSFLE.
- LDSFLE: reads the sponsor records of the batch in sequence; per record it resolves
  the student name (ARR004 via the student master), the school and course unit (class
  master, then course unit master), and writes up to 14 rows per page.
- Roll keys on the batch entry screen: 88 reads the next sponsor record (wrapping to
  the first at the end); 89 reads the previous record (wrapping to the last at the
  start); the batch number field is updated accordingly and the user is returned to the
  batch entry screen (the list is loaded only on acceptance).

## 4. Logical Application Structure

```
Menu S629
  +-- SPM863CL (controller)
      +-- SGM580 ............ school user authority gate ('SCH', level 1, PRGNM 'SPM865')
      +-- SPM863 ............ main program
            +-- DAT508, DAT507 .... system date fetch and conversion
            +-- SPM864 .............. sponsor batch search (Cmd 02, flag 'M')
            +-- SGM527 .............. school access authority check (3 call sites)
            +-- DEV500 ................ record-in-use prompt with retry
            +-- ARR830 ................ customer number search (Cmd 03)
            +-- ARR004 ................ build full name from name parts
            +-- SST501 ................ student number search (Cmd 02)
            +-- SST604 ................ student class search/enquiry (Cmd 03, 'S')
            +-- SST646 ................ student master enquiry ('M')
            +-- files: SPMSPR (update), ARCUST, SSTMST, SSTMTM, SGMCLS, SGMCCU,
                       SPMDNHL1, SPMDND, SCHUSR, MENUCTL, MENUPRF (read)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school authority check
(SGM580, 'SCH', level 1, program name 'SPM865' as found in source). Only an authorised
user runs the program, which loads the user's internal user number (from the menu user
profile, or zero), the menu control banner strings and the system date, then presents
the batch entry screen. From there the user can search a batch (Cmd 02, via SPM864 in
a repeat loop), step through batches with the roll keys, accept a batch (Cmd 07:
entered, existing, and school-authority checks), or create a new batch (Cmd 09: next
number auto-assigned, customer entered/validated, then the first record entered).
Acceptance loads the sponsor student list (student, name, school, class, course unit
per row, paged). On the list the user can add a new sponsor record (Cmd 09: student
and class entered or searched, full validation, write with audit stamp, then add more
to the same batch), select a row ('X': school-authority check, then read-only view
with Cmd 24 delete guarded by the debit note scan), or drill into the student master
('M') or student class ('S'). Returning at any level makes no changes; the only writes
to SPMSPR are the Cmd 07 create and the guarded Cmd 24 delete.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S629 Corporate Sponsor Student Class] --> B[Controller SPM863CL]
    B --> C[SGM580 school user auth: SCH group, level 1, program SPM865]
    C --> D{Auth OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[SPM863: load user number, menu control strings, system date]
    E --> G[Screen 1: sponsor batch entry]
    G -- Cmd 01 Return --> Z
    G -- Cmd 02 Search Batch --> H[SPM864 batch search, repeat until batch returned]
    H -- batch found in sponsor master --> K[Screen 2: sponsor student list]
    H -- batch not found --> K
    G -- roll keys --> G
    G -- Cmd 09 Add Batch --> I1[Next batch number assigned automatically]
    I1 --> I2[Screen 3: customer entry, Cmd 03 customer search]
    I2 -- customer missing or invalid --> I2
    I2 -- customer valid, Cmd 07 Accept --> J
    G -- Cmd 07 Accept --> L{Batch entered and exists}
    L -- no, error 11 or 12 --> G
    L -- yes --> L2{User authorised for batch school, SGM527}
    L2 -- no, error 14 --> G
    L2 -- yes --> K
    K -- Cmd 09 Add Rec --> J
    K -- X select, authorised --> X[Screen 4: sponsor record read-only, Cmd 24 Delete]
    K -- X select, not authorised --> K
    K -- M --> K1[SST646 student master enquiry]
    K1 --> K
    K -- S --> K2[SST604 student class enquiry]
    K2 --> K
    K -- Cmd 01 End --> G
    J[Screen 4: sponsor record entry, new mode]
    J -- Cmd 02 Search Student --> J1[SST501 student search]
    J1 --> J
    J -- Cmd 03 Search Student Class --> J2[SST604 student class search]
    J2 --> J
    J -- validation failed, errors 03 04 06 09 10 13 --> J
    J -- Cmd 07 Accept, all valid --> O[Write sponsor record, stamp date time user]
    O --> J
    J -- Cmd 01 Return --> K
    X -- Cmd 24 Delete --> D1{Debit note line matches student and class}
    D1 -- yes, error 08 --> X
    D1 -- no --> D2[Delete sponsor record, reload list]
    D2 --> K
    X -- Cmd 01 Return --> K
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Auth check returns 'OK' | SGM580 cancel code | controller ends |
| D2 | Internal user profile exists | MENUPRF chain | internal user number set to zero |
| D3 | Batch number entered (accept) | user input | error 11, re-enter |
| D4 | Batch exists | SPMSPR chain by batch | error 12, re-enter |
| D5 | User authorised for the batch school | SGM527 ('Y' only) | error 14, re-enter |
| D6 | Search returned a non-zero batch | SPM864 result | search repeats / returns to entry |
| D7 | Customer number entered (new batch) | user/search input | error 01, re-enter |
| D8 | Customer exists | ARCUST chain | error 02, re-enter |
| D9 | Student number entered (new record) | user/search input | error 03, field highlighted |
| D10 | Student exists | SSTMST chain | error 04, field highlighted |
| D11 | Class number entered and exists | SGMCLS chain | error 06, field highlighted |
| D12 | User authorised for the class school | SGM527 ('Y' only) | error 13, fields highlighted |
| D13 | Active student class record exists | SSTMTM scan (end date rule) | error 09, fields highlighted |
| D14 | No duplicate batch + customer + student + class | SPMSPR chain by full key | error 10, fields highlighted |
| D15 | Row school authorised on 'X' select | SGM527 ('Y' only) | error 14, row flagged |
| D16 | No debit note line matches student + class | SPMDNHL1/SPMDND scan | error 08, delete blocked |
| D17 | Existing record located by full key | SPMSPR chain (retry via DEV500) | in-use prompt with retry |
| D18 | Selection code is X, M or S | subfile row | value cleared silently |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 not 'OK' | Ended (no module run) |
| Authorising | SGM580 'OK' | Batch entry screen |
| Batch entry | Cmd01 | Ended |
| Batch entry | Cmd02 search result | List screen (list reloaded only if batch found) |
| Batch entry | roll keys | Batch entry (stepped batch number) |
| Batch entry | Cmd09 | New batch screen (next number assigned) |
| Batch entry | Cmd07 with validation failure | Batch entry (error shown) |
| Batch entry | Cmd07 with all checks passed | List screen |
| New batch | Cmd01 | Batch entry |
| New batch | customer invalid | New batch (error shown) |
| New batch | Cmd07, customer valid | Record screen (new mode) |
| List | Cmd01 | Batch entry |
| List | Cmd09 | Record screen (new mode) |
| List | 'X' row, authorised | Record screen (existing mode, record locked) |
| List | 'X' row, not authorised | List (error 14, row flagged) |
| List | 'M' / 'S' row | External enquiry, then List (reloaded) |
| Record (new mode) | Cmd07 with validation failure | Record (error shown) |
| Record (new mode) | Cmd07, all valid | Record (new mode, record written, fields cleared) |
| Record (new mode) | Cmd01 | List (reloaded) |
| Record (existing mode) | Cmd24, debit note match | Record (error 08) |
| Record (existing mode) | Cmd24, no match | List (record deleted, reloaded) |
| Record (existing mode) | Cmd01 | List (lock released, reloaded) |
| Any screen | user exits | Ended (no changes from returns) |

## 8. Business Rules

(Embedded in full from `SPM863-Business-Rules-Wiki.md`.)

### BR-001: School User Authentication Required, Program Name 'SPM865'
Before any module processing, the controller retrieves the signed-in user profile and
checks it against the school user authority table (program SGM580) with group 'SCH',
minimum access level 1, and program name 'SPM865'. The staged controller source declares
the program name value as 'SPM865' (not 'SPM863'); the business intent of this value is
"Unable to determine from source code.", but the practical effect is that entry to this
menu requires program-level authorisation for 'SPM865'. If the check does not return
'OK', the controller ends at once and no screen is shown.
Source: SPM863CL.CLP lines 4-19 (DCL &PRGNM VALUE('SPM865'); RTVUSRPRF; CALL SGM580
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); IF &CANCOD
*NE 'OK' GOTO END).

### BR-002: Internal User Number Comes From The Menu User Profile
On start-up the program chains the menu user profile file by user profile. If a record
exists, the user's internal user number (5-digit "user number" field of the menu user
profile) is used for every school access authority check (SGM527) and is stamped as the
"created by" value of new sponsor records. If no record exists for the user, the
internal user number is treated as zero.
Source: SPM863.RPG lines 53-55 (CHAIN MENUPRF by QUSER; found: copy user number to
internal user number; not found: zero). MENUPRF layout: staged MENUPRF.pf (key = user
profile; fields include 5-digit user number).

### BR-003: Menu Control Display Strings Are Loaded
On start-up the program opens the menu control file, chains the control record (control
key '1'), and closes the file. The control-center and control-screen text from that
record is displayed in the banner of every screen.
Source: SPM863.RPG lines 57-59 (OPEN/CHAIN/CLOSE MENUCTL); SPM863FM.DSPF (CTLCTR and
CTLSCR fields with REFFLD( MENUCTL) on every screen).

### BR-004: System Date Is Fetched With The Century And Normalised
The screen system date is obtained via program DAT508 (with the century inclusive) and
is then normalised to a comparable packed form via program DAT507 (input format DMY,
output format YMD). The normalised system date is used for the active-enrolment test
(BR-015) and stamped as the creation date of new records (BR-017). The screen date is
displayed as DD/MM/YYYY and the current time is displayed in the banner.
Source: SPM863.RPG lines 62-73 (CALL DAT508 PARM SCDATE; CALL DAT507 PARM SCDATE,
'DMY', 'YMD', OTDATE; TIME).

### BR-005: A Sponsor Batch Must Be Entered Before Acceptance
On the batch entry screen, pressing Accept (Cmd 07) with no batch number entered shows
the error "Batch # must be entered." and returns to the entry screen.
Source: SPM863.RPG lines 138-141 (batch number IFEQ zero -> error 11).

### BR-006: The Sponsor Batch Must Exist
The entered or searched batch must be found in the sponsor student master; otherwise the
error "Batch # is not valid." is shown (on acceptance) and the user returns to the batch
entry screen.
Source: SPM863.RPG lines 143-165 (CHAIN SPMSPR by batch; not found -> error 12).

### BR-007: The User Must Be Authorised For The School Of The Batch
When the batch is accepted and found, the class held by the batch's sponsor record is
resolved in the class master, and the school access authority check (program SGM527) is
run for the user against the school of that class. Only 'Y' (authorised) may continue;
otherwise the error "You are not authorised to access/mtd this batch record." is shown.
The same check is repeated for the school shown on a list row when the row is selected
(BR-021) and for the school of the class when a new record is created (BR-014).
Source: SPM863.RPG lines 144-158 (CHAIN SGMCLS by class; CALL SGM527 PARM internal user
number, school number, result; result IFNE 'Y' -> error 14).

### BR-008: Batch Search Repeats Until A Batch Is Returned
Cmd 02 on the batch entry screen calls the corporate batch enquiry program (SPM864) in
a maintenance mode (flag 'M' is passed; the search program's own screens and behaviour
are documented in module S633). The call repeats until the search returns a non-zero
batch number; if the user cancels the search, the user is returned to the batch entry
screen to retry. When a batch number is returned: if the batch is found in the sponsor
student master, the sponsor student list is reloaded for it and the user goes to the
list screen; if the batch is not found, the user still goes to the list screen but the
list is not reloaded (and the batch is rejected with error 12 if accepted).
Source: SPM863.RPG lines 87-98 (Cmd 02 DO loop: CALL SPM864 PARM batch, 'M'; returned
batch CABEQ zero -> START; CHAIN SPMSPR; found -> NEWOPT -> list screen).

### BR-009: New Batch Numbers Are Assigned Sequentially
When a new sponsor batch is created (Cmd 09 on the batch entry screen), the program
assigns the next batch number: one more than the highest existing batch number, or 1 if
the sponsor student master is empty. The number is displayed on the new-batch screen and
cannot be changed (it is display-only on screen).
Source: SPM863.RPG subroutine GETNO, lines 243-251 (SETGT highest; READP; not found ->
max + 1; found -> 1).

### BR-010: The Sponsoring Customer Is Required And Must Exist
On the new-batch screen the customer number is mandatory ("Customer # must be entered.")
and must be found in the customer master ("Customer # is not valid."). Cmd 03 on that
screen opens the customer number search (program ARR830) in a loop until a non-zero
customer number is returned; a cancelled search returns to the new-batch screen.
Source: SPM863.RPG lines 266-304 (Cmd 03 DO loop: CALL ARR830 PARM customer, 'N', 0;
customer IFEQ zero -> error 01; CHAIN ARCUST; not found -> error 02).

### BR-011: The Customer Display Name Falls Back From Business To Personal Name
The customer name shown on screen (and on the list header) is the customer's business
name when present; otherwise it is built from the customer's personal name parts
(first, last, maiden) via program ARR004. The same rule is applied when the list is
loaded and after every batch change.
Source: SPM863.RPG lines 286-298 (new-batch screen) and 580-593 (subroutine NEWOPT).

### BR-012: The Student Is Required And Must Exist
When a sponsor student record is created, the student number is mandatory ("Student #
must be entered.") and must be found in the student master ("Student # is not valid.").
Cmd 02 on the record screen opens the student number search prompt (program SST501); the
returned student is validated against the student master and the student's full name is
displayed (built via ARR004 from the student's name parts).
Source: SPM863.RPG lines 470-491 (validation, errors 03/04) and 386-404 (Cmd 02: CALL
SST501; CHAIN student master; ARR004).

### BR-013: The Class Must Be Entered And Must Exist
The class number is mandatory; a blank or not-found class both produce the error
"Class # is not valid." (the class field is highlighted). When the class is found, the
course unit name is displayed (resolved via the class's course unit in the course unit
master).
Source: SPM863.RPG lines 494-505 (class IFEQ zero -> error 06; CHAIN SGMCLS; not found
-> error 06; CHAIN SGMCCU by course unit -> unit name).

### BR-014: The User Must Be Authorised For The School Of The Class
When the class of a new record is found, the school access authority check (SGM527) is
run for the user against the school of the class. Only 'Y' may continue; otherwise the
error "You are not authorised to access this class record." is shown and the student and
class fields are highlighted.
Source: SPM863.RPG lines 507-516 (CALL SGM527 PARM internal user number, class school,
result; result IFNE 'Y' -> error 13).

### BR-015: An Active Student Class Record Must Exist
The student must have an active enrolment in the class. The program scans the student
class file for the student and class; an enrolment is considered active when its end
date is zero (open-ended) or its end date is on or after the system date and different
from its start date. If no active enrolment is found, the error "Active student class
record not found." is shown and record creation is blocked.
Source: SPM863.RPG lines 522-541 (SETLL/READ student class file by student + class;
end date IFEQ 0 -> active; end date IFGE system date ANDNE start date -> active; none
-> error 09).

### BR-016: A Duplicate Sponsor Record Is Rejected
A sponsor record can exist only once per combination of batch, customer, student and
class. If a record with that combination already exists in the sponsor student master,
the error "Sponsor student record exist not allow to create rec." is shown and creation
is blocked.
Source: SPM863.RPG lines 545-550 (CHAIN SPMSPR by batch + customer + student + class;
found -> error 10).

### BR-017: Every Created Record Carries A Creation Audit Stamp
When a record is created, the sponsor student master record is written with: the batch
number, the customer number, the student number, the class number, the creation date
(system date), the creation time (current time), and the created-by value (the user's
internal user number). After the write, the entry fields are cleared so the user can add
a further student to the same batch without leaving the record screen.
Source: SPM863.RPG lines 556-567 (copy entry fields to master fields; creation date =
system date; creation time = time; created by = internal user number; WRITER SPMSPR;
INITS2; back to record screen).

### BR-018: Deletion Is Blocked When A Debit Note Exists For The Student And Class
When Cmd 24 (Delete) is pressed on an existing sponsor record, the program scans every
debit note header of the record's customer and, for each note, every debit note line. If
any debit note line carries the same student number and class number, deletion is
blocked with the error "Debit note record exist not allow to delete this record." Only
when no matching debit note line exists is the sponsor record deleted from the sponsor
student master and the list reloaded.
Source: SPM863.RPG lines 443-464 (SETLL/READ debit note header by customer; per note
SETLL/READ debit note detail by note number; line student IFEQ record student ANDNE line
class -> error 08; otherwise CHAIN SPMSPR and DELETE).

### BR-019: Selecting A Row Opens The Record Read-Only With In-Use Protection
Selecting a list row ('X') loads that sponsor record (by batch, customer, student and
class) with a record lock, and displays it read-only on the record screen: the customer,
student, class and course unit are shown, and the created-by name (resolved via the
school user file), created date and created time are displayed. Cmd 24 (Delete) is the
only maintenance command on this screen. If the record cannot be located by its full
key, a "record in use" prompt (program DEV500) is shown with the message "Determine who
is using student rec before pressing Cmd 05" and offers to retry; the retry re-attempts
the lookup. On leaving the screen (Cmd 01) the record lock is released.
Source: SPM863.RPG lines 318-384 (existing-record path: CHAIN SPMSPR by full key; not
found -> DEV500 PARM program 'SPM863', file 'SPMSPR', retry; found -> fill display
fields including created-by name via SCHUSR and created date conversion; Cmd 01 ->
UNLCK SPMSPR); SPM863FM.DSPF SCRN6 (created-by/date/time fields and Cmd 24 displayed
only in existing-record mode).

### BR-020: The Sponsor Student List Shows Derived Data Per Row
The list (subfile) is loaded for the selected batch from the sponsor student master.
Each row displays: the student number, the student's full name (built via ARR004 from
the student master name parts), the school number (from the class master), the class
number, and the course unit name (from the course unit master via the class's course
unit). The list is paged (14 records per page, 13 displayed) and the batch number,
customer number and customer name are shown in the list header. The customer name
follows BR-011.
Source: SPM863.RPG subroutine NEWOPT lines 575-604 and subroutine LDSFLE lines 608-646;
SPM863FM.DSPF SCRN3 (SFLSIZ 14 / SFLPAG 13) and SCRN4 (row fields).

### BR-021: Per-Row Actions Are Limited To Select, Student Master, Student Class
On the list screen each row has a selection column that accepts:
- 'X' (Select): the school access authority check (SGM527) is first run against the
  school shown on the row; if the user is not authorised, the error "You are not
  authorised to access/mtd this batch record." is shown and the row is flagged; if
  authorised, the row's sponsor record is opened read-only (BR-019).
- 'M' (Student Master): opens the student master enquiry (program SST646) for the row's
  student (flag 'I' is passed).
- 'S' (Student Class): opens the student class enquiry (program SST604) for the row's
  student with class number 0 and start date 0 (flag 'I' is passed).
Any other value in the selection column is cleared without a message. After the changed
rows are processed, the list is reloaded and redisplayed.
Source: SPM863.RPG lines 190-235 (changed-row loop: SEL 'X' -> SGM527 by row school ->
error 14 or MTDREC; SEL 'S' -> CALL SST604 PARM student, 0, 0, 'I'; SEL 'M' -> CALL
SST646 PARM student, 'I'; other -> clear); SPM863FM.DSPF SCRN5 (row action hints).

### BR-022: Roll Keys Step Through Existing Sponsor Batches
On the batch entry screen the roll-up and roll-down keys step through existing sponsor
batches: roll-up moves to the next batch (wrapping to the first batch at the end);
roll-down moves to the previous batch (wrapping to the last batch at the start). The
list is not reloaded by the roll keys; it is loaded when the batch is accepted.
Source: SPM863.RPG lines 109-134 (indicator 88: READ next, wrap via SETLL; indicator 89:
READP previous, wrap via SETGT); SPM863FM.DSPF (ROLLUP(88)/ROLLDOWN(89)).

### BR-023: Returning At Any Level Makes No Changes
Cmd 01 (Return/End) is available on every screen and simply backs out: from the record
screen to the list (releasing any record lock), from the list to the batch entry
screen, from the new-batch screen to the batch entry screen, and from the batch entry
screen it ends the program. No data is changed by returning.
Source: SPM863.RPG lines 84 (entry screen -> END), 176-177 (list -> entry), 263-264
(new batch -> entry), 380-384 (record -> list, UNLCK SPMSPR in existing-record mode).

## 9. User Stories

(Embedded in full from `SPM863-User-Stories.md`.)

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can maintain corporate sponsor
student records.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, 'SCH', minimum level 1, program name 'SPM865' as declared in the
  staged controller).
- If the check does not return 'OK', the controller ends immediately and no screen is
  shown.
- On success, the program runs with my internal user number, user level, school number
  and special level as returned by the check.

### US-002 | Have my internal user number picked up from my menu profile
As a **school administration user**, I want my internal user number to be taken from my
menu user profile, so that the same number is used for school authority checks and is
stamped on every record I create.
Acceptance criteria:
- On start-up, the menu user profile is chained by my user profile.
- If my record exists, its 5-digit user number is used for every school access
  authority check (SGM527) in the session and is stamped as "created by" on new sponsor
  records.
- If my record does not exist, the internal user number is treated as zero.

### US-003 | Search an existing sponsor batch
As a **school administration user**, I want to search the sponsor batch number, so
that I can open the batch I need without typing.
Acceptance criteria:
- Cmd 02 on the batch entry screen opens the corporate batch search (SPM864) in
  maintenance mode (flag 'M').
- The search repeats until a batch number is returned; if I cancel the search I am
  returned to the batch entry screen to retry.
- If the returned batch is found in the sponsor student master, the sponsor student
  list is loaded for it and I go to the list screen.
- If the batch is not found, the list is not reloaded, and accepting the batch is
  rejected with "Batch # is not valid."

### US-004 | Page through existing sponsor batches with the roll keys
As a **school administration user**, I want to step through existing sponsor batches
with the roll keys, so that I can browse nearby batches quickly.
Acceptance criteria:
- Roll-up on the batch entry screen moves to the next sponsor batch; at the last batch
  it wraps to the first.
- Roll-down moves to the previous sponsor batch; at the first batch it wraps to the
  last.
- The list is loaded only when the batch is accepted (Cmd 07).

### US-005 | Create a new sponsor batch for a customer
As a **school administration user**, I want to create a new sponsor batch, so that a
corporate customer's sponsorship can be recorded for its students.
Acceptance criteria:
- Cmd 09 (Add Batch) assigns the next batch number automatically: one more than the
  highest existing batch number, or 1 if none exist. The number is shown but cannot be
  changed.
- I am taken to the new-batch screen, where the customer number is mandatory
  ("Customer # must be entered.") and must exist ("Customer # is not valid.").
- Cmd 03 on the new-batch screen opens the customer search (ARR830) and repeats until a
  customer number is returned; a cancelled search returns to the new-batch screen.
- The customer name is displayed automatically: the business name when present,
  otherwise the personal name built from the name parts.
- On Cmd 07 (Accept) I go directly to the sponsor student record screen to enter the
  first sponsored student and class for the new batch.

### US-006 | Accept the batch into the list with authority checks
As a **school administration user**, I want the batch validated and my school authority
checked before I see its student list, so that I cannot work on a batch outside my
authorised schools.
Acceptance criteria:
- Accepting with no batch number entered shows "Batch # must be entered."
- Accepting a batch that does not exist shows "Batch # is not valid."
- When the batch is found, the school of the batch's class is checked against my
  authority (SGM527); if I am not authorised, "You are not authorised to access/mtd
  this batch record." is shown and the list is not opened.
- On success, the sponsor student list for the batch is displayed.

### US-007 | See the sponsor student list for the batch
As a **school administration user**, I want to see every sponsored student-class
combination in the batch, so that I can review what the customer sponsors.
Acceptance criteria:
- The list header shows the batch number, the customer number and the customer name.
- Each row shows the student number, the student's full name, the school number, the
  class number and the course unit name.
- The list is paged (14 records per page) and the row action hints are shown ('X'
  Select, 'M' Student Master, 'S' Student Class, Cmd 09 Add Rec, Cmd 01 End).

### US-008 | Add a sponsor student record to a batch
As a **school administration user**, I want to add a sponsored student and class to a
batch, so that the customer's sponsorship of that student's class is recorded.
Acceptance criteria:
- Cmd 09 (Add Rec) on the list screen opens the record screen for the displayed batch
  and customer; after a new batch is created (US-005) the same screen follows the
  customer entry.
- Cmd 02 (Search Student) opens the student search (SST501); the returned student is
  validated and the student's full name is displayed.
- Cmd 03 (Search Student Class) opens the student class search (SST604) for the
  student; the returned student and class fill the fields.
- On Cmd 07 (Accept), after all validations pass (US-009), a sponsor record is written
  with the batch, customer, student, class, creation date (system date), creation time
  and created-by (my internal user number).
- After a record is created the entry fields are cleared and I can add a further
  student to the same batch without leaving the record screen.

### US-009 | Be validated before a record is created
As a **school administration user**, I want invalid sponsor record entries rejected
with clear messages, so that the sponsor master only holds correct, authorised
sponsorships.
Acceptance criteria:
- A missing student number gives "Student # must be entered."; a student not in the
  student master gives "Student # is not valid."
- A missing or not-found class gives "Class # is not valid."
- If I am not authorised for the school of the class (SGM527), "You are not authorised
  to access this class record." is shown.
- If the student has no active enrolment in the class (an enrolment is active when its
  end date is open-ended, or its end date is on/after today and different from its start
  date), "Active student class record not found." is shown.
- If the same batch + customer + student + class combination already exists, "Sponsor
  student record exist not allow to create rec." is shown.

### US-010 | View an existing sponsor student record (read-only)
As a **school administration user**, I want to open a sponsor record read-only, so that
I can see who created it and when, before deciding to delete it.
Acceptance criteria:
- Marking a list row 'X' opens the row's sponsor record, locked, with the customer,
  student, class and course unit displayed.
- The created-by user name (resolved from the internal user number), the created date
  and the created time are displayed.
- On this screen only Cmd 01 (Return) and Cmd 24 (Delete) are offered.
- If the record cannot be located by its full key, a "record in use" prompt is shown
  with "Determine who is using student rec before pressing Cmd 05" and offers to retry.
- Returning (Cmd 01) releases the record lock and goes back to the list.

### US-011 | Delete a sponsor student record, with the debit note guard
As a **school administration user**, I want to delete a sponsor record only when it has
not been billed, so that the sponsor master never loses a record that already has
debits against it.
Acceptance criteria:
- Cmd 24 (Delete) on the existing-record screen scans every debit note of the customer
  and every line of each note.
- If any debit note line carries the same student and class, deletion is blocked with
  "Debit note record exist not allow to delete this record." and the screen is
  redisplayed.
- If no matching line exists, the sponsor record is deleted and the list is reloaded.

### US-012 | Drill into the student master or student class for a row
As a **school administration user**, I want to jump from a list row to the student
master or student class enquiry, so that I can see the underlying student data.
Acceptance criteria:
- Marking a row 'M' opens the student master enquiry (SST646) for the row's student.
- Marking a row 'S' opens the student class enquiry (SST604) for the row's student.
- Marking a row 'X' is first checked against my school authority for the row's school
  (SGM527); if I am not authorised, "You are not authorised to access/mtd this batch
  record." is shown and the row is flagged.
- Any other value in the selection column is cleared without a message.
- After the changed rows are processed, the list is reloaded and redisplayed.

### US-013 | Leave at any point without making changes
As a **school administration user**, I want to leave the module at any point without
changing data, so that a mistaken session cannot affect the sponsor master.
Acceptance criteria:
- Cmd 01 on the record screen returns to the list (releasing any record lock).
- Cmd 01 on the list screen returns to the batch entry screen.
- Cmd 01 on the new-batch screen returns to the batch entry screen.
- Cmd 01 on the batch entry screen ends the program.
- No data is changed by any of these returns.

## 9A. Embedded ERD (Business View)

(Full content of `SPM863-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Sponsor Student Record | SPMSPR | Batch number (record unique per batch + customer + student + class) | The sponsor master; the only file updated (write, delete) |
| Customer | ARCUST | Customer number | The sponsoring corporate customer; existence and name lookup |
| Student | SSTMST | Student number | Sponsored student; existence and name lookup |
| Student Class | SSTMTM | Student + class | Enrolment records; the active-enrolment test for new sponsor records |
| Class | SGMCLS | Class number | Sponsored class; school and course unit resolution |
| Course Unit | SGMCCU | Course unit code | Course unit name shown on the list and record screens |
| School User | SCHUSR | Internal user number | Created-by user name displayed on existing records |
| Debit Note Header | SPMDNHL1 | Customer number | Customer's debit notes; scanned by the delete guard |
| Debit Note Detail | SPMDND | Debit note number | Debit note lines (student, class); the delete guard compares these |
| Menu User Profile | MENUPRF | User profile | Source of the internal user number used for authority checks and the created-by stamp |
| Menu Control | MENUCTL | Control key ('1') | Control-center and control-screen display strings |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CUSTOMER ||--o{ SPONSOR_STUDENT_RECORD : "sponsors"
    STUDENT ||--o{ SPONSOR_STUDENT_RECORD : "is sponsored in"
    CLASS ||--o{ SPONSOR_STUDENT_RECORD : "class of"
    STUDENT_CLASS ||--o{ SPONSOR_STUDENT_RECORD : "authorises when active"
    CLASS }o--|| COURSE_UNIT : "belongs to"
    STUDENT ||--o{ STUDENT_CLASS : "enrolled in"
    CLASS ||--o{ STUDENT_CLASS : "holds"
    CUSTOMER ||--o{ DEBIT_NOTE_HEADER : "billed by"
    DEBIT_NOTE_HEADER ||--o{ DEBIT_NOTE_DETAIL : "lines"
    DEBIT_NOTE_DETAIL }o--|| STUDENT : "debited to"
    DEBIT_NOTE_DETAIL }o--|| CLASS : "debited for"
    MENU_USER_PROFILE ||--o| SCHOOL_USER : "resolves to"
    SCHOOL_USER ||--o{ SPONSOR_STUDENT_RECORD : "created"

    SPONSOR_STUDENT_RECORD {
        string BatchNumber
        string CustomerNumber
        string StudentNumber
        string ClassNumber
        date CreatedDate
        time CreatedTime
        string CreatedBy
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
    STUDENT_CLASS {
        string StudentNumber
        string ClassNumber
        date StartDate
        date EndDate
    }
    CLASS {
        string ClassNumber
        string SchoolNumber
        string CourseUnitCode
    }
    COURSE_UNIT {
        string CourseUnitCode
        string CourseUnitName
    }
    SCHOOL_USER {
        string InternalUserNumber
        string UserName
    }
    DEBIT_NOTE_HEADER {
        string CustomerNumber
        string DebitNoteNumber
    }
    DEBIT_NOTE_DETAIL {
        string DebitNoteNumber
        string StudentNumber
        string ClassNumber
    }
    MENU_USER_PROFILE {
        string UserProfile
        string InternalUserNumber
    }
    MENU_CONTROL {
        string ControlKey
        string ControlCenterText
        string ControlScreenText
    }
```

### 9A.3 Entity Definitions

Field names are as referenced in the staged RPG (file definitions are not staged in
this folder except MENUPRF; names for other files are inferred from the program).

#### 9A.3.1 Sponsor Student Record (SPMSPR)

| Field | Type | Business meaning |
|---|---|---|
| SPSBCH | Numeric | Sponsor batch number (first key field) |
| SPSSNM | Numeric | Sponsoring customer number (key part) |
| SPSSTN | Numeric | Sponsored student number (key part) |
| SPSCLN | Numeric | Sponsored class number (key part) |
| SPSCDT | Date (packed) | Creation date, stamped with the system date |
| SPSCTI | Time (packed) | Creation time, stamped with the current time |
| SPSCID | Numeric | Created-by internal user number (from the menu user profile) |

#### 9A.3.2 Customer (ARCUST)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric | The sponsoring customer (key) |
| CSBUSN | Char | Business name; used for display when present |
| CSFRST / CSLAST / CSMAID | Char | Personal name parts; combined by ARR004 when the business name is blank |

#### 9A.3.3 Student (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | The sponsored student (key) |
| SSFNAM / SSLNAM / SSONAM | Char | Student name parts; combined by ARR004 for display |

#### 9A.3.4 Student Class (SSTMTM)

| Field | Type | Business meaning |
|---|---|---|
| Student number + class number | Numeric | Enrolment key (the program scans by student then class) |
| SSMCSD | Date (packed) | Enrolment start date |
| SSMCED | Date (packed) | Enrolment end date; zero = open-ended, and the basis of the "active" test |

#### 9A.3.5 Class (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | The sponsored class (key) |
| STRNUM | Numeric | School of the class (used by the SGM527 authority checks and shown on list rows) |
| SGUNUM | Char | Course unit of the class (links to the course unit master) |

#### 9A.3.6 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | Char | Course unit code (key) |
| SGUSNM | Char | Course unit name shown on the list rows and the record screen |

#### 9A.3.7 School User (SCHUSR)

| Field | Type | Business meaning |
|---|---|---|
| Internal user number | Numeric | 5-digit internal user number (key) |
| SCHNAM | Char | User name displayed as "created by" on existing sponsor records |

#### 9A.3.8 Debit Note Header (SPMDNHL1)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric | Owning customer (key); the delete guard scans all notes of the record's customer |
| SPDNUM | Numeric | Debit note number (links to the detail lines) |

#### 9A.3.9 Debit Note Detail (SPMDND)

| Field | Type | Business meaning |
|---|---|---|
| SPDNUM | Numeric | Debit note number (key) |
| SPDSTN | Numeric | Student on the debit note line (compared with the sponsor record's student) |
| SPDCLN | Numeric | Class on the debit note line (compared with the sponsor record's class) |

#### 9A.3.10 Menu User Profile (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | Char 10 | User profile (key; chained with the signed-in profile) |
| MENUSR | Numeric 5 | Internal user number; copied into the session (zero when no record) |
| MENDEF / MENJBD / MENPRQ / MENUJQ / MENCMP | Char / Numeric | Other profile defaults (default menu, job description, override output queue, job queue, default company) -- not consumed by this module |

#### 9A.3.11 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | Control record; the program chains key '1' |
| CTLCTR | Char | Control-center text displayed in the screen banner |
| CTLSCR | Char | Control-screen text displayed in the screen banner |

### 9A.4 Relationship Descriptions

- **CUSTOMER -- SPONSOR_STUDENT_RECORD:** a customer can sponsor many
  student-class combinations across batches; every sponsor record carries the
  customer number.
- **STUDENT -- SPONSOR_STUDENT_RECORD:** a student can appear in many sponsor records
  (different batches, classes, customers).
- **CLASS -- SPONSOR_STUDENT_RECORD:** a class can be sponsored by many records; the
  class provides the school (for authority checks) and the course unit (for display).
- **STUDENT_CLASS -- SPONSOR_STUDENT_RECORD:** a sponsor record may only be created
  while an active student class record exists for the same student and class (end date
  open-ended, or end date on/after the system date and different from the start date).
- **CLASS -- COURSE_UNIT:** each class belongs to one course unit, looked up for the
  course unit name on the list and record screens.
- **CUSTOMER -- DEBIT_NOTE_HEADER -- DEBIT_NOTE_DETAIL:** a customer's debit notes are
  headers with detail lines; the delete guard walks the customer's headers and their
  lines, and blocks deletion when any line matches the sponsor record's student and
  class.
- **DEBIT_NOTE_DETAIL -- STUDENT / CLASS:** debit note lines reference the debited
  student and class, which is what makes the guard possible.
- **MENU_USER_PROFILE -- SCHOOL_USER:** the menu user profile resolves the signed-in
  user profile to an internal user number; the school user file resolves that number to
  the displayed user name.
- **SCHOOL_USER -- SPONSOR_STUDENT_RECORD:** each sponsor record stamps the creating
  user's internal user number, giving creation auditability.
- **MENU_CONTROL:** a control record providing the banner display strings; it has no
  record-level relationship to the other entities.

### 9A.5 Key Design Notes

- SPMSPR is the only file this module updates (write on create, delete on Cmd 24, and
  record locks while an existing record is displayed); all other entities are read-only
  references.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The sponsor student list on screen is a derived, in-session subfile (display file
  SCRN3/SCRN4), not a stored entity.
- The delete guard intentionally matches on student + class only (no period or batch),
  so any historical debit note line for that student and class under the customer blocks
  deletion.
- The batch key is the leading key field of SPMSPR; the full record key is batch +
  customer + student + class (used by the duplicate check and by the record
  selection/delete paths).

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Customer number must be entered (new batch) | 01 |
| V02 | Customer must exist in the customer master | 02 |
| V03 | Batch number must be entered (accept on entry screen) | 11 |
| V04 | Batch must exist in the sponsor student master | 12 |
| V05 | User must be authorised for the school of the batch | 14 |
| V06 | Student number must be entered (new record) | 03 |
| V07 | Student must exist in the student master | 04 |
| V08 | Class number must be entered and must exist | 06 |
| V09 | User must be authorised for the school of the class | 13 |
| V10 | Student must have an active student class record | 09 |
| V11 | No duplicate sponsor record per batch + customer + student + class | 10 |
| V12 | Deletion blocked when a debit note line matches student + class | 08 |
| V13 | Row selection column accepts X, M, S only; other values are cleared | (no message; value cleared) |

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Sponsor batch | SPMSPR (batch key) | Grouping of sponsored student-class combinations for a customer |
| Sponsor student record | SPMSPR | One sponsored student in one class under one batch and customer, with creation audit |
| Sponsoring customer | ARCUST | The corporate customer (business or personal name) |
| Active student class | SSTMTM | The enrolment that authorises a new sponsor record |
| Debit note line | SPMDND | The billing evidence that blocks deletion |
| Sponsor student list | in-session subfile (SCRN3/SCRN4) | Derived, paged view of a batch's sponsor records |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SPM863FM | Display | read/write | SCRN1 batch entry, SCRN2 new batch, SCRN3/4 list subfile, SCRN5 list hints, SCRN6 record |
| SPMSPR | Disk (update) | chain, setll, setgt, read, readp, write, delete, lock/unlock | Sponsor student master: the only updated file |
| ARCUST | Disk (keyed) | chain | Customer existence and name (business, personal parts) |
| SSTMST | Disk (keyed) | chain | Student existence and name parts |
| SSTMTM | Disk (keyed) | setll, read | Active-enrolment test (student + class) |
| SGMCLS | Disk (keyed) | chain | Class existence, school number, course unit |
| SGMCCU | Disk (keyed) | chain | Course unit name |
| SPMDNHL1 | Disk (keyed) | setll, read | Customer's debit note headers (delete guard) |
| SPMDND | Disk (keyed) | setll, read | Debit note lines, student + class (delete guard) |
| SCHUSR | Disk (keyed) | chain | Created-by user name display |
| MENUCTL | Disk (keyed) | open, chain, close | Banner control strings (control key '1') |
| MENUPRF | Disk (keyed) | chain | Internal user number (zero when no record) |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** batch number (typed, searched via SPM864, or stepped with roll keys);
   customer number (typed or searched via ARR830); student number (typed or searched
   via SST501); class number (typed or searched via SST604); row selection codes
   (X/M/S).
2. **Derivation:** customer name (business name, else ARR004 personal name); student
   name (ARR004 from name parts); course unit name (via the class's course unit);
   created-by name (via the school user file); system date via DAT508/DAT507; internal
   user number via the menu user profile.
3. **Validation:** batch (entered, existing, school authority via SGM527); customer
   (entered, existing); student (entered, existing); class (entered, existing, school
   authority via SGM527); active enrolment (SSTMTM end-date rule); duplicate (SPMSPR
   full key); deletion (debit note scan).
4. **Output:** sponsor record write (SPMSPR) with the creation stamp; sponsor record
   delete (SPMSPR) when the debit note guard passes; subfile display (list); record
   locks held while an existing record is displayed.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Batch entry screen

| Field (business) | Behaviour |
|---|---|
| Date / Time banner | System date (DD/MM/YYYY) and time (display only) |
| Menu control strings | Control center / control screen text (display only) |
| Corporate Sponsor Batch | Editable batch number |
| Error line | Validation messages (red) |
| Keys | Cmd01 Return, Cmd02 Search Sponsor Batch, Cmd07 Accept, Cmd09 Add Batch; ROLLUP/ROLLDOWN step through existing batches |

### 14.2 SCRN2 -- New batch screen

| Field (business) | Behaviour |
|---|---|
| Batch Number | Display only; auto-assigned next number |
| Customer Number | Editable; Cmd03 search (ARR830) |
| Customer name | Display; business name, else built personal name |
| Error line | Customer validation messages (blinking) |
| Keys | Cmd01 Return, Cmd03 Search Customer, Cmd07 Accept; roll key hint shown |

### 14.3 SCRN5 + SCRN3 + SCRN4 -- Sponsor student list

| Field (business) | Behaviour |
|---|---|
| Batch # / Customer # / Customer name | Display (list header) |
| Student #, Student Name | Display per row (derived from the sponsor record and student master) |
| School, Class #, Course | Display per row (derived from the class and course unit masters) |
| Selection column | X (Select) / M (Student Master) / S (Student Class); other values cleared |
| Error line | Validation messages (red) |
| Hints | Cmd01 End, 'X' Select, 'M' Student Master, 'S' Student Class, Cmd09 Add Rec, Roll keys to Page |
| Keys | Cmd01, Cmd09 (Add Rec), CHANGE(02), roll keys; subfile 14 records / 13 displayed |

### 14.4 SCRN6 -- Sponsor student record screen

| Field (business) | Behaviour |
|---|---|
| Batch # | Display |
| Customer Number / name | Display |
| Student Number / name | New mode: editable + Cmd02 search; Existing mode: display |
| Class Number / unit | New mode: editable + Cmd03 search; Existing mode: display |
| Created By (# and name) | Existing mode: display (name via the school user file) |
| Created Date / time | Existing mode: display (date shown DD/MM/YYYY) |
| Error line | Validation messages (red); offending fields highlighted |
| Keys | Cmd01 Return (both modes); new mode: Cmd02 Search Student#, Cmd03 Search Student Class, Cmd07 Accept; existing mode: Cmd24 Delete |

## 15. Reports

No printer file is used by the staged program; the module produces no printed report.
The display file carries the PRINT keyword, but no print routine is invoked in the
staged source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SPM863CL | School user authority check ('SCH', level 1, PRGNM 'SPM865') | Available (staged) |
| 2 | SPM863 | SPM863CL | Main program | Available (staged, this module) |
| 3 | SPM864 | SPM863 | Corporate batch search (Cmd 02, flag 'M') | Available (staged, module S633) |
| 4 | DAT508 | SPM863 | System date with century | Available (staged) |
| 5 | DAT507 | SPM863 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| 6 | SGM527 | SPM863 | School access authority check (3 call sites) | Available (staged) |
| 7 | DEV500 | SPM863 | Record-in-use prompt with retry | Available (CTLSRC) |
| 8 | ARR830 | SPM863 | Customer number search (Cmd 03) | Available (staged) |
| 9 | ARR004 | SPM863 | Build full name from name parts | Available (staged) |
| 10 | SST501 | SPM863 | Student number search (Cmd 02 on record screen) | Not found (staged stub only) |
| 11 | SST604 | SPM863 | Student class search/enquiry (Cmd 03, 'S') | Not found (staged stub only) |
| 12 | SST646 | SPM863 | Student master enquiry ('M') | Available (staged) |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SPM863FM | SCRN1, SCRN2, SCRN3 (SFLCTL), SCRN4 (SFL), SCRN5, SCRN6 | SPM863 |

## 17. Error Handling

- All validation failures raise a numbered message (01-14, listed in section 8 / the
  wiki) on the error line and return the user to the current screen; no data is lost on
  re-entry, and offending fields are highlighted where the source sets the
  highlight indicators.
- Invalid row selection values are cleared silently (the selection cell is
  error-checked; no message is raised).
- The record-in-use situation (existing record not located by full key) is handled by
  the DEV500 prompt with a retry option; if the user does not retry, the record screen
  is displayed with the previous field values (defensive path; outcome "Unable to
  determine from source code.").
- Record locks: an existing record is locked while displayed (chained on an update
  file) and explicitly unlocked on Cmd 01; the controller has no cleanup to perform.
- The debit note guard is a hard pre-flight check for deletion (error 08).

## 18. Security

- Entry gate: SGM580 ('SCH', minimum level 1, PRGNM 'SPM865' -- as found in the staged
  controller; not the module's own program name 'SPM863'; see BR-001). The returned
  internal user number, user level, school number and special level are passed to the
  program context; a failed check ends the run at once.
- School scope: SGM527 is called at three points (batch school on acceptance, row
  school on 'X' select, class school on record creation), each with the user's internal
  user number from the menu user profile; only 'Y' continues.
- Auditability: every created record stamps the creating user's internal user number,
  and the displayed created-by name is resolved through the school user file.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S629 Corporate Sponsor Student Class] --> L2[Level 2: SPM863CL controller]
    L2 --> L3a[SGM580 auth gate]
    L2 --> L3b[SPM863 main program]
    L3b --> L4a[SPM864 batch search]
    L3b --> L4b[DAT508 system date]
    L3b --> L4c[DAT507 date convert]
    L3b --> L4d[SGM527 school authority]
    L3b --> L4e[DEV500 in-use prompt]
    L3b --> L4f[ARR830 customer search]
    L3b --> L4g[ARR004 name build]
    L3b --> L4h[SST501 student search]
    L3b --> L4i[SST604 student class]
    L3b --> L4j[SST646 student master]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S629 | 1 |
| 2 | SPM863CL | 1 |
| 3 | SGM580, SPM863 | 2 |
| 4 | SPM864, DAT508, DAT507, SGM527, DEV500, ARR830, ARR004, SST501, SST604, SST646 | 10 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S629] --> CLP[SPM863CL controller]
    CLP --> A1[SGM580 auth]
    CLP --> P[SPM863 main program]
    P --> B1[SPM864 batch search]
    P --> B2[DAT508 system date]
    P --> B3[DAT507 date convert]
    P --> B4[SGM527 school authority]
    P --> B5[DEV500 in-use prompt]
    P --> B6[ARR830 customer search]
    P --> B7[ARR004 name build]
    P --> B8[SST501 student search]
    P --> B9[SST604 student class]
    P --> B10[SST646 student master]
    P --> F1[SPM863FM display file]
    P --> F2[SPMSPR sponsor master, update]
    P --> F3[ARCUST, SSTMST, SSTMTM, SGMCLS, SGMCCU, read]
    P --> F4[SPMDNHL1, SPMDND debit notes, read]
    P --> F5[SCHUSR, MENUCTL, MENUPRF, read]
```

## 21. Logical Architecture

- **Presentation:** 5250 display screens: batch entry (SCRN1), new batch (SCRN2),
  sponsor list (SCRN5 hints + SCRN3 control overlay + SCRN4 subfile), and the sponsor
  record screen in two modes (SCRN6).
- **Business logic:** single OPM RPG program (SPM863) implementing screen flow,
  validation, subfile build, the debit note delete guard, record locks and the
  creation audit stamp.
- **Control/orchestration:** OPM CL controller (SPM863CL) owning only the SGM580
  authorisation gate and the call to SPM863.
- **Data:** one updated master (SPMSPR, sponsor student master) plus read-only
  reference masters (customer, student, student class, class, course unit, school
  user, debit notes, menu profile, menu control).
- **External:** none beyond the called enquiry/search programs (SST501, SST604,
  SST646, SPM864, ARR830).

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- 680-line fixed-format OPM RPG with a single main loop built from GOTO/TAG navigation
  (START, SCR01, SCR05, SCR06, RETRY, ENDMTD) plus 6 subroutines (GETNO, NEWBCH, MTDREC,
  NEWOPT, LDSFLE, INITS2); the record screen (MTDREC) interleaves the existing-record
  and new-record paths with one indicator.
- The same SGM527 authority call block is repeated three times (batch acceptance, row
  select, class validation) with slightly different error messages and highlight
  indicators.
- The customer-name resolution (business name, else ARR004 personal name) is duplicated
  in the new-batch path and in NEWOPT.

### 23.2 Notable Patterns

- Controller-managed single auth gate (SGM580) with no work-file lifecycle; the RPG
  owns all data access.
- Indicator-driven dual-mode screen (SCRN6): new-record mode offers search/accept;
  existing-record mode offers delete; field enablement and created-by display are
  indicator-controlled in the display file.
- Record locking via chained access on the update file, with an explicit unlock on
  return and a DEV500 "record in use" retry prompt when the full key does not resolve.
- Subfile paging pattern (NEWOPT/LDSFLE) with per-row master-data enrichment (student
  name, school, course unit).
- Creation audit stamp (date, time, internal user number) written with every new record.

### 23.3 Missing Documentation

- SST501 and SST604: staged as 3-line placeholder stubs only -- interfaces documented
  from call sites only ("Unable to determine from source code.").
- SPM864: documented under module S633; the 'M' flag's exact screen-level effect is
  covered there.
- The business intent of the SGM580 program name 'SPM865' in the controller is not
  documented in source.
- Message 07 is defined but never raised (see 23.4).

### 23.4 Commented-out / removed code

No commented-out code (column 7 '-') was found in the staged source. The observations
recorded instead:

| Location | Observation | What it means |
|---|---|---|
| SPM863CL.CLP line 9 | &PRGNM default value 'SPM865' | SGM580 gate uses a different program name than the module itself; intent "Unable to determine from source code." |
| SPM863.RPG line 673 | Message 07 "Sponsor student class rec does not exist." | Defined in the message table but never referenced by any operation |
| SPM863FM.DSPF line 8 | PRINT keyword | Display file supports print, but no print operation is invoked in the staged program |
| SPM863FM.DSPF history stamps | 1991 (VINCENT/QPGMR) and 2005 (TAYLH) recompile stamps | Display file maintained since 1991; no commented-out fields present |

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SPM863FM | Display file (staged) | Available (staged) |
| SPMSPR | Sponsor student master (update) | Available (SCSRC family, definition not staged) |
| ARCUST | Customer master (read) | Available (SCSRC family, definition not staged) |
| SSTMST | Student master (read) | Available (SCSRC family, definition not staged) |
| SSTMTM | Student class (read) | Available (SCSRC family, definition not staged) |
| SGMCLS | Class master (read) | Available (SCSRC family, definition not staged) |
| SGMCCU | Course unit master (read) | Available (SCSRC family, definition not staged) |
| SCHUSR | School user (read) | Available (SCSRC family, definition not staged) |
| SPMDNHL1 | Debit note header (read) | Available (SCSRC family, definition not staged) |
| SPMDND | Debit note detail (read) | Available (SCSRC family, definition not staged) |
| MENUCTL | Menu control (read) | Available (CTLSRC) |
| MENUPRF | Menu user profile (read) | Available (staged) |

(Physical file definitions are not staged in this folder except MENUPRF; file layouts
are documented only where fields are referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (staged) |
| SPM863 | Available (staged, this module) |
| SPM864 | Available (staged, module S633) |
| DAT508 | Available (staged) |
| DAT507 | Available (CTLSRC) |
| SGM527 | Available (staged) |
| DEV500 | Available (CTLSRC) |
| ARR830 | Available (staged) |
| ARR004 | Available (staged) |
| SST501 | Not found (staged stub only) |
| SST604 | Not found (staged stub only) |
| SST646 | Available (staged) |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM863FM | Available (staged) |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 12 external program dependencies: 10 Available (SGM580, SPM863, SPM864, DAT508,
  DAT507, SGM527, DEV500, ARR830, ARR004, SST646) and 2 Not found (SST501, SST604 --
  both staged as 3-line stubs only).
- 1 display file staged; 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM863CL.CLP | 27 | 01_SOURCE_FILE/SPM863CL_Corporate_Sponsor_Student_Class/SPM863CL.CLP |
| SPM863.RPG | 680 | 01_SOURCE_FILE/SPM863CL_Corporate_Sponsor_Student_Class/SPM863.RPG |
| SPM863FM.DSPF | 269 | 01_SOURCE_FILE/SPM863CL_Corporate_Sponsor_Student_Class/SPM863FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SPM863CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, PRGNM 'SPM865') | _SUBPROGRAMS (SGM580.rpg, real content) |
| SPM863 | Main program (no parameters) | This module folder |

### D.2 SPM863 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| SPM864 | Sponsor batch search (Cmd 02, flag 'M') | 01_SOURCE_FILE/SPM864CL_Corporate_Student_Batch_Enquiry |
| DAT508 | System date with century | _SUBPROGRAMS (DAT508.rpg, real content) |
| DAT507 | DMY/YMD date conversions | CTLSRC (confirmed available) |
| SGM527 | School access authority check (3 sites) | _SUBPROGRAMS (SGM527.rpg, real content) |
| DEV500 | Record-in-use prompt with retry | CTLSRC (confirmed available) |
| ARR830 | Customer number search (Cmd 03) | _SUBPROGRAMS (ARR830.rpg, real content) |
| ARR004 | Build full name from name parts | _SUBPROGRAMS (ARR004.rpg, real content) |
| SST501 | Student number search (Cmd 02 on record screen) | Not found (staged stub only) |
| SST604 | Student class search/enquiry (Cmd 03, 'S') | Not found (staged stub only) |
| SST646 | Student master enquiry ('M') | _SUBPROGRAMS (SST646.rpg, real content) |
