# SST900 -- To Remind O/S Payment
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.1) |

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

**To Remind O/S Payment** (menu S613) allows a school administration user to send a
single SMS to a student, or to the student's parent/guardian, reminding them of the
student's outstanding (O/S) payment balance. The user enters the student number (typed
or searched) and the school code of the outstanding invoice; the system verifies that
the student exists, that the school is valid and user-authorised, that the student has
an active outstanding balance at that school, that no invoice is pending for payment,
and that a valid recipient mobile number can be resolved (the student's own number, or
the parent's/guardian's household number, with age-limit routing). The message is built
from fixed SMS template number 17 plus the formatted outstanding amount plus the school
SMS contact name and number, and shown in full before acceptance. The user reviews the
student's outstanding invoices and total, then accepts; the accepted message and batch
record are written to temporary work files and handed to the SMS sender program by the
controller.

The screen carries a notice that the late administration charge must be generated
before the message is sent. One SMS per run, one recipient.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST900CL.CLP | 49 | Controller: auth, work-file setup, call chain, cleanup |
| SST900.RPG | 854 | Main program: entry screen, validation, phone resolution, invoice review list, batch build |
| SST900FM.DSPF | 208 | Display file: SCRN1 (entry), SCRN2 (list control), SCRN3 (subfile), SCRN4 (exit control) |

### 1.2 Scope

In scope: the controller call chain, entry and review screens, all validations,
outstanding invoice checks, recipient phone resolution rules, message assembly, work-
file batch build, and the hand-off to the SMS sender.
Out of scope / not traceable: the internal behaviour of SST895 (SMS sender) and of the
un-staged support programs (SST862, SST501, CHKMBL, MBRGET, ADDMBR, ADDLFMBR, ZAPMBR)
-- "Unable to determine from source code."

## 2. Program Overview

### 2.1 SST900CL (CLP, controller)

1. Retrieves the signed-in user profile (RTVUSRPRF).
2. Calls SGM580 with group 'SCH', the user profile, minimum level 1 (MINLVL variable
   initialised to 1), and program name 'SST900'. SGM580 returns the internal user
   number, user level, cancel code, school number, and special level. On a non-'OK'
   cancel code the program jumps to ENDALL and ends.
3. Creates a session work-file member (MBRGET), adds members to WRKLBL and WRKFIL
   (ADDMBR twice), adds a logical member WRKLBLL1 over WRKLBL (ADDLFMBR), and
   overrides all three files to the member with SHARE(*YES).
4. Calls SST900 with nine parameters: internal user number, school number, message
   source, message type, reference type, school (returned), message text 1 (256,
   returned), message text 2 (203, returned), and a two-character cancel code
   (returned).
5. If SST900 returns 'OK', calls SST895 with the message header fields (source '2 ',
   type 'SCH', the user's school number, reference 'C', and the two message text
   parts) so the accepted message in the overridden work files is sent.
6. Removes all file overrides (DLTOVR *ALL) and zaps the three work-file members
   (ZAPMBR three times), then ends.

### 2.2 SST900 (RPG, main program)

A fixed-format OPM display program. It:

- initialises message header fields ('2 ' source by class/student number, 'SCH' type
  from school, 'C' reference = student);
- loads control values at start-up: the menu control record, the SMS balance (system
  option 0183 value, else zero), the household age limit (system option 8220 value,
  else zero), the system date (DATE10 then DAT507 DMY to YMD), and the student's
  default school from the school master by internal user number;
- deletes any leftover records in the session work files;
- runs the entry screen loop (SCRN1) with all input validation (sections 3.1, 6, 10);
- resolves the recipient mobile number (subroutine STHPN, section 3.2);
- builds the message preview (template 17 segments + amount + contact);
- on key press builds the outstanding invoice review subfile (subroutine LDSFLE,
  section 3.3) and offers the review screen (SCRN2/SCRN3/SCRN4);
- on final Accept (Cmd07) writes one batch record and one message text record and
  returns 'OK'.

Subroutines: STHPN (recipient phone: student then household), GETHHY (household phone
walk via SSTHHYL1), GETTYP (household relationship label), GETPHN (default single
school 'S' contact), LDSFLE (outstanding invoice subfile build), INTHDR (initialise
entry fields), INTDTL (initialise detail row).

### 2.3 SST900FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Entry: student #, outstanding amount, school + name, school contact # + name appeared in SMS, message preview, error line, late-charge notice. Keys: Cmd01 Return, Cmd02 Search Student #, Cmd03 School Contact #, Cmd04 View Outstanding (after student found), Cmd05 View Student Class (after student found), Cmd07 Accept |
| SCRN3 | Subfile (SFLSIZ 6 / SFLPAG 5): school, class #, unit name, issue date, invoice #, payment due date, item type, invoice type, billing month, amount, status |
| SCRN2 | Subfile control (overlay): student # + name, student type, mobile # + phone-from label, school + name, message preview, error line. Keys: Cmd01 Return, Cmd05 Student Master, Cmd07 Accept (when list present), Roll keys |
| SCRN4 | Exit control screen shown behind the list screen (Return / Accept / Student Master hints, Total Outstanding) |

## 3. Functional Specification

### 3.1 Entry Screen (SCRN1)

