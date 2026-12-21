# SST983 -- To Remind Payment Statement Due Dt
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A |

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

**To Remind Payment Statement Due Dt** (menu S614) allows a school administration user
to send an SMS to students who are on the school's payment statement and still have
outstanding (O/S) payment, reminding them of the payment statement due day (program
header: "only to non-GIRO still have O/S"). The module is gated by the monthly payment
statement generation date (the statement control record for the current month must
exist and its generation day must be on or before today). The user enters or searches
the school, confirms the school contact that signs the message, reviews the
system-built list of students still having O/S with their mobile numbers, selects the
recipients, and accepts. The accepted batch (per-student detail plus per-student
message text) is written to temporary work files and handed to the SMS sender program
by the controller.

The message wording comes from a fixed SMS template (number 35, shared with SST979).
The reminded amount is the next month's activity amount with GST applied. All SMS sent
are logged, and the user is reminded on screen that they are responsible for the
message contents.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST983CL.CLP | 60 | Controller: auth, work-file setup, call chain, cleanup |
| SST983.RPG | 978 | Main program: statement gate, template/amount load, entry screen, validation, student list, batch build |
| SST983FM.DSPF | 160 | Display file: SCRN1 (entry), SCRN2 (list control), SCRN3 (subfile), SCRN4 (exit control) |

### 1.2 Scope

In scope: the controller call chain, the monthly statement gate, entry and list
screens, all validations, student list build and O/S inclusion rules, phone-number
selection rules, SMS balance check, work-file batch build, and the hand-off to the SMS
sender.
Out of scope / not traceable: the internal behaviour of SST895 (SMS sender), SST862
(contact selection), SPM938 (student O/S view), CHKMBL (mobile validity) and of the
staged-stub utilities (SGM526, MBRGET, ADDMBR, ADDLFMBR, ZAPMBR) -- "Unable to
determine from source code."

## 2. Program Overview

### 2.1 SST983CL (CLP, controller)

1. Retrieves the signed-in user profile (RTVUSRPRF).
2. Calls SGM580 with group 'SCH', the user profile, minimum level 1 (MINLVL variable
   initialised to 1), and program name 'SST983' (9 parameters: 'SCH', user profile,
   min level, internal number, user level, program name, cancel code, school number,
   special level). On a non-'OK' cancel code the program jumps to ENDALL and ends.
3. Creates a session work-file member (MBRGET), adds members to WRKLBL, WRKFIL and
   WRKPAY (ADDMBR x3), adds a logical member WRKLBLL1 over WRKLBL (ADDLFMBR), and
   overrides all four files to the member with SHARE(*YES).
4. Calls SST983 with nine parameters: internal user number, school number, message
   source, message type, reference type, school, message text 1 (256), message text 2
   (203), and a two-character cancel code (returned).
5. If SST983 returns 'OK' (which also means the school parameter now holds the selected
   school and the two message text fields hold the assembled text), calls SST895 with
   the message header fields (source, type, school, reference, and the two message text
   fields) so the accepted batch in the overridden work files is sent.
6. Removes all file overrides (DLTOVR *ALL) and zaps the four work-file members
   (ZAPMBR x4), then ends.

### 2.2 SST983 (RPG, main program)

A fixed-format OPM display program. It:

- initialises message header fields ('2 ' source = by other/school, 'SCH' type = from
  school, 'C' reference = student) and loads control values (menu control SMS balance
  with the option 0183 zero-switch, age limit option 8220 (applied by the under-age
  phone rule, BR-012), GST code option 7503, system date via DAT508/DAT507, and the
  statement generation gate
  from the statement control file for program 'SPM649' and the current month);
- at start-up loads the fixed SMS template 35 (ending the run silently if it is not
  found), computes the next month's activity amount with GST (SGMACT + GETGST +
  GETALP), takes the initial contact display from a type 'D' school contact, and
  assembles the message preview;
- runs the entry screen loop (SCRN1) with all input validation (sections 3.1, 6, 10);
- builds the student list into subfile SCRN3 (subroutine LDSFLE: statement rows, O/S
  check, phone resolution);
- on acceptance builds the review screen (SCRN2 + SCRN3), validates the selection, and
  on final Accept writes per-student records to WRKLBL and WRKFIL and returns 'OK'
  with the selected school number.

Subroutines: LDSFLE (build the student subfile), CHKOS (O/S check), GETPHN (default
single 'S' contact), GETSTU (add student to the payment flag file), GETMST (student
master/phone resolution), WRTBLS (write subfile rows), MOVMSG (assemble the message
preview), INTDTL (initialise a subfile row), GETHHY (household phone from SSTHHYL1),
GETTYP (household relationship label).

### 2.3 SST983FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Entry: school #, school name, school contact # and name-appeared-in-SMS, message preview, error line. Title 'SST983-1', banner "Send SMS To Remind O/S Due Day - By Sch". Keys: Cmd01 (Return), Cmd02 (Search School), Cmd03 (School Contact#, enabled once a school is present), Cmd07 (Accept). Notice: "all SMS sent will be logged / You are responsible for the message contents sent." |
| SCRN3 | Subfile (SFLSIZ 9 / SFLPAG 8): Sel (X/S/O/blank; locked when the row is not selectable), student #, student name, mobile phone, phone-from label (Student/Father/Mother/Guardian) |
| SCRN2 | Subfile control (overlay): banner, message preview, school # and name, list header ("Student / # / Mobile Phone / From"), error line. Keys: Cmd01 (Return to entry), Cmd07 (Accept, enabled when the list is present), Roll keys |
| SCRN4 | Exit control screen shown behind the list screen (Return / Accept / "Sel: X-Sel Rec S-Student Class O-O/S" hints) |

## 3. Functional Specification

### 3.1 Entry Screen (SCRN1)

The screen shows the system date/time, the assembled message preview, and input
fields: school number (with school name display), school contact number, and the name
that appears in the SMS. A notice states that all SMS sent are logged and that the
user is responsible for the message contents.

Sequence per screen entry:

1. Cmd01 (Return): end with a blank status; nothing is sent (the controller skips the
   SMS sender).
2. Statement gate: if the statement control record for the current month is missing
   (error 13) or its generation day is still in the future (error 14), the error is
   shown and the user re-enters.
3. Cmd02 (Search School): opens the school number search (SGM526) for the user; the
   returned number fills the school field; the school name is looked up and the
   contact is re-defaulted.
4. School validation: the school must be non-zero (error 02), must exist (error 03),
   and the user must be authorised for it -- SGM527 is run on every school entry
   (error 01 when not authorised). A newly selected school is flagged for the
   first-time contact handling below.
5. First-time school selection: the contact is auto-filled when the school has exactly
   one contact of type 'S' (subroutine GETPHN); otherwise the user is prompted to
   select a contact (SST862). The selected contact fills the phone, the name, and the
   message preview.
6. Contact mandatory checks: the contact phone number (error 10) and the contact/store
   name (error 12) must be present.
7. Cmd03 (School Contact #, enabled once a school is present): opens the school
   contact selection (SST862) and fills the contact phone and name.
8. Student list build (section 3.2).
9. Pre-flight checks: the batch count must fit the SMS balance (error 08) and the list
   must not be empty (error 09).
10. Cmd07 (Accept): proceed to the review screen.

### 3.2 Student List Build (subroutine LDSFLE)

The payment flag file (WRKPAY) is emptied, then the school payment statement detail
file (SPMPSTL3) is walked for the selected school. Per statement row:

- the row is considered only if its payment-by field is not blank, its account field
  is blank, and its statement type is not ADV, COV or DEP;
- the student is deduplicated via the payment flag file (subroutine GETSTU -- a
  student is added only once per list build).

For each new student the O/S check (subroutine CHKOS) decides inclusion:

- a student with a student invoice record (SPMIVHL1) is included;
- otherwise the student's class records (SSTMTM) are examined (only records whose
  class start date differs from the class end date; a zero end date is treated as
  open): a student is included if any such class started on/before today, ends
  on/after today, has an open (zero) end date, and has a class paid-up month on/
  before the system month; or if any such class started on/before today, ends on/
  after today, has a closed (dated) end date, and has a class paid-up month before
  the class end month and on/before the system month; or if any class starts on/
  after today with a class paid-up month on/before the system month;
