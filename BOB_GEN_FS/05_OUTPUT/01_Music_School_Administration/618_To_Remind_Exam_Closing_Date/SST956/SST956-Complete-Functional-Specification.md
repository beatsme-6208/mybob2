# SST956 -- To Remind Exam Closing Date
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

**To Remind Exam Closing Date** (menu S618) allows a school administration user to
send an SMS to the students (or parents/guardians) of a class, reminding them of the
exam closing date for that class. The user enters the class, the exam grade, and the
exam closing date (day of week looked up and displayed), confirms the school contact
that signs the message, reviews the full assembled message and the system-built list
of students with valid mobile numbers, selects the recipients, and accepts. The
accepted batch (per-student detail plus per-student message text) is written to
temporary work files and handed to the SMS sender program by the controller.

The message wording comes from a fixed SMS template (number 27). All SMS sent are
logged, and the user is reminded on screen that they are responsible for the message
contents.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST956CL.CLP | 52 | Controller: auth, work-file setup, call chain, cleanup |
| SST956.RPG | 852 | Main program: entry screen, validation, student list, batch build |
| SST956FM.DSPF | 199 | Display file: SCRN1 (entry), SCRN2 (list), SCRN3 (subfile), SCRN4 (exit control) |

### 1.2 Scope

In scope: the controller call chain, entry and review screens, all validations,
student list build rules, phone-number selection rules, SMS balance check, work-file
batch build, and the hand-off to the SMS sender.
Out of scope / not traceable: the internal behaviour of SST895 (SMS sender) and of
the un-staged support programs (SST862, CHKMBL, DAT512, MBRGET, ADDMBR, ADDLFMBR,
ZAPMBR) -- "Unable to determine from source code."

## 2. Program Overview

### 2.1 SST956CL (CLP, controller)

1. Retrieves the signed-in user profile (RTVUSRPRF RTNUSRPRF(&ASUSR)).
2. Calls SGM580 with group 'SCH', the user profile, minimum level 1 (MINLVL variable
   initialised to 1), and program name 'SST956' (PRGNM variable initialised to
   'SST956'). The remaining returned parameters are the user's internal number, user
   level, school number, and special level. On a non-'OK' cancel code the program
   jumps to ENDALL and ends without running the module.
3. Creates a session work-file member (MBRGET), adds a member to the batch list file
   WRKLBL (ADDMBR), adds a logical member WRKLBLL1 over WRKLBL (ADDLFMBR), adds a
   member to the message text file WRKFIL (ADDMBR), and overrides all three files to
   the member with SHARE(*YES).
4. Calls SST956 with nine parameters: internal user number, school number, message
   source, message type, reference type, school, message text 1 (256), message text 2
   (203), and a two-character cancel code (returned).
5. If SST956 returns 'OK', calls SST895 with the message header fields (source,
   type, school, reference, and the two message text fields) so the accepted batch in
   the overridden work files is sent.
6. Removes all file overrides (DLTOVR *ALL) and zaps the three work-file members
   (ZAPMBR x3), then ends.

### 2.2 SST956 (RPG, main program)

A fixed-format OPM display program. It:

- initialises message header fields ('1 ' source = by class, 'SCH' type = from
  school, 'C' reference = student) and loads control values (menu control record
  MENUCTL, system option 0183 from OPTIONE, the household age limit from system
  option 8220 in OPTIONS, system date via DATE10/DAT507, and the fixed SMS template
  27 from the SMS template file);
- deletes leftover records in the session work files (subroutine-free start-up
  loops);
- runs the entry screen loop (SCRN1) with all input validation (sections 3.1, 6, 10);
- builds the class student list into subfile SCRN3 (subroutine LDSFLE);
- on proceeding to the review screen builds SCRN2 + SCRN3, validates the selection,
  and on final acceptance writes per-student records to WRKLBL and WRKFIL and
  returns 'OK'.

Subroutines: GETPHN (default single school contact), GETALP (numeric class # to
alpha), INTDTL (initialise subfile row), GETHHY (household phone walk from the
household phone lookup), GETTYP (household relationship label).

### 2.3 SST956FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Entry: template message preview, class #, exam grade + description, closing date + day of week, school contact # and the name that appears in the SMS, error line, logging notice. Keys: Cmd01 Return, Cmd02 Search Class #, Cmd03 School Contact # (after class found), Cmd04 Search Exam Grade, Cmd05 View Class Detail (after class found), Cmd07 Accept |
| SCRN3 | Subfile (SFLSIZ 9 / SFLPAG 8): Sel (X/check, locked when not selectable), student #, student name, enrolment start date, enrolment end date, mobile phone, phone-from label |
| SCRN2 | Subfile control (overlay): class #, course unit code + description, closing date + day, exam grade + description, message preview. Keys: Cmd01 Return, Cmd03 Class Details, Cmd07 Accept (when list present), Roll keys |
| SCRN4 | Exit control screen shown behind the list screen (Return / Accept / Roll hints) and error line |

## 3. Functional Specification

### 3.1 Entry Screen (SCRN1)

The screen shows the system date/time, the fixed SMS template preview, and input
fields: class number, exam grade (with description), exam closing date (with day of
week), school contact number, and the name that appears in the SMS. A notice states
that all SMS sent are logged and that the user is responsible for the message
contents.

Sequence per screen entry:

1. Cmd01 (Return): end with status 'NK'; nothing is sent.
2. Template check: template 27 must exist and be active (status 'A'); otherwise error
   (01* / 18).
