# To Remind O/S Payment
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S613 | Primary Program: SST900 | Controller: SST900CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **To Remind O/S Payment**
module (menu S613). The module lets a school user compose and dispatch a single SMS to a
student, or to the student's parent/guardian, reminding them of the student's outstanding
payment (O/S) balance.

The user enters a student number (typed or searched) and the school code, the system
verifies that the student has an outstanding balance at that school and that the user is
authorised for the school, resolves the recipient mobile number (the student's own
number, or the parent/guardian household number), previews the full message built from a
fixed SMS template, lets the user review the outstanding invoices, and on acceptance
hands the message to the SMS sender program via the controller.

The content is derived strictly from the staged source:

- `SST900CL.CLP` (controller, 49 lines)
- `SST900.RPG` (main program, 854 lines)
- `SST900FM.DSPF` (display file, 4 record formats: SCRN1, SCRN2, SCRN3, SCRN4)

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

**To Remind O/S Payment** is an SMS dispatch module of the Music School Administration
System. When a student has an outstanding balance, the school administration user:

1. Enters the student number (typed or via the student search) and the school code of
   the outstanding invoice.
2. Confirms the school SMS contact (the contact name and phone number that signs the
   outgoing message).
3. Reviews the full message that will be sent: a fixed template with the outstanding
   amount, the student's name context, and the school contact name and number inserted.
4. Reviews the list of the student's outstanding invoices (class, invoice number, dates,
   type, month, amount, status) and the total outstanding.
5. Accepts. The message record and batch record are written to work files and the
   controller hands over to the SMS sender program to send the single message.

A screen notice reminds the user, in pink: "Note: Before sending this message, please
ensure that late admin charge is generated." That is, the reminder SMS is intended to go
out only after any late administration charge has been raised, so the amount quoted is
up to date.

The message wording comes from a **fixed SMS template (template number 17)** stored in
the SMS template file. The template number is hardcoded and not shown for entry on
screen. The system inserts the outstanding amount (formatted dollars and cents), then
the contact introduction, the contact name, and the contact number, and shows the
complete message on screen before the user accepts.

One SMS is sent per run, to one recipient: the student's own mobile number, or -- when
the student is below the household age limit, has no usable mobile number, or the number
fails validation -- the parent's/guardian's household mobile number.

## 2. How to Access This Module

- Menu S613 "To Remind O/S Payment" calls controller program **SST900CL**.
- The controller first runs the standard school-user authorisation check (program
  SGM580, group 'SCH', minimum access level 1, program name 'SST900'). If the user is
  not authorised, the controller ends without running the module.
- The controller then sets up temporary work-file members (one per session) and runs
  program **SST900**, which presents the entry screen, performs all validation, builds
  the outstanding invoice review list, and on final acceptance returns status 'OK' with
  the work files filled.
