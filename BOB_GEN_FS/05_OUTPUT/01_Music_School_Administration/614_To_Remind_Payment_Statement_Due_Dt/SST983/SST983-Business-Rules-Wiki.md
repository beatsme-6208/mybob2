# To Remind Payment Statement Due Dt
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S614 | Primary Program: SST983 | Controller: SST983CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **To Remind Payment
Statement Due Dt** module (menu S614). The module lets a school administration user
send an SMS to students who still have outstanding (O/S) payment, reminding them of
the payment statement due day. Per the program header, the message is intended "only
to non-GIRO still have O/S" students.

The content is derived strictly from the staged source:

- `SST983CL.CLP` (controller, 60 lines)
- `SST983.RPG` (main program, 978 lines)
- `SST983FM.DSPF` (display file, 160 lines: SCRN1, SCRN2, SCRN3, SCRN4)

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

**To Remind Payment Statement Due Dt** is an SMS dispatch module of the Music School
Administration System. When the monthly payment statement has been generated for the
current month (on or after its generation day), the school administration user:

1. Enters (or searches) the school number.
2. Confirms the school contact (name and phone number) that signs the outgoing message.
3. Reviews the system-generated list of students in that school who are on the payment
   statement and still have outstanding payment, each with the mobile number to be used.
4. Selects which students are to be reminded.
5. Accepts the batch. The per-student message texts are written to work files and the
   controller hands over to the SMS sender program to send the messages.

A screen notice reminds the user: "Please be reminded that all SMS sent will be logged.
You are responsible for the message contents sent."