3. Cmd02 (Search Class #): opens the class number search (SGM602) for the user's
   school; the returned number fills the class field.
4. Class validation: non-zero (error 02), must exist (error 03 with the class number
   in alphabetic form via GETALP); cross-school authority re-check (SGM527) when the
   run school differs from the user's default school (error 01). On success the
   "class found" state is set (Cmd03/Cmd05 enabled) and the run school is updated.
5. Cmd03 (School Contact #, enabled once a class is found): opens the school contact
   selection (SST862) and fills the contact phone and name.
6. Cmd04 (Search Exam Grade): opens the exam grade enquiry (SXM508); the grade
   description is looked up in the exam grade master and displayed.
7. Cmd05 (View Class Detail, enabled once a class is found): opens the class detail
   view (SGM601).
8. Closing date validation: not blank (error 05), valid DDMMYYYY format (SGM525,
   error 06), within the allowed year range (DAT506, error 07), on or after the
   system date (error 07), and a day that exists in the inventory calendar (error
   16); the resolved day of week is displayed and kept for the message.
9. Exam grade validation: not blank (error 12), valid grade code (error 13).
10. School contact check (first pass): auto-default when the school has exactly one
    'S' contact (GETPHN), otherwise user selection via SST862; phone and name
    mandatory (errors 10 / 20).
11. Message assembly (first pass): template parts + exam grade description + closing
    date (DD/MM/YY plus day of week) + contact phone number + contact name; preview
    displayed.
12. Student list build (section 3.2) and balance/presence checks (V09-V10).
13. The entry screen then proceeds to the review screen (Cmd07 Accept; the
    indicator logic also advances the screen on the Enter key).

### 3.2 Class Student List Build (subroutine LDSFLE)

For the selected class, the program reads the student class enrolment file
(SSTMTML2) and, per student:

- skips enrolments that have ended (enrolment end date before the system date, or
  enrolment start date equal to enrolment end date);
- converts the enrolment start/end dates to DDMMYYYY for display;
- looks up the student name (SSTMSX) and the student detail (SSTMST); when the
  student's birth date is present, the age is calculated from the birth date and the
  current system date (SST509);
- determines the mobile number to be used:
  - if the student's age is below the household age limit (BR-014), the student's
    own number is not used and the household walk below is run directly;
  - if the student's own phone is present it must start with '+65' (the prefix is
    stripped) and pass the mobile validity check (CHKMBL); the row is marked
    selectable ('X') with the phone source labelled Student; a number that does not
    qualify makes the row non-selectable and the phone column is shown blank;
  - if the student's phone is blank or unusable, the household phone lookup file
    (SSTHHYL1) is walked in sequence; the first household number that starts with
    '+65' and passes the validity check is used, the row becomes selectable, and the
    contact source is labelled by relationship (Father / Mother / Guardian); if none
    qualifies, the row is not selectable (see section 23.3 for a loop-termination
    observation in this case);
- marks the row selectable or locked, and writes it to the subfile.

The total count of usable students is used for the SMS balance check (V09) and the
non-empty-list check (V10).

### 3.3 Review / List Screen (SCRN2 + SCRN3)

Shows the class header (class #, course unit code and description, closing date with
day of week, exam grade and description), the full message preview, and the student
subfile.

- Cmd01 (Return): back to the entry screen (nothing sent).
- Cmd03 (Class Details): re-open the class detail view (SGM601).
- Entry validation of the list: the subfile must have records (error 04), at least
  one student must be selectable (error 09), the Sel column must be 'X' or blank
  only (error 15, invalid values cleared), and at least one 'X' must remain (error
  09).
- Final acceptance (Cmd07 Accept; the indicator logic also finalises on the Enter
  key): for each 'X' row, writes a batch detail record to WRKLBL (student #, name,
  phone used, class #, school #) and a message text record to WRKFIL (student #
  key, prefix with the student's name inserted, suffix with the contact name and
  number), then returns 'OK' to the controller.

### 3.4 Controller Hand-Off

On 'OK' the controller calls SST895 (SMS sender) with the message header fields and
assembled texts while the work files remain overridden; sending/logging detail is
"Unable to determine from source code." (SST895 not staged). The controller then
removes all overrides and zaps the work file members.

## 4. Logical Application Structure

```
Menu S618
  +-- SST956CL (controller)
      +-- SGM580 ............ school user authority gate
      +-- MBRGET/ADDMBR/ADDLFMBR .... session work-file member setup
      +-- SST956 ............ main program
      |     +-- DATE10, DAT507 ...... system date handling
      |     +-- SGM602 .............. class number search (Cmd02)
      |     +-- SGM601 .............. class detail view (Cmd05 / review Cmd03)
      |     +-- SXM508 ................ exam grade search (Cmd04)
      |     +-- SGM527 .............. school access authority check
      |     +-- SGM525, DAT506 ...... date format / year-range checks
      |     +-- DAT512 ................ calendar date conversion
      |     +-- SST862 .............. school contact selection (Cmd03)
      |     +-- CHKMBL ................ mobile number validity check
      |     +-- SST509 ................ age from birth date (BR-014)
      |     +-- GETALP, TBLF04 ...... alpha convert / day-table lookup
      +-- SST895 ............ SMS sender (only when status OK)
      +-- ZAPMBR x3 ......... work-file member cleanup
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school authority
check. Only an authorised user gets a session work-file member and the entry screen.
The user selects a class (typed or searched); the system validates the class and
re-checks school authority where applicable. The exam grade is entered or searched
and must be a valid grade; the closing date is validated for format, year range,
not-in-past, and inventory-calendar existence, and its day of week is resolved and
shown. The school contact is auto-defaulted when unique or chosen via the contact
selection; it must be present with a name. The final message is assembled and
previewed. The student list is built from active enrolments with a deliverable
mobile number (student's own, else household). If the batch fits the SMS balance and
at least one student is present, the review screen is shown, where the user marks
students 'X' and accepts. Acceptance writes the per-student batch and message-text
records and returns 'OK'; the controller then calls the SMS sender and cleans up.
Returning from the entry screen at any point ends the run with 'NK' and sends
nothing.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S618 To Remind Exam Closing Date] --> B[Controller SST956CL]
    B --> C[SGM580 school user auth, level 1, program SST956]
    C --> D{Auth OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[Create and override per-session work file members]
    E --> F[Run SST956, clear old work file records]
    F --> G[Load fixed SMS template number 27]
    G --> H[Screen 1: enter class, exam grade, closing date, school contact]
    H --> I{Cmd 01 Return}
    I -- yes --> K[End with status NK, nothing sent]
    I -- no --> J{Template exists and active}
    J -- no --> H
    J -- yes --> L{Class exists and school authorised}
    L -- no --> H
    L -- yes --> M{Exam grade present and valid}
    M -- no --> H
    M -- yes --> N{Closing date valid and in inventory calendar}
    N -- no --> H
    N -- yes --> O{School contact phone and name present}
    O -- no --> H
    O -- yes --> P[Build final SMS text and show preview]
    P --> Q[Build student list from active enrolments, mark selectable rows]
    Q --> R{Batch size within SMS balance and at least one student}
    R -- no --> H
    R -- yes --> S[Screen 2: review class, message and student list]
    S --> T{Cmd 01 Return}
    T -- yes --> H
    T -- no --> U{At least one student selected with X}
    U -- no --> S
    U -- yes --> V[Accept: write per-student batch list and message text records]
    V --> W[Return status OK to controller]
    W --> X[Controller calls SST895 to send the SMS batch]
    X --> Y[Remove overrides, zap work file members, end]
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Auth check returns 'OK' | SGM580 cancel code | controller ends (ENDALL) |
| D2 | Template 27 exists and status 'A' | MKTSMT chain + status field | error 01* / 18, re-enter |
| D3 | Class # non-zero | user/search input | error 02, re-enter |
| D4 | Class exists | SGMCLS chain | error 03 with alphabetic class #, re-enter |
| D5 | User authorised for school | SGM527 (only when run school differs from default) | error 01, re-enter |
| D6 | Exam grade non-blank | user input / search | error 12, re-enter |
| D7 | Exam grade valid | SGMGRDL1 chain | error 13, re-enter |
| D8 | Closing date non-blank, valid format, year range, >= system date | SGM525/DAT506/DAT507/system date | errors 05/06/07, re-enter |
| D9 | Closing date in inventory calendar | DAT512 + INVCAL + TBLF04 | error 16, re-enter |
| D10 | School contact phone and name present | GETPHN / SST862 result | errors 10 / 20, re-enter |
| D11 | Batch count <= SMS balance | count vs menu control / option value | error 08, re-enter |
| D12 | At least one usable student in list | list count | error 09, re-enter |
| D13 | Subfile has records on review screen | subfile status | error 04, re-enter |
| D14 | At least one student selected | selection count | error 09, re-enter |
| D15 | Sel column is 'X' or blank only | subfile rows | error 15, value cleared |
| D16 | Final acceptance on review screen | command key | re-enter |
| D17 | Status 'OK' returned to controller | CANCOD | controller skips SST895 |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 not 'OK' | Ended (no module run) |
| Authorising | SGM580 'OK' | Entry screen (work files prepared) |
| Entry screen | Cmd01 Return | Ended with 'NK' (nothing sent) |
| Entry screen | any validation failure | Entry screen (error shown) |
| Entry screen | all validations pass + Accept | Review/list screen |
| Review/list screen | Cmd01 Return | Entry screen |
| Review/list screen | validation failure | Review/list screen (error shown) |
| Review/list screen | Cmd07 Accept | Batch prepared ('OK') |
| Batch prepared | controller calls SST895 | Sent (behaviour: Unable to determine from source code.) |
| Sent / Ended | controller cleanup | Ended (overrides removed, members zapped) |

## 8. Business Rules

(Embedded in full from `SST956-Business-Rules-Wiki.md`.)

### BR-001: School User Authentication Required
Before any module processing, the controller retrieves the signed-in user profile
and checks it against the school user authority table using the 'SCH' group at
minimum access level 1 for program name 'SST956' (SGM580, nine parameters including
the program name). If the check does not return 'OK', the controller exits
immediately and the module never runs.
Source: SST956CL.CLP lines 24-31.

### BR-002: A Temporary Per-Session Workspace Is Created and Removed
The controller creates a new work-file member for each session (via MBRGET), adds
members to the batch list file (ADDMBR), adds a logical member over the batch list
(ADDLFMBR), and adds a member to the message text file (ADDMBR). All three files are
then overridden to the session member (OVRDBF, SHARE(*YES)). After processing, all
overrides are removed (DLTOVR *ALL) and the three members are zapped (ZAPMBR x3), so
every session starts clean and leaves no residue.
Source: SST956CL.CLP lines 34-40 and 47-50.

### BR-003: Leftover Records From A Previous Session Are Cleared
On start-up the program deletes all remaining records in the session work-file
member (the logical batch list and the message text file) before the first screen is
displayed, so a previously interrupted session cannot contaminate the new batch.
Source: SST956.RPG lines 140-153.

### BR-004: SMS Template Number 27 Is Hardcoded
The module always uses SMS template number 27 (program header note: "Hard code
message template number 27"). The template number is not user-editable. The template
must exist in the SMS template file and must have status 'A' (active); otherwise the
module stops with an error and nothing can be sent.
Source: SST956.RPG lines 159-178 and 196-208; header line 15.

### BR-005: The Class Must Exist
The class number must be non-zero and must resolve to a class master record. If it
cannot be found, the user is shown the error with the class number converted to its
alphabetic form (GETALP). The staged program does not apply a class status check;
existence only is verified.
Source: SST956.RPG lines 210-239.

### BR-006: Cross-School Authorisation Is Re-checked
When a class is found, if the school resolved by the entry authorisation differs
from the user's default school, an explicit school access authority check (program
SGM527) is run for the user against that school. Only a 'Y' (authorised) result
continues; otherwise the error "You are not authorised to send sms for this class."
is shown and the class cannot be used. (See section 23.3: the school comparison
field is not assigned in the staged listing.)
Source: SST956.RPG lines 242-256.

### BR-007: The School SMS Contact Must Exist And Be Confirmed
The message is attributed to a school contact (name shown in the SMS as the sender
name, together with the contact phone number). On the first validation pass, if the
school has exactly one contact of type 'S' in the school contact file, it is
auto-filled (subroutine GETPHN). Otherwise the user must select one (Cmd 03, via
program SST862). Both the contact phone number and the contact/store name are
mandatory -- if either is blank the module stops with the corresponding error.
Source: SST956.RPG lines 389-415; subroutine GETPHN lines 721-739.

### BR-008: The Exam Grade Is Required And Must Be Valid
The exam grade code must be entered and must not be blank (error 12). The code must
resolve to a record in the exam grade master (error 13 if not found). Cmd 04 opens
the exam grade enquiry/search (program SXM508) to pick the grade; the grade
description is looked up in the exam grade master and displayed.
Source: SST956.RPG lines 276-287 and 375-387.

### BR-009: The Closing Date Is Required And Date-Rule Validated
The exam closing date must not be blank (zero), must be a valid DDMMYYYY calendar
date (SGM525), must be within the allowed year range (DAT506), and must be on or
after the system date. The date is converted from DDMMYYYY to YYYYMMDD internally.
Source: SST956.RPG lines 295-334.

### BR-010: The Closing Date Must Be An Inventory Calendar Day
The closing date must resolve to a day of week in the inventory calendar (DAT512
century/YYMMDD conversion plus chain); otherwise the module reports "Closing date
not found in inventory calendar." The resolved day code is translated to a
day-of-week description via the day table (TBLF04, table SZDAYC) and is both
displayed on screen and inserted into the message.
Source: SST956.RPG lines 336-373.

### BR-011: The Final SMS Text Is Built From Template 27 Plus Transaction Data
On the first successful validation pass the outgoing message is assembled from the
template's text parts plus: the exam grade description (inserted into the template),
the closing date formatted DD/MM/YY with the day-of-week abbreviation, the school
contact name, and the school contact phone number. A per-student version substitutes
the student's name into the template. The complete assembled message is displayed on
screen (message preview) before the user can accept.
Source: SST956.RPG lines 417-453; header note 181224.

### BR-012: The Student List Is Built From Active Enrolments Only
The class student list is built from the student class enrolment file for the
selected class. Students whose enrolment period has already finished (end date
before the system date, or enrolment start date equal to enrolment end date) are
skipped. Enrolment start and end dates are converted to DDMMYYYY for display.
Source: SST956.RPG lines 593-625 (subroutine LDSFLE).

### BR-013: A Student Is Selectable Only If A Valid Mobile Number Is Found
For each student the program looks for a deliverable mobile number:
- If the student is below the household age limit (BR-014), the student's own number
  is not used at all; the household walk below is run directly.
- If the student's own phone number (student detail file) exists, it must carry the
  '+65' country prefix (the prefix is stripped before use) and pass the mobile
  number validity check (CHKMBL). A student number that does not qualify makes the
  row non-selectable; the phone column is then shown blank.
- If the student's number is blank or unusable, the program walks the student's
  household phone records (household phone lookup file) in sequence and uses the
  first household number that carries '+65' and passes the validity check; the row
  becomes selectable and the contact source is labelled by relationship (Father /
  Mother / Guardian).
- If no valid number is found, the row is shown but not selectable (see section
  23.3 for a loop-termination observation in this case).
Source: SST956.RPG lines 636-649 (age rule, active) and 650-686; lines 692-703
(household walk loop and no-number handling, active); subroutines GETHHY (lines
768-809) and GETTYP (lines 813-825, including the active ENDIF at line 824);
header 011222.

### BR-014: Under-Age Students Are Routed To The Household Number
The program header (181224) states "If age < household limit will send to Parent or
guardian", and the staged code implements this rule as ACTIVE code (the 18124
change markers sit in columns 1-5 with column 7 blank; they are change markers,
not comments):
- On start-up the household age limit is initialised to zero; the system option
  record 8220 in the system options file (OPTIONS) is then chained, and when that
  record exists the age limit value (source label "AgeLimit", taken from the
  control queue at offset 52) is loaded as the limit; when the record is absent the
  limit stays zero.
- Per student in the list, the age is initialised to zero; when the student's birth
  date is present (non-zero), the age is calculated from the birth date and the
  current system date (SST509). The exact age convention inside SST509 is "Unable
  to determine from source code." (staged stub only).
- When the student's age is below the household age limit, the student's own number
  is not used: the row's selection is cleared and control jumps directly to the
  household number walk (BR-013, subroutine GETHHY); the first valid household
  number is used, labelled Father / Mother / Guardian.
- When the limit is zero (no option 8220 record) or the student has no birth date,
  the rule cannot trigger (age 0 is not below 0); the student's own valid number is
  used first and the household fallback (BR-013) applies only when the student's
  own number is blank or unusable.
Source: SST956.RPG header lines 11-13; F spec line 21 (OPTIONS file opened,
active); lines 119-121 (limit initialised to zero, OPTIONS 8220 chained, limit
loaded when the record is found); lines 636-649 (age initialised, SSBDAT IFNE 0
calls SST509, AGE IFLT WAGEL branch) -- all column 7 blank, i.e. active code.

### BR-015: SMS Balance Must Cover The Batch
The number of selectable students in the batch must not exceed the available SMS
count. The available count is derived from the system control records: the menu
control record (key 1) is loaded, and the option file is then chained on system
option 0183 -- when that record exists, the count takes the value held in the
control queue (offset 103); when the record is not found, the count is forced to
zero (blocking all sends). The business meaning of the control-queue value is
"Unable to determine from source code." (file definitions not staged). If the batch
is larger than the count, the module reports "SMS bal qty is not sufficient for
this class to send message." and returns to entry.
Source: SST956.RPG lines 111-117 (OPEN/CHAIN MENUCTL; CHAIN OPTIONE 0183; when
found the count is the control-queue value at offset 103, when not found the
count is zeroed) and 457-461.

### BR-016: At Least One Student Must Be Present And Selected
If no student qualifies for the class, the module reports "There is no record
selected for SMS to be sent." Before final acceptance at least one student row must
be marked for selection. The selection column accepts only 'X' or blank; any other
entry produces the error "Pls use 'X' to select student." and is cleared.
Source: SST956.RPG lines 463-467 and 510-536.

### BR-017: On Final Acceptance, Per-Student Records Are Written To The Work Files
When the batch is accepted on the review screen, for every student marked 'X' the
program writes two work-file records: a student detail record (student number, name,
phone number used, class number, school number) to the batch list file, and a
per-student message text record (student number key, message prefix with the
student's name inserted, and the message suffix with the contact name and number) to
the message text file. The program then returns status 'OK' to the controller.
Source: SST956.RPG lines 541-586.

### BR-018: The Controller Hands An Accepted Batch To The SMS Sender
Only when SST956 returns 'OK' does the controller call program SST895 with the
message header fields (message source '1 ' = by class, type 'SCH' = from school,
reference 'C' = student) and the assembled text, while the two work files containing
the batch remain overridden for it. The sending/logging behaviour inside SST895 is
"Unable to determine from source code." (SST895 is not staged), but the screen
notice confirms that all sent SMS are logged. The controller then removes all
overrides and zaps the work-file members.
Source: SST956CL.CLP lines 41-50; SST956.RPG lines 105-109; SST956FM.DSPF lines
40-45.

### BR-019: Returning From Entry Cancels Without Sending
Cmd 01 (Return) on the entry screen ends the session with status 'NK'; no SMS is
prepared or sent. Cmd 01 from the review screen returns to the entry screen without
sending. Cmd 03 on the review screen re-opens the class detail view (SGM601).
Source: SST956.RPG lines 189-194, 489, 493-497.

## 9. User Stories

(Embedded in full from `SST956-User-Stories.md`.)

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can send exam closing date
reminders.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, 'SCH', minimum level 1, program 'SST956').
- If the check does not return 'OK', the controller ends immediately and no screen
  is shown.
- On success, my internal user number and school number are available to the
  program.

### US-002 | Get a clean temporary workspace for every session
As a **school administration user**, I want each run to use its own temporary work
files that are cleared afterwards, so that a previous or interrupted run can never
mix data into my batch.
Acceptance criteria:
- The controller creates a new work-file member (and the logical member over the
  batch list) and overrides the batch list and message text files to it before the
  program runs.
- The program deletes any leftover records in those files before the first screen.
- After the run (whether accepted or cancelled), overrides are removed and the
  members are zapped.

### US-003 | See the fixed SMS template and its wording before entering anything
As a **school administration user**, I want to see the exact message wording that
will be used, so that I know what students will receive.
Acceptance criteria:
- The module always loads SMS template number 27 (the template number is not
  user-editable).
- If template 27 does not exist, or its status is not active, an error is shown and
  nothing can be sent.
- The template preview text is displayed on the entry screen and again on the review
  screen.

### US-004 | Pick a class by number or by searching
As a **school administration user**, I want to enter or search the class number, so
that I can target the correct class quickly.
Acceptance criteria:
- Cmd 02 opens the class number search (SGM602) for my school and fills the class
  field.
- The class number must not be blank.
- The class must exist; otherwise the error shows the class number in alphabetic
  form.
- If the school of the run differs from my default school, my school access
  authority (SGM527) is checked and the unauthorised error appears.
- Cmd 05 opens the class detail view (SGM601).
- Once a class is accepted, the course unit code and description appear on the
  review screen.

### US-005 | Choose the exam grade for the reminder
As a **school administration user**, I want to select the exam grade that the
reminder refers to, so that the message is specific.
Acceptance criteria:
- Cmd 04 opens the exam grade enquiry/search (SXM508) and fills the exam grade
  field; the grade description is displayed.
- The exam grade must not be blank.
- The exam grade must be a valid grade code.
- The exam grade description is inserted into the assembled message.

### US-006 | Be validated on the exam closing date
As a **school administration user**, I want invalid closing date entries rejected
with a clear message, so that students are never reminded about an impossible date.
Acceptance criteria:
- The closing date is mandatory.
- The closing date must be a valid DDMMYYYY calendar date within the allowed year
  range.
- The closing date must be on or after the system date.
- The closing date must be a day that exists in the inventory calendar; the resolved
  day of week is shown next to the date and is included in the message.

### US-007 | Choose the school contact that appears in the SMS
As a **school administration user**, I want the school contact (name and number)
that appears in the SMS to be correct, so that students see who the message is
from.
Acceptance criteria:
- If my school has exactly one contact of type 'S' in the school contact file, it is
  filled in automatically.
- Cmd 03 (available once a class is found) opens the school contact selection
  (SST862) to change or pick the contact.
- Both the contact phone number and the contact/store name are mandatory; missing
  values produce the corresponding error.

### US-008 | See the full message that will be sent
As a **school administration user**, I want to read the complete assembled message
before accepting, so that I can verify the date, the exam grade and the sender
name.
Acceptance criteria:
- The preview combines the template text parts with the exam grade description, the
  closing date (DD/MM/YY plus day of week), the contact phone number and the contact
  name.
- The preview is shown on the entry screen once all validations pass, and again on
  the review screen.
- The screen reminds me that all sent SMS are logged and that I am responsible for
  the message contents.

### US-009 | See the list of class students with their mobile numbers
As a **school administration user**, I want a list of the class students with the
mobile number that will be used, so that I can judge who can actually receive the
SMS.
Acceptance criteria:
- The list is built from the class's enrolments; students whose enrolment period has
  ended are excluded.
- Each row shows student number, name, enrolment start and end dates, the mobile
  number to be used, and the phone source (Student, Father, Mother or Guardian).
- A row is selectable only if a valid mobile number was found: the student's own
  number (with '+65' prefix, prefix stripped before use) or, failing that, the first
  valid household number; the number must pass the mobile validity check.
- Rows without a valid number are shown but not selectable, and the phone column is
  blank for them.

### US-010 | Select the students to be reminded
As a **school administration user**, I want to mark exactly which students receive
the SMS, so that I can limit the batch.
Acceptance criteria:
- The selection column accepts 'X' (select) or blank only; any other character
  produces the selection error and is cleared.
- The review screen (Cmd 03) can re-open the class detail view.
- If no student is present in the list, or none is selectable or selected, the
  "no record selected" message is shown and acceptance is not possible.

### US-011 | Have the SMS balance checked before sending
As a **school administration user**, I want the batch size checked against the
available SMS count, so that sending is not attempted when the count is
insufficient.
Acceptance criteria:
- If the number of students in the batch exceeds the available SMS count, the
  insufficient-balance message is shown and the user returns to entry.

### US-012 | Accept the batch and hand it to the SMS sender
As a **school administration user**, I want one Accept action to prepare and hand
over the whole batch, so that sending is a single controlled step.
Acceptance criteria:
- Accept (Cmd 07) on the review screen writes, for every 'X' student, a batch detail
  record and a per-student final message text.
- The program returns status 'OK' to the controller.
- The controller then calls the SMS sender program (SST895) with the batch and
  cleans up the temporary files. The sender's internal behaviour is "Unable to
  determine from source code." (SST895 is not staged).

### US-013 | Cancel out without sending anything
As a **school administration user**, I want to leave the module at any point without
sending, so that a mistaken entry cannot be dispatched.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the run with status 'NK'; no SMS is
  prepared or sent.
- Cmd 01 (Return) on the review screen goes back to the entry screen without
  sending.

## 9A. Embedded ERD (Business View)

(Full content of `SST956-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Class Master | SGMCLS | Class number | The class being reminded; school, course unit, class closing date |
| Course Unit | SGMCCU | Course unit code | Course unit code and description shown on the review screen |
| Exam Grade | SGMGRDL1 | Exam grade code | Exam grade description inserted into the message |
| Student Master | SSTMSX | Student number | Student name for the message |
| Student Detail | SSTMST | Student number | Student phone, household number, birth date (age-limit rule) |
| Student Enrolment | SSTMTML2 | Class number + student number | Which students are in the class (start/end dates) |
| Household Phone | SSTHHYL1 | Household number | Fallback phone numbers (Father/Mother/Guardian) |
| SMS Template | MKTSMT | Template number (27 fixed) | Message wording |
| School Contact | MKTSTE | School number | Sender name/number shown in the SMS |
| Inventory Calendar | INVCAL | Century + date | Day-of-week existence check for the closing date |
| Menu Control | MENUCTL | Control key 1 | Source of the SMS balance value |
| System Options | OPTIONE / OPTIONS | Option key 0183 / 8220 | Balance switch; household age limit (active) |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | Student number | Per-student batch detail written on acceptance |
| SMS Batch Text | WRKFIL | Student number | Per-student final message text written on acceptance |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CLASS_MASTER ||--o| COURSE_UNIT : "belongs to"
    CLASS_MASTER ||--o{ STUDENT_ENROLLMENT : "enrols"
    STUDENT_ENROLLMENT }o--|| STUDENT_MASTER : "for student"
    STUDENT_MASTER ||--o| STUDENT_DETAIL : "profiled in"
    STUDENT_DETAIL ||--o{ HOUSEHOLD_PHONE : "household phones"
    CLASS_MASTER ||--o| INVENTORY_CALENDAR : "closing date day from"
    SMS_TEMPLATE ||--o{ SMS_BATCH_TEXT : "words the message"
    EXAM_GRADE ||--o{ SMS_BATCH_TEXT : "named in"
    SCHOOL_CONTACT ||--o{ SMS_BATCH_TEXT : "signed by"
    STUDENT_MASTER ||--o{ SMS_BATCH_LIST : "receives"
    CLASS_MASTER ||--o{ SMS_BATCH_LIST : "reminded on"
    SMS_BATCH_LIST ||--|| SMS_BATCH_TEXT : "texted with"
    SYSTEM_CONTROL ||--o{ SMS_BATCH_LIST : "balances the batch"

    CLASS_MASTER {
        string ClassNumber
        string SchoolNumber
        string CourseUnitCode
        date ClassClosingDate
    }
    COURSE_UNIT {
        string CourseUnitCode
        string CourseUnitName
        string CourseUnitDescription
    }
    EXAM_GRADE {
        string ExamGradeCode
        string ExamGradeDescription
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
    STUDENT_ENROLLMENT {
        string ClassNumber
        string StudentNumber
        date EnrolmentStartDate
        date EnrolmentEndDate
    }
    HOUSEHOLD_PHONE {
        string HouseholdNumber
        string HouseholdPhone
        string Relationship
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
    INVENTORY_CALENDAR {
        string Century
        string Date
        string DayOfWeek
    }
    SMS_BATCH_LIST {
        string StudentNumber
        string StudentName
        string PhoneUsed
        string ClassNumber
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

#### 9A.3.1 Class Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| WCLNUM | Numeric | Class number (key); the class being reminded |
| STRNUM | Numeric | School number the class belongs to (used as the run school on the review screen) |
| WCLSDT | Date | Class closing date -- the entry field value that is validated in this module |
| SGUNUM | Char | Course unit the class belongs to (looked up for the review screen) |

#### 9A.3.2 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | Char | Course unit code (key) |
| SGUSNM | Char | Course unit code/name shown on the review screen |
| SGUDSC | Char | Course unit description shown on the review screen |

#### 9A.3.3 Exam Grade (SGMGRDL1)

| Field | Type | Business meaning |
|---|---|---|
| WXMGNM | Char | Exam grade code (key); entered or searched (Cmd 04 via SXM508) |
| SXMGDS | Char | Exam grade description inserted into the message and shown on screen |

#### 9A.3.4 Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | Numeric | Student number (key) |
| SSNAME | Char | Student name inserted into the message per student |

#### 9A.3.5 Student Detail (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | Numeric | Student number (key) |
| SSBDAT | Date | Birth date (drives the SST509 age calculation when present; age-limit rule BR-014) |
| SSPAGR | Char | Student/parent phone number (must start with +65 to be usable; prefix stripped) |
| SSHHDN | Char | Household number (links to household phones) |

#### 9A.3.6 Student Enrolment (SSTMTML2)

| Field | Type | Business meaning |
|---|---|---|
| Class number + SSNUMB | Numeric | Enrolment key for the class |
| SSMCSD | Date | Enrolment start date (start = end treated as not active) |
| SSMCED | Date | Enrolment end date (end date before the system date is skipped) |

#### 9A.3.7 Household Phone (SSTHHYL1)

| Field | Type | Business meaning |
|---|---|---|
| SSHHDN | Char | Household number (key) |
| SHYHPN | Char | Household phone number (must start with +65 to be usable; prefix stripped) |
| SHYTYP | Char | Relationship: F = Father, M = Mother, G = Guardian (labelled in the list) |

#### 9A.3.8 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| SMTNUM | Numeric | Template number; the module hardcodes 27 (key) |
| SMTTXT | Char | Message text (split into parts in the program) |
| SMTSTS | Char | Status; must be 'A' (active) for the module to run |

#### 9A.3.9 School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| STETYP | Char | Contact type; 'S' = school SMS contact |
| STEP HN | Char | Contact phone number (appears in the SMS) |
| STENAM | Char | Contact/store name (appears in the SMS) |

#### 9A.3.10 Inventory Calendar (INVCAL)

| Field | Type | Business meaning |
|---|---|---|
| Century + date | Numeric | Century + YYMMDD date (key; built via the date conversion program) |
| DATDAY | Char | Day of week for the date (translated via the day table) |

#### 9A.3.11 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| Balance value (WBALN in the program) | Numeric | Available SMS count; final value set by the option 0183 result (see System Options) |

#### 9A.3.12 System Options (OPTIONE, OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option 0183 (OPTIONE) | Char | When the record exists, the SMS balance is the control-queue value (offset 103); when absent, the balance is forced to zero |
| Option 8220 (OPTIONS) | Char | Household age limit -- active; when the record exists, the limit is the control-queue value (offset 52, source label AgeLimit); when absent, the limit is zero |

#### 9A.3.13 SMS Batch List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| WSNUMB | Numeric | Student number (per-student record) |
| WSNAME | Char | Student name |
| WSADD1 | Char | Phone number used for this student |
| WSPOST | Char | Class number |
| WTRNUM | Numeric | School number |

#### 9A.3.14 SMS Batch Text (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| WFKYF1 | Char | Student number key |
| WFDAF1 | Char | Message prefix (template with the student's name inserted) |
| WFDAF2 | Char | Message suffix (contact name and number) |

### 9A.4 Relationship Descriptions

- **CLASS_MASTER -- COURSE_UNIT:** each class belongs to one course unit, looked up
  for the review screen header.
- **CLASS_MASTER -- STUDENT_ENROLLMENT -- STUDENT_MASTER:** the class's enrolled
  students come from the enrolment rows; each row references a student master
  record. Enrolments that have ended are excluded from the list.
- **STUDENT_DETAIL -- HOUSEHOLD_PHONE:** a student detail record carries a household
  number; the household phone file holds one or more household phone numbers with a
  relationship type; the first valid one is used as the fallback message number when
  the student's own number is unusable, or when the student is below the household
  age limit (BR-014).
- **CLASS_MASTER -- INVENTORY_CALENDAR:** the closing date must resolve to a day of
  week through the calendar; the resolved day is shown on screen and inserted into
  the message.
- **EXAM_GRADE -- SMS_BATCH_TEXT:** the exam grade description chosen on the entry
  screen is inserted into every per-student message.
- **SCHOOL_CONTACT -- SMS_BATCH_TEXT:** the selected school contact name and number
  form the signature part of every per-student message.
- **SMS_TEMPLATE -- SMS_BATCH_TEXT:** template 27 supplies the fixed wording of
  every per-student message.
- **STUDENT_MASTER -- SMS_BATCH_LIST -- SMS_BATCH_TEXT:** on acceptance, each
  selected student produces one batch detail record and one message text record,
  paired by student number; the controller passes both work files to the SMS sender.
- **SYSTEM_CONTROL -- SMS_BATCH_LIST:** the menu control / system option values gate
  the batch size (SMS balance) before acceptance.

### 9A.5 Key Design Notes

- The module is read-only against all master files; the only writes are the two work
  files (batch list and batch text) that carry the accepted batch to the SMS sender.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The household phone entity (SSTHHYL1) replaced the older household file (*STHHD)
  on 24/11/2022; the old file is retired in this module.
- The student list is a derived, in-session subfile (display file SCRN3), not a
  stored entity.
- The age limit option (8220) and its dependent rule (under-age student routed to
  the household number) are active in the staged code; the rule is effective only
  while the option 8220 record is defined and the student's birth date is present
  (otherwise the limit is zero and the rule cannot trigger).

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Class number must not be zero/blank after entry or search | 02 |
| V02 | Class must exist (else error with alphabetic class #) | 03 |
| V03 | User must be authorised for the school of the class | 01 |
| V04 | Closing date not blank; DDMMYYYY format; valid year range; >= system date | 05 / 06 / 07 |
| V05 | Closing date must exist in inventory calendar | 16 |
| V06 | Exam grade not blank; valid exam grade code | 12 / 13 |
| V07 | School contact phone and name must be present | 10 / 20 |
| V08 | Template 27 must exist and be active | 01* / 18 |
| V09 | Batch size must not exceed SMS balance | 08 |
| V10 | At least one student in list; at least one X-selected; Sel only X or blank | 09 / 09 / 15 |

\* Template-missing branch reuses message 01's text slot in the code.

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Exam closing date reminder request | Entry screen | Class + exam grade + closing date + school contact |
| SMS template (27) | MKTSMT | Fixed wording of the message |
| Exam grade | SGMGRDL1 | Grade description inserted in the message |
| School contact | MKTSTE | Sender name/number in the message |
| Class student | SSTMTML2 + SSTMSX + SSTMST (+ SSTHHYL1) | Recipient with a usable mobile number |
| Assembled message | in-session | Template + transaction data + student name |
| SMS batch | WRKLBL + WRKFIL | Per-student detail and text handed to SST895 |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SST956FM | Display | read/write | SCRN1 entry, SCRN2/SCRN3 list subfile, SCRN4 exit control |
| MENUCTL | Disk | read (chain) | Control values; SMS balance source (CTLQNV) |
| OPTIONE | Disk | read (chain 0183) | Balance switch |
| OPTIONS | Disk | read (chain 8220) | Household age limit source (active) |
| INVCAL | Disk | read (chain) | Day-of-week lookup for the closing date |
| SGMCLS | Disk | read (chain) | Class master (school, course unit, closing date) |
| SGMGRDL1 | Disk | read (chain) | Exam grade description |
| SGMCCU | Disk | read (chain) | Course unit code/description on the review screen |
| SSTMSX | Disk | read (chain) | Student name |
| SSTMST | Disk | read (chain) | Student phone, household number |
| SSTMTML2 | Disk | read (setll/read) | Student enrolments per class |
| SSTHHYL1 | Disk | read (setll/read) | Household phone numbers |
| *STHHD | Disk | (commented out, retired 24/11/2022) | Former household file |
| MKTSMT | Disk | read (chain 27) | SMS template text and status |
| MKTSTE | Disk | read (setll/read) | School SMS contacts |
| WRKLBL / WRKLBLL1 | Disk | update / read | Per-student batch detail (logical read on start-up) |
| WRKFIL | Disk | update / read | Per-student message text |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters class #, exam grade, closing date on SCRN1; Cmd02 (SGM602)
   feeds the class #, Cmd04 (SXM508) the exam grade, Cmd03 (SST862) the school
   contact; Cmd05/Cmd03 (SGM601) display class detail.
2. **Derivation:** class master -> course unit + run school; exam grade master ->
   grade description; inventory calendar + day table -> day of week for the closing
   date; system date via DATE10/DAT507.
3. **Validation:** date rules (SGM525/DAT506/DAT512 + INVCAL + TBLF04), school
   authority (SGM527), template (MKTSMT), contact (MKTSTE / SST862), balance
   (MENUCTL/OPTIONE), grade (SGMGRDL1).
4. **List build:** SSTMTML2 (enrolments) -> SSTMSX (name) -> SSTMST (phone,
   household) -> CHKMBL validity -> SSTHHYL1 fallback (GETHHY/GETTYP) -> SCRN3
   subfile rows.
5. **Output:** per-student WRKLBL + WRKFIL records -> controller -> SST895 (SMS
   send; behaviour "Unable to determine from source code.") -> work files zapped.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry screen

| Field (business) | Behaviour |
|---|---|
| Date / Time banner | System date and time (display only) |
| Template message preview | Fixed template 27 text (display only); template number not editable |
| Class number | Editable; Cmd02 search; Cmd05 view detail (after class found) |
| Exam grade (+ description) | Editable; Cmd04 search; description displayed |
| Closing date (+ day of week) | Editable; day-of-week shown once resolved |
| School contact # (Cmd03, after class found) | Editable; auto-filled when the school has one 'S' contact |
| Name appeared in SMS | Display; from the selected contact |
| Error line | Validation messages (section 10) |
| Notice | "all SMS sent will be logged"; user responsible for contents |
| Keys | Cmd01 Return, Cmd02 Search Class #, Cmd03 School Contact #, Cmd04 Search Exam Grade, Cmd05 View Class Detail, Cmd07 Accept |

### 14.2 SCRN2/SCRN3 -- Review/list screen

| Field (business) | Behaviour |
|---|---|
| Class number, course unit code + description | Display |
| Closing date (+ day of week) | Display (DD/MM/YYYY) |
| Exam grade + description | Display |
| Message preview | Full assembled message (display only) |
| Student rows (subfile, 9 per page) | Sel (X/blank, locked when not selectable), student #, name, enrolment start/end dates, mobile number, phone-from (Student/Father/Mother/Guardian) |
| Keys | Cmd01 Return, Cmd03 Class Details, Cmd07 Accept, Roll keys |

### 14.3 SCRN4 -- Exit control screen

Shows Return / Accept / Roll hints behind the list screen and carries the error
line.

## 15. Reports

No printer file is used by the staged program; the module produces no printed
report. The display file carries the PRINT keyword, but no print routine is invoked
in the staged source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SST956CL | School user authority check ('SCH', level 1, PRGNM 'SST956') | Available (CTLSRC) |
| 2 | MBRGET | SST956CL | Free work-file member name | Not found (staged stub only) |
| 3 | ADDMBR | SST956CL | Add members to WRKLBL, WRKFIL | Not found (staged stub only) |
| 4 | ADDLFMBR | SST956CL | Add logical member WRKLBLL1 | Not found (staged stub only) |
| 5 | SST956 | SST956CL | Main program | Available (SCSRC, staged) |
| 6 | SST895 | SST956CL | SMS sender (status 'OK' only) | Not found |
| 7 | ZAPMBR | SST956CL | Zap work-file members | Not found (staged stub only) |
| 8 | DATE10 | SST956 | System date (DDMMYYYY) | Available (CTLSRC) |
| 9 | DAT507 | SST956 | Date format conversion | Available (CTLSRC) |
| 10 | SGM525 | SST956 | DDMMYYYY calendar-date validation | Available (SCSRC) |
| 11 | DAT506 | SST956 | Date year-range validation | Available (CTLSRC) |
| 12 | DAT512 | SST956 | Date to century/YYMMDD conversion | Not found (staged stub only) |
| 13 | SXM508 | SST956 | Exam grade enquiry/search (Cmd 04) | Available (SCSRC) |
| 14 | SGM602 | SST956 | Class number search (Cmd 02) | Available (SCSRC) |
| 15 | SGM601 | SST956 | Class detail view (Cmd 05 / review Cmd 03) | Available (SCSRC) |
| 16 | SGM527 | SST956 | User school access authority check | Available (SCSRC) |
| 17 | SST862 | SST956 | School contact selection | Not found |
| 18 | CHKMBL | SST956 | Mobile number validity check | Not found |
| 19 | SST509 | SST956 | Age calculation from birth date + system date; called when the student's birth date is present (181224) | Available (SCSRC) |
| 20 | GETALP | SST956 | Numeric to alphabetic conversion | Available (CTLSRC) |
| 21 | TBLF04 | SST956 | Day-table lookup (SZDAYC) | Available (MMSRC) |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SST956FM | SCRN1, SCRN2 (SFLCTL), SCRN3 (SFL), SCRN4 | SST956 |

## 17. Error Handling

- All validation failures raise a numbered message (01-20, listed in section 9 of the
  companion wiki) on the error line and return the user to the current screen (GOTO
  SCR01 / SCR02); no data is lost on re-entry.
- The entry-point KA command exits with status 'NK'; the controller treats any
  non-'OK' status as "do not send" (it skips the SST895 call) and still performs
  cleanup (DLTOVR *ALL and ZAPMBR x3).
- There is no explicit error handling around the controller's utility calls
  (MBRGET/ADDMBR/ADDLFMBR/ZAPMBR); their failure modes are "Unable to determine
  from source code." (programs staged as stubs only).
- The SMS balance and empty-list checks act as pre-flight guards before the review
  screen is offered.

## 18. Security

- Entry gate: SGM580 ('SCH', minimum level 1, PRGNM 'SST956' -- the controller's own
  name; no program-name mismatch). The user's internal number and school number are
  passed into the program; a failed check ends the run at once (jump to ENDALL,
  before any work-file member is created).
- School scope: SGM527 re-check when the run school differs from the user's default
  school; only 'Y' continues. The field holding the authorised school number is not
  assigned in the staged listing (section 23.3).
- There is no user-identifiable authorisation embedded in the message; the sender
  identity is the school contact chosen on screen.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S618 To Remind Exam Closing Date] --> L2[Level 2: SST956CL controller]
    L2 --> L3a[SGM580 auth gate]
    L2 --> L3b[MBRGET member name]
    L2 --> L3c[ADDMBR work members]
    L2 --> L3d[ADDLFMBR logical member]
    L2 --> L3e[SST956 main program]
    L2 --> L3f[SST895 SMS sender, on OK only]
    L2 --> L3g[ZAPMBR cleanup]
    L3e --> L4a[DATE10 system date]
    L3e --> L4b[DAT507 date convert]
    L3e --> L4c[SGM602 class search]
    L3e --> L4d[SGM601 class detail]
    L3e --> L4e[SXM508 exam grade search]
    L3e --> L4f[SGM527 school authority]
    L3e --> L4g[SGM525 date format]
    L3e --> L4h[DAT506 year range]
    L3e --> L4i[DAT512 date convert]
    L3e --> L4j[SST862 contact select]
    L3e --> L4k[CHKMBL mobile check]
    L3e --> L4n[SST509 age calc]
    L3e --> L4l[GETALP alpha convert]
    L3e --> L4m[TBLF04 table lookup]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S618 | 1 |
| 2 | SST956CL | 1 |
| 3 | SGM580, MBRGET, ADDMBR, ADDLFMBR, SST956, SST895, ZAPMBR | 7 |
| 4 | DATE10, DAT507, SGM602, SGM601, SXM508, SGM527, SGM525, DAT506, DAT512, SST862, CHKMBL, SST509, GETALP, TBLF04 | 14 |

Note: SST509 (age calculation) is called from the student list build whenever the
student's birth date is present (BR-014); it is part of the live call hierarchy.

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S618] --> CLP[SST956CL controller]
    CLP --> A1[SGM580 auth]
    CLP --> A2[MBRGET]
    CLP --> A3[ADDMBR]
    CLP --> A4[ADDLFMBR]
    CLP --> P[SST956 main program]
    CLP --> A5[SST895 SMS sender]
    CLP --> A6[ZAPMBR]
    P --> B1[SGM602 class search]
    P --> B2[SGM601 class detail]
    P --> B3[SXM508 exam grade search]
    P --> B4[SGM527 school authority]
    P --> B5[SGM525 date format check]
    P --> B6[DAT506 year range check]
    P --> B7[DATE10 system date]
    P --> B8[DAT507 date convert]
    P --> B9[DAT512 date to century-date]
    P --> B10[SST862 contact select]
    P --> B11[CHKMBL mobile check]
    P --> B14[SST509 age calc]
    P --> B12[GETALP alpha convert]
    P --> B13[TBLF04 table lookup]
    P --> F1[SST956FM display file]
    P --> F2[work files WRKLBL, WRKFIL]
```

## 21. Logical Architecture

- **Presentation:** 5250 display screens (SCRN1 entry; SCRN2/3 overlay list with
  9-row subfile; SCRN4 control).
- **Business logic:** single OPM RPG program (SST956) implementing validation, list
  build, phone-number resolution, message assembly and batch preparation.
- **Control/orchestration:** OPM CL controller (SST956CL) owning authorisation,
  session work-file lifecycle, and the hand-off to the SMS sender.
- **Data:** read-only master data (class, exam grade, students, households, contacts,
  template, calendar) plus two session work files as the hand-off payload.
- **External:** SMS delivery performed by SST895 (not staged; logging asserted by
  the screen notice).

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- 852-line fixed-format OPM RPG with a long single main loop (GOTO/TAG based) plus
  6 subroutines (LDSFLE, GETPHN, GETALP, INTDTL, GETHHY, GETTYP); control flow is
  tag-based (SCR01/SCR02 loops) rather than subroutine decomposed.
- The student list build (LDSFLE) interleaves enrolment filtering, phone resolution
  and household fallback with multiple tags and indicators.
- The template check runs on every entry-screen pass (re-chain of the SMS template
  file), in addition to the start-up load.

### 23.2 Notable Patterns

- Controller-managed session work files (MBRGET/ADDMBR/ADDLFMBR/OVRDBF...ZAPMBR) as
  the hand-off payload to the SMS sender -- a shared pattern across the SST SMS
  family.
- Hardcoded SMS template number (27); the header note records the hardcoding
  explicitly.
- Indicator-driven screen field enablement (Cmd03/Cmd05 enabled only after a class
  is found; the message preview is displayed only after the first successful
  validation pass).
- Day-table lookups via TBLF04 (table SZDAYC) for the day-of-week description.
- The phone column on the student list is populated only for selectable rows;
  non-selectable rows show a blank phone.

### 23.3 Missing Documentation

- SST895, SST862, CHKMBL: not staged -- interfaces documented from call sites only.
- MBRGET, ADDMBR, ADDLFMBR, ZAPMBR, DAT512: staged as stubs/placeholders only --
  behaviour inferred from call sites.
- Business meaning of system option 0183 (present: balance is the control-queue
  value at offset 103; absent: balance forced to zero) is not documented in source.
- The household walk loop (lines 692-698) has no visible exit when a student has no
  valid household number (the "cannot select" indicator is cleared only on success
  in GETHHY); the runtime outcome for that case is "Unable to determine from source
  code."
- The field holding the authorised school number (compared against the user's
  default school to trigger the SGM527 re-check) is not assigned anywhere in the
  staged listing; the value actually used at run time is "Unable to determine from
  source code."

### 23.4 Commented-out / removed code

| Lines | Change marker | What was removed |
|---|---|---|
| CLP line 10 | (unmarked) | DCL &MSGTXT LEN(160) -- replaced by &MSGTX1/&MSGTX2 |
| F spec *STHHD (line 27) | 01122 | Old household file *STHHD (replaced by SSTHHYL1) |
| 658 | (unmarked) | Copy of the student number to a scratch field before validation |
| 693-696 | 01122 | Direct *STHHD household chain and DO/ENDDO pair (replaced by subroutine GETHHY) |

Note: the 18124-marked lines (F spec line 21, lines 39-40, 119-121, 637-649) and the
01122-marked lines 700-703 and 824 are not comments: the markers sit in columns 1-5
with column 7 blank, i.e. they are active change-marked code (age-limit rule
BR-014, no-number row handling, and the closing ENDIF of the Guardian branch in
GETTYP respectively).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SST956FM | Display file (staged) | Available (SCSRC) |
| SGMCLS | Class master | Available (SCSRC) |
| SGMCCU | Course unit master | Available (SCSRC) |
| SGMGRDL1 | Exam grade master | Available (SCSRC) |
| SSTMSX | Student master | Available (SCSRC) |
| SSTMST | Student detail | Available (SCSRC) |
| SSTMTML2 | Student class enrolment | Available (SCSRC) |
| SSTHHYL1 | Household phone lookup | Available (SCSRC) |
| *STHHD | Retired household file | Not found (not used; commented out) |
| MKTSMT | SMS template master | Available (SCSRC) |
| MKTSTE | School SMS contact | Available (SCSRC) |
| INVCAL | Inventory calendar | Available |
| MENUCTL | Menu control | Available (CTLSRC) |
| OPTIONE | System options (0183 balance switch) | Not found (definition not staged) |
| OPTIONS | System options (8220 household age limit) | Available |
| WRKLBL / WRKLBLL1 / WRKFIL | Session work files | Available (work files) |

(Physical file definitions are not staged in this module folder; availability marks
reflect the program family and the staged source tree. File layouts are documented
only where fields are referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (CTLSRC) |
| MBRGET | Not found (staged stub only) |
| ADDMBR | Not found (staged stub only) |
| ADDLFMBR | Not found (staged stub only) |
| SST956 | Available (SCSRC, staged) |
| SST895 | Not found |
| ZAPMBR | Not found (staged stub only) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| SGM525 | Available (SCSRC) |
| DAT506 | Available (CTLSRC) |
| DAT512 | Not found (staged stub only) |
| SXM508 | Available (SCSRC) |
| SGM602 | Available (SCSRC) |
| SGM601 | Available (SCSRC) |
| SGM527 | Available (SCSRC) |
| SST862 | Not found |
| CHKMBL | Not found |
| SST509 | Available (SCSRC; called when the student's birth date is present) |
| GETALP | Available (CTLSRC) |
| TBLF04 | Available (MMSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SST956FM | Available (SCSRC, staged) |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 19 external program calls (excluding SST956 itself): 11 Available (SGM580, DATE10,
  DAT507, SGM525, DAT506, SXM508, SGM602, SGM601, SGM527, GETALP, TBLF04) and 8 Not
  found (MBRGET, ADDMBR, ADDLFMBR, ZAPMBR, SST895, DAT512, SST862, CHKMBL). SST509 is
  staged and is invoked when the student's birth date is present (BR-014).
- 1 display file staged; 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST956CL.CLP | 52 | 01_SOURCE_FILE/SST956CL_To_Remind_Exam_Closing_Date/SST956CL.CLP |
| SST956.RPG | 852 | 01_SOURCE_FILE/SST956CL_To_Remind_Exam_Closing_Date/SST956.RPG |
| SST956FM.DSPF | 199 | 01_SOURCE_FILE/SST956CL_To_Remind_Exam_Closing_Date/SST956FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SST956CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, 'SST956') | _SUBPROGRAMS (SGM580.rpg; CTLSRC) |
| MBRGET | Free member name | _SUBPROGRAMS (placeholder stub only) |
| ADDMBR | Add WRKLBL/WRKFIL members | _SUBPROGRAMS (stub only) |
| ADDLFMBR | Add WRKLBLL1 logical member | _SUBPROGRAMS (stub only) |
| SST956 | Main program (9 parameters incl. returned status) | This module folder |
| SST895 | SMS sender (only when status 'OK') | Not found |
| ZAPMBR | Remove the 3 work-file members | _SUBPROGRAMS (stub only) |

### D.2 SST956 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date (DDMMYYYY) | CTLSRC (confirmed available) |
| DAT507 | DMY/YMD date conversions | CTLSRC (confirmed available) |
| SGM602 | Class number search (Cmd02) | 01_SOURCE_FILE/SGM602_Class_Master_Enquiry |
| SGM601 | Class detail view (Cmd05 / review Cmd03) | _SUBPROGRAMS (SGM601.rpg) |
| SXM508 | Exam grade enquiry/search (Cmd04) | 01_SOURCE_FILE/SXM508_Exam_Grade_Enquiry |
| SGM527 | School access authority check | _SUBPROGRAMS (SGM527.rpg) |
| SGM525 | DDMMYYYY format validation | _SUBPROGRAMS (SGM525.rpg) |
| DAT506 | Year-range validation | _SUBPROGRAMS (DAT506.rpg; CTLSRC family) |
| DAT512 | Date to century/YYMMDD | _SUBPROGRAMS (placeholder stub only; live path BIBASSRC/CTLSRC/DAT512) |
| SST862 | School contact selection | Not found |
| CHKMBL | Mobile number validity | Not found |
| SST509 | Age from birth date (called when birth date present, BR-014) | _SUBPROGRAMS (SST509.rpg) |
| GETALP | Numeric class # to alpha | _SUBPROGRAMS (GETALP.rpg) |
| TBLF04 | Day-table lookup (SZDAYC) | MMSRC (confirmed available) |