- Only when SST900 returns 'OK' does the controller call program **SST895** (SMS sender
  -- source not staged; its internal behaviour is "Unable to determine from source
  code."), then removes the temporary work-file members and ends.

## 3. User Stories

Full stories with acceptance criteria are in `SST900-User-Stories.md`.

- US-001 | Be authorised as a school user before the module runs
- US-002 | Get a clean temporary workspace for every session
- US-003 | See the fixed SMS template and the late-charge notice before entering anything
- US-004 | Pick a student by number or by searching
- US-005 | Select the school of the outstanding invoice
- US-006 | Be stopped when the student has no sendable outstanding balance
- US-007 | Choose or auto-fill the school contact that signs the SMS
- US-008 | Have the recipient mobile number resolved (student, else parent/guardian)
- US-009 | See the full message, with the outstanding amount, before accepting
- US-010 | Review the student's outstanding invoices and total
- US-011 | Have the SMS balance checked before sending
- US-012 | Accept and hand the message to the SMS sender
- US-013 | Cancel out without sending anything

## 4. Business Rules

### BR-001: School User Authentication Required
Before any module processing, the controller checks the signed-in user profile against
the school user authority table using the 'SCH' group at minimum access level 1 for
program name 'SST900'. If the check does not return 'OK', the controller exits
immediately and the module never runs. On success the user's internal number, user
level, school number, and special level are passed into the program.
Source: SST900CL.CLP lines 24-28 (RTVUSRPRF; CALL SGM580 'SCH', MINLVL 1, PRGNM
'SST900', 9 parameters).

### BR-002: A Temporary Per-Session Workspace Is Created and Removed
The controller creates a new work-file member for each session (MBRGET), adds members to
the batch list file WRKLBL and the message text file WRKFIL (ADDMBR twice), adds a
logical member WRKLBLL1 over WRKLBL (ADDLFMBR), and overrides all three files to the
member with SHARE(*YES). After processing, all overrides are removed (DLTOVR *ALL) and
the three members are zapped (ZAPMBR three times), so every session starts clean and
leaves no residue.
Source: SST900CL.CLP lines 31-37 (setup) and 44-47 (cleanup).

### BR-003: Leftover Records From A Previous Session Are Cleared
On start-up the program deletes all remaining records in the work-file member before the
first screen is displayed, so a previously interrupted session cannot contaminate the new
run.
Source: SST900.RPG lines 139-151 (SETLL/DELETR loops on WRKLBLL1 and WRKFIL).

### BR-004: SMS Template Number 17 Is Hardcoded and Must Be Active
The module always uses SMS template number 17. The number is set in the program (header
comment: "Hard code message template number 17") and is not an editable screen field.
The template must exist in the SMS template file; if it cannot be found the module stops
with error 01. If the template is found but its status is not 'A' (active), the module
stops with error 07 and no SMS can be sent.
Source: SST900.RPG lines 163-175, 239-253, 404-409; header comment lines 17-18.

### BR-005: A Valid Student Must Be Entered
The student number must not be zero. The student must exist in the student master; if
the number cannot be resolved the module stops with error 02. The student can be typed
directly or picked via the student search (Cmd02). When a student is found, its name is
shown and the "View Outstanding" and "View Student Class" keys become available.
Source: SST900.RPG lines 196-203 (Cmd02 search), 256-271 (zero check, student master
chain), 262-266 (indicator 62 "student found" key enablement).

### BR-006: The School Must Be Valid And Changing It Resets The Contact
The school code must not be zero; if zero, error 09. The school must exist in the school
master; if not found, error 11. When the user changes the school code (to a different
non-zero value), the school name, the contact phone, and the contact name displayed in
the message are cleared, and a new contact must be established (auto-default or
selected).
Source: SST900.RPG lines 273-298 (school validation and contact reset on change).

### BR-007: Cross-School Authorisation Is Re-checked (SGM527)
Two separate cross-school authorisation checks are made with program SGM527 using the
user's internal number:
1. When the school code is validated, the user must be authorised for the entered school
   (failure: error 12 "You are not authorised to access this school").
2. While scanning the student's outstanding invoices, each invoice's school is checked
   and at least one invoice school must be a school the user is authorised for (failure:
   error 04 "You are not authorised to send SMS for the outstanding invoice").
Source: SST900.RPG lines 299-309 (check 1), 324-338 (check 2 inside the invoice scan).

### BR-008: The Student Must Have An Outstanding Balance
The program scans all of the student's outstanding invoice header records. Invoices with
status 'A' (active) have their balance and GST summed to form the outstanding amount
used in the message. If this total is zero, the module stops with error 03 "There is no
outstanding for this student."
Source: SST900.RPG lines 313-323, 351-355.

### BR-009: Invoices Pending For Payment Block The Send
If any of the student's outstanding invoices has status 'W', their balance and GST are
summed into a separate "pending" total, and if that total is non-zero the module stops
with error 15 "There is O/S pending for payment. Not allow to send SMS." No reminder may
be sent while any invoice is in the pending state.
Source: SST900.RPG lines 313, 342-345, 358-362.

### BR-010: The Selected School Must Match An Outstanding Invoice School
If none of the student's outstanding invoices belongs to the school the user entered,
the module stops with error 14 "School entered must be one of the outstanding invoice
school." This ties the reminder to the school that is actually owed money.
Source: SST900.RPG lines 315-316, 325-327, 366-370 (indicator 72 logic).

### BR-011: The User Must Be Authorised For The Invoice School
If none of the student's outstanding invoices belongs to a school the user is authorised
for (per SGM527), the module stops with error 04 even though the student has an
outstanding balance.
Source: SST900.RPG lines 324-338, 373-377 (indicator 71 logic).

### BR-012: The School SMS Contact (Phone And Name) Is Required
The message is signed with a school SMS contact: its phone number and its name. If no
contact phone is present, the school contact selection program is invoked; the contact
phone number must be found (else error 10) and the contact name must be found (else
error 13). The displayed "Name Appeared in SMS" field shows the contact name that will
appear in the message.
Source: SST900.RPG lines 380-400 (contact fetch and checks), 206-215 (Cmd03 selection),
735-754 (GETPHN auto-default).

### BR-013: The Recipient Mobile Number Is Resolved In A Fixed Order
The recipient of the SMS is resolved in this order (subroutine STHPN):
1. The student's own mobile number. It is usable only if it starts with '+', and if it
   starts with '+65' the prefix is stripped; the result must pass the mobile validity
   check (CHKMBL). If it passes, the contact label is "Student's Mobile" and that number
   is the recipient.
2. The parent/guardian household mobile numbers (household phone file SSTHHYL1, walked
   in sequence). Each number must start with '+', the '+65' prefix is stripped if
   present, and the result must pass CHKMBL. The first number that qualifies is used,
   labelled by relationship: "Father's Mobile", "Mother's Mobile", or "Guardian's
   Mobile".
An additional routing rule from the 06/12/2024 change: when the student's age (computed
from the birth date via SST509 against the system date) is below the household age limit
(system option 8220; zero when that option record is absent), the household path is used
directly -- the message goes to the parent or guardian rather than the student. Because
the age limit is zero unless the option record exists, this routes only students under
the configured limit.
If no valid number is found at all, the module stops with error 06 "Student mobile
number not found."
Source: SST900.RPG lines 118-120 (age limit option), 573-633 (STHPN), 779-832 (GETHHY/
GETTYP household walk and labels), 833-838 (label key: 01 Student's, 02 Father's,
03 Mother's, 04 Guardian's Mobile).