- students meeting none of these conditions are excluded (not reminded). The
  31/12/2024 amendment split the currently-running class test into the open-end and
  closed-end branches above: a closed-end class no longer qualifies once the paid-
  up month has reached the class end month (header note: skip when the end month is
  on/before the system month and paid-up month = end month).

The included students are then written to the subfile (subroutine WRTBLS), per student
(subroutine GETMST):

- the student name is taken from the student master (SSTMSX);
- the student phone (SSTMST) must carry the '+65' prefix (stripped before use) and
  pass the mobile validity check (CHKMBL) to make the row selectable ("Student"
  source);
- if the student phone is blank or unusable, the household phone file (SSTHHYL1) is
  walked (subroutine GETHHY); the first household number that carries '+65' and passes
  the validity check is used, labelled by relationship (Father / Mother / Guardian via
  subroutine GETTYP);
- if no valid number is found, the row is shown but not selectable (selection locked);
- the batch count is incremented per row written (and additionally when a household
  fallback number is found).

### 3.3 Review / List Screen (SCRN2 + SCRN3 + SCRN4)

Shows the banner, the full message preview, the school number/name, and the student
subfile (9 rows per page, scrollable).

- Cmd01 (Return): back to the entry screen (nothing sent).
- List validation per pass: the subfile must display records (error 04), the batch
  count must be non-zero (error 09), and the selection column is processed:
  - 'X' -- the student is counted for selection;
  - 'S' -- the row is marked 'X' and the student's class is viewed (SST604);
  - 'O' -- the row is marked 'X' and the student's O/S is viewed (SPM938);
  - blank -- the row is cleared;
  - any other entry -- error 11 ("Pls use 'X' to select student.") and the value is
    cleared.
