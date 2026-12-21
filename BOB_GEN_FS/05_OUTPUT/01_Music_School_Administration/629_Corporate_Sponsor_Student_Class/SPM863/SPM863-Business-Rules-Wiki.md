# Corporate Sponsor Student Class
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S629 | Primary Program: SPM863 | Controller: SPM863CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Corporate Sponsor
Student Class** module (menu S629). The module maintains "sponsor batches": groupings
of corporate (customer) sponsorship for specific students attending specific classes.
A school user can search for or create a sponsor batch, review the list of sponsor
student records in a batch, add new sponsor student records to a batch, view an
existing sponsor student record, and delete a sponsor student record (blocked where the
record has already been billed on a debit note).

The content is derived strictly from the staged source:

- `SPM863CL.CLP` (controller, 27 lines)
- `SPM863.RPG` (main program, 680 lines)
- `SPM863FM.DSPF` (display file, 6 record formats: SCRN1, SCRN2, SCRN3, SCRN4, SCRN5, SCRN6)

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
11. Modification History
12. Known Gaps and Business Risks
13. Considerations for Modernisation

## 1. System Overview

**Corporate Sponsor Student Class** is a maintenance module of the Music School
Administration System. A sponsor batch ties a corporate customer to one or more
sponsored student-class combinations. The user:

1. Enters or searches a sponsor batch number on the batch entry screen.
2. Accepts the batch (Cmd 07). The system checks the batch exists and that the user is
   authorised for the school of the batch, then displays the sponsor student list for
   the batch (one row per sponsored student-class combination, with the student name,
   school, class and course unit).
3. Can add a new sponsor batch (Cmd 09): the system assigns the next batch number
   automatically, the user enters (or searches) the sponsoring customer, and then enters
   the first sponsored student and class. More students can be added to the same batch
   from the list screen (Cmd 09).
4. Can select a row of the list ('X') to open that sponsor student record read-only
   (showing who created it and when) and delete it (Cmd 24). Deletion is blocked when a
   debit note line already exists for the same student and class under the customer.
5. Can drill from a row into the student master ('M') or the student class enquiry ('S').

The sponsor student master file is the only file this module updates. Every created
record is stamped with the creation date, creation time and the creating user's internal
user number.

## 2. How to Access This Module

- Menu S629 "Corporate Sponsor Student Class" calls controller program **SPM863CL**.
- The controller retrieves the signed-in user profile and calls the standard school
  user authorisation check (program SGM580) with group 'SCH', minimum access level 1,
  and program name **'SPM865'** (the value found in the staged controller source --
  note this is not 'SPM863'). If the check does not return 'OK', the controller ends
  and the module never runs.
- On 'OK', the controller calls program **SPM863**, which presents the screens,
  performs all validation, and reads/updates the sponsor student master.
- There is no post-processing in the controller: after SPM863 ends, the controller ends.

## 3. User Stories

Full stories with acceptance criteria are in `SPM863-User-Stories.md`.

- US-001 | Be authorised as a school user before the module runs
- US-002 | Have my internal user number picked up from my menu profile
- US-003 | Search an existing sponsor batch
- US-004 | Page through existing sponsor batches with the roll keys
- US-005 | Create a new sponsor batch for a customer
- US-006 | Accept the batch into the list with authority checks
- US-007 | See the sponsor student list for the batch
- US-008 | Add a sponsor student record to a batch
- US-009 | Be validated before a record is created
- US-010 | View an existing sponsor student record (read-only)
- US-011 | Delete a sponsor student record, with the debit note guard
- US-012 | Drill into the student master or student class for a row
- US-013 | Leave at any point without making changes

## 4. Business Rules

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

## 5. Process Flow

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

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Customer number must be entered (new batch) | 01 "Customer # must be entered." |
| V02 | Customer must exist in the customer master | 02 "Customer # is not valid." |
| V03 | Batch number must be entered (accept on entry screen) | 11 "Batch # must be entered." |
| V04 | Batch must exist in the sponsor student master | 12 "Batch # is not valid." |
| V05 | User must be authorised for the school of the batch | 14 |
| V06 | Student number must be entered (new record) | 03 "Student # must be entered." |
| V07 | Student must exist in the student master | 04 "Student # is not valid." |
| V08 | Class number must be entered and must exist | 06 "Class # is not valid." |
| V09 | User must be authorised for the school of the class | 13 |
| V10 | Student must have an active student class record | 09 "Active student class record not found." |
| V11 | No duplicate sponsor record per batch + customer + student + class | 10 |
| V12 | Deletion blocked when a debit note line matches student + class | 08 |
| V13 | Row selection column accepts X, M, S only; other values are cleared | (no message; value cleared) |