### BR-014: The Message Is Built From Template 17 Plus The Amount Plus The Contact
The final SMS text is assembled as two parts:
- Part 1: the opening segment of template 17 (characters 1-5), then the first character
  of the student's name, then the middle segment of the template (characters 50-153),
  then the outstanding amount formatted as dollars.cents (placed in the amount slot,
  characters 154-160), then the closing segment of the template (characters 161-248).
- Part 2: the contact introduction segment (template 17, characters 1-77 of the
  long-form template view), then the contact name (template positions 79-86, overwritten
  with the contact name from the screen), then the contact phone number (template
  positions 88-95, overwritten with the contact number from the screen).
The combined text (part 1 followed by part 2) is shown in full in the message preview
before the user accepts. The student-name insertion in part 1 is active code in the
current source (the first character of the name is concatenated after the opening
segment); only the older MSGTX1/MSGTX2/MSGNM-based assembly (lines 411-416) and the
older full-message assembly block (lines 481-490) are commented out. The template
segments themselves carry the wording (including, per the 02/12/2013 header change,
the "YAMAHA" prefix now held in the template since the sender name changed to the
sender number).
Source: SST900.RPG lines 456-479 (assembly), 54-63 and 72-84 (template segment
definitions; old boundaries on lines 61-63 and 78-84 are commented out), header
comment lines 10-11.

### BR-015: The Outstanding Amount Is Formatted With Zero Fills
The outstanding total (sum of status-'A' invoice balances plus GST) is split into
dollars and cents. Each part is converted to text with left justification; a blank
result is filled with zero ('0' for dollars, '00' for cents), and cents below 10 get a
leading '0'. The amount appears in the message as, for example, "1,234.56" (dollar
formatting per the numeric-to-alpha helper).
Source: SST900.RPG lines 418-453.