- At least one 'X' must remain (error 09).
- Cmd07 (Accept): the batch list (WRKLBL) and message text (WRKFIL) files are emptied,
  then for each 'X' student (not already written in this pass) a batch detail record
  (student #, name, phone used, school #) is written to WRKLBL and a per-student
  message text record (student # key, per-student prefix with the student name, amount
  and template parts, and the suffix with the contact details) to WRKFIL. The program
  then updates the school parameter with the selected school and returns 'OK'.

### 3.4 Controller Hand-Off

On 'OK' the controller calls SST895 (SMS sender) with the message header (source '2 ',
type 'SCH', reference 'C'), the school number and the two message text fields; the
overridden work files carry the batch. Sending/logging detail is "Unable to determine
from source code." (SST895 not staged). The controller then removes the overrides and
zaps the four work-file members.

## 4. Logical Application Structure

```
Menu S614
  +-- SST983CL (controller)
      +-- SGM580 ............ school user authority gate
      +-- MBRGET/ADDMBR/ADDLFMBR .... session work-file member setup
      +-- SST983 ............ main program
      |     +-- DAT508, DAT507 ...... system date handling
      |     +-- SGMPTB, SGMACT ...... statement gate / next-month amount (file reads)
      |     +-- GETGST .............. GST rate for next month
      |     +-- GETALP .............. amount to alphabetic form
      |     +-- SGM526 .............. school number search (Cmd02)
      |     +-- SGM527 .............. school access authority check
      |     +-- SST862 .............. school contact selection (Cmd03 / first school)
      |     +-- CHKMBL ................ mobile number validity check
      |     +-- SST509 .............. age calculation (under-age phone rule, BR-012)
      |     +-- SST604 .............. view student class (list selection 'S')
      |     +-- SPM938 .............. view student O/S (list selection 'O')
      +-- SST895 ............ SMS sender (only when status OK)
      +-- ZAPMBR x4 ......... work-file member cleanup
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school authority check.
Only an authorised user gets a session work-file member set and the program. At
start-up the program loads the fixed template 35 (a missing template ends the run
silently), computes the next month's activity amount with GST, and takes the initial
contact display. On the entry screen the monthly statement gate is re-checked (the
statement control record for the current month must exist and its generation day must
be on or before today). The user enters or searches the school; the school must exist
and the user must be authorised for it (SGM527 on every school entry). The school
contact is auto-defaulted when the school has a single 'S' contact, otherwise prompted
or chosen via Cmd 03; the contact phone and name are mandatory. The student list is
built from the school's payment statement rows: rows are filtered, each student is
tested for outstanding payment (invoice record, or qualifying class start/end/
paid-up-month combination), and a usable mobile number (student's own, else
household) is resolved. If the batch fits the SMS balance and at least one student is
present, Cmd 07 opens the review screen, where the user marks students 'X' (using 'S'
or 'O' to inspect a student's class or O/S, which also selects the row) and accepts.
Acceptance empties and refills the batch work files and returns 'OK' with the school
number; the controller then calls the SMS sender and cleans up. Returning from the
entry screen at any point ends the run without sending.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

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

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Auth check returns 'OK' | SGM580 cancel code | controller ends (ENDALL) |
| D2 | Template 35 exists | MKTSMT chain at start-up | program ends silently (blank status, nothing sent) |
| D3 | Statement control record exists for 'SPM649' and current month | SGMPTB chain | error 13, re-enter |
| D4 | Statement generation day on or before today | SGMPTB generation day vs system day | error 14, re-enter |
| D5 | School # non-zero | user/search input | error 02, re-enter |
| D6 | School exists | TBLSTR chain | error 03, re-enter |
| D7 | User authorised for the entered school (every school entry) | SGM527 | error 01, re-enter |
| D8 | School contact phone present | GETPHN / SST862 result | error 10, re-enter |
| D9 | School contact/store name present | GETPHN / SST862 result | error 12, re-enter |
| D10 | Batch count <= SMS balance | count vs balance (option 0183 zero-switch) | error 08, re-enter |
| D11 | List not empty | count check | error 09, re-enter |
| D12 | Subfile displays records | subfile state | error 04, re-enter |
| D13 | Selection column is X / S / O / blank only | subfile rows | error 11, value cleared |
| D14 | At least one 'X' selected | count check | error 09, re-enter |
| D15 | Accept key pressed with no error | command key | re-enter |
| D16 | Status 'OK' returned to controller | cancel code | controller skips SST895 |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 not 'OK' | Ended (no module run) |
| Authorising | SGM580 'OK' | Start-up (work files prepared) |
| Start-up | Template 35 missing | Ended silently (nothing sent) |
| Start-up | Template found, amount computed | Entry screen |
| Entry screen | Cmd01 Return | Ended (nothing sent) |
| Entry screen | Statement gate failure | Entry screen (error 13 / 14) |
| Entry screen | School or contact validation failure | Entry screen (error shown) |
| Entry screen | Balance / empty-list failure | Entry screen (error 08 / 09) |
| Entry screen | all checks pass + Cmd07 | Review/list screen |
| Review/list screen | Cmd01 Return | Entry screen |
| Review/list screen | selection/list validation failure | Review/list screen (error shown) |
| Review/list screen | Cmd07 Accept | Batch prepared ('OK', school written back) |
| Batch prepared | controller calls SST895 | Sent (behaviour: Unable to determine from source code.) |
| Sent / Ended | controller cleanup | Ended (overrides removed, members zapped) |

## 8. Business Rules

(Embedded in full from `SST983-Business-Rules-Wiki.md`.)

### BR-001: School User Authentication Required
Before any module processing, the controller checks the signed-in user profile against
the school user authority table using the 'SCH' group at minimum access level 1 for
program name 'SST983'. If the check does not return 'OK', the controller exits
immediately and the module never runs. The user's internal number, access level and
authorised school number returned by the check are passed into the program.
Source: SST983CL.CLP lines 31-35.

### BR-002: A Temporary Per-Session Workspace Is Created and Removed
The controller creates a new work-file member for each session (via MBRGET) and adds
members to the three work files (student batch list, message text, student payment
flag) plus a logical member over the batch list (ADDMBR x3, ADDLFMBR x1), overriding
all four files to that member. After processing, all overrides are removed and the
four members are zapped, so every session starts clean and leaves no residue.
Source: SST983CL.CLP lines 38-46 and 54-58.

### BR-003: Leftover Records From A Previous Session Are Cleared
Before the first student list is built, the program deletes all remaining records in
the student payment flag file. The batch list and message text files are deleted
entirely at the moment of final acceptance, before the accepted batch is written. A
previously interrupted session therefore cannot contaminate the new batch.
Source: SST983.RPG lines 642-648 and 570-583.

### BR-004: SMS Template Number 35 Is Hardcoded And Missing Template Ends The Run Silently
The module always uses SMS template number 35 (program header note: "Hard code message
template number 35 -- SHARTE SMS TEXT WITH SST979"). The template must exist in the SMS
template file at start-up; if it is not found, the program ends immediately with a
blank (non-'OK') status and nothing is sent -- no error message is displayed. The
defined error messages "Template Message does not exist." and "Template Message is not
active, not allow to send." are present in the source but are not raised by any code
path in the staged program, and no template status (active flag) check is performed.
Source: SST983.RPG lines 181-198; error table lines 969-970; header note line 17.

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
Source: SST983.RPG lines 162-174 and 363-373.

### BR-006: School Must Be Valid And The User Authorised
The school number must not be zero ("Please enter a valid school code."), must resolve
to an existing school ("School code does not exist."), and the user must be authorised
for that school: an explicit school access authority check (program SGM527) is run for
the user against the entered school on every school entry. If the user is not
authorised, the message "You are not authorised to send sms for this store." is shown
and the school cannot be used.
Source: SST983.RPG lines 390-427.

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
Source: SST983.RPG lines 340-348, 429-448, 461-474, 449-459; subroutine GETPHN lines 737-758.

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
Source: SST983.RPG lines 244-333 (month-carry lines 250-253, first-day-of-next-
month construction lines 257-262); age-limit option read lines 264-266.

### BR-009: The Final SMS Text Is Built From Template Pieces, The Amount, And The Contact
The outgoing message is assembled from the parts of template 35 plus the computed
amount and the school contact name/phone number. A preview of the assembled message is
displayed on the entry screen and again on the list screen before the user can accept.
On acceptance, per student, the per-student text is built from the template lead-in,
the student name (the staged code concatenates only the first character of the stored
student name into the text), the middle template part, the amount part, and a one
character tail part; the trailing part carries the contact name and phone number.
Source: SST983.RPG subroutine MOVMSG lines 869-887 and lines 601-611; message part
definitions lines 58-88.

### BR-010: The Student List Is Built From The School Payment Statement Rows
The student list is built from the school payment statement detail file for the
selected school. Only rows where the payment-by field is not blank, the account field
is blank, and the statement type is none of ADV, COV or DEP are considered. Each
qualifying row's student is then tested for outstanding payment (BR-011). Students
already processed during the same list build are not added twice.
Source: SST983.RPG lines 651-669; subroutine GETSTU lines 762-768.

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
Source: SST983.RPG subroutine GETMST lines 772-849 (age calculation lines 788-794,
under-age rule lines 797-801, phone handling, CHKMBL call); subroutines GETHHY
(lines 901-941) and GETTYP (lines 945-957); phone source labels lines 958-963.

### BR-013: SMS Balance Must Cover The Batch
The number of students in the built list must not exceed the available SMS count. The
available count is derived from the system control records: if a specific system
option record (option 0183) exists, the available count is treated as zero (blocking
all sends); otherwise the count equals the value held in the menu control record. If
the list is larger than the count, the module reports "SMS bal qty is not sufficient
for this school to send message." and returns to entry.
Source: SST983.RPG lines 134-142 and 481-486.

### BR-014: The List Must Have Students, And At Least One Must Be Selected
If the built list contains no student, the module reports "There is no record selected
for SMS to be sent." The review screen also requires the subfile to actually display
records ("There is no record in the browse list. Please check.") and at least one
student row marked for selection. The selection column accepts 'X' (select), 'S'
(view the student's class via SST604, which also selects the row), 'O' (view the
student's O/S via SPM938, which also selects the row), or blank (clear); any other
entry produces "Pls use 'X' to select student." and is cleared.
Source: SST983.RPG lines 488-492, 505-514, 516-551.

### BR-015: On Final Acceptance, Per-Student Records Are Written To The Work Files
When the user presses Accept on the list screen, the batch list and message text files
are emptied, then for every student marked 'X' (and not already written in this
acceptance pass) the program writes a student detail record (student number, name,
phone used, school number) to the batch list file, and a per-student message text
record (student number key, per-student message prefix, message suffix with the
contact details) to the message text file. The program then updates the school
parameter with the selected school number and returns status 'OK' to the controller.
Source: SST983.RPG lines 568-625.

### BR-016: The Controller Hands An Accepted Batch To The SMS Sender
Only when SST983 returns 'OK' does the controller call program SST895 with the message
header fields (source '2 ' = by other/school, type 'SCH' = from school, reference 'C'
= student, the school number, and the two message text fields) and the work files
containing the accepted batch. The sending/logging behaviour inside SST895 is "Unable
to determine from source code." (SST895 is not staged), but the screen notice confirms
that all sent SMS are logged.
Source: SST983CL.CLP lines 47-52; SST983.RPG lines 130-132.

### BR-017: Returning From Entry Cancels Without Sending
Cmd 01 (Return) on the entry screen ends the session with a blank (non-'OK') status;
no SMS is prepared or sent, and the controller skips the sender call. Cmd 01 from the
list screen returns to the entry screen without sending.
Source: SST983.RPG lines 359-361 and 501-503.

## 9. User Stories

(Embedded in full from `SST983-User-Stories.md`.)

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can send payment statement reminder
SMS.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, 'SCH', minimum level 1, program 'SST983').
- If the check does not return 'OK', the controller ends immediately and no screen is
  shown.
- On success, my internal user number, access level and school number are available to
  the program.
Business Rules Covered: BR-001.

### US-002 | Get a clean temporary workspace for every session
As a **school administration user**, I want each run to use its own temporary work
files that are cleared afterwards, so that a previous or interrupted run can never mix
data into my batch.
Acceptance criteria:
- The controller creates a new work-file member and overrides the batch list, message
  text, student payment flag and logical batch list files to it before the program runs.
- The program clears the payment flag file before the first student list is built, and
  empties the batch list and message text files at final acceptance before writing the
  new batch.
- After the run (whether accepted or cancelled), overrides are removed and the four
  members are zapped.
Business Rules Covered: BR-002, BR-003.

### US-003 | Be stopped when this month's payment statement has not been generated yet
As a **school administration user**, I want the module to refuse to run before the
monthly payment statement has been generated, so that I never remind students about a
statement that does not exist yet.
Acceptance criteria:
- If the monthly statement control record for the current month is missing, the entry
  screen shows "Payment statement generation date not found." and nothing can proceed.
- If the statement generation day of the month is still in the future, the entry screen
  shows "Payment statement not generated yet.Not allow to send SMS." and nothing can
  proceed.
- Both checks re-run on every pass through the entry screen.
Business Rules Covered: BR-005.

### US-004 | See the fixed SMS template message and its wording
As a **school administration user**, I want to see the exact message wording that will
be used, so that I know what students will receive.
Acceptance criteria:
- The module always loads SMS template number 35 (the number is not user-editable; the
  template is shared with the SST979 module).
- If template 35 does not exist, the program ends without sending anything (no error
  text is displayed; the defined template error messages are not raised).
- The template preview text is displayed on the entry screen and again on the list
  screen.
Business Rules Covered: BR-004.

### US-005 | Pick the school by number or by searching, with authorisation enforced
As a **school administration user**, I want to enter or search the school number, so
that I can target the correct school quickly and safely.
Acceptance criteria:
- The school number must not be zero ("Please enter a valid school code.").
- The school must exist ("School code does not exist.").
- Cmd 02 opens the school number search (program SGM526) and fills the school field.
- On every school entry my school access authority (SGM527) is checked; when I am not
  authorised the message "You are not authorised to send sms for this store." appears
  and the school cannot be used.
- The school name is displayed once a valid school is entered.
Business Rules Covered: BR-006.

### US-006 | Have the school SMS contact defaulted or selected
As a **school administration user**, I want the school contact (name and number) that
appears in the SMS to be correct, so that students see who the message is from.
Acceptance criteria:
- At start-up, a type 'D' contact for the school (if any) fills the initial display.
- When I select a school for the first time, if the school has exactly one contact of
  type 'S' it is filled in automatically; otherwise I am prompted to select a contact
  (program SST862).
- Cmd 03 (enabled once a school is present) re-opens the contact selection.
- Both the contact phone number and the contact/store name are mandatory; missing
  values produce "Contact phone number not found.Pls check SMS school contact file."
  or "Store Name is blank, check School Contac# !".
Business Rules Covered: BR-007.

### US-007 | See the full message that will be sent, including the reminded amount
As a **school administration user**, I want to read the complete assembled message
before accepting, so that I can verify the reminded amount and the sender name.
Acceptance criteria:
- The preview combines the template 35 text parts with the next month's activity amount
  (GST applied at the rate in force on the first day of the next month) and the contact
  name/number.
- The preview is shown on the entry screen and again on the list screen.
- The screen reminds me that all sent SMS are logged and that I am responsible for the
  message contents.
Business Rules Covered: BR-008, BR-009.

### US-008 | See the list of students who still have O/S with their mobile numbers
As a **school administration user**, I want a list of the school's students who are on
the payment statement and still have outstanding payment, with the mobile number that
will be used, so that I can judge who can actually receive the SMS.
Acceptance criteria:
- The list is built from the school payment statement detail rows: only rows with a
  non-blank payment-by field, a blank account field, and a statement type other than
  ADV, COV or DEP are considered.
- A student is included only if they still have O/S: they have a student invoice
  record, or a currently running class (started on/before today, ending on/after
  today) with an open end date and a paid-up month on/before the system month, or a
  currently running class with a closed (dated) end date whose paid-up month is
  before the class end month and on/before the system month, or a class starting
  on/after today with a paid-up month on/before the system month.
- Each row shows student number, name, the mobile number to be used, and the phone
  source (Student, Father, Mother or Guardian).
- A row is selectable only if a valid mobile number was found: the student's own number
  (with '+65' prefix, prefix stripped before use) or, failing that (or when the
  student's age, calculated from the birth date, is below the age limit in system
  option 8220), the first valid household number; the number must pass the mobile
  validity check.
- Rows without a valid number are shown but not selectable.
Business Rules Covered: BR-010, BR-011, BR-012.

### US-009 | Select students and inspect a student's class or O/S before selecting
As a **school administration user**, I want to mark exactly which students receive the
SMS, and to check a student's class or O/S details while doing so, so that I can limit
the batch confidently.
Acceptance criteria:
- The selection column accepts 'X' (select), 'S' (view the student's class via program
  SST604, which also selects the row), 'O' (view the student's O/S via program SPM938,
  which also selects the row), or blank (clear selection); any other character produces
  "Pls use 'X' to select student." and is cleared.
- If the list is empty, the message "There is no record selected for SMS to be sent."
  is shown; if the subfile shows no records, "There is no record in the browse list.
  Please check." is shown.
- Before acceptance, at least one student row must be marked 'X'.
Business Rules Covered: BR-014.

### US-010 | Have the SMS balance checked before sending
As a **school administration user**, I want the batch size checked against the
available SMS count, so that sending is not attempted when the count is insufficient.
Acceptance criteria:
- If a specific system option record (0183) exists, the available count is treated as
  zero and all sends are blocked.
- Otherwise the available count equals the value held in the menu control record.
- If the built list exceeds the available count, the message "SMS bal qty is not
  sufficient for this school to send message." is shown and the user returns to entry.
Business Rules Covered: BR-013.

### US-011 | Accept the batch and hand it to the SMS sender
As a **school administration user**, I want one Accept action to prepare and hand over
the whole batch, so that sending is a single controlled step.
Acceptance criteria:
- Cmd 07 (Accept) on the list screen empties the batch list and message text files,
  then writes, for every 'X' student, a batch detail record (student number, name,
  phone used, school number) and a per-student final message text (template with the
  student name, the amount, and the contact details).
- The program returns status 'OK' together with the selected school number.
- The controller then calls the SMS sender program (SST895) with the message header
  (source 'by other/school', type 'from school', reference 'student'), the school
  number and the two message text fields, and cleans up the temporary files. The
  sender's internal behaviour is "Unable to determine from source code." (SST895 is not
  staged).
Business Rules Covered: BR-015, BR-016.

### US-012 | Cancel out without sending anything
As a **school administration user**, I want to leave the module at any point without
sending, so that a mistaken entry cannot be dispatched.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the run without 'OK' status; no SMS is
  prepared or sent and the controller skips the sender call.
- Cmd 01 (Return) on the list screen goes back to the entry screen without sending.
Business Rules Covered: BR-017.

## 9A. Embedded ERD (Business View)

(Full content of `SST983-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Master | TBLSTR | School number | School existence and name |
| School Contact | MKTSTE | School + contact type | Type 'S' contacts for selection/auto-default; type 'D' contact for initial display |
| SMS Template | MKTSMT | Template number (35 fixed) | Message wording (shared with SST979) |
| Statement Generation Control | SGMPTB | Program ('SPM649') + month | Monthly statement generation day -- gates the run |
| Monthly Activity | SGMACT | Month (next month) | Activity amount, basis of the reminded amount (with GST) |
| School Payment Statement | SPMPSTL3 | School number | Statement rows -- basis of the student list (student, payment-by, account, statement type) |
| Student Invoice | SPMIVHL1 | Student number | Invoice existence -- O/S check |
| Student Class Master | SSTMTM | Student number | Class start/end dates and paid-up month -- O/S check |
| Student Master | SSTMSX | Student number | Student name for the message and list |
| Student Detail | SSTMST | Student number | Student phone, household number, birth date |
| Household Phone | SSTHHYL1 | Household number | Fallback phone numbers (Father/Mother/Guardian) |
| Household Master | *STHHD | Household number | Not opened (F-spec commented out); replaced by SSTHHYL1 on 28/11/2022 |
| System Options | OPTIONE / OPTIONS | Option key 0183 / 8220 / 7503 | Balance switch; age limit (under-age phone rule); GST code |
| Menu Control | MENUCTL | Control key 1 | Source of the SMS balance value |
| Student Payment Flag | WRKPAY | Student number | Per-student in-session flag (O/S membership / deduplication) |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | Student number | Per-student batch detail written on acceptance |
| SMS Batch Text | WRKFIL | Student number | Per-student final message text written on acceptance |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ SCHOOL_CONTACT : "contacted via"
    SCHOOL_MASTER ||--o{ SCHOOL_PAYMENT_STATEMENT : "statement rows for"
    SCHOOL_MASTER ||--o| STATEMENT_GENERATION_CONTROL : "gated by month"
    SCHOOL_PAYMENT_STATEMENT }o--|| STUDENT_MASTER : "covers student"
    STATEMENT_GENERATION_CONTROL }o--o| MONTHLY_ACTIVITY : "statement month"
    MONTHLY_ACTIVITY ||--o{ SMS_BATCH_TEXT : "amount inserted in"
    SMS_TEMPLATE ||--o{ SMS_BATCH_TEXT : "words the message"
    SCHOOL_CONTACT ||--o{ SMS_BATCH_TEXT : "signed by"
    STUDENT_INVOICE }o--|| STUDENT_MASTER : "billed to"
    STUDENT_CLASS_MASTER }o--|| STUDENT_MASTER : "enrols"
    STUDENT_CLASS_MASTER }o--o{ SCHOOL_PAYMENT_STATEMENT : "statement basis"
    STUDENT_MASTER ||--o| STUDENT_DETAIL : "profiled in"
    STUDENT_DETAIL ||--o{ HOUSEHOLD_PHONE : "household phones"
    STUDENT_PAYMENT_FLAG ||--|| STUDENT_MASTER : "flags O/S for"
    STUDENT_PAYMENT_FLAG ||--o{ SMS_BATCH_LIST : "feeds"
    SMS_BATCH_LIST ||--|| SMS_BATCH_TEXT : "texted with"
    SYSTEM_CONTROL ||--o{ SMS_BATCH_LIST : "balances the batch"

    SCHOOL_MASTER {
        string SchoolName
        string SchoolNumber
    }
    SCHOOL_CONTACT {
        string SchoolNumber
        string ContactType
        string ContactPhone
        string ContactName
    }
    SMS_TEMPLATE {
        string TemplateNumber
        string MessageText
    }
    STATEMENT_GENERATION_CONTROL {
        string ControlProgram
        string Month
        string GenerationDay
    }
    MONTHLY_ACTIVITY {
        string Month
        number ActivityAmount
    }
    SCHOOL_PAYMENT_STATEMENT {
        string SchoolNumber
        string StudentNumber
        string PaymentBy
        string Account
        string StatementType
    }
    STUDENT_INVOICE {
        string StudentNumber
    }
    STUDENT_CLASS_MASTER {
        string StudentNumber
        date ClassStartDate
        date ClassEndDate
        string ClassPaidUpMonth
    }
    STUDENT_MASTER {
        string StudentNumber
        string StudentName
    }
    STUDENT_DETAIL {
        string StudentNumber
        date BirthDate
        string StudentPhone
        string HouseholdNumber
    }
    HOUSEHOLD_PHONE {
        string HouseholdNumber
        string HouseholdPhone
        string Relationship
    }
    STUDENT_PAYMENT_FLAG {
        string StudentNumber
    }
    SMS_BATCH_LIST {
        string StudentNumber
        string StudentName
        string PhoneUsed
        string SchoolNumber
    }
    SMS_BATCH_TEXT {
        string StudentNumber
        string MessagePrefix
        string MessageSuffix
    }
    SYSTEM_CONTROL {
        string SmsBalanceValue
    }
```

### 9A.3 Entity Definitions

#### School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| School name | Char | Displayed once a valid school is entered |

#### School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| Contact type + school number | Char/Numeric | Key; 'S' = school SMS contact (selection/auto-default), 'D' = initial display default |
| Contact phone | Char | Appears in the SMS (mandatory before sending) |
| Contact name | Char | Sender name in the SMS (mandatory before sending) |

#### SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| Template number | Numeric | The module hardcodes 35, shared with SST979 (key) |
| Message text | Char | Split into parts (lead-in, middle, amount slot, tail, suffix) in the program |

#### Statement Generation Control (SGMPTB)

| Field | Type | Business meaning |
|---|---|---|
| Control program + month | Char/Numeric | Key; the program chains 'SPM649' (payment statement program) + current YYYYMM |
| Generation day | Numeric | Day of month the payment statement is generated; the run is blocked while it is after today |

#### Monthly Activity (SGMACT)

| Field | Type | Business meaning |
|---|---|---|
| Month (YYYYMM) | Numeric | Key; the module chains the next month |
| Activity amount | Numeric | Basis of the reminded amount; GST is applied before display |

#### School Payment Statement (SPMPSTL3)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | Statement rows for the selected school (key) |
| Student number | Numeric | Student on the statement |
| Payment-by field | Char | Must not be blank for the row to be considered |
| Account field | Char | Must be blank for the row to be considered |
| Statement type | Char | ADV, COV, DEP rows are excluded |

#### Student Invoice (SPMIVHL1)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Key; a found invoice record marks the student as having O/S |

#### Student Class Master (SSTMTM)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Class records per student (key) |
| Class start date | Date | Used in the O/S inclusion tests (on/before or on/after today) |
| Class end date | Date | Open (zero) end is treated as open-ended; closed (dated) end classes qualify only while the paid-up month is before the end month (31/12/2024 rule) |
| Class paid-up month | Numeric | Must be on/before the system month for inclusion; exact business semantics "Unable to determine from source code." |

#### Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Student (key) |
| Student name | Char | Shown on the list and inserted into the per-student message |

#### Student Detail (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Student (key) |
| Birth date | Date | Age calculation (SST509); drives the under-age household-number rule (BR-012) |
| Student phone | Char | Must start with +65 to be usable (prefix stripped before use) |
| Household number | Char | Links to household phones |

#### Household Phone (SSTHHYL1)

| Field | Type | Business meaning |
|---|---|---|
| Household number | Char | Household (key) |
| Household phone | Char | Must start with +65 to be usable (prefix stripped before use) |
| Relationship | Char | F = Father, M = Mother, G = Guardian (labelled in the list) |

#### System Options (OPTIONE, OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option 0183 (OPTIONE) | Char | If the record exists, the SMS balance is treated as zero |
| Option 8220 (OPTIONS) | Char | Age limit -- read at start-up and applied: a student below the limit is reminded via the household number (BR-012) |
| Option 7503 (OPTIONS) | Char | GST code used for the rate lookup for the reminded amount |

#### Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| Control value | Numeric | Value used as the SMS balance count when system option 0183 is absent |

#### Student Payment Flag (WRKPAY)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Per-student flag written while the list is built; deduplicates the walk and records session O/S membership |

#### SMS Batch List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Per-student record (key) |
| Student name | Char | Student name |
| Phone used | Char | Mobile number used for this student |
| School number | Numeric | School of the run |

#### SMS Batch Text (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Char | Per-student key |
| Message prefix | Char | Per-student text (template lead-in, student name part, middle part, amount part, tail) |
| Message suffix | Char | Trailing part with the contact name and phone number |

### 9A.4 Relationship Descriptions

- **SCHOOL_MASTER -- SCHOOL_CONTACT:** a school's contact records of type 'S' are the
  candidates for the sender name/number in the SMS; a type 'D' record (if present)
  provides the initial display at start-up.
- **SCHOOL_MASTER -- SCHOOL_PAYMENT_STATEMENT:** the selected school's statement rows
  (student, payment-by, account, statement type) are the basis of the student list.
- **SCHOOL_MASTER -- STATEMENT_GENERATION_CONTROL:** the monthly control record for the
  payment statement program ('SPM649') and the current month gates the whole run via
  its generation day.
- **STATEMENT_GENERATION_CONTROL -- MONTHLY_ACTIVITY:** the statement month drives the
  next-month activity lookup that supplies the reminded amount.
- **SCHOOL_PAYMENT_STATEMENT -- STUDENT_MASTER:** each statement row references a
  student master record.
- **STUDENT_INVOICE / STUDENT_CLASS_MASTER -- STUDENT_MASTER:** both are walked per
  student to decide whether the student still has O/S (invoice found, or a qualifying
  class start/end/paid-up-month combination).
- **STUDENT_DETAIL -- HOUSEHOLD_PHONE:** a student detail record carries a household
  number; the household phone file holds one or more numbers with a relationship type;
  the first valid one is used as the fallback message number.
- **SMS_TEMPLATE -- SMS_BATCH_TEXT:** template 35 supplies the fixed wording of every
  per-student message; the next-month activity amount (with GST) and the school contact
  name/number are inserted.
- **STUDENT_PAYMENT_FLAG -- SMS_BATCH_LIST -- SMS_BATCH_TEXT:** the in-session flag
  file drives the list build; on acceptance each selected student produces one batch
  detail record and one message text record, paired by student number; the controller
  passes both work files to the SMS sender.
- **SYSTEM_CONTROL -- SMS_BATCH_LIST:** the menu control value (zeroed when option
  0183 exists) is the SMS balance the batch must fit.

### 9A.5 Key Design Notes

- The module is read-only against all master files; the only writes are the session
  work files (student payment flag, batch list, batch text) that carry the accepted
  batch to the SMS sender.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The household phone entity (SSTHHYL1) replaced the older household file (*STHHD) on
  28/11/2022; the old file is no longer opened (its F-spec is commented out) and its
  direct read is commented out.
- The student list is a derived, in-session subfile (display file SCRN3), not a stored
  entity.
- The age limit option (8220) and its dependent rule (under-age student forces the
  household number) are active in the staged source (BR-012).
- The per-student message splits into a prefix (per student, in WRKFIL) and a shared
  suffix (contact details); the sender program is expected to recombine them.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Monthly statement control record must exist for program 'SPM649' and the current month | 13 |
| V02 | Statement generation day must be on or before today | 14 |
| V03 | School number must not be zero/blank after entry or search | 02 |
| V04 | School must exist | 03 |
| V05 | User must be authorised for the entered school (SGM527, every school entry) | 01 |
| V06 | School contact phone number must be present | 10 |
| V07 | School contact/store name must be present | 12 |
| V08 | Batch count must not exceed SMS balance (balance zeroed if option 0183 exists) | 08 |
| V09 | At least one student in the built list; at least one X-selected on the review screen | 09 / 09 |
| V10 | Subfile must display records on the review screen | 04 |
| V11 | Selection column accepts only X / S / O / blank | 11 |

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Payment statement reminder request | Entry screen | School + school contact (template and amount are system-fixed) |
| SMS template (35) | MKTSMT | Fixed wording of the message (shared with SST979) |
| Monthly statement control | SGMPTB ('SPM649', current month) | Generation-day gate for the run |
| Reminded amount | SGMACT + GETGST | Next-month activity amount with GST, shown in the message |
| School contact | MKTSTE | Sender name/number in the message |
| O/S student | SPMPSTL3 + SPMIVHL1 + SSTMTM + SSTMSX + SSTMST (+ SSTHHYL1) | Recipient with a usable mobile number |
| Assembled message | in-session | Template parts + amount + contact (+ per-student name on acceptance) |
| SMS batch | WRKLBL + WRKFIL | Per-student detail and text handed to SST895 |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SST983FM | Display | read/write | SCRN1 entry, SCRN2/3 list subfile, SCRN4 exit control |
| MENUCTL | Disk | read (chain 1) | SMS balance source |
| OPTIONE | Disk | read (chain 0183) | Balance switch (zeroes the count when present) |
| OPTIONS | Disk | read (chain 8220, 7503) | Age limit (under-age phone rule, BR-012); GST code |
| TBLSTR | Disk | read (chain) | School existence and name |
| SGMPTB | Disk | read (chain 'SPM649' + YYYYMM) | Statement generation day gate |
| SGMACT | Disk | read (chain next YYYYMM) | Activity amount for the reminded amount |
| SPMPSTL3 | Disk | read (setll/read school) | School payment statement rows (list basis) |
| SPMIVHL1 | Disk | read (chain student) | Student invoice existence (O/S check) |
| SSTMTM | Disk | read (setll/read student) | Class start/end dates, paid-up month (O/S check) |
| SSTMSX | Disk | read (chain student) | Student name |
| SSTMST | Disk | read (chain student) | Student phone, household number, birth date |
| *STHHD | Disk | (not opened: F-spec commented out, line 32; retired 28/11/2022) | Former household file |
| SSTHHYL1 | Disk | read (setll/read household) | Household phone numbers |
| MKTSMT | Disk | read (chain 35) | SMS template text |
| MKTSTE | Disk | read (chain 'D'+school; setll/read school) | School SMS contacts |
| WRKPAY | Disk | update/read | Per-student payment flag (list build) |
| WRKLBL / WRKLBLL1 | Disk | update/read | Per-student batch detail (logical read for dedup on acceptance) |
| WRKFIL | Disk | update | Per-student message text |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters/searches the school number (Cmd02 via SGM526); selects the
   contact (Cmd03 or first-school prompt via SST862); marks subfile rows X/S/O
   (S via SST604, O via SPM938).
2. **Derivation:** system date via DAT508/DAT507; next-month date, activity amount with
   GST (SGMACT, GETGST with the option 7503 GST code, GETALP alphabetic conversion);
   statement gate from SGMPTB for 'SPM649' and the current month.
3. **Validation:** school (TBLSTR existence, SGM527 authorisation), contact presence,
   statement gate, balance (MENUCTL/OPTIONE), O/S membership (SPMIVHL1, SSTMTM),
   mobile number validity (CHKMBL).
4. **List build:** SPMPSTL3 rows (filtered) -> WRKPAY dedup (GETSTU) + CHKOS ->
   WRTBLS -> GETMST (name, phone, household fallback GETHHY/GETTYP) -> SCRN3 subfile
   rows.
5. **Output:** per-student WRKLBL + WRKFIL records for every selected student ->
   controller (school + message text written back) -> SST895 (SMS send; behaviour
   "Unable to determine from source code.") -> work files zapped.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry screen

(green-screen title: 'SST983-1', banner "Send SMS To Remind O/S Due Day - By Sch")

| Field (business) | Behaviour |
|---|---|
| Date / Time banner | System date and time (display only) |
| Message preview | Full assembled message (display only; template 35 + amount + contact) |
| School number | Editable (3 digits); Cmd02 search; school name displayed alongside |
| School contact number | Editable (20 chars); auto-filled when the school has one 'S' contact; Cmd03 re-selects (enabled once a school is present) |
| Name appeared in SMS | Display (8 chars); from the selected contact |
| Error line | Validation messages (section 10) |
| Notice | "all SMS sent will be logged"; user responsible for contents |
| Keys | Cmd01 Return, Cmd02 Search School, Cmd03 School Contact# (after school present), Cmd07 Accept |

### 14.2 SCRN2/SCRN3 -- Review/list screen

(green-screen title: 'SST983-2')

| Field (business) | Behaviour |
|---|---|
| Message preview | Full assembled message (display only) |
| School number, school name | Display |
| List header | "Student / # / Mobile Phone / From" |
| Student rows (subfile, 9 per page) | Sel (X/S/O/blank; locked when not selectable), student #, name, mobile phone, phone-from (Student/Father/Mother/Guardian) |
| Keys | Cmd01 Return, Cmd07 Accept (when list present), Roll keys |

### 14.3 SCRN4 -- Exit control screen

Shows behind the list screen: "Cmd 01 = Return", "Cmd 07 = Accept" (when the list is
present), the error line, and the hint "Sel: X-Sel Rec S-Student Class O-O/S".

## 15. Reports

No printer file is used by the staged program; the module produces no printed report.
The display file carries the PRINT keyword, but no print routine is invoked in the
staged source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SST983CL | School user authority check ('SCH', level 1, PRGNM 'SST983') | Available (CTLSRC) |
| 2 | MBRGET | SST983CL | Free work-file member name | Not found (staged stub only) |
| 3 | ADDMBR | SST983CL | Add members to WRKLBL, WRKFIL, WRKPAY | Not found (staged stub only) |
| 4 | ADDLFMBR | SST983CL | Add logical member WRKLBLL1 | Not found (staged stub only) |
| 5 | SST983 | SST983CL | Main program | Available (staged) |
| 6 | SST895 | SST983CL | SMS sender (status 'OK' only) | Not found |
| 7 | ZAPMBR | SST983CL | Zap work-file members | Not found (staged stub only) |
| 8 | DAT508 | SST983 | System date (DDMMYYYY) | Available (CTLSRC) |
| 9 | DAT507 | SST983 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| 10 | SGM526 | SST983 | School number search (Cmd02) | Not found (staged stub only) |
| 11 | SGM527 | SST983 | User school access authority check | Available (SCSRC) |
| 12 | SST862 | SST983 | School contact selection (Cmd03 / first school) | Not found |
| 13 | GETGST | SST983 | GST rate lookup for next month | Available (MMSRC) |
| 14 | SST509 | SST983 | Age calculation (under-age phone rule, BR-012) | Available (SCSRC) |
| 15 | CHKMBL | SST983 | Mobile number validity check | Not found |
| 16 | GETALP | SST983 | Amount to alphabetic conversion | Available (CTLSRC) |
| 17 | SST604 | SST983 | View student class (list selection 'S') | Available (SCSRC) |
| 18 | SPM938 | SST983 | View student O/S (list selection 'O') | Not found |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SST983FM | SCRN1, SCRN2 (SFLCTL), SCRN3 (SFL), SCRN4 | SST983 |

## 17. Error Handling

- All validation failures raise a numbered message (01-14, listed in the wiki section
  10) on the error line and return the user to the current screen (GOTO SCR01 /
  SCR02); no data is lost on re-entry.
- A missing template 35 is the only failure that ends the run without a message: the
  program jumps to the end point with a blank status, so the controller skips the SMS
  sender and performs cleanup.
- The entry-point KA command exits with a blank status; the controller treats any
  non-'OK' status as "do not send" (it skips the SST895 call) and still performs
  cleanup.
- There is no explicit error handling around the controller's utility calls
  (MBRGET/ADDMBR/ADDLFMBR/ZAPMBR); their failure modes are "Unable to determine from
  source code." (staged as stubs only).
- The statement gate, SMS balance and empty-list checks act as pre-flight guards
  before the review screen is offered.

## 18. Security

- Entry gate: SGM580 ('SCH', minimum level 1, PRGNM 'SST983' -- the controller's own
  name; no program-name mismatch). The user's internal number, access level and school
  number are passed into the program; a failed check ends the run at once.
- School scope: SGM527 is called for the user against the entered school on every
  school entry on the entry screen (stricter than checking only on school change);
  only 'Y' continues.
- No user-identifiable authorisation is embedded in the message; the sender identity
  is the school contact chosen on screen.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S614 To Remind Payment Statement Due Dt] --> L2[Level 2: SST983CL controller]
    L2 --> L3a[SGM580 auth gate]
    L2 --> L3b[MBRGET member name]
    L2 --> L3c[ADDMBR work members]
    L2 --> L3d[ADDLFMBR logical member]
    L2 --> L3e[SST983 main program]
    L2 --> L3f[SST895 SMS sender, on OK only]
    L2 --> L3g[ZAPMBR cleanup]
    L3e --> L4a[DAT508 system date]
    L3e --> L4b[DAT507 date convert]
    L3e --> L4c[SGM526 school search]
    L3e --> L4d[SGM527 school authority]
    L3e --> L4e[SST862 contact select]
    L3e --> L4f[GETGST rate lookup]
    L3e --> L4g[SST509 age calc, under-age rule]
    L3e --> L4h[CHKMBL mobile check]
    L3e --> L4i[GETALP alpha convert]
    L3e --> L4j[SST604 student class view]
    L3e --> L4k[SPM938 student O/S view]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S614 | 1 |
| 2 | SST983CL | 1 |
| 3 | SGM580, MBRGET, ADDMBR, ADDLFMBR, SST983, SST895, ZAPMBR | 7 |
| 4 | DAT508, DAT507, SGM526, SGM527, SST862, GETGST, SST509, CHKMBL, GETALP, SST604, SPM938 | 11 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S614] --> CLP[SST983CL controller]
    CLP --> A1[SGM580 auth]
    CLP --> A2[MBRGET]
    CLP --> A3[ADDMBR]
    CLP --> A4[ADDLFMBR]
    CLP --> P[SST983 main program]
    CLP --> A5[SST895 SMS sender]
    CLP --> A6[ZAPMBR]
    P --> B1[DAT508 system date]
    P --> B2[DAT507 date convert]
    P --> B3[SGM526 school search]
    P --> B4[SGM527 school authority]
    P --> B5[SST862 contact select]
    P --> B6[GETGST rate lookup]
    P --> B7[SST509 age calc, under-age rule]
    P --> B8[CHKMBL mobile check]
    P --> B9[GETALP alpha convert]
    P --> B10[SST604 student class view]
    P --> B11[SPM938 student O/S view]
    P --> F1[SST983FM display file]
    P --> F2[work files WRKPAY, WRKLBL, WRKFIL]
```

## 21. Logical Architecture

- **Presentation:** 5250 display screens (SCRN1 entry; SCRN2/3 overlay list with a
  9-row subfile; SCRN4 control screen).
- **Business logic:** single OPM RPG program (SST983) implementing the statement gate,
  template/amount loading, validation, list build, O/S testing, phone-number
  resolution, message assembly and batch preparation.
- **Control/orchestration:** OPM CL controller (SST983CL) owning authorisation,
  session work-file lifecycle, and the hand-off to the SMS sender.
- **Data:** read-only master data (school, contacts, templates, statement control,
  activity, statement rows, invoices, class records, students, households) plus three
  session work files as the hand-off payload.
- **External:** SMS delivery performed by SST895 (not staged; logging asserted by the
  screen notice).

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- 978-line fixed-format OPM RPG with a long single main loop (GOTO/TAG based:
  SCR01/SCR02) plus 10 subroutines; control flow is tag-based rather than
  subroutine-decomposed.
- The O/S test (CHKOS) carries dated edit markers (31122/31124) in the sequence area
  of its active lines; the markers record the 31/12/2024 edit and do not retire any
  branch (all three inclusion branches are active code).
- The message text layout (message part definitions) carries three dated edit
  markers (08044, 03124, 04124). The markers are sequence-area edit dates and do
  not by themselves indicate removed code: some marked lines are active (e.g. lines
  193-194 and 198, which build the current message parts) while the superseded
  layout lines are genuine column-7 '*' comment lines (a line is a comment only
  when column 7 is '*' or '-'; sequence-area markers on active lines are not
  comments).

### 23.2 Notable Patterns

- Controller-managed session work files (MBRGET/ADDMBR/OVRDBF...ZAPMBR) as the
  hand-off payload to the SMS sender -- a shared pattern across the SST SMS family
  (this module uses four work files, adding the student payment flag file).
- Hardcoded SMS template number (35) shared with SST979, with a silent end (no error
  message) when the template is missing; the defined template error texts are unused.
- Monthly statement gate keyed by a hardcoded program name ('SPM649') in the statement
  control file -- the module is coupled to the payment statement generation process.
- GST is applied to the reminded amount using the rate in force on the first day of
  the next month (GST code from system option 7503).
- Indicator-driven screen field enablement: Cmd03 (school contact) only after a school
  is present; Cmd07/Accept and the subfile display only when the list has records;
  selection column locked per row when no valid mobile number was found.
- Selection-column verbs ('S' view class, 'O' view O/S) double as auto-select.

### 23.3 Missing Documentation

- SST895, SST862, SPM938, CHKMBL: not staged -- interfaces documented from call sites
  only.
- SPM649 (the payment statement program referenced by the gate) is not staged; the
  process that creates the SGMPTB record is outside the staged source.
- The business meaning of the SPMPSTL3 row filter fields (payment-by, account,
  statement type ADV/COV/DEP) and of the student class "paid-up month" field is
  "Unable to determine from source code."
- The per-student text build concatenates only the first character of the student name
  (and a one-character tail part) into the message; this is the staged behaviour, but
  whether it is intentional (an initial in the greeting) or a defect is "Unable to
  determine from source code."
- The balance count used for the SMS balance check is incremented per subfile row and
  additionally when a household fallback is found; the exact intended count is "Unable
  to determine from source code." (it is at least the selectable count).

### 23.4 Commented-out / removed code

| Lines | Change marker | What was removed |
|---|---|---|
| 200-242 | 08044 | Ordinal day-suffix (st/nd/rd/th) message build -- retired with the message text change |
| 66-78 | 08044 | Alternate message text 1/2 layouts -- retired |
| 185, 189-190, 333, 563, 874-876, 881 | 03124/04124/08044 | Legacy message part blank/copy lines superseded by the active layout |
| 249, 252 | (unmarked) | Legacy month loop DOW/ENDDO delimiters only; the carry lines 250-251 and 253 (marker 29127) are active code |
| 810 | (unmarked) | Alternate phone copy to the filter field before validation |
| 843-845 | 28112 | Direct *STHHD household chain (replaced by SSTHHYL1 via the household subroutine) |
| 939, 946 | 28112 | Stray commented lines in the household subroutines (the ENDHHY tag at line 940 is active) |
| 32 | 28112 | *STHHD household file F-spec -- commented out; the file is not opened |

Staged line ranges that are ACTIVE code and were previously misread as removed
(column 7 is a space; the sequence-area characters are dated edit markers, not
comment markers): 250-253 month-carry (December rolls to January by adding 88);
257-262 first-day-of-next-month (WQDATE) construction; 699-702 end-year-month
calculation and 704-710 open-end, 712-719 closed-end, 722-726 future-start O/S
branches; 788-801 age calculation and under-age household rule; 940 (ENDHHY tag)
and 941/957 (ENDSR); 193-194 and 198 (08044 message lines).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SST983FM | Display file (staged) | Available |
| TBLSTR | School master | Available (CTLSRC) |
| MKTSTE | School SMS contact | Available (SCSRC family, read-only use) |
| MKTSMT | SMS template master | Available (SCSRC family, read-only use) |
| SGMPTB | Statement generation control | Available (SCSRC family, read-only use) |
| SGMACT | Monthly activity amount | Available (SCSRC family, read-only use) |
| SPMPSTL3 | School payment statement detail | Available (SCSRC family, read-only use) |
| SPMIVHL1 | Student invoice | Available (SCSRC family, read-only use) |
| SSTMTM | Student class master | Available (SCSRC family, read-only use) |
| SSTMSX | Student master | Available (SCSRC family, read-only use) |
| SSTMST | Student detail | Available (SCSRC family, read-only use) |
| SSTHHYL1 | Household phone lookup | Available (SCSRC family, read-only use) |
| *STHHD | Retired household file | Not opened (F-spec commented out, line 32; direct read commented out, lines 843-845) |
| MENUCTL | Menu control | Available (CTLSRC) |
| OPTIONE / OPTIONS | System options | Available (read-only use) |
| WRKPAY / WRKLBL / WRKLBLL1 / WRKFIL | Session work files | Available (work files) |

(Physical file definitions are not staged in this folder; availability marks reflect
the program family and staged staging. File layouts documented only where fields are
referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (CTLSRC) |
| MBRGET | Not found (staged stub only) |
| ADDMBR | Not found (staged stub only) |
| ADDLFMBR | Not found (staged stub only) |
| ZAPMBR | Not found (staged stub only) |
| SST983 | Available (staged) |
| SST895 | Not found |
| DAT508 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| SGM526 | Not found (staged stub only) |
| SGM527 | Available (SCSRC) |
| SST862 | Not found |
| GETGST | Available (MMSRC) |
| SST509 | Available (SCSRC) |
| CHKMBL | Not found |
| GETALP | Available (CTLSRC) |
| SST604 | Available (SCSRC) |
| SPM938 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST983FM | Available (staged) |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 18 external program calls: 9 Available (SGM580, SST983, DAT508, DAT507, SGM527,
  GETGST, SST509, GETALP, SST604), 5 Not found (staged stub only) (MBRGET, ADDMBR,
  ADDLFMBR, ZAPMBR, SGM526) and 4 Not found (SST895, SST862, CHKMBL, SPM938).
- 1 display file staged; 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST983CL.CLP | 60 | 01_SOURCE_FILE/SST983CL_To_Remind_Payment_Statement_Due_Dt/SST983CL.CLP |
| SST983.RPG | 978 | 01_SOURCE_FILE/SST983CL_To_Remind_Payment_Statement_Due_Dt/SST983.RPG |
| SST983FM.DSPF | 160 | 01_SOURCE_FILE/SST983CL_To_Remind_Payment_Statement_Due_Dt/SST983FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SST983CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, 'SST983') | CTLSRC (confirmed available) |
| MBRGET | Free member name | _SUBPROGRAMS (staged stub only) |
| ADDMBR | Add WRKLBL/WRKFIL/WRKPAY members | _SUBPROGRAMS (staged stub only) |
| ADDLFMBR | Add WRKLBLL1 logical member | _SUBPROGRAMS (staged stub only) |
| SST983 | Main program (9 parameters incl. returned status and written-back school/text) | This module folder |
| SST895 | SMS sender (only when status 'OK') | Not found |
| ZAPMBR | Remove the 4 work-file members | _SUBPROGRAMS (staged stub only) |

### D.2 SST983 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date (DDMMYYYY) | CTLSRC (confirmed available) |
| DAT507 | DMY/YMD date conversions | CTLSRC (confirmed available) |
| SGM526 | School number search (Cmd02) | _SUBPROGRAMS (staged stub only) |
| SGM527 | School access authority check (every school entry) | _SUBPROGRAMS (real content) |
| SST862 | School contact selection (Cmd03 / first school) | Not found |
| GETGST | GST rate for next month (code from OPTIONS 7503) | MMSRC (confirmed available) |
| SST509 | Age from birth date (under-age phone rule, BR-012) | _SUBPROGRAMS (real content) |
| CHKMBL | Mobile number validity | Not found |
| GETALP | Amount to alphabetic form | CTLSRC (confirmed available) |
| SST604 | View student class (list selection 'S') | 01_SOURCE_FILE/SST604_Student_Class_Enquiry |
| SPM938 | View student O/S (list selection 'O') | Not found |