The screen shows the system date/time, a pink notice ("Before sending this message,
please ensure that late admin charge is generated"), the statement "The following
message will be sent to student/parent/guardian", the full message preview, and input
fields: student number, outstanding amount (display), school code + school name,
school contact number, and the name that appears in the SMS.

Sequence per screen entry:

1. Cmd01 (Return): end with status 'NK'; nothing is sent.
2. Cmd02 (Search Student #): opens the student search (SST501); the returned number
   fills the student field.
3. Cmd03 (School Contact #): opens the school contact selection (SST862); the returned
   phone and name fill the contact fields.
4. Cmd04 (View Student O/S, enabled once a student is found): opens the student
   outstanding view (SPM938) and returns to the entry screen.
5. Cmd05 (View Student Class, enabled once a student is found): opens the student class
   view (SST604) and returns to the entry screen.
6. Template check: template 17 must exist (else error 01) and be active (else error
   07).
7. Student validation: non-zero (else error 02) and must exist in the student master
   (else error 02); the name is shown and the view keys become enabled.
8. School validation: non-zero (else error 09), must exist (else error 11). A changed
   school clears the school name, contact phone and contact name. The user must be
   authorised for the school (SGM527, else error 12). When the school has a single
   'S' contact it is auto-filled (GETPHN).
9. Outstanding checks (section 6, D8-D11): the student must have a status-'A'
   outstanding total (else error 03); no status-'W' (pending) total (else error 15);
   the entered school must be one of the invoice schools (else error 14); at least one
   invoice school must be user-authorised (else error 04).
10. Contact check: if no contact phone is present the contact selection is invoked
    automatically; phone (else error 10) and name (else error 13) must be present.
11. Message assembly: template 17 segments + student name (first character) + formatted
    outstanding amount + contact introduction + contact name + contact number; preview
    displayed (section 3.4).
12. Recipient phone resolution (section 3.2): no valid number gives error 06.
13. SMS balance check: balance must not be zero (else error 08).
14. Cmd07 (Accept) -- or any command key with the preview satisfied: build the review
    subfile (section 3.3) and open the review screen. A bare re-entry (no key) simply
    redispays the entry screen with the preview.

### 3.2 Recipient Phone Resolution (subroutine STHPN)

For the validated student the program resolves the single recipient of the SMS:

- The student detail record must exist (student master chain in 3.1 already proved the
  student; here the detail record is chained by student number -- if missing, no phone
  is found).
- Age is computed from the birth date against the system date (SST509) when a birth
  date is present (else zero).
- If the age is below the household age limit (system option 8220 value; zero when the
  record is absent), the household path is taken directly -- the message goes to the
  parent or guardian.
- Otherwise, the student's own mobile number is used when it is present, starts with
  '+', and (after stripping the '+65' prefix when present) passes the mobile validity
  check (CHKMBL). The recipient label is then "Student's Mobile".
- Otherwise (blank, non-+ number, invalid number, or under-age), the household phones
  (SSTHHYL1) are walked in sequence for the student's household: each number must start
  with '+', the '+65' prefix is stripped when present, and the result must pass
  CHKMBL. The first qualifying number is used, labelled by relationship: "Father's
  Mobile", "Mother's Mobile", or "Guardian's Mobile".
- If no number qualifies, the run fails with error 06 ("Student mobile number not
  found.").

### 3.3 Review / List Screen (SCRN2 + SCRN3)

Shows the student header (student # and name, student type, the resolved mobile number
in red, the phone-from label), the school and name, and the full message preview, with
a subfile of the student's outstanding invoices:

- The subfile is built (LDSFLE) from the outstanding invoice header file keyed by
  student number and student type '1'; invoices with status 'A' or 'W' are listed.
- Per invoice: the class number is resolved to the course unit number (class master)
  and then to the unit name (course unit file); the issue date and payment due date
  are converted to DD/MM/YYYY; the invoice number, invoice type and school are shown.
- Detail lines with a balance greater than zero are listed: item status, item type
  (described from the fee type table when the type is not 'C'), billing month, and
  line amount = (unit balance + GST) x quantity; the sum is displayed as "Total
  Outstanding".

- Cmd01 (Return): back to the entry screen (nothing sent).
- Cmd05 (Student Master): opens the student master view (SST646) and returns to the
  list.
- The subfile must contain rows (else error 05).
- Cmd07 (Accept): writes the batch and message records and returns 'OK' (section 3.4).

### 3.4 Controller Hand-Off

On Accept the program writes one record to WRKLBL (time, student #, student name,
recipient mobile, school #) and one record to WRKFIL (student # key, message part 1,
message part 2), sets the status to 'OK', and returns. The controller, on 'OK', calls
SST895 (SMS sender) with the message header ('2 ' source, 'SCH' type, the user's
school, 'C' reference) and the two message text parts; the sender reads the overridden
work files -- sending/logging detail is "Unable to determine from source code."
(SST895 not staged). The controller then removes overrides and zaps the work file
members.

## 4. Logical Application Structure

```
Menu S613
  +-- SST900CL (controller)
      +-- SGM580 ............ school user authority gate
      +-- MBRGET/ADDMBR/ADDLFMBR .... session work-file member setup
      +-- SST900 ............ main program
      |     +-- DATE10, DAT507 ...... system date handling
      |     +-- SST501 .............. student number search (Cmd02)
      |     +-- SST862 .............. school contact selection (Cmd03)
      |     +-- SPM938 ................ student outstanding view (Cmd04)
      |     +-- SST604 ................ student class view (Cmd05)
      |     +-- SGM527 ................ cross-school user authority check (x2)
      |     +-- SST509 ................ age calculation
      |     +-- CHKMBL ................ mobile number validity check
      |     +-- GETALP ................ numeric to alpha (amount formatting)
      |     +-- SST646 ................ student master view (list Cmd05)
      +-- SST895 ............ SMS sender (only when status OK)
      +-- ZAPMBR x3 ......... work-file member cleanup
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school authority check
(SGM580, 'SCH' group, level 1, program 'SST900'). Only an authorised user gets a
session work-file member and the entry screen. The user enters a student number (typed
or via the student search) and the school code. The system checks that fixed template
17 exists and is active, that the student exists, that the school exists and is
user-authorised (SGM527), that the student has a status-'A' outstanding balance, that
no invoice is pending for payment (status 'W'), that the entered school is one of the
invoice schools, and that at least one invoice school is user-authorised. The school
SMS contact is auto-filled when unique or selected via the contact selection, and must
carry both a phone and a name. The recipient mobile is then resolved: the student's
own valid number, or -- when under the household age limit, or when no valid own
number exists -- the first valid parent/guardian household number. The message is
assembled (template 17 segments + student name first character + formatted amount +
contact introduction + contact name + contact number) and previewed. The SMS balance
must be non-zero. On Accept the
outstanding invoice list is built and shown on the review screen; the list must be
non-empty. Final acceptance writes one batch record and one message text record and
returns 'OK'; the controller then calls the SMS sender and cleans up. Returning from
the entry screen at any point ends the run with 'NK' and sends nothing.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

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
    M -- yes --> M2{School matches an invoice school and user authorised for it}
    M2 -- no --> H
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

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Auth check returns 'OK' | SGM580 cancel code | controller ends (ENDALL) |
| D2 | Template 17 exists | MKTSMT chain | error 01, re-enter |
| D3 | Template 17 status 'A' | MKTSMT status field | error 07, re-enter |
| D4 | Student # non-zero | user/search input | error 02, re-enter |
| D5 | Student exists | SSTMSX chain | error 02, re-enter |
| D6 | School # non-zero | user input | error 09, re-enter |
| D7 | School exists | TBLSTR chain | error 11, re-enter |
| D8 | User authorised for entered school | SGM527 | error 12, re-enter |
| D9 | Status-'A' outstanding total not zero | SPMIVHL2 scan | error 03, re-enter |
| D10 | No status-'W' (pending) outstanding | SPMIVHL2 scan | error 15, re-enter |
| D11 | Entered school is an invoice school | SPMIVHL2 scan (indicator 72) | error 14, re-enter |
| D12 | At least one invoice school user-authorised | SPMIVHL2 scan + SGM527 (indicator 71) | error 04, re-enter |
| D13 | Contact phone present | SST862 / GETPHN result | error 10, re-enter |
| D14 | Contact name present | SST862 / GETPHN result | error 13, re-enter |
| D15 | Age below household age limit | SST509 age vs OPTIONS 8220 | student-own path taken |
| D16 | Student own mobile usable (+, +65 strip, CHKMBL) | SSTMST + CHKMBL | household path taken |
| D17 | Household phone usable (+, +65 strip, CHKMBL) | SSTHHYL1 + CHKMBL | next household row, else error 06 |
| D18 | SMS balance not zero | OPTIONE 0183 value | error 08, re-enter |
| D19 | Review subfile has rows | LDSFLE count | error 05, re-enter |
| D20 | Final Accept (Cmd07 on list screen) | command key | re-enter |
| D21 | Status 'OK' returned to controller | CANCOD | controller skips SST895 |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 not 'OK' | Ended (no module run) |
| Authorising | SGM580 'OK' | Entry screen (work files prepared, old records cleared) |
| Entry screen | Cmd01 Return | Ended with 'NK' (nothing sent) |
| Entry screen | any validation failure | Entry screen (error shown) |
| Entry screen | all validations pass + command key | Review/list screen |
| Review/list screen | Cmd01 Return | Entry screen |
| Review/list screen | list empty | Review/list screen (error 05) |
| Review/list screen | Cmd07 Accept | Batch prepared ('OK') |
| Batch prepared | controller calls SST895 | Sent (behaviour: Unable to determine from source code.) |
| Sent / Ended | controller cleanup | Ended (overrides removed, members zapped) |

## 8. Business Rules

(Embedded in full from `SST900-Business-Rules-Wiki.md`.)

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

## 9. User Stories

(Embedded in full from `SST900-User-Stories.md`.)

### US-001 | Be authorised as a school user before the module runs
As a school user, I am checked against the school user authority table (group 'SCH',
minimum access level 1, program 'SST900') before anything else, so that only authorised
school staff can send payment reminders.
Acceptance criteria:
- Given I am not authorised, when I select the menu, then the module ends without
  showing any screen (BR-001).
- Given I am authorised, when the check passes, then my internal number, level, school
  and special level are available to the program.

### US-002 | Get a clean temporary workspace for every session
As a user, each run gets its own temporary batch and message workspace that is cleared
at start and removed at the end, so an interrupted previous run can never mix its
message into my run.
Acceptance criteria:
- Given a previous run was interrupted, when I start, then any leftover records in the
  workspace are deleted before the first screen (BR-003).
- When my run ends for any reason, then the workspace members are removed (BR-002).

### US-003 | See the fixed SMS template and the late-charge notice before entering anything
As a user, when the screen opens I see the wording of the fixed template (number 17)
that will be used, and a notice reminding me to ensure the late administration charge
is generated before sending, so the amount I quote is up to date.
Acceptance criteria:
- Given template 17 is missing, when I use the screen, then I am told "Template# 17
  does not exist or not valid.Please check." (BR-004).
- Given template 17 is not active, when I use the screen, then I am told "Template
  Message is not active, not allow to send." (BR-004).
- The notice "Before sending this message, please ensure that late admin charge is
  generated" is visible (BR-022).

### US-004 | Pick a student by number or by searching
As a user, I can type a student number or press Cmd02 to open the student search and
pick one, and once the student is found I see the student name and the "View
Outstanding" (Cmd04) and "View Student Class" (Cmd05) keys become available.
Acceptance criteria:
- Given a zero student number, when I proceed, then I am told "Please enter a valid
  student #." (BR-005).
- Given a number that does not resolve to a student, when I proceed, then the same
  error is shown (BR-005).
- Given a found student, then Cmd04 opens the student outstanding view and Cmd05 opens
  the student class view, each returning to the entry screen.

### US-005 | Select the school of the outstanding invoice
As a user, I enter (or keep) the school code of the invoice I want to remind, and if I
change the school the previously shown contact phone and name are cleared so I do not
accidentally sign the message with the wrong school's contact.
Acceptance criteria:
- Given a zero school code, when I proceed, then I am told "Please enter a valid school
  code." (BR-006).
- Given a school that does not exist, when I proceed, then the school error is shown
  (BR-006).
- Given I change the school to a different one, then the school name, contact phone and
  contact name are cleared and re-established (BR-006).
- Given I am not authorised for the entered school, when I proceed, then I am told
  "You are not authorised to access this school." (BR-007).

### US-006 | Be stopped when the student has no sendable outstanding balance
As a user, the system checks the student's outstanding invoices before I can proceed, so
I never send a reminder that is wrong.
Acceptance criteria:
- Given the student has no active outstanding, when I proceed, then I am told "There is
  no outstanding for this student." (BR-008).
- Given any invoice is pending for payment, when I proceed, then I am told "There is
  O/S pending for payment. Not allow to send SMS." (BR-009).
- Given my entered school is not one of the student's outstanding invoice schools, when
  I proceed, then I am told "School entered must be one of the outstanding invoice
  school." (BR-010).
- Given none of the invoice schools is one I am authorised for, when I proceed, then I
  am told "You are not authorised to send SMS for the outstanding invoice." (BR-011).

### US-007 | Choose or auto-fill the school contact that signs the SMS
As a user, the contact that signs the message is auto-filled when the school has a
single SMS contact, or I choose one via Cmd03 (school contact selection); the contact
name I chose is shown in "Name Appeared in SMS".
Acceptance criteria:
- Given the school has exactly one SMS-type contact, then its phone and name are
  auto-filled (BR-012).
- Given no contact phone is found, when I proceed, then I am told "Contact phone number
  not found.Pls check school SMS contact file." (BR-012).
- Given no contact name is found, when I proceed, then I am told "Contact school name
  not found.Pls check school SMS contact file." (BR-012).

### US-008 | Have the recipient mobile number resolved (student, else parent/guardian)
As a user, the system decides who receives the SMS: the student's own mobile number
when it is valid, otherwise the parent's or guardian's household number; a student below
the configured household age limit goes straight to the parent/guardian. The number I
am about to send to is shown, labelled by whose number it is.
Acceptance criteria:
- Given the student's own number is present, starts with +65, and passes the mobile
  validity check, then it is used and labelled "Student's Mobile" (BR-013).
- Given the student's number is blank, does not start with +, fails validation, or the
  student is below the household age limit, then the household numbers are tried in
  order and the first valid one is used, labelled "Father's Mobile", "Mother's Mobile",
  or "Guardian's Mobile" (BR-013).
- Given no valid number can be found, when I proceed, then I am told "Student mobile
  number not found." (BR-013).

### US-009 | See the full message, with the outstanding amount, before accepting
As a user, the complete SMS text is assembled and shown in full (template 17 segments
plus the outstanding amount formatted as dollars and cents, plus the contact
introduction, contact name and contact number) before I can accept, so I know exactly
what will be sent.
Acceptance criteria:
- Given a student with an outstanding total, then the amount appears in the message
  formatted as dollars.cents with zero fills (BR-014, BR-015).
- The preview shows message part 1 (opening template + student name first character +
  middle template + amount + closing template) followed by message part 2 (contact
  introduction + contact name + contact number) (BR-014).

### US-010 | Review the student's outstanding invoices and total
As a user, before sending I can review the list of the student's outstanding invoices:
school, class (as course unit name), issue date, invoice number, payment due date,
invoice and item type, billing month, and line amount -- with the total outstanding
shown, so I can confirm the reminder relates to the right invoices.
Acceptance criteria:
- Given I move to the review screen, then the subfile lists the student's outstanding
  invoices and their positive-balance detail lines (BR-016).
- Given the list received no rows, when I try to proceed, then I am told "There is no
  record in the browse list. Please check." (BR-017).
- Cmd05 on the review screen opens the student master view and returns to the list.

### US-011 | Have the SMS balance checked before sending
As a user, the system checks that an SMS balance is available before I can review and
send, so I am not left with a failed send.
Acceptance criteria:
- Given the SMS balance value is zero, when I proceed, then I am told "SMS bal qty is
  not sufficient for this class to send message." (BR-018).
- Given the balance is non-zero, then the review screen is offered.

### US-012 | Accept and hand the message to the SMS sender
As a user, when I press Cmd07 Accept on the review screen, one batch record (time,
student, recipient mobile, school) and one message text record are written and the
controller hands them to the SMS sender program; only this path sends anything.
Acceptance criteria:
- Given I accept, then exactly one recipient record and one message text record are
  written and status 'OK' is returned to the controller (BR-019).
- Given status 'OK', then the controller invokes the SMS sender with the message
  header and the two message parts (BR-020); actual delivery behaviour is "Unable to
  determine from source code."

### US-013 | Cancel out without sending anything
As a user, I can return from the entry screen (Cmd01) or go back from the review screen
at any time and be certain nothing was sent.
Acceptance criteria:
- Given I return from the entry screen, then the run ends with status 'NK' and the
  controller skips the SMS sender (BR-021).
- Given I return from the review screen, then I am back on the entry screen with
  nothing sent (BR-021).

## 9A. Embedded ERD (Business View)

(Full content of `SST900-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Master | TBLSTR | School number | School name; school must exist (BR-006) |
| Student Master | SSTMSX | Student number | Student must exist; name shown (BR-005) |
| Student Detail | SSTMST | Student number | Birth date, own mobile, household number (BR-013) |
| Household Phone | SSTHHYL1 | Household number | Parent/guardian fallback recipient numbers |
| Outstanding Invoice | SPMIVHL2 | Student number (+ type) | Student's O/S invoices; status, balance, GST, school (BR-008 to BR-011) |
| Outstanding Invoice Detail | SPMIVD | Invoice number | Line amounts for the review list (BR-016) |
| Class Master | SGMCLM | Class number | Class to course unit for the review list |
| Course Unit | SGMCCU | Course unit code | Course unit name shown on the review list |
| Fee Type Table | TBLFLD | Type code + field | Item type descriptions on the review list |
| SMS Template | MKTSMT | Template number (17 fixed) | Message wording (BR-004, BR-014) |
| School Contact | MKTSTE | School number | Sender contact phone and name (BR-012) |
| Menu Control | MENUCTL | Control key 1 | Control record opened at start-up |
| System Option | OPTIONE / OPTIONS | Option key 0183 / 8220 | SMS balance switch; household age limit |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | Student number | One batch record written on acceptance |
| SMS Batch Text | WRKFIL | Student number | One message text record written on acceptance |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ OUTSTANDING_INVOICE : "invoices at"
    STUDENT_MASTER ||--o{ OUTSTANDING_INVOICE : "owes"
    STUDENT_MASTER ||--o| STUDENT_DETAIL : "profiled in"
    STUDENT_DETAIL ||--o{ HOUSEHOLD_PHONE : "household phones"
    OUTSTANDING_INVOICE ||--o{ OUTSTANDING_INVOICE_DETAIL : "has lines"
    OUTSTANDING_INVOICE_DETAIL }o--o| FEE_TYPE_TABLE : "item type from"
    OUTSTANDING_INVOICE }o--o| CLASS_MASTER : "class of"
    CLASS_MASTER ||--o| COURSE_UNIT : "belongs to"
    SCHOOL_MASTER ||--o{ SCHOOL_CONTACT : "contacted via"
    SMS_TEMPLATE ||--o{ SMS_BATCH_TEXT : "words the message"
    SCHOOL_CONTACT ||--o{ SMS_BATCH_TEXT : "signed by"
    STUDENT_MASTER ||--o| SMS_BATCH_LIST : "receives"
    STUDENT_DETAIL ||--o| SMS_BATCH_LIST : "phone resolved from"
    SMS_BATCH_LIST ||--|| SMS_BATCH_TEXT : "texted with"
    SYSTEM_OPTION ||--o{ SMS_BATCH_LIST : "gates the send"

    SCHOOL_MASTER {
        string SchoolNumber
        string SchoolName
    }
    STUDENT_MASTER {
        string StudentNumber
        string StudentName
    }
    STUDENT_DETAIL {
        string StudentNumber
        date BirthDate
        string StudentMobile
        string HouseholdNumber
    }
    HOUSEHOLD_PHONE {
        string HouseholdNumber
        string HouseholdPhone
        string Relationship
    }
    OUTSTANDING_INVOICE {
        string StudentNumber
        string SchoolNumber
        string InvoiceStatus
        decimal Balance
        decimal GST
        date IssueDate
        date PaymentDueDate
        string InvoiceType
        string ClassNumber
    }
    OUTSTANDING_INVOICE_DETAIL {
        string InvoiceNumber
        string ItemStatus
        string ItemType
        string BillingMonth
        decimal LineBalance
        decimal LineGST
        integer Quantity
    }
    CLASS_MASTER {
        string ClassNumber
        string CourseUnitNumber
    }
    COURSE_UNIT {
        string CourseUnitCode
        string CourseUnitName
    }
    FEE_TYPE_TABLE {
        string TypeCode
        string TypeDescription
    }
    SMS_TEMPLATE {
        string TemplateNumber
        string MessageText
        string Status
    }
    SCHOOL_CONTACT {
        string SchoolNumber
        string ContactType
        string ContactPhone
        string ContactName
    }
    SYSTEM_OPTION {
        string OptionKey
        string OptionValue
    }
    SMS_BATCH_LIST {
        string StudentNumber
        string StudentName
        string RecipientMobile
        string SchoolNumber
        time AcceptTime
    }
    SMS_BATCH_TEXT {
        string StudentNumber
        string MessagePart1
        string MessagePart2
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric 3 | School (key); the entered school must exist here |
| School name | Char 30 | Shown on screen; cleared when the school is changed |

#### 9A.3.2 Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric 8 | Student (key); must resolve for the run to proceed |
| Student name | Char 44 | Shown on screen and stored on the batch record |

#### 9A.3.3 Student Detail (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric 8 | Student (key) |
| Birth date | Date | Age calculation (SST509) for the age-limit routing |
| Student mobile | Char | Student's own mobile; must start with +, +65 stripped, CHKMBL valid |
| Household number | Char | Links to the household phone records |

#### 9A.3.4 Household Phone (SSTHHYL1)

| Field | Type | Business meaning |
|---|---|---|
| Household number | Char | Household (key) |
| Household phone | Char | Must start with +; +65 stripped; CHKMBL valid to be usable |
| Relationship | Char | F = Father, M = Mother, G = Guardian (labels the recipient) |

Note: the retired household file *STHHD is still opened by the file specification but
is not read in active code (superseded by this file on 28/11/2022).

#### 9A.3.5 Outstanding Invoice (SPMIVHL2)

| Field | Type | Business meaning |
|---|---|---|
| Student number (+ student type) | Numeric / Char | Scan key for the student's invoices (type fixed to '1') |
| School number | Numeric 3 | Invoice school; must match the entered school and be user-authorised |
| Invoice status | Char | 'A' = active (summed into the message amount); 'W' = pending for payment (blocks the send); 'W' rows also appear in the review list |
| Balance / GST | Numeric | Summed per status into the outstanding and pending totals |
| Issue date | Date | Shown on the review list (DMY) |
| Payment due date | Date | Shown on the review list (DMY) |
| Invoice type | Char | Shown on the review list |
| Class number | Numeric | Looked up in the class master for the course unit name |

#### 9A.3.6 Outstanding Invoice Detail (SPMIVD)

| Field | Type | Business meaning |
|---|---|---|
| Invoice number | Numeric | Links to the invoice header (key) |
| Item balance / GST | Numeric | Line amount components |
| Quantity | Numeric | Multiplies the line amount (balance + GST) x quantity |
| Item status / type | Char | Shown on the list; type description from the fee type table when the type is not 'C' |
| Billing month | Numeric 6 | Shown on the list |

Only lines with a balance greater than zero are listed; their amounts accumulate into
the displayed total outstanding.

#### 9A.3.7 Class Master (SGMCLM)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Invoice class (key) |
| Course unit number | Numeric | Resolves to the course unit name on the list |

#### 9A.3.8 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| Course unit code | Char | Unit (key) |
| Course unit name | Char 8 | Shown in the "Unit" column of the review list |

#### 9A.3.9 Fee Type Table (TBLFLD)

| Field | Type | Business meaning |
|---|---|---|
| Type code ('SPGTYP' + item type) | Char 6 | Key used to look up the description |
| Type description | Char | Shown in the "Item" column of the review list |

#### 9A.3.10 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| Template number | Numeric | The module hardcodes 17 (key) |
| Message text | Char 252 | Split into fixed segments: opening (chars 1-5), middle (chars 50-153), amount slot (chars 154-160, holds the formatted amount), closing (chars 161-248); long-form view chars 1-77 supply the contact introduction, and chars 79-86 / 88-95 are overwritten with the contact name and phone |
| Status | Char | Must be 'A' (active) to send |

#### 9A.3.11 School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| Contact type | Char | 'S' = school SMS contact |
| Contact phone | Char 20 | Appears in the message; required |
| Contact name | Char 8 | Appears in the message; required; auto-defaulted when the school has one 'S' contact |

#### 9A.3.12 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record chained at start-up (value used by other modules; the SMS balance comes from the system option when present, else zero) |

#### 9A.3.13 System Option (OPTIONE / OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option 0183 (OPTIONE) | Char key | If present, its value is the SMS balance count; if absent the balance is zero and no send is possible |
| Option 8220 (OPTIONS) | Char key | If present, its value is the household age limit; if absent the limit is zero |

#### 9A.3.14 SMS Batch List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Batch record key (one record per run) |
| Student name | Char | Student named on the record |
| Recipient mobile | Char 10 | The mobile number the SMS will be sent to |
| School number | Numeric 3 | The validated school |
| Accept time | Time | Time captured at acceptance |

#### 9A.3.15 SMS Batch Text (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| Student number key | Char | Message record key (one record per run) |
| Message part 1 | Char 256 | Opening template + student name (first character) + middle template + formatted amount + closing template |
| Message part 2 | Char 203 | Contact introduction + contact name + contact number |

### 9A.4 Relationship Descriptions

- **SCHOOL_MASTER -- OUTSTANDING_INVOICE:** a school holds many outstanding invoices;
  the invoice's school must equal the school entered by the user, and the user must be
  authorised for it.
- **STUDENT_MASTER -- OUTSTANDING_INVOICE:** a student can have many outstanding
  invoices; the module scans all of them by student number (and student type '1').
- **STUDENT_DETAIL -- HOUSEHOLD_PHONE:** the student detail carries a household number;
  the household phone file holds the parent/guardian numbers walked in sequence when the
  student's own number cannot be used or the age limit routes the student to the
  household.
- **OUTSTANDING_INVOICE -- OUTSTANDING_INVOICE_DETAIL:** each invoice has detail lines;
  positive-balance lines are listed and summed into the displayed total.
- **OUTSTANDING_INVOICE -- CLASS_MASTER -- COURSE_UNIT:** the invoice's class number
  resolves to a course unit, whose name is shown on the review list.
- **OUTSTANDING_INVOICE_DETAIL -- FEE_TYPE_TABLE:** non-'C' item types are translated to
  a description for the review list.
- **SCHOOL_MASTER -- SCHOOL_CONTACT:** the school's 'S'-type contacts are the candidates
  for the sender name/number in the message.
- **SMS_TEMPLATE -- SMS_BATCH_TEXT:** template 17 supplies the fixed wording of the
  message (both parts).
- **STUDENT_MASTER -- SMS_BATCH_LIST -- SMS_BATCH_TEXT:** on acceptance, one batch
  record and one message text record are written, paired by student number, and handed
  to the SMS sender by the controller.
- **SYSTEM_OPTION -- SMS_BATCH_LIST:** option 0183 gates the send (balance), option
  8220 drives the age-limit recipient routing.

### 9A.5 Key Design Notes

- The module is read-only against all master files; the only writes are the two session
  work files (batch list and batch text) that carry the accepted message to the SMS
  sender.
- One run produces at most one recipient and one message (per-student scope), unlike
  the class-broadcast sibling modules.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The household phone file (SSTHHYL1) replaced the older household file (*STHHD) on
  28/11/2022; *STHHD remains in the open list but is never read.
- The review list is a derived, in-session subfile (display file SCRN3), not a stored
  entity.
- The outstanding invoice entity serves two roles: the status-'A' rows determine the
  amount quoted in the SMS, while the status-'W' rows are a hard block on sending.

## 10. Validation Rules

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

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Payment reminder request | Entry screen | Student # + school code + contact |
| Outstanding invoice set | SPMIVHL2 / SPMIVD | Source of the amount and the review list |
| SMS template (17) | MKTSMT | Fixed wording of the message |
| School contact | MKTSTE | Sender name/number in the message |
| Recipient (student or parent/guardian) | SSTMST / SSTHHYL1 | Mobile number and relationship label |
| Assembled message | in-session | Template 17 segments + amount + contact |
| SMS batch | WRKLBL + WRKFIL | One recipient record and one message text record handed to SST895 |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SST900FM | Display | read/write | SCRN1 entry, SCRN2/SCRN3 list subfile, SCRN4 exit control |
| MENUCTL | Disk | read (chain) | Control record at start-up |
| OPTIONE | Disk | read (chain 0183) | SMS balance value (else zero) |
| OPTIONS | Disk | read (chain 8220) | Household age limit (else zero) |
| TBLSTR | Disk | read (chain) | School name; default school from user |
| SSTMST | Disk | read (chain) | Student birth date, own mobile, household number |
| SSTMSX | Disk | read (chain) | Student name / existence |
| SSTHHYL1 | Disk | read (setll/read) | Household phone numbers (fallback recipients) |
| *STHHD | Disk | (no active reference; retired 28/11/2022) | Former household file |
| SPMIVHL2 | Disk | read (setll/read) | Outstanding invoice header (scan + list) |
| SPMIVD | Disk | read (setll/read) | Outstanding invoice detail lines |
| SGMCLM | Disk | read (chain) | Class number to course unit number |
| SGMCCU | Disk | read (chain) | Course unit name |
| TBLFLD | Disk | read (chain) | Item type descriptions |
| MKTSMT | Disk | read (chain 17) | SMS template text and status |
| MKTSTE | Disk | read (setll/read) | School SMS contacts |
| WRKLBL / WRKLBLL1 | Disk | update / read | Batch record (logical read on start-up) |
| WRKFIL | Disk | update / read | Message text record |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters student # and school code on SCRN1; Cmd02 (SST501) feeds the
   student #; Cmd03 (SST862) feeds the school contact; Cmd04 (SPM938) and Cmd05
   (SST604) display student outstanding / class detail.
2. **Derivation:** student detail -> birth date (age via SST509) + own mobile +
   household number; household phones (SSTHHYL1) -> fallback recipient; outstanding
   invoices (SPMIVHL2/SPMIVD) -> amounts, review list (SGMCLM/SGMCCU/TBLFLD for
   names); system date via DATE10/DAT507.
3. **Validation:** school (TBLSTR), student (SSTMSX), cross-school authority (SGM527
   x2), outstanding status (SPMIVHL2), contact (MKTSTE/SST862), recipient mobile
   (CHKMBL), balance (OPTIONE 0183), template (MKTSMT).
4. **Output:** one WRKLBL record + one WRKFIL record -> controller -> SST895 (SMS
   send; behaviour "Unable to determine from source code.") -> work files zapped.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry screen

| Field (business) | Behaviour |
|---|---|
| Date / Time banner | System date and time (display only) |
| Late-charge notice | "Before sending this message, please ensure that late admin charge is generated" (display only) |
| Message preview | Full assembled message, template 17 based (display only) |
| Student # | Editable; Cmd02 search; Cmd04/Cmd05 enabled once found |
| Outstanding amount | Display ($ formatted); highlighted on student/amount errors |
| School + name | Editable code; name display; both cleared on school change |
| School contact # | Display (blue); filled by Cmd03 or auto-default |
| Name appeared in SMS | Display; the contact name in the message |
| Error line | Validation messages (section 10) |
| Keys | Cmd01 Return, Cmd02 Search Student #, Cmd03 School Contact #, Cmd04 View Outstanding, Cmd05 View Student Class, Cmd07 Accept |

### 14.2 SCRN2/SCRN3 -- Review/list screen

| Field (business) | Behaviour |
|---|---|
| Student # and name | Display |
| Student type | Display (type fixed to '1' in the list build) |
| Mobile # (red) + phone-from label | The resolved recipient number and whose number it is |
| School + name | Display |
| Message preview | Full assembled message (display only) |
| Invoice rows (subfile, 5 per page) | School, class #, unit name, issue date, invoice #, payment due date, item type, invoice type, billing month, amount, status |
| Total Outstanding | Sum of listed line amounts (display only) |
| Keys | Cmd01 Return, Cmd05 Student Master, Cmd07 Accept, Roll keys |

### 14.3 SCRN4 -- Exit control screen

Shows Return / Accept / Student Master hints and the Total Outstanding behind the list
screen.

## 15. Reports

No printer file is used by the staged program; the module produces no printed report.
The display file carries the PRINT keyword, but no print routine is invoked in the
staged source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SST900CL | School user authority check ('SCH', level 1, PRGNM 'SST900') | Available |
| 2 | MBRGET | SST900CL | Free work-file member name | Not found (staged stub only) |
| 3 | ADDMBR | SST900CL | Add members to WRKLBL, WRKFIL | Not found (staged stub only) |
| 4 | ADDLFMBR | SST900CL | Add logical member WRKLBLL1 | Not found (staged stub only) |
| 5 | SST900 | SST900CL | Main program | Available (staged) |
| 6 | SST895 | SST900CL | SMS sender (status 'OK' only) | Not found |
| 7 | ZAPMBR | SST900CL | Zap work-file members | Not found (staged stub only) |
| 8 | DATE10 | SST900 | System date (DDMMYYYY) | Available (CTLSRC) |
| 9 | DAT507 | SST900 | Date format conversion | Available (CTLSRC) |
| 10 | SST501 | SST900 | Student number search (Cmd02) | Not found (staged stub only) |
| 11 | SST862 | SST900 | School contact selection (Cmd03) | Not found |
| 12 | SPM938 | SST900 | Student outstanding view (Cmd04) | Available |
| 13 | SST604 | SST900 | Student class view (Cmd05) | Available |
| 14 | SGM527 | SST900 | Cross-school user authority check (x2) | Available |
| 15 | GETALP | SST900 | Numeric to alphabetic conversion | Available |
| 16 | SST509 | SST900 | Age calculation | Available |
| 17 | CHKMBL | SST900 | Mobile number validity check | Not found |
| 18 | SST646 | SST900 | Student master view (list Cmd05) | Available |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SST900FM | SCRN1, SCRN2 (SFLCTL), SCRN3 (SFL), SCRN4 | SST900 |

## 17. Error Handling

- All validation failures raise a numbered message (01-15, listed in section 10 of the
  wiki) on the error line and return the user to the current screen (GOTO SCR01 /
  SCR02); no data is lost on re-entry.
- The entry-point Cmd01 exits with status 'NK'; the controller treats any non-'OK'
  status as "do not send" (it skips the SST895 call) and still performs cleanup.
- There is no explicit error handling around the controller's utility calls
  (MBRGET/ADDMBR/ZAPMBR); their failure modes are "Unable to determine from source
  code." (programs not staged).
- The SMS balance, no-outstanding, pending, school-match and authorisation checks act
  as pre-flight guards before the review screen is offered.

## 18. Security

- Entry gate: SGM580 ('SCH' group, minimum level 1, PRGNM 'SST900' -- the program the
  controller actually runs; no program-name mismatch). The user's internal number and
  school number are passed into the program; a failed check ends the run at once
  (ENDALL).
- Cross-school scope: SGM527 re-checks with the user's internal number -- once for the
  entered school and once per outstanding invoice school.
- No user-identifiable authorisation is embedded in the message; the sender identity is
  the school contact chosen on screen.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S613 To Remind O/S Payment] --> L2[Level 2: SST900CL controller]
    L2 --> L3a[SGM580 auth gate]
    L2 --> L3b[MBRGET member name]
    L2 --> L3c[ADDMBR work members]
    L2 --> L3d[ADDLFMBR logical member]
    L2 --> L3e[SST900 main program]
    L2 --> L3f[SST895 SMS sender, on OK only]
    L2 --> L3g[ZAPMBR cleanup]
    L3e --> L4a[DATE10 system date]
    L3e --> L4b[DAT507 date convert]
    L3e --> L4c[SST501 student search]
    L3e --> L4d[SST862 contact select]
    L3e --> L4e[SPM938 outstanding view]
    L3e --> L4f[SST604 student class view]
    L3e --> L4g[SGM527 cross-school authority]
    L3e --> L4h[SST509 age calc]
    L3e --> L4i[CHKMBL mobile check]
    L3e --> L4j[GETALP alpha convert]
    L3e --> L4k[SST646 student master view]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S613 | 1 |
| 2 | SST900CL | 1 |
| 3 | SGM580, MBRGET, ADDMBR, ADDLFMBR, SST900, SST895, ZAPMBR | 7 |
| 4 | DATE10, DAT507, SST501, SST862, SPM938, SST604, SGM527, SST509, CHKMBL, GETALP, SST646 | 11 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S613] --> CLP[SST900CL controller]
    CLP --> A1[SGM580 auth]
    CLP --> A2[MBRGET]
    CLP --> A3[ADDMBR]
    CLP --> A4[ADDLFMBR]
    CLP --> P[SST900 main program]
    CLP --> A5[SST895 SMS sender]
    CLP --> A6[ZAPMBR]
    P --> B1[SST501 student search]
    P --> B2[SST862 contact select]
    P --> B3[SPM938 outstanding view]
    P --> B4[SST604 student class view]
    P --> B5[SGM527 cross-school authority]
    P --> B6[DATE10 system date]
    P --> B7[DAT507 date convert]
    P --> B8[SST509 age calc]
    P --> B9[CHKMBL mobile check]
    P --> B10[GETALP alpha convert]
    P --> B11[SST646 student master view]
    P --> F1[SST900FM display file]
    P --> F2[work files WRKLBL, WRKFIL]
```

## 21. Logical Architecture

- **Presentation:** 5250 display screens (SCRN1 entry; SCRN2/3 overlay list with 5-row
  subfile; SCRN4 control).
- **Business logic:** single OPM RPG program (SST900) implementing validation,
  outstanding checks, phone resolution, message assembly and batch preparation.
- **Control/orchestration:** OPM CL controller (SST900CL) owning authorisation,
  session work-file lifecycle, and the hand-off to the SMS sender.
- **Data:** read-only master data (students, households, invoices, classes, units,
  schools, contacts, templates, options) plus two session work files as the hand-off
  payload.
- **External:** SMS delivery performed by SST895 (not staged).

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- 854-line fixed-format OPM RPG with a long single main loop (GOTO/TAG based) plus 6
  subroutines; control flow is tag-based (SCR01/SCR02 loops) rather than subroutine
  decomposed.
- The template text is split by fixed character positions (segments of a 252-char
  field), a layout that was reworked on 06/12/2024 (old segment boundaries remain
  commented in the I-spec area).
- The recipient phone resolution (STHPN) interleaves age-limit routing, +65 prefix
  handling and CHKMBL validation with multiple tags and one indicator (61 = use
  household).

### 23.2 Notable Patterns

- Controller-managed session work files (MBRGET/ADDMBR/OVRDBF...ZAPMBR) as the
  hand-off payload to the SMS sender -- a shared pattern across the SST SMS family.
- Hardcoded SMS template number (17); no on-screen template field.
- Indicator-driven screen key enablement (Cmd04/Cmd05 enabled only after a student is
  found, via indicator 62).
- SGM527 cross-school authority used at two independent call sites (entered school and
  invoice school).
- Per-student scope: exactly one recipient and one message per run (contrast with the
  class-broadcast siblings such as SST896).

### 23.3 Missing Documentation

- SST895, SST862, SST501, CHKMBL, MBRGET, ADDMBR, ADDLFMBR, ZAPMBR: not staged --
  interfaces documented from call sites only.
- Business meaning of system option 0183 (its value is the SMS balance; absent = zero
  balance) and 8220 (household age limit) is not documented in source.
- The student type description field (WTYPTT) on the review screen has no visible
  assignment in the staged code; its display value is "Unable to determine from source
  code."
- The WRKLBL/WRKFIL file definitions are not staged; field meanings are documented from
  the write statements.

### 23.4 Commented-out / removed code

Every row below is byte-verified: column 6 carries the spec letter and column 7
carries '*', so the line is a genuine comment. A change marker in columns 1-5 (a date
stamp such as 06124, or '|'/'----' strike marks) does NOT make a line a comment: where
column 7 is a space the line is active code, and those lines are listed afterwards.

| Lines | Change marker | What is commented out (inert) |
|---|---|---|
| 61-63 | (legacy) / 06124 | Old template segment boundaries (50 141 MSG03 / 142 145 MSG04 / 149 248 MSG05); superseded by the active 06124 layout on lines 58-60 (50 153 / 154 160 / 161 248) |
| 64-70 | (legacy) / 06124 | Old message text 1 / text 2 layouts (MSGTX1 1-49, MSGNM 6-49, MSGTX2 1-99) retired |
| 78-84 | 02123 / 06124 | Old long-form template splits (MSGTX3 1-211, then 1-26/27-34/36-43, then YAMAHA 27-32/34-41/43-50); superseded by the active layout on lines 75-77 (MSG31 1-77, MSGSCH 79-86, MSGTEL 88-95) |
| 411-416 | 06124 | Older message-text-area assembly (blank MSGTX1 and MSGTX2, MSG01 to MSGTX1, MSG03 to MSGTX2, student name to MSGNM) -- replaced by the amount-in-template assembly on lines 461-471 |
| 481-490 | (legacy) / 06124 | Older full message assembly block (MSGTX1/MSGTX2/OSDLRS/OSCNTS/MSG05/MSGTX3) superseded by the assembly on lines 456-479 |
| 627-629 | 28112 | Direct *STHHD household chain (CHAIN *STHHD, N95 DO / ENDDO) replaced by the active EXSR GETHHY (SSTHHYL1) on line 630 |

Previously misread as commented out, but byte-verified ACTIVE (column 7 is a space;
only columns 1-5 carry change markers):

- Lines 59-60: current template segment definitions (154 160 MSG04 / 161 248 MSG05) --
  active I-specs; with line 58 (50 153 MSG03) they form the current 06124 layout.
- Lines 76-77: current long-form segment definitions (79 86 MSGSCH / 88 95 MSGTEL) --
  active I-specs used by the part-2 assembly (contact name and phone).
- Line 23: OPTIONS file specification -- active F-spec; OPTIONS is chained at line 119.
- Lines 118-120: household age-limit load -- active: the limit is forced to zero, then
  OPTIONS 8220 is chained, and the option value is used when the record exists.
- Lines 158-159: default-school load -- active: when the user's default school chains,
  the school name is copied to the screen.
- Lines 168-170: template segment blanks -- MSG03, MSG04 and MSG05 are all blanked on
  each entry-screen pass (not "MSG03/MSG04 only").
- Lines 461-465: amount formatting -- active: the dollars text, '.' and the cents text
  are concatenated into the amount field and moved into the amount slot (line 465).
- Lines 468-469: name + middle-segment concatenation into message part 1 -- active
  (the student-name first character and the 50-153 middle segment are part of the live
  message; see BR-014).
- Lines 586-592 and 595-620: age-limit routing and the student-own-number validation in
  STHPN -- active: age below the household limit routes to the household (586-588), a
  blank own number routes to the household (590-591), and the +/+65/CHKMBL own-number
  validation with label 01 runs on lines 595-620.

Header change history (RPG lines 8-15), all by TAYLH:
- 21/10/2010: note changed from "is clear.." to "is cleared..".
- 02/12/2013: "YAMAHA" added in front of the school name since the sender name changed
  to the sender number (wording now carried in the template).
- 28/11/2022: household phone read changed from *STHHD to SSTHHYL1.
- 06/12/2024: message text change requested by EDU/MD; when the age is below the
  household limit the message is sent to the parent or guardian.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SST900FM | Display file (staged) | Available |
| MENUCTL | Menu control (control record) | Available (CTLSRC) |
| OPTIONE / OPTIONS | System options (balance 0183, age limit 8220) | Available (read-only use) |
| TBLSTR | School master | Available (SCSRC) |
| SSTMST | Student detail | Available (SCSRC) |
| SSTMSX | Student master | Available (SCSRC) |
| SSTHHYL1 | Household phone lookup | Available (SCSRC) |
| *STHHD | Retired household file | Not used (no active reference) |
| SPMIVHL2 | Outstanding invoice header | Available (SCSRC) |
| SPMIVD | Outstanding invoice detail | Available (SCSRC) |
| SGMCLM | Class master | Available (SCSRC) |
| SGMCCU | Course unit | Available (SCSRC) |
| TBLFLD | Fee type table | Available (MMSRC) |
| MKTSMT | SMS template master | Available (SCSRC) |
| MKTSTE | School SMS contact | Available (SCSRC) |
| WRKLBL / WRKLBLL1 / WRKFIL | Session work files | Available (work files) |

(Physical file definitions for the master files are not staged in this folder;
availability marks reflect the program family and the staged staging. File layouts are
documented only where fields are referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (staged) |
| MBRGET | Not found (staged stub only) |
| ADDMBR | Not found (staged stub only) |
| ADDLFMBR | Not found (staged stub only) |
| SST900 | Available (staged) |
| SST895 | Not found |
| ZAPMBR | Not found (staged stub only) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| SST501 | Not found (staged stub only) |
| SST862 | Not found |
| SPM938 | Available (staged) |
| SST604 | Available (staged) |
| SGM527 | Available (staged) |
| GETALP | Available (staged) |
| SST509 | Available (staged) |
| CHKMBL | Not found |
| SST646 | Available (staged) |

### A.3 Display Files

| File | Availability |
|---|---|
| SST900FM | Available (staged) |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 18 external program calls: 10 Available (SGM580, SST900, DATE10, DAT507, SPM938,
  SST604, SGM527, GETALP, SST509, SST646) and 8 Not found (MBRGET, ADDMBR, ADDLFMBR,
  ZAPMBR -- staged stubs only -- plus SST895, SST862, SST501, CHKMBL).
- 1 display file staged; 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST900CL.CLP | 49 | 01_SOURCE_FILE/SST900CL_To_Remind_OS_Payment/SST900CL.CLP |
| SST900.RPG | 854 | 01_SOURCE_FILE/SST900CL_To_Remind_OS_Payment/SST900.RPG |
| SST900FM.DSPF | 208 | 01_SOURCE_FILE/SST900CL_To_Remind_OS_Payment/SST900FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SST900CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, 'SST900') | _SUBPROGRAMS (SGM580.rpg) |
| MBRGET | Free member name | Not found (staged stub only) |
| ADDMBR | Add WRKLBL/WRKFIL members | Not found (staged stub only) |
| ADDLFMBR | Add WRKLBLL1 logical member | Not found (staged stub only) |
| SST900 | Main program (9 parameters incl. returned status and message texts) | This module folder |
| SST895 | SMS sender (only when status 'OK') | Not found |
| ZAPMBR | Remove the 3 work-file members | Not found (staged stub only) |

### D.2 SST900 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date (DDMMYYYY) | CTLSRC (confirmed available) |
| DAT507 | DMY/YMD date conversions | CTLSRC (confirmed available) |
| SST501 | Student number search (Cmd02) | Not found (staged stub only) |
| SST862 | School contact selection (Cmd03 / auto) | Not found |
| SPM938 | Student outstanding view (Cmd04) | _SUBPROGRAMS (SPM938.rpg) |
| SST604 | Student class view (Cmd05) | 01_SOURCE_FILE/SST604_Student_Class_Enquiry |
| SGM527 | Cross-school authority check (entered school + invoice schools) | _SUBPROGRAMS (SGM527.rpg) |
| SST509 | Age from birth date and system date | _SUBPROGRAMS (SST509.rpg) |
| CHKMBL | Mobile number validity (student + household numbers) | Not found |
| GETALP | Numeric to alphabetic (amount dollars/cents) | _SUBPROGRAMS (GETALP.rpg) |
| SST646 | Student master view (review screen Cmd05) | _SUBPROGRAMS (SST646.rpg) |