### BR-016: The Review List Shows The Student's Outstanding Invoices And Details
On moving to the review screen, the program builds a subfile of the student's
outstanding invoices (status 'A' or 'W'), keyed by student number and student type '1'.
For each invoice it shows: school, class number (converted via the class master to the
course unit number, whose name is looked up in the course unit file), issue date and
invoice number (dates converted to DD/MM/YYYY), invoice type, and the payment due date.
Detail rows with a balance greater than zero show the item status, the item type (with
its description from the fee type table when the type is not 'C'), the billing month,
and the line amount (unit balance plus GST, multiplied by quantity). The sum of the
line amounts is shown as "Total Outstanding".
Source: SST900.RPG lines 638-731 (LDSFLE); SST900FM.DSPF SCRN3/SCRN4.

### BR-017: The Review List Must Not Be Empty Before Accepting
If the subfile received no rows, the user cannot accept: the module returns to the entry
screen with error 05 "There is no record in the browse list. Please check."
Source: SST900.RPG lines 535-539.

### BR-018: The SMS Balance Must Be Greater Than Zero
The SMS balance count is loaded at start-up from the menu control value, but only when
system option record 0183 exists; if it does not exist the balance is set to zero. When
the balance is zero the module stops with error 08 ("SMS bal qty is not sufficient") and
the message cannot be sent. (The check is a zero check for a single message, not a
count comparison.)
Source: SST900.RPG lines 110-116 (balance load), 504-509 (zero check).

### BR-019: On Acceptance One Batch Record And One Message Text Record Are Written
On final acceptance (Cmd07 on the review screen) the program writes exactly one batch
record to the work file WRKLBL -- time, student number, student name, the recipient
mobile number used, and the school number -- and one message text record to WRKFIL --
keyed by student number, carrying message part 1 and message part 2 -- and returns
status 'OK' to the controller. One SMS per run, one recipient.
Source: SST900.RPG lines 544-565.