## 7. Data Entities

Business names; physical file names in parentheses:

- Sponsor Student Record (SPMSPR) -- the sponsor student master; the only file updated by this module
- Customer (ARCUST) -- customer number, business name, personal name parts
- Student (SSTMST) -- student number, student name parts
- Student Class (SSTMTM) -- student + class enrolment with start and end dates
- Class (SGMCLS) -- class number, school number, course unit
- Course Unit (SGMCCU) -- course unit code, course unit name
- School User (SCHUSR) -- internal user number, user name
- Debit Note Header (SPMDNHL1) -- customer number, debit note number
- Debit Note Detail (SPMDND) -- debit note number, student number, class number
- Menu User Profile (MENUPRF) -- user profile, internal user number
- Menu Control (MENUCTL) -- control key, control-center and control-screen display strings

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SPM863CL | School user authority check ('SCH', level 1, PRGNM 'SPM865') | Available (staged) |
| SPM863 | SPM863CL | Main program (this module) | Available (staged, this module) |
| SPM864 | SPM863 | Corporate batch enquiry/search (Cmd 02, flag 'M') | Available (staged, module S633) |
| DAT508 | SPM863 | System date with century | Available (staged) |
| DAT507 | SPM863 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| SGM527 | SPM863 | School access authority check (3 call sites) | Available (staged) |
| DEV500 | SPM863 | Record-in-use prompt with retry option | Available (CTLSRC) |
| ARR830 | SPM863 | Customer number search (Cmd 03 on new-batch screen) | Available (staged) |
| ARR004 | SPM863 | Build full name from name parts | Available (staged) |
| SST501 | SPM863 | Student number search prompt (Cmd 02 on record screen) | Not found (staged stub only) |
| SST604 | SPM863 | Student class enquiry/search (Cmd 03 on record screen, 'S' on list rows) | Not found (staged stub only) |
| SST646 | SPM863 | Student master enquiry ('M' on list rows) | Available (staged) |

### Database Files Used

| File | Use in this module |
|---|---|
| SPM863FM | Display (SCRN1 batch entry, SCRN2 new batch, SCRN3 list control, SCRN4 list subfile row, SCRN5 list hints, SCRN6 record) |
| SPMSPR | Update (sponsor student master: chain, setll, read, write, delete) |
| ARCUST | Read (customer master: existence, name) |
| SSTMST | Read (student master: existence, name) |
| SSTMTM | Read (student class: active-enrolment test) |
| SGMCLS | Read (class master: existence, school, course unit) |
| SGMCCU | Read (course unit name) |
| SPMDNHL1 | Read (debit note header, by customer) |
| SPMDND | Read (debit note detail, by debit note number) |
| SCHUSR | Read (created-by user name display) |
| MENUCTL | Read (control-center / control-screen display strings) |
| MENUPRF | Read (internal user number) |

(Physical file definitions are not staged in this folder except MENUPRF; file layouts
are documented only where fields are referenced in the staged RPG.)

## 9. Security and Authorization

- Entry authorisation: controller SPM863CL calls SGM580 with group 'SCH', the signed-in
  user profile, minimum access level 1, and program name 'SPM865' (as found in the
  staged source; not 'SPM863' -- see BR-001). The returned internal user number, user
  level, school number and special level are available to the program (only the
  internal user number is consumed by the staged RPG). A non-'OK' result ends the
  controller at once.
- School-level re-checks: program SGM527 is called at three points, each with the
  user's internal user number (from the menu user profile, BR-002) and a school number:
  1. on batch acceptance, against the school of the batch's class (error 14);
  2. when a list row is selected ('X'), against the school shown on the row (error 14);
  3. when a new record is created, against the school of the entered class (error 13).
  Only a 'Y' result continues.
- The created-by stamp on new records is the user's internal user number, giving
  audit traceability of who created each sponsor record.
- There is no additional control visible in the staged source; access is otherwise
  enforced by the calling menu and IBM i object authority.