The message wording comes from a **fixed SMS template (template number 35)** stored in
the SMS template file, shared with program SST979 per the program header note. The user
cannot change the template number; the system inserts the reminded amount (the next
month's activity amount with GST applied) and the school contact name/number into the
template to build the final message, which is shown in full on screen before the user
accepts.

## 2. How to Access This Module

- Menu S614 "To Remind Payment Statement Due Dt" calls controller program **SST983CL**.
- The controller first runs the standard school-user authorisation check (program
  SGM580, group 'SCH', minimum access level 1, program name 'SST983'). If the user is
  not authorised, the controller ends without running the module.
- The controller then sets up temporary work-file members (one per session, four work
  files: student batch list, batch text, student payment flag and a logical view of the
  batch list) and runs program **SST983**, which performs the monthly statement gate,
  loads the fixed message template, presents the entry screen, performs all validation,
  builds the student list, and on final acceptance returns status 'OK' with the school
  number and the two message text fields filled.
- Only when SST983 returns 'OK' does the controller call program **SST895** (SMS sender
  -- source not staged; its internal behaviour is "Unable to determine from source
  code."), then removes the temporary work-file members and ends.

## 3. User Stories

Full stories with acceptance criteria are in `SST983-User-Stories.md`.

- US-001 | Be authorised as a school user before the module runs
- US-002 | Get a clean temporary workspace for every session
- US-003 | Be stopped when this month's payment statement has not been generated yet
- US-004 | See the fixed SMS template message and its wording
- US-005 | Pick the school by number or by searching, with authorisation enforced
- US-006 | Have the school SMS contact defaulted or selected
- US-007 | See the full message that will be sent, including the reminded amount
- US-008 | See the list of students who still have O/S with their mobile numbers
- US-009 | Select students and inspect a student's class or O/S before selecting
- US-010 | Have the SMS balance checked before sending
- US-011 | Accept the batch and hand it to the SMS sender
- US-012 | Cancel out without sending anything

## 4. Business Rules

### BR-001: School User Authentication Required
Before any module processing, the controller checks the signed-in user profile against
the school user authority table using the 'SCH' group at minimum access level 1 for
program name 'SST983'. If the check does not return 'OK', the controller exits
immediately and the module never runs. The user's internal number, access level and
authorised school number returned by the check are passed into the program.
Source: SST983CL.CLP lines 31-35 (RTVUSRPRF; CALL SGM580 'SCH', MINLVL 1, PRGNM 'SST983').

### BR-002: A Temporary Per-Session Workspace Is Created and Removed
The controller creates a new work-file member for each session (via MBRGET) and adds
members to the three work files (student batch list, message text, student payment
flag) plus a logical member over the batch list (ADDMBR x3, ADDLFMBR x1), overriding
all four files to that member. After processing, all overrides are removed and the
four members are zapped, so every session starts clean and leaves no residue.
Source: SST983CL.CLP lines 38-46 (setup) and 54-58 (cleanup, ZAPMBR x4).

### BR-003: Leftover Records From A Previous Session Are Cleared
Before the first student list is built, the program deletes all remaining records in
the student payment flag file. The batch list and message text files are deleted
entirely at the moment of final acceptance, before the accepted batch is written. A
previously interrupted session therefore cannot contaminate the new batch.
Source: SST983.RPG lines 642-648 (payment flag cleared in list build), 570-583 (batch
list and message text cleared on acceptance).

### BR-004: SMS Template Number 35 Is Hardcoded And Missing Template Ends The Run Silently
The module always uses SMS template number 35 (program header note: "Hard code message
template number 35 -- SHARTE SMS TEXT WITH SST979"). The template must exist in the SMS
template file at start-up; if it is not found, the program ends immediately with a
blank (non-'OK') status and nothing is sent -- no error message is displayed. The
defined error messages "Template Message does not exist." and "Template Message is not
active, not allow to send." are present in the source but are not raised by any code
path in the staged program, and no template status (active flag) check is performed.
Source: SST983.RPG lines 181-198 (Z-ADD 35; CHAIN MKTSMT; GOTO END on miss); error table
lines 969-970 (unused messages 05/06); header note line 17.

### BR-005: The Run Is Gated By The Monthly Payment Statement Generation Date
The module may only be used for the current month once the payment statement has been
generated. The program looks up the monthly statement control record for the payment
statement program (program name 'SPM649' hardcoded as the lookup key) and the current
year-month:
- If no such record exists, the entry screen shows "Payment statement generation date
  not found." and no further action is possible for this month.
- If the statement generation day of the month is still in the future (after today),
  the entry screen shows "Payment statement not generated yet.Not allow to send SMS."
Both checks re-run on every pass through the entry screen.
Source: SST983.RPG lines 162-174 (SGMPTB chain, generation-day test) and 363-373 (error 13/14 display).

### BR-006: School Must Be Valid And The User Authorised
The school number must not be zero ("Please enter a valid school code."), must resolve
to an existing school ("School code does not exist."), and the user must be authorised
for that school: an explicit school access authority check (program SGM527) is run for
the user against the entered school on every school entry. If the user is not
authorised, the message "You are not authorised to send sms for this store." is shown
and the school cannot be used.
Source: SST983.RPG lines 390-427 (school zero check, school master lookup, SGM527 call; errors 02, 03, 01).

### BR-007: The School SMS Contact Is Defaulted, Prompt-Selected, And Mandatory
The message is attributed to a school contact (name and phone number shown in the SMS).
- At start-up, a contact of type 'D' for the entered school (if any) fills the initial
  name/number display.
- When the school is first selected (new school in the session), if the school has
  exactly one contact of type 'S' in the school contact file it is auto-filled;
  otherwise the user is prompted to select a contact (program SST862).
- Cmd 03 on the entry screen re-opens the contact selection at any time after a school
  is present.
- Both the contact phone number and the contact/store name are mandatory; if either is
  blank the module stops with the corresponding error.
Source: SST983.RPG lines 340-348 (type 'D' default), 429-448 (first-school auto/prompt, subroutine GETPHN), 461-474 (Cmd 03), 449-459 (mandatory checks, errors 10/12); subroutine GETPHN lines 737-758.

### BR-008: The Reminded Amount Is The Next Month's Activity Amount With GST
The amount shown in the message is computed from the monthly activity record for the
**next** month: the activity amount is increased by the GST rate in force, where the
GST rate is looked up for the first day of the next month using the GST code stored in
system option record 7503. The resulting amount (dollars and cents) is converted to
alphabetic form and inserted into the message. The age-limit system option record
(8220) is also read at start-up and applied in the list build: a student whose age
is below the limit is reminded via the household number instead of their own
(BR-012). The next-month value rolls from December (month 13) to January of the
following year by adding 88 (lines 250-253), and the GST rate is looked up for the
first day of the next month (lines 257-262).
Source: SST983.RPG lines 244-333 (next-month computation, OPTIONS 7503 GST code, GETGST call, SGMACT chain, amount formatting via GETALP, message-part fill); month-carry lines 250-253, first-day-of-next-month construction lines 257-262; age-limit option read lines 264-266.

### BR-009: The Final SMS Text Is Built From Template Pieces, The Amount, And The Contact
The outgoing message is assembled from the parts of template 35 plus the computed
amount and the school contact name/phone number. A preview of the assembled message is
displayed on the entry screen and again on the list screen before the user can accept.
On acceptance, per student, the per-student text is built from the template lead-in,
the student name (the staged code concatenates only the first character of the stored
student name into the text), the middle template part, the amount part, and a one
character tail part; the trailing part carries the contact name and phone number.
Source: SST983.RPG subroutine MOVMSG lines 869-887 (preview assembly) and lines 601-611 (per-student text build on acceptance); message part definitions lines 58-88.

### BR-010: The Student List Is Built From The School Payment Statement Rows
The student list is built from the school payment statement detail file for the
selected school. Only rows where the payment-by field is not blank, the account field
is blank, and the statement type is none of ADV, COV or DEP are considered. Each
qualifying row's student is then tested for outstanding payment (BR-011). Students
already processed during the same list build are not added twice.
Source: SST983.RPG lines 651-669 (statement file walk and row filters), subroutine GETSTU lines 762-768 (deduplication into the payment flag file).

### BR-011: A Student Is Reminded Only If The Student Still Has O/S
A student from the payment statement is included in the list only if the program
concludes the student still has outstanding payment. The check (in order):
- If the student has a student invoice record, the student is included.
- Otherwise, the student's student-class records are examined (only records whose
  class start date differs from the class end date; a zero end date is treated as
  open, 99999999). A student is included if any class record has the class start
  date on or before today AND the class end date on or after today AND the class
  end date is open AND the class paid-up month is on or before the system month;
  or any class record has the class start date on or before today AND the class end
  date on or after today AND the class end date is closed (dated) AND the class
  paid-up month is before the class end month AND the class paid-up month is on or
  before the system month; or any class record has the class start date on or after
  today AND the class paid-up month is on or before the system month.
- Students meeting none of these conditions are excluded from the list (not
  reminded).
The 31/12/2024 amendment (header note: "skip if student end month <= sys end and
paid = end month") split the currently-running class test into the open-end and
closed-end branches above; a closed-end class no longer qualifies once the paid-up
month has reached the class end month. The exact business meaning of "paid-up
month" beyond the field in the student class master is "Unable to determine from
source code."
Source: SST983.RPG subroutine CHKOS lines 679-733 (invoice chain, class record walk,
three active rule branches: lines 704-710 open-end, 712-719 closed-end, 722-726
future-start); header note 311224 (lines 14-15).

### BR-012: A Student Row Is Selectable Only If A Valid Mobile Number Is Found
For each student in the list the program looks for a deliverable mobile number:
- If the student detail record is missing, the row is not selectable.
- The student's age is calculated from the birth date (program SST509, called when
  the birth date is present; age stays 0 when no birth date is stored). If the age
  is below the age limit (system option 8220; no limit in force when the option
  record is absent), the student's own number is not used at all and the household
  lookup below is performed instead.
- Otherwise, if the student's own phone number is present it must carry the '+65'
  country prefix (the prefix is stripped before use) and pass the mobile number
  validity check (CHKMBL). A qualifying number makes the row selectable and labels
  the source "Student".
- If the student's number is blank or unusable (under age, blank, missing '+65'
  prefix, or failing the validity check), the program walks the student's household
  phone records (household phone lookup file) in sequence and uses the first
  household number that carries '+65' and passes the validity check; the contact
  source is labelled by relationship (Father / Mother / Guardian) and the row
  becomes selectable.
- If no valid number is found, the row is shown but not selectable (selection
  locked).
Source: SST983.RPG subroutine GETMST lines 772-849 (age calculation lines 788-794, under-age rule lines 797-801, phone handling, CHKMBL call), subroutines GETHHY (lines 901-941) and GETTYP (lines 945-957); phone source labels lines 958-963.

### BR-013: SMS Balance Must Cover The Batch
The number of students in the built list must not exceed the available SMS count. The
available count is derived from the system control records: if a specific system
option record (option 0183) exists, the available count is treated as zero (blocking
all sends); otherwise the count equals the value held in the menu control record. If
the list is larger than the count, the module reports "SMS bal qty is not sufficient
for this school to send message." and returns to entry.
Source: SST983.RPG lines 134-142 (MENUCTL chain; OPTIONE 0183) and 481-486 (count vs balance, error 08).

### BR-014: The List Must Have Students, And At Least One Must Be Selected
If the built list contains no student, the module reports "There is no record selected
for SMS to be sent." The review screen also requires the subfile to actually display
records ("There is no record in the browse list. Please check.") and at least one
student row marked for selection. The selection column accepts 'X' (select), 'S'
(view the student's class via SST604, which also selects the row), 'O' (view the
student's O/S via SPM938, which also selects the row), or blank (clear); any other
entry produces "Pls use 'X' to select student." and is cleared.
Source: SST983.RPG lines 488-492 (empty list, error 09), 505-514 (subfile/no-selection checks, errors 04/09), 516-551 (selection loop, SST604/SPM938 calls, error 11).

### BR-015: On Final Acceptance, Per-Student Records Are Written To The Work Files
When the user presses Accept on the list screen, the batch list and message text files
are emptied, then for every student marked 'X' (and not already written in this
acceptance pass) the program writes a student detail record (student number, name,
phone used, school number) to the batch list file, and a per-student message text
record (student number key, per-student message prefix, message suffix with the
contact details) to the message text file. The program then updates the school
parameter with the selected school number and returns status 'OK' to the controller.
Source: SST983.RPG lines 568-625 (Cmd 07 processing; WRITER WRKLBL / WRITER WRKFIL; school written back; MOVEL 'OK').

### BR-016: The Controller Hands An Accepted Batch To The SMS Sender
Only when SST983 returns 'OK' does the controller call program SST895 with the message
header fields (source '2 ' = by other/school, type 'SCH' = from school, reference 'C'
= student, the school number, and the two message text fields) and the work files
containing the accepted batch. The sending/logging behaviour inside SST895 is "Unable
to determine from source code." (SST895 is not staged), but the screen notice confirms
that all sent SMS are logged.
Source: SST983CL.CLP lines 47-52 (IF CANCOD 'OK' CALL SST895); SST983.RPG lines 130-132 (header fields).

### BR-017: Returning From Entry Cancels Without Sending
Cmd 01 (Return) on the entry screen ends the session with a blank (non-'OK') status;
no SMS is prepared or sent, and the controller skips the sender call. Cmd 01 from the
list screen returns to the entry screen without sending.
Source: SST983.RPG lines 359-361 (entry Return) and 501-503 (list Return).

## 5. Process Flow

1. Menu S614 runs the controller SST983CL, which gates the user through the school
   authority check (SGM580, group 'SCH', level 1, program 'SST983') and prepares four
   per-session work-file members.
2. The program loads the fixed SMS template 35 (ending the run silently if it is
   missing), computes the next month's activity amount with GST, and takes the initial
   contact display from a type 'D' contact for the entered school.
3. On the entry screen the monthly statement gate is re-checked (statement record for
   the current month must exist and its generation day must be on or before today).
4. The user enters or searches (Cmd 02) the school; the school must exist and the user
   must be authorised for it (SGM527). On first selection the school contact is
   auto-filled (single 'S' contact) or prompted (SST862); Cmd 03 re-selects. Contact
   phone and name are mandatory.
5. The student list is built: payment statement rows for the school are filtered, each
   student is tested for outstanding payment, and a usable mobile number (student's
   own or household) is resolved per student.
6. The batch count must fit the SMS balance and the list must not be empty.
7. The review screen shows the full message preview and the student subfile; the user
   marks students 'X' (or uses 'S'/'O' to inspect a student's class or O/S, which also
   selects the row). At least one 'X' is required.
8. Accept writes the per-student batch list and message text records to the work files
   and returns 'OK' with the school number; the controller then calls SST895 to send
   the batch, removes the overrides, zaps the work-file members, and ends.
9. Returning from the entry screen at any point ends the run without sending.

> **Figure 1 -- Process Flow**
> Mermaid source below (rendered image to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S614 To Remind Payment Statement Due Dt] --> B[Controller SST983CL]
    B --> C[SGM580 school user auth, level 1, program SST983]
    C --> D{Auth OK}
    D -- no --> Z1[End, module not run]
    D -- yes --> E[Create and override 4 work file members]
    E --> F[Load SMS template 35, compute next-month amount with GST]
    F --> G{Template 35 found}
    G -- no --> Z2[End silently, nothing sent]
    G -- yes --> H[Screen 1: statement gate, enter or search school, confirm contact]
    H --> H1{Cmd 01 Return}
    H1 -- yes --> Z3[End, nothing sent]
    H1 -- no --> I{Statement record exists and generation day on or before today}
    I -- no --> H
    I -- yes --> J{School valid and user authorised}
    J -- no --> H
    J -- yes --> K{School contact phone and name present}
    K -- no --> H
    K -- yes --> L[Build student list from statement rows still having O/S]
    L --> M{Batch count within SMS balance and at least one student}
    M -- no --> H
    M -- yes --> N[Screen 2: review message and student list]
    N --> N1{Cmd 01 Return}
    N1 -- yes --> H
    N1 -- no --> O{At least one student selected with X}
    O -- no --> N
    O -- yes --> P[Cmd 07 Accept: write per-student batch list and text records]
    P --> Q[Return status OK with school number]
    Q --> R[Controller calls SST895 to send the SMS batch]
    R --> S[Remove overrides, zap work file members, end]
```

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Monthly statement control record must exist for program 'SPM649' and the current month | 13 "Payment statement generation date not found." |
| V02 | Statement generation day must be on or before today | 14 "Payment statement not generated yet.Not allow to send SMS." |
| V03 | School number must not be zero/blank after entry or search | 02 "Please enter a valid school code." |
| V04 | School must exist | 03 "School code does not exist." |
| V05 | User must be authorised for the entered school (SGM527, every school entry) | 01 "You are not authorised to send sms for this store." |
| V06 | School contact phone number must be present | 10 "Contact phone number not found.Pls check SMS school contact file." |
| V07 | School contact/store name must be present | 12 "Store Name is blank, check School Contac# !" |
| V08 | Batch count must not exceed SMS balance (balance zeroed if option 0183 exists) | 08 "SMS bal qty is not sufficient for this school to send message." |
| V09 | At least one student in the built list; at least one X-selected on the review screen | 09 "There is no record selected for SMS to be sent." |
| V10 | Subfile must display records on the review screen | 04 "There is no record in the browse list. Please check." |
| V11 | Selection column accepts only X / S / O / blank | 11 "Pls use 'X' to select student." |

## 7. Data Entities

Business names; physical file names in parentheses:

- School Master (TBLSTR) -- school number, school name
- School Contact (MKTSTE) -- contact type ('S' = school SMS contact, 'D' = display
  default), phone number, contact/store name
- SMS Template Master (MKTSMT) -- template number (35 fixed, shared with SST979),
  message text
- Statement Generation Control (SGMPTB) -- per program ('SPM649') and month: payment
  statement generation day of month
- Monthly Activity (SGMACT) -- per month: activity amount (basis of the reminded amount)
- School Payment Statement Detail (SPMPSTL3) -- per school: statement rows with student
  number, payment-by field, account field, statement type (ADV/COV/DEP excluded)
- Student Invoice (SPMIVHL1) -- invoice records per student (O/S evidence)
- Student Class Master (SSTMTM) -- per student: class start date, class end date,
  class paid-up month
- Student Master (SSTMSX) -- student number, student name
- Student Detail (SSTMST) -- student number, birth date, student phone, household number
- Household Phone Lookup (SSTHHYL1) -- household number, household phone number,
  relationship (F/M/G)
- Household Master (*STHHD) -- not opened (F-spec commented out, line 32); direct
  reads commented out and replaced by the household phone lookup on 28/11/2022
  (retired in this module)
- System Options (OPTIONE, OPTIONS) -- option 0183 (balance switch), option 8220 (age
  limit -- under-age phone rule, BR-012), option 7503 (GST code)
- GST Rate (via program GETGST) -- rate in force on a given date for the GST code
- Menu Control (MENUCTL) -- control values including the SMS balance source
- Student Payment Flag (WRKPAY) -- per-student flag written while the list is built
  (deduplication and O/S membership for the session)
- SMS Batch List (WRKLBL, logical WRKLBLL1) -- per-student batch detail written on
  acceptance
- SMS Batch Text (WRKFIL) -- per-student final message text written on acceptance

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST983CL | School user authority check ('SCH', level 1, PRGNM 'SST983') | Available (CTLSRC) |
| MBRGET | SST983CL | Obtain a free work-file member name | Not found (staged stub only) |
| ADDMBR | SST983CL | Add work-file members (WRKLBL, WRKFIL, WRKPAY) | Not found (staged stub only) |
| ADDLFMBR | SST983CL | Add logical file member (WRKLBLL1) | Not found (staged stub only) |
| SST983 | SST983CL | Main program (this module) | Available (staged) |
| SST895 | SST983CL | SMS sender, called only when status is 'OK' | Not found |
| ZAPMBR | SST983CL | Remove work-file members after run | Not found (staged stub only) |
| DAT508 | SST983 | Get system date (DDMMYYYY) | Available (CTLSRC) |
| DAT507 | SST983 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| SGM526 | SST983 | School number search (Cmd 02) | Not found (staged stub only) |
| SGM527 | SST983 | User school access authority check | Available (SCSRC) |
| SST862 | SST983 | School SMS contact selection (Cmd 03 and first-school prompt) | Not found |
| GETGST | SST983 | GST rate lookup for next month | Available (MMSRC) |
| SST509 | SST983 | Age calculation (under-age phone rule, BR-012) | Available (SCSRC) |
| CHKMBL | SST983 | Mobile number validity check | Not found |
| GETALP | SST983 | Convert amount to alphabetic form | Available (CTLSRC) |
| SST604 | SST983 | View student's class (list selection 'S') | Available (SCSRC) |
| SPM938 | SST983 | View student's O/S (list selection 'O') | Not found |

### Database Files Used

| File | Use in this module |
|---|---|
| MENUCTL | Read (menu control values, SMS balance source) |
| OPTIONE | Read (option 0183, balance switch) |
| OPTIONS | Read (option 8220 age limit -- under-age phone rule, BR-012; option 7503 GST code) |
| TBLSTR | Read (school existence and name) |
| SGMPTB | Read (statement generation day for program 'SPM649', current month) |
| SGMACT | Read (activity amount for next month) |
| SPMPSTL3 | Read (school payment statement rows -- basis of the student list) |
| SPMIVHL1 | Read (student invoice existence -- O/S check) |
| SSTMTM | Read (class start/end dates, paid-up month -- O/S check) |
| SSTMSX | Read (student name) |
| SSTMST | Read (student phone, household number, birth date) |
| *STHHD | Not opened (F-spec commented out, line 32); direct read commented out (replaced by SSTHHYL1 on 28/11/2022) |
| SSTHHYL1 | Read (household phone numbers) |
| MKTSMT | Read (SMS template 35) |
| MKTSTE | Read (school SMS contacts, types 'S' and 'D') |
| WRKPAY | Update (per-student payment flag during list build) |
| WRKLBL (logical WRKLBLL1) | Update (per-student batch detail, on acceptance) |
| WRKFIL | Update (per-student message text, on acceptance) |
| SST983FM | Display (SCRN1 entry, SCRN2 list, SCRN3 subfile, SCRN4 exit control) |

## 9. Security and Authorization

- Entry authorisation: controller SST983CL calls SGM580 with group 'SCH', the signed-in
  user profile, minimum access level 1, and program name 'SST983' (the controller's own
  program name -- no mismatch). The user's internal number, access level, and default
  school number returned by SGM580 are passed into SST983. A non-'OK' result ends the
  program at once.
- School-level check: program SGM527 is called for the user against the entered school
  on **every** school entry on the entry screen (not only when the school differs from
  the default school); only 'Y' (authorised) continues, otherwise error 01 is shown.
- There is no additional menu-level or object-level control visible in the staged
  source; access is otherwise enforced by the calling menu and IBM i object authority.

## 10. Error Messages

Messages as defined in the program (number, verbatim text, typical trigger):

| # | Text |
|---|---|
| 01 | You are not authorised to send sms for this store. |
| 02 | Please enter a valid school code. |
| 03 | School code does not exist. |
| 04 | There is no record in the browse list. Please check. |
| 05 | Template Message does not exist. (text defined; not raised by any code path -- a missing template ends the run silently) |
| 06 | Template Message is not active, not allow to send. (text defined; not raised -- no template status check in the staged code) |
| 07 | Please enter road name & period of road closure. (text defined; leftover from a sibling template family, not used here) |
| 08 | SMS bal qty is not sufficient for this school to send message. |
| 09 | There is no record selected for SMS to be sent. |
| 10 | Contact phone number not found.Pls check SMS school contact file. |
| 11 | Pls use 'X' to select student. |
| 12 | Store Name is blank, check School Contac# ! |
| 13 | Payment statement generation date not found. |
| 14 | Payment statement not generated yet.Not allow to send SMS. |

Phone source labels: 01 Student, 02 Father, 03 Mother, 04 Guardian.

## 11. Known Gaps and Business Risks

- **SST895 (SMS sender) is not staged.** The sending mechanism, logging format and
  failure handling are "Unable to determine from source code."
- **SST862 (school contact selection), SPM938 (student O/S view) and CHKMBL (mobile
  validity) are not staged.** Their internal logic is "Unable to determine from source
  code."; their roles are documented from the call sites.
- **SGM526 (school search) and MBRGET/ADDMBR/ADDLFMBR/ZAPMBR (member utilities) exist
  only as staged stubs.** Their behaviour is inferred from the call sites only.
- **Template 35 is hardcoded and shared with SST979.** If template 35 is deleted, the
  module ends silently with no error message (defined messages 05/06 are never raised);
  if it is edited, the wording change also affects SST979. There is no template status
  (active flag) check in the staged code.
- **The monthly statement gate depends on a record for program 'SPM649'** in the
  statement control file. The maintenance process that creates this record (presumably
  the payment statement generation run) is outside the staged source.
- **The 31/12/2024 O/S rule change (active in source).** A closed (dated) end class
  is included only while the paid-up month is before the class end month (header
  note: skip when the end month is on/before the system month and paid-up month =
  end month); the dated edit markers (31122/31124) sit in the sequence area of
  active lines and retire no branch. The exact business intent of the field
  "paid-up month" is "Unable to determine from source code."
- **Age limit rule (active in source).** The student age limit option (option 8220)
  is read at start-up and applied: when the student's age (computed by SST509 from
  the birth date when a birth date is stored) is below the limit, the student's own
  number is skipped and the household number is used instead (BR-012). When no
  option 8220 record exists the limit is zero and no student is under age.
- **SMS balance derivation is unusual.** If system option record 0183 exists the
  available count is forced to zero, otherwise it equals a menu control value; the
  business intent (switch vs balance storage) is "Unable to determine from source code."
- **The batch count used for the balance check is not exactly the number of selectable
  students** -- it is incremented per student written to the list and additionally when
  a household fallback number is found; it is at least the number of selectable
  students, so the balance guard is conservative.
- **Commented-out code** (never silently ignored; a line is a comment only when
  column 7 is '*'): ordinal day-suffix (st/nd/rd/th) message build (lines 200-242),
  alternate message text layouts (lines 66-78, 85-88), legacy message part
  blank/copy lines (185, 189-190, 333, 563, 874-876, 881), the *STHHD file F-spec
  (line 32) and direct *STHHD household read (lines 843-845, replaced by SSTHHYL1,
  281122), legacy month loop delimiters (lines 249, 252; the month-carry lines
  250-253 are active), and stray commented lines in the household subroutine
  (lines 939, 946). The sequence-area markers 04124/29127/31122/31124 appear in the
  columns 1-5 area of ACTIVE lines and do not indicate removed code.

## 12. Considerations for Modernisation

- Replace the fixed template number 35 with a configurable template per message type,
  raise the already-defined template errors instead of ending silently, and check the
  template active status.
- Separate the shared template with SST979 into distinct templates (or a parameter) so
  wording changes for the payment-statement reminder do not ripple to the sibling module.
- Make the monthly statement gate explicit on screen (e.g. show the statement
  generation date and the reminded month/amount) instead of relying on two error
  messages and a silent start-up template failure.
- Centralise the work-file member lifecycle (MBRGET/ADDMBR/ZAPMBR) into a shared
  utility with error handling; the controller currently assumes the calls succeed.
- The per-student message is duplicated into two work files (detail + text); a single
  batch record with an embedded text field would simplify the hand-off to SST895.
- Phone-number validation (+65 prefix and CHKMBL) is Singapore-specific; a
  country-aware format check would make the module portable.
- Surface the SMS balance and the reason for a zero balance on screen, rather than a
  single error message.
- Document or retire the "paid-up month" field semantics in the student class master;
  the O/S inclusion rule depends on it.
- Add confirmation of what SST895 does (sending channel, logging, retry) as part of any
  modernisation effort, since it is outside the staged source.