### BR-020: The Controller Hands The Message To The SMS Sender Only On 'OK'
Only when the program returns 'OK' does the controller call the SMS sender program
SST895 with the message header (source '2 ' by class/student number, type 'SCH' from
school, reference 'C' = student, the user's school number) and the two message text
parts. The sender reads the overridden work files; its sending and logging behaviour is
"Unable to determine from source code." (SST895 not staged).
Source: SST900CL.CLP lines 40-42; SST900.RPG lines 106-108 (message header values).

### BR-021: Returning From Entry Cancels Without Sending
Cmd01 (Return) on the entry screen ends the run with status 'NK'; the controller skips
the SMS sender and only performs cleanup. Returning from the review screen goes back to
the entry screen with nothing sent. No partial send is possible.
Source: SST900.RPG lines 190-193, 522-524; SST900CL.CLP lines 40-41.

### BR-022: The Late Administration Charge Must Exist Before Sending
A screen notice instructs the user to ensure that the late administration charge has
been generated before sending the reminder, so that the quoted outstanding amount
includes any late charge. The system does not verify this automatically; it is a
documented user obligation.
Source: SST900FM.DSPF SCRN1 lines 41-47 (pink note); no program check found.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Mermaid source below; rendered image to be created separately as
> `diagrams/fig1_process_flow.jpg`.

```mermaid
flowchart TD
    A[Menu S613 To Remind O/S Payment] --> B[Controller SST900CL]
    B --> C[SGM580 school user auth, level 1, program SST900]
    C --> D{Auth OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[Create and override per-session work file members]
    E --> F[Run SST900, clear old work file records]
    F --> G[Load balance, age limit, system date, fixed template 17]
    G --> H[Screen 1: enter student number and school, view outstanding amount]
    H --> I{Cmd 01 Return}
    I -- yes --> K[End with status NK, nothing sent]
    I -- no --> J{Template 17 exists and active}
    J -- no --> H
    J -- yes --> L{Student valid, school valid and authorised}
    L -- no --> H
    L -- yes --> M{Student has active outstanding and none pending}
    M -- no --> H
    M -- no2 --> M2{School matches an invoice school and user authorised for it}
    M2 -- no --> H
    M -- yes --> M2
    M2 -- yes --> N{School contact phone and name present}
    N -- no --> H
    N -- yes --> O[Build message: template 17 plus amount plus contact, show preview]
    O --> P[Resolve recipient mobile: student own, else parent or guardian household]
    P --> Q{Recipient mobile found and SMS balance not zero}
    Q -- no --> H
    Q -- yes --> R[Screen 2: review outstanding invoices, total and message]
    R --> S{Cmd 01 Return}
    S -- yes --> H
    S -- no --> T{List not empty}
    T -- no --> R
    T -- yes --> U[Cmd 07 Accept: write one batch record and one message text record]
    U --> V[Return status OK to controller]
    V --> W[Controller calls SST895 to send the SMS]
    W --> Y[Remove overrides, zap work file members, end]
```

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Template 17 must exist in the SMS template file | 01 |
| V02 | Template 17 must be active (status 'A') | 07 |
| V03 | Student number must not be zero | 02 |
| V04 | Student must exist in the student master | 02 |
| V05 | School code must not be zero | 09 |
| V06 | School must exist in the school master | 11 |
| V07 | User must be authorised for the entered school (SGM527) | 12 |
| V08 | Student must have at least one status-'A' outstanding invoice (total not zero) | 03 |
| V09 | No outstanding invoice may be in status 'W' (pending for payment) | 15 |
| V10 | Entered school must be one of the student's outstanding invoice schools | 14 |
| V11 | At least one invoice school must be a school the user is authorised for (SGM527) | 04 |
| V12 | School SMS contact phone number must be present | 10 |
| V13 | School SMS contact name must be present | 13 |
| V14 | A valid recipient mobile number must be resolvable (student or household, +65 rule, CHKMBL) | 06 |
| V15 | SMS balance must not be zero | 08 |
| V16 | The review list must contain at least one row before accept | 05 |

## 7. Data Entities

Business entities used by the module (physical names in the ERD document):

- Student master and student detail (name; birth date, own mobile, household link)
- Household phone (parent/guardian numbers with relationship)
- Outstanding invoice header and detail (status, balances, GST, class, dates)
- Class master and course unit (for the review list)
- Fee type table (item type descriptions)
- School master (school name)
- School contact (SMS contact number and name)
- SMS template (template 17 wording)
- Menu control and system options (SMS balance; household age limit)
- Session work files: batch list and message text (hand-off payload)

Full definitions, keys and relationships: `SST900-ERD.md`.

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose |
|---|---|---|
| SGM580 | SST900CL | School user authority gate ('SCH', level 1, 'SST900') |
| MBRGET | SST900CL | Free work-file member name |
| ADDMBR (x2) | SST900CL | Add members to WRKLBL, WRKFIL |
| ADDLFMBR | SST900CL | Add logical member WRKLBLL1 |
| SST900 | SST900CL | Main program (9 parameters, status returned) |
| SST895 | SST900CL | SMS sender (only when status 'OK') |
| ZAPMBR (x3) | SST900CL | Zap work-file members |
| DATE10 | SST900 | System date (DDMMYYYY) |
| DAT507 | SST900 | Date format conversion (YMD to DMY and DMY to YMD) |
| SST501 | SST900 | Student number search (Cmd02) |
| SST862 | SST900 | School contact selection (Cmd03) |
| SPM938 | SST900 | View student outstanding (Cmd04) |
| SST604 | SST900 | View student class (Cmd05) |
| SGM527 | SST900 | Cross-school user authority check (two call sites) |
| GETALP | SST900 | Numeric to alphabetic conversion (amount formatting) |
| SST509 | SST900 | Age from birth date and system date |
| CHKMBL | SST900 | Mobile number validity check |

### Database Files Used

| File | Use |
|---|---|
| SST896FM replaced by SST900FM | Display file (entry, review, subfile, exit control) |
| MENUCTL | Menu control record; SMS balance source value |
| OPTIONE | System option 0183 (balance switch) |
| OPTIONS | System option 8220 (household age limit) |
| TBLSTR | School master (name) |
| SSTMST | Student detail (birth date, own mobile, household number) |
| SSTMSX | Student master (name, existence) |
| SSTHHYL1 | Household phone (fallback recipient numbers) |
| *STHHD | Household file opened but not read in active code (superseded by SSTHHYL1) |
| SPMIVHL2 | Outstanding invoice header |
| SPMIVD | Outstanding invoice detail |
| SGMCLM | Class master (class number to course unit) |
| SGMCCU | Course unit (name on review list) |
| TBLFLD | Fee type table (item type descriptions) |
| MKTSMT | SMS template (template 17) |
| MKTSTE | School SMS contact |
| WRKLBL / WRKLBLL1 / WRKFIL | Session work files (batch and message hand-off) |

## 9. Security and Authorization

- Entry gate: the controller's SGM580 call ('SCH' group, minimum level 1, program name
  'SST900' -- the same program name the controller uses; no mismatch). A failed check
  ends the run at once (ENDALL).