## 10. Error Messages

Messages as defined in the program (number, text, typical trigger):

| # | Text |
|---|---|
| 01 | Customer # must be entered. |
| 02 | Customer # is not valid. |
| 03 | Student # must be entered. |
| 04 | Student # is not valid. |
| 05 | Determine who is using student rec before pressing Cmd 05 |
| 06 | Class # is not valid. |
| 07 | Sponsor student class rec does not exist. |
| 08 | Debit note record exist not allow to delete this record. |
| 09 | Active student class record not found. |
| 10 | Sponsor student record exist not allow to create rec. |
| 11 | Batch # must be entered. |
| 12 | Batch # is not valid. |
| 13 | You are not authorised to access this class record. |
| 14 | You are not authorised to access/mtd this batch record. |

Note: message 07 is defined in the message table but is not referenced by any operation
in the staged source (see Modification History).

## 11. Modification History

- **No commented-out code (column 7 '-') was found in the staged source.** The staged
  RPG, CLP and DSPF contain no retired logic lines; the notes below record the
  discrepancies that were observed instead:
  - Message 07 ("Sponsor student class rec does not exist.") is defined in the message
    table (SPM863.RPG line 673) but is never raised by the staged program.
  - The controller declares the SGM580 program name as 'SPM865' (SPM863CL.CLP line 9)
    although the module's own program is SPM863; the business intent is "Unable to
    determine from source code." (documented in BR-001).
  - The display file carries the PRINT keyword (SPM863FM.DSPF line 8) but no print
    operation is invoked in the staged program.
- Program header (SPM863.RPG lines 1-8): created by Tay Lai Hoon Janice on 25/05/2005,
  Yamaha requirement "Sponsor Student Maintenance".
- Display file history stamps: TAYLH 20050713 and earlier entries dated 05/1991
  (VINCENT / QPGMR), indicating the display file has been maintained since 1991 and
  recompiled in 2005.

## 12. Known Gaps and Business Risks

- **SST501 (student search) and SST604 (student class search/enquiry) are not staged**
  (3-line placeholder stubs only). Their screens and selection behaviour are "Unable to
  determine from source code."; their roles are documented from the call sites.
- **SPM864 (corporate batch enquiry)** is staged under module S633; its internal search
  screens and the meaning of the 'M' flag are documented there, not here.
- **The SGM580 program name 'SPM865'** in the controller means entry to this menu is
  gated by authorisation for a different program name than the module itself; whether
  this is intentional (shared authorisation with the School Debit Note Creation module)
  or a copy defect is "Unable to determine from source code."
- **If a selected row's record cannot be located** by its full key and the user does not
  retry the in-use prompt, the record screen is displayed with the previous field
  values; the practical outcome of this defensive path is "Unable to determine from
  source code."
- **The batch-acceptance authority check uses the class of the batch's positioned
  record** (the first sponsor record of the batch in key order); a batch containing
  records from several schools is therefore checked against one school only at that
  gate, with the row-level check (BR-021) providing the per-school control at use time.
- **The debit note guard compares student and class only** (not the period of the
  sponsorship); any historical debit note line for the same student + class under the
  customer blocks deletion of the sponsor record.
- **Physical file definitions** for SPMSPR, ARCUST, SSTMST, SSTMTM, SGMCLS, SGMCCU,
  SCHUSR, SPMDNHL1, SPMDND and MENUCTL are not staged in this folder; layouts are
  documented only as far as the staged RPG references them.

## 13. Considerations for Modernisation

- Align the controller's SGM580 program name with the module's own program ID (or
  document the shared 'SPM865' authorisation explicitly) so that access control matches
  the menu.
- Use the unused message 07 (or remove it) so the message table matches actual
  behaviour.
- The batch-acceptance school check is based on one positioned record; checking the
  schools actually present in the batch (or deferring fully to the row-level check)
  would be more consistent.
- The debit note guard walks all of a customer's debit notes and lines in a nested
  scan; an indexed lookup on (customer, student, class) would scale better.
- The tag/GOTO control flow with a single main loop (entry, new-batch and record
  screens interleaved) could be restructured into per-screen subroutines to reduce the
  risk of indicator cross-talk.
- Selection codes ('X', 'M', 'S') are validated by clearing invalid values silently;
  an explicit prompt would reduce user confusion.