- Cross-school access: SGM527 is called with the user's internal number and a school
  number at two points (the entered school, and each outstanding invoice school). Both
  must pass in the ways described in BR-007/BR-011.
- The sender identity in the message is the school SMS contact chosen on screen; no
  user identity is embedded in the message.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 10. Error Messages

(From the program's ERR message table, SST900.RPG lines 839-854.)

| # | Message |
|---|---|
| 01 | Template# 17 does not exist or not valid.Please check. |
| 02 | Please enter a valid student #. |
| 03 | There is no outstanding for this student. |
| 04 | You are not authorised to send SMS for the outstanding invoice. |
| 05 | There is no record in the browse list. Please check. |
| 06 | Student mobile number not found. |
| 07 | Template Message is not active, not allow to send. |
| 08 | SMS bal qty is not sufficient for this class to send message. |
| 09 | Please enter a valid school code. |
| 10 | Contact phone number not found.Pls check school SMS contact file. |
| 11 | Please enter a valid school code. |
| 12 | You are not authorised to access this school. |
| 13 | Contact school name not found.Pls check school SMS contact file. |
| 14 | School entered must be one of the outstanding invoice school. |
| 15 | There is O/S pending for payment. Not allow to send SMS. |

Note: errors 09 and 11 carry the same text (zero school code vs school not found).

## 11. Known Gaps and Business Risks

- The SMS sender (SST895) is not staged: delivery mechanics, per-message logging, and
  failure behaviour are "Unable to determine from source code." The screen notice in the
  SST896 sibling and the family pattern imply logging, but for this module it is not
  asserted in the staged source.
- The "late admin charge is generated" precondition (BR-022) is a manual user
  obligation; nothing in the staged program verifies that a late charge exists before
  sending.
- The SMS balance check (BR-018) only tests zero vs non-zero; a balance value of 1 does
  not limit more than one send, and there is no per-run decrement visible in the staged
  source.
- The household age limit (BR-013) is only active when the system option 8220 record
  exists with a value; with no record, the limit is zero and the rule never routes a
  student to the household on age alone.
- The household file *STHHD is still opened by the file specification but is never read
  in active code (its one reference is commented out and replaced by the household
  phone lookup SSTHHYL1 on 28/11/2022). It is dead weight in the open list.
- The review list shows status-'W' (pending) invoices, although sending is blocked while
  any 'W' invoice exists; the list is therefore a display-only view in that state.
- Error 08's text refers to "this class", a copy from a class-based sibling module; for
  this per-student module the wording is misleading but the logic is per-student.
- The student type description field on the review screen has no visible assignment in
  the staged code (student type is fixed to '1' in the list build); its display value
  is "Unable to determine from source code."

## 12. Considerations for Modernisation

- Replace the hardcoded template number (17) with a configurable, auditable template
  reference per message purpose.
- Enforce the late-charge precondition in the program (check for an open late admin
  charge) instead of relying on a screen note.
- Add a real SMS balance decrement and per-sender quota, and fix the "this class"
  wording in the balance error message.
- Remove the dead *STHHD file specification and the large commented-out legacy message
  assembly blocks.
- Move the age-limit routing to explicit student/household contact preferences with a
  configurable limit, rather than a hidden system option record.
- Standardise the +65 handling and mobile validation (CHKMBL) into one shared service
  with clear error messages for non-Singapore numbers.
