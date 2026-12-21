# SST952 -- To Inform School Holiday - By Cls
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

**To Inform School Holiday - By Cls** (menu S617) allows a school administration user
to send an SMS to the students (or parents/guardians) of a class, informing them that
the school is on holiday for a given period. The user enters the class number and the
holiday From/To dates, confirms the school contact that signs the message, reviews the
system-built list of students whose enrolments fall within the holiday period and who
have a deliverable mobile number, selects the recipients, and accepts. The accepted
batch (per-student detail plus per-student message text) is written to temporary work
files and handed to the SMS sender program by the controller.

The message wording comes from a fixed SMS template (number 60, hardcoded). The
holiday period (From date with day of week, To date with day of week) is substituted
into the template, and the student's name is inserted per student. All SMS sent are
logged, and the user is reminded on screen that they are responsible for the message
contents.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST952CL.CLP | 54 | Controller: auth, work-file setup, call chain, cleanup |
| SST952.RPG | 949 | Main program: entry screen, validation, student list, batch build |
| SST952FM.DSPF | 210 | Display file: SCRN1 (entry), SCRN2 (subfile control), SCRN3 (subfile), SCRN4 (exit control) |

### 1.2 Scope

In scope: the controller call chain, entry and list screens, all validations, student
list build rules, phone-number selection rules (including the household age-limit
rule), SMS balance check, work-file batch build, and the hand-off to the SMS sender.
Out of scope / not traceable: the internal behaviour of SST895 (SMS sender) and of the
un-staged support programs (SGM525, DAT506, SST862, SST509, CHKMBL, MBRGET, ADDMBR,
ADDLFMBR, ZAPMBR) -- "Unable to determine from source code."

## 2. Program Overview

### 2.1 SST952CL (CLP, controller)

1. Retrieves the signed-in user profile (RTVUSRPRF).
2. Calls SGM580 with group 'SCH', the user profile, minimum level 1 (MINLVL variable
   initialised to 1), and program name 'SST952'. On a non-'OK' cancel code the program
   jumps to ENDALL and ends.
3. Creates a session work-file member (MBRGET), adds members to WRKLBL and WRKFIL
   (ADDMBR x2), adds a logical member WRKLBLL1 over WRKLBL (ADDLFMBR), and overrides
   all three files to the member with SHARE(*YES).
4. Calls SST952 with ten parameters: internal user number, default school number,
   message source, message type, source type, school (written back by the program as
   the send school), message text 1 (256), message text 2 (203), a 200-character text
   holder, and a two-character cancel code (returned).
5. If SST952 returns 'OK', calls SST895 with the message header fields (source, type,
   the school written back by SST952, reference, and the two message text fields) so
   the accepted batch in the overridden work files is sent.
6. Removes all file overrides (DLTOVR *ALL) and zaps the three work-file members
   (ZAPMBR x3), then ends.

### 2.2 SST952 (RPG, main program)

A fixed-format OPM display program. It:

- initialises message header fields ('1 ' source = by class number, 'SCH' type = from
  school, 'C' reference = student) and loads control values (menu control record,
  household age limit from system option 8220, SMS balance from menu control with the
  option 0183 switch, system date via DATE10/DAT507, hardcoded template 60);
- deletes any leftover records in the session work files;
- runs the entry screen loop (SCRN1) with all input validation (sections 3.1, 6, 10);
- builds the class student list into subfile SCRN3 (subroutine LDSFLE);
- on acceptance builds the review screen (SCRN2 + SCRN3), validates the selection, and
  on final Accept (Cmd07) writes per-student records to WRKLBL and WRKFIL and returns
  'OK'.

Subroutines: GETPHN (default single school contact), GETALP (numeric class # to
alpha), INTDTL (initialise subfile row), GETHHY (household phone from SSTHHYL1),
GETTYP (household relationship label).

### 2.3 SST952FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Entry: class #, school holiday From date, To date, school contact # and name, template message preview, error line. Keys: Cmd01 (Return), Cmd02 (search class #), Cmd03 (school contact #, after class entered), Cmd05 (view class detail, after class entered), Cmd07 (Accept -> review screen) |
| SCRN3 | Subfile (SFLSIZ 7 / SFLPAG 6 on SCRN2): Sel (X/check), student #, student name, enrolment start/end dates, mobile number, phone-from label |
| SCRN2 | Subfile control (overlay): class #, school name, course unit code + description, actual comm/end dates, day, start/end time, teacher #/name, message preview, error line. Keys: Cmd01 (Return to entry), Cmd03 (Class Details), Cmd07 (Accept, when list present), Roll keys |
| SCRN4 | Exit control screen shown behind the list screen (Return / Accept / Roll hints) |

## 3. Functional Specification

### 3.1 Entry Screen (SCRN1)

The screen shows the system date/time, the fixed template preview text ("The
following message will be sent to this class:"), and input fields: class number,
School Holiday From date, School Holiday To date, school contact number, and the name
that appears in the SMS. A notice states that all SMS sent are logged and that the
user is responsible for the message contents.

Sequence per screen entry:

1. Cmd01 (Return): end; the status remains non-'OK' and nothing is sent.
2. Cmd02 (Search Class #): opens the class number search (SGM602) for the user's
   school; the returned number fills the class field.
3. Holiday From date validation: not blank, valid DDMMYYYY (SGM525), valid year range
   (DAT506), on or after the system date (V04-V07).
4. Holiday To date validation: not blank, valid DDMMYYYY, valid year range, on or
   after the From date (V08-V11).
5. Both dates are converted to a century/date key (DAT512) and looked up in the
   inventory calendar for the day-of-week text; a miss sets the text to the
   placeholder 'DAT' without raising an error (BR-008).
6. Class validation: non-zero, must exist (else error with the alphabetic class #);
   school authority re-check (SGM527) when the class school differs from the default
   school. No class status check is performed.
7. On a newly resolved school: the school contact default is forced to be
   re-evaluated (GETPHN auto-default when the school has exactly one 'S' contact,
   otherwise the user is prompted via the contact selection; Cmd03 re-opens it).
8. Contact check: phone and name mandatory (V12).
9. Cmd05 (View Class Detail, enabled once a class is entered): opens the class detail
   view (SGM601).
10. Student list build (section 3.2) and balance/presence checks (V13-V14).
11. Message assembly: template parts with the holiday period substituted plus contact
    name and phone; preview displayed (BR-009).
12. Cmd07 (Accept): the list header is resolved (school name, course unit, actual
    dates, schedule day/time/teacher) and the review screen is shown.

### 3.2 Class Student List Build (subroutine LDSFLE)

For the selected class, the program reads the student class schedule (SSTMTML2) and,
per student:

- skips single-day enrolments (start = end) that have already passed (end date before
  the system date);
- skips enrolments that have ended (non-zero end date before the system date);
- skips enrolments whose end date (when non-zero) is before the holiday start date;
- skips enrolments whose start date is after the holiday end date (future-start
  students after the holiday);
- looks up the student name (SSTMSX) and the student detail (SSTMST); a student
  without a detail record is shown but locked (not selectable); the birth date feeds
  an age calculation (SST509);
- applies the household age-limit rule: a student younger than the household age
  limit (system option 8220, zero when absent) bypasses the student's own phone and
  is offered only through the household phone path (BR-013);
- determines the mobile number to be used:
  - if the student's own phone is present it must start with '+65' (the prefix is
    stripped) and pass the mobile validity check (CHKMBL); otherwise the row is not
    selectable;
  - if the student's phone is blank or unusable, the household phone file (SSTHHYL1)
    is walked in sequence; the first household number that starts with '+65' and
    passes the validity check is used, labelled by relationship (Father / Mother /
    Guardian); if none qualifies, the row is not selectable;
- marks the row selectable ('X') or locked, counts selectable students, and writes it
  to the subfile.

The selectable count is used for the SMS balance check (V13) and the non-empty-list
check (V14).

### 3.3 Review / List Screen (SCRN2 + SCRN3)

Shows the class header (class #, school name, course unit, actual comm/end dates,
day, start/end time, teacher), the full message preview, and the student subfile.

- Cmd01 (Return): back to the entry screen (nothing sent).
- Cmd03 (Class Details): re-open class detail (SGM601).
- Entry validation of the list: the subfile must have records (error 04), at least one
  student must be selectable (error 06), the Sel column must be 'X' or blank only
  (error 08, invalid values cleared), and at least one 'X' must remain (error 06).
- Cmd07 (Accept): for each 'X' row, writes a batch detail record to WRKLBL (student
  #, name, phone used, class #, school #, teacher name, class start/end times) and a
  message text record to WRKFIL (student # key, prefix with the student's name and
  the holiday period, suffix with the contact parts), then returns 'OK' and writes
  the class school back to the controller.

### 3.4 Controller Hand-Off

On 'OK' the controller calls SST895 (SMS sender) with the message header and the
overridden work files, including the school number written back by SST952;
sending/logging detail is "Unable to determine from source code." (SST895 not
staged). The controller then removes overrides and zaps the work file members.

## 4. Logical Application Structure

```
Menu S617
  +-- SST952CL (controller)
      +-- SGM580 .................. school user authority gate
      +-- MBRGET/ADDMBR/ADDLFMBR .. session work-file member setup
      +-- SST952 .................. main program
      |     +-- DATE10, DAT507 .... system date handling
      |     +-- SGM602 ............ class number search (Cmd02)
      |     +-- SGM601 ............ class detail view (Cmd05 / list Cmd03)
      |     +-- SGM527 ............ school access authority check
      |     +-- SGM525, DAT506 .... date format / year-range checks
      |     +-- DAT512 ............ date to century/YYMMDD key
      |     +-- SST862 ............ school contact selection (Cmd03)
      |     +-- SST509 ............ age calculation
      |     +-- CHKMBL ............ mobile number validity check
      |     +-- GETALP, TBLF04 .... alpha convert / day-table lookup
      +-- SST895 .................. SMS sender (only when status OK)
      +-- ZAPMBR x3 ............... work-file member cleanup
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school authority check.
Only an authorised user gets a session work-file member and the entry screen. The
program clears any leftover work-file records, loads the hardcoded template 60 text
(without checking that the template exists or is active), and displays the entry
screen. The user selects a class (typed or searched) and enters the holiday From/To
dates. The dates are validated for format, year range, and ordering (From on or after
today; To on or after From), and each is looked up in the inventory calendar for the
day-of-week text (a miss degrades the text to 'DAT' without an error). The class must
exist; if its school differs from the user's default school, school authority is
re-checked (SGM527). The school contact is auto-defaulted when unique or chosen via
the contact selection; phone and name are mandatory. The final message is assembled
(template parts with the holiday period substituted, plus contact name/phone) and
previewed. The student list is built from the class's enrolments inside the holiday
window, with a deliverable mobile number (student's own, else household; under-age
students go straight to the household path). If the batch fits the SMS balance and at
least one student is present, Cmd07 opens the review screen, where the user marks
students 'X' and accepts. Acceptance writes the per-student batch and message-text
records and returns 'OK' plus the class school; the controller then calls the SMS
sender and cleans up. Returning from the entry screen at any point ends the run
without sending.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S617 To Inform School Holiday - By Cls] --> B[Controller SST952CL]
    B --> C[SGM580 school user auth, level 1, program SST952]
    C --> D{Auth OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[Create and override per-session work file members]
    E --> F[Run SST952, clear old work file records]
    F --> G[Load hardcoded SMS template number 60, no status check]
    G --> H[Screen 1: enter class, holiday From date, To date]
    H --> I{Cmd 01 Return}
    I -- yes --> K[End with non-OK status, nothing sent]
    I -- no --> J{Holiday From date valid, in year range, on or after today}
    J -- no --> H
    J -- yes --> L{Holiday To date valid, in year range, on or after From}
    L -- no --> H
    L -- yes --> M[Look up both dates in inventory calendar for day-of-week text]
    M --> N{Class exists}
    N -- no --> H
    N -- yes --> O{User authorised for class school, SGM527 when not default school}
    O -- no --> H
    O -- yes --> P{School contact phone and name present}
    P -- no --> H
    P -- yes --> Q[Build final SMS text with holiday period, show preview]
    Q --> R[Build student list from enrolments inside holiday window, mark selectable rows]
    R --> S{Batch size within SMS balance and at least one student}
    S -- no --> H
    S -- yes --> T[Screen 2: review class header, message and student list]
    T --> U{Cmd 01 Return}
    U -- yes --> H
    U -- no --> V{At least one student selected with X}
    V -- no --> T
    V -- yes --> W[Cmd 07 Accept: write per-student batch list and message text records]
    W --> X[Return status OK and school to controller]
    X --> Y[Controller calls SST895 to send the SMS batch]
    Y --> AA[Remove overrides, zap work file members, end]
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Auth check returns 'OK' | SGM580 cancel code | controller ends (ENDALL) |
| D2 | Holiday From date non-blank, valid format, year range, >= system date | user input / SGM525 / DAT506 / system date | errors 12/13 + DAT506 text/16, re-enter |
| D3 | Holiday To date non-blank, valid, year range, >= From date | user input / SGM525 / DAT506 / From date | errors 14/15 + DAT506 text/17, re-enter |
| D4 | Date found in inventory calendar (day-of-week text) | DAT512 + INVCAL | day text set to 'DAT', no error, continue |
| D5 | Class # non-zero | user/search input | error 02, re-enter |
| D6 | Class exists | SGMCLS chain | error 03 with alphabetic class #, re-enter |
| D7 | User authorised for class school | SGM527 (only when class school differs from default) | error 01, re-enter |
| D8 | School contact phone and name present | GETPHN / SST862 result | errors 07 / 10, re-enter |
| D9 | Enrolment inside holiday window | SSTMTML2 start/end vs system date and holiday dates | student skipped |
| D10 | Student detail record exists | SSTMST chain | row shown, not selectable |
| D11 | Student age >= household age limit (option 8220) | SST509 age vs option value | household phone path forced |
| D12 | Own phone present, '+65' prefixed, valid per CHKMBL | SSTMST phone / CHKMBL | household phone path / not selectable |
| D13 | A valid household phone found | SSTHHYL1 walk / CHKMBL | row not selectable |
| D14 | Batch count <= SMS balance | count vs WBALN (menu control, option 0183 switch) | error 05, re-enter |
| D15 | At least one student present / selectable / selected | count checks | error 06, re-enter |
| D16 | Sel column is 'X' or blank only | subfile rows | error 08, value cleared |
| D17 | Final Accept (Cmd07 on list screen) | command key | re-enter |
| D18 | Status 'OK' returned to controller | CANCOD | controller skips SST895 |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 not 'OK' | Ended (no module run) |
| Authorising | SGM580 'OK' | Entry screen (work files prepared and cleared) |
| Entry screen | Cmd01 Return | Ended with non-'OK' status (nothing sent) |
| Entry screen | any validation failure | Entry screen (error shown) |
| Entry screen | all validations pass + Cmd07 | Review/list screen (header resolved) |
| Review/list screen | Cmd01 Return | Entry screen |
| Review/list screen | validation failure | Review/list screen (error shown) |
| Review/list screen | Cmd07 Accept | Batch prepared ('OK', school written back) |
| Batch prepared | controller calls SST895 | Sent (behaviour: Unable to determine from source code.) |
| Sent / Ended | controller cleanup | Ended (overrides removed, members zapped) |

## 8. Business Rules

(Embedded in full from `SST952-Business-Rules-Wiki.md`.)

### BR-001: School User Authentication Required
Before any module processing, the controller checks the signed-in user profile against
the school user authority table using the 'SCH' group at minimum access level 1 for
program name 'SST952'. If the check does not return 'OK', the controller exits
immediately and the module never runs.
Source: SST952CL.CLP lines 28-32.

### BR-002: A Temporary Per-Session Workspace Is Created and Removed
The controller creates a new work-file member for each session (via MBRGET, then
ADDMBR to the batch list file, ADDLFMBR to add the logical member, and ADDMBR to the
message text file) and overrides all three files to that member with share access.
After processing, all overrides are removed and the three members are zapped, so every
session starts clean and leaves no residue.
Source: SST952CL.CLP lines 35-41 and 49-52.

### BR-003: Leftover Records From A Previous Session Are Cleared
On start-up the program deletes all remaining records in the batch list logical file
and the message text file before the first screen is displayed, so a previously
interrupted session cannot contaminate the new batch.
Source: SST952.RPG lines 156-168.

### BR-004: SMS Template Number 60 Is Hardcoded, With No Existence Or Status Check
The module always uses SMS template number 60 (hardcoded; changed to 60 on 12/02/2025
per the program header). There is no on-screen template number field. The program
chains the template to load its text, but it performs no check that the template
exists and no check that its status is active: the error messages "Template Message is
not active, not allow to send." (09) and "Template Message does not exist." (11) are
defined in the program's message table but are never raised by the code. If the
template is absent, the message text parts remain blank and the assembled message is
effectively empty, yet the module can still proceed.
Source: SST952.RPG lines 174-209; message table lines 941, 943 (unused).

### BR-005: Class Must Exist (No Active-Status Check)
The class number must resolve to a class master record. If it cannot be found, the
user is shown the error "Class # ... does not exist!" with the class number converted
to its alphabetic form. Unlike the class-cancellation module, this module does not
check the class status field; any existing class record can be selected.
Source: SST952.RPG lines 364-381 (no status check present in code).

### BR-006: School Authorisation Is Re-checked For The Selected Class
The school of the selected class is resolved from the class master record. If it
differs from the user's default school (the one returned by the entry authorisation),
an explicit school access authority check (program SGM527) is run for the user against
that school. If the user is not authorised, the error "You are not authorised to send
sms for this class." is shown and the class cannot be used. When the school changes,
the school contact default is forced to be re-evaluated.
Source: SST952.RPG lines 384-403.

### BR-007: Holiday From/To Dates Are Mandatory And Date-Rule Validated
The School Holiday From date must not be blank, must be a valid DDMMYYYY calendar
date, must be within the allowed year range, and must be on or after the system date.
The To date must not be blank, must be a valid DDMMYYYY calendar date within the
allowed year range, and must be on or after the From date. Neither date is bounded by
the class's actual commencement/end dates.
Source: SST952.RPG lines 233-337.

### BR-008: Holiday Dates Are Looked Up In The Inventory Calendar (Display Only)
Each holiday date is converted to a century/date key and looked up in the inventory
calendar to obtain the day of week shown in the message. If a date is not found in the
calendar, the day-of-week text is set to the placeholder 'DAT' and no error is raised;
processing continues. The lookup therefore affects the message wording, not
eligibility.
Source: SST952.RPG lines 269-280 and 339-350.

### BR-009: The Holiday Period Is Inserted Into The Message In Place Of The Template's Fourth Text Part
The assembled message substitutes the template's fourth text part with the text
"From DD/MM/YYYY <day> To DD/MM/YYYY <day>" built from the validated holiday dates.
The full assembled message (all template parts plus the holiday period, the school
contact name and the contact phone) is displayed on the entry screen and again on the
list screen before the user can accept.
Source: SST952.RPG lines 289-296, 352-360 and 469-481.

### BR-010: School SMS Contact Must Exist And Be Confirmed
The message is attributed to a school contact (name and phone shown in the SMS). If
the school has exactly one contact of type 'S' in the school contact file, it is
auto-filled; otherwise the user is prompted to select one (Cmd 03, via program
SST862). Both the contact phone number and the contact/store name are mandatory. The
contact is re-defaulted whenever the run school changes.
Source: SST952.RPG lines 406-447; subroutine GETPHN (lines 821-839).

### BR-011: The Student List Is Built From Class Enrolments Inside The Holiday Window
The class student list is built from the student class schedule file for the selected
class. A student is skipped when:
- the enrolment is a single-day enrolment (start date = end date) that has already
  passed (end date before the system date);
- the enrolment has an end date before the system date (ended enrolment);
- the enrolment has a non-zero end date that is before the holiday start date (the
  enrolment ended before the holiday begins); or
- the enrolment start date is after the holiday end date (future start after the
  holiday).
These window filters were added on 25/08/2015.
Source: SST952.RPG lines 694-710; header 250815.

### BR-012: A Student Without A Detail Record Is Not Selectable
For each enrolled student the program looks up the student name (student index file)
and the student detail record. If the detail record cannot be found, the student row is
shown in the list but locked (not selectable).
Source: SST952.RPG lines 728-736; header 210125.

### BR-013: Under-Age Students Are Sent Via A Parent Or Guardian Number
The program calculates each student's age from the birth date (when present) via the
age calculation program and compares it with the household age limit held in system
option 8220 (default zero when the option record is absent, in which case the rule
never fires). A student younger than the household age limit bypasses the student's own
phone number entirely and is offered only through the household (parent or guardian)
phone path.
Source: SST952.RPG lines 129-133 (option read) and 737-751; header 210125.

### BR-014: A Student Is Selectable Only If A Valid Mobile Number Is Found
For each student the program looks for a deliverable mobile number:
- If the student's own phone number exists, it must carry the '+65' country prefix and
  pass the mobile number validity check; the '+65' prefix is stripped before use. A
  student number that is blank or does not qualify makes the row non-selectable.
- If the student's number is blank or unusable (or the student was routed to the
  household path by the age rule), the program walks the student's household phone
  records in sequence and uses the first household number that carries '+65' and
  passes the validity check; the contact source is labelled by relationship
  (Father / Mother / Guardian); if none qualifies, the row is not selectable.
- If a valid number is found, the row is marked selectable ('X') and counted toward
  the batch.
The household phone lookup was moved from the old household file (*STHHD) to the
household phone file (SSTHHYL1) on 28/11/2022; the old chain is commented out in the
source.
Source: SST952.RPG lines 752-809; subroutines GETHHY (lines 869-910) and GETTYP
(lines 914-926); headers 281122, 210125.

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
Source: SST952.RPG lines 125-127 (OPEN/CHAIN MENUCTL), 135-137 (CHAIN OPTIONE
0183; when found the count is the control-queue value at offset 103, when not
found the count is zeroed) and 457-462 (WCNT IFGT WBALN -> error 05).

### BR-016: At Least One Student Must Be Present And Selected
If no student qualifies for the class, the module reports "There is no record selected
for SMS to be sent." Before final acceptance at least one student row must be marked.
The selection column accepts only 'X' or blank; any other entry produces the error
"Pls use 'X' to select student." and is cleared.
Source: SST952.RPG lines 464-468 and 578-615, 669-673.

### BR-017: On Final Acceptance, Per-Student Records Are Written To The Work Files
When the user presses Accept on the list screen, for every student marked 'X' the
program writes a student detail record (student number, name, phone used, class
number, school number, teacher name, class start/end times) to the batch list file,
and a per-student message text record (student number key, prefix containing the
template parts and the student's name with the holiday period inserted, and the
suffix containing the contact name/phone parts) to the message text file. The program
then returns status 'OK' to the controller.
Source: SST952.RPG lines 635-674.

### BR-018: The Controller Hands An Accepted Batch To The SMS Sender
Only when SST952 returns 'OK' does the controller call program SST895 with the
message header fields (source '1 ' = by class number, type 'SCH' = from school,
reference 'C' = student, the two message text parts) and the school number that the
program wrote back (the school of the informed class). The sending/logging behaviour
inside SST895 is "Unable to determine from source code." (SST895 is not staged), but
the screen notice confirms that all sent SMS are logged.
Source: SST952CL.CLP lines 42-47; SST952.RPG lines 119-123 and 488.

### BR-019: Returning From Entry Cancels Without Sending
Cmd 01 (Return) on the entry screen ends the session with a blank (non-'OK') status;
no SMS is prepared or sent, and the controller skips the sender call. Cmd 01 from the
list screen returns to the entry screen without sending.
Source: SST952.RPG lines 219 and 568.

### BR-020: The List Screen Header Is Built From Master And Schedule Records
After the user presses Accept on the entry screen, the program resolves the school
name, the course unit code and description, and the class's actual commencement and
end dates (displayed in DD/MM/YYYY form) for the list screen header. The class
schedule row covering the system date (a row whose start and end dates straddle today)
is used to display the day of week, start/end time and teacher; if no dated row
qualifies, the teacher is recovered from the schedule lookup file, and the day/times
are shown blank. The day of week is translated through the day table.
Source: SST952.RPG lines 485-556.

### BR-021: Message Header Codes Are Fixed
The message header fields are initialised once at start-up and never edited on screen:
message source '1 ' (by class number), message type 'SCH' (from school), and source
type 'C' (student). The holiday message therefore always carries the student-level
reference.
Source: SST952.RPG lines 119-123.

### BR-022: All Sent SMS Are Logged And The User Is Responsible
The entry and list screens display a standing notice that all SMS sent are logged and
that the user is responsible for the message contents sent.
Source: SST952FM.DSPF lines 40-44 (SCRN1); notice repeated in the list screen layout.

## 9. User Stories

(Embedded in full from `SST952-User-Stories.md`.)

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can send school-holiday SMS.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, group 'SCH', minimum level 1, program 'SST952').
- If the check does not return 'OK', the controller ends immediately and no screen is
  shown.
- On success, my internal user number and default school number are available to the
  program.

### US-002 | Get a clean temporary workspace for every session
As a **school administration user**, I want each run to use its own temporary work
files that are cleared afterwards, so that a previous or interrupted run can never mix
data into my batch.
Acceptance criteria:
- The controller creates a new work-file member (batch list, its logical member, and
  message text) and overrides them before the program runs.
- The program deletes any leftover records in those files before the first screen.
- After the run (whether accepted or cancelled), overrides are removed and the
  members are zapped.

### US-003 | See the fixed SMS template wording before entering anything
As a **school administration user**, I want the exact message wording to be based on
the fixed school-holiday template, so that I know what students will receive.
Acceptance criteria:
- The module always loads SMS template number 60 (hardcoded in the program; there is
  no on-screen template field).
- The template preview text is displayed on the entry screen and again on the list
  screen.
- The program does not check that the template exists or is active (the corresponding
  error messages are defined but never raised); if the template is absent the message
  parts stay blank and the module can still proceed.

### US-004 | Pick a class by number or by searching
As a **school administration user**, I want to enter or search the class number, so
that I can target the correct class quickly.
Acceptance criteria:
- Cmd 02 opens the class number search (SGM602) for my school and fills the class
  field.
- The class must exist; otherwise the error shows the class number in alphabetic form.
- If the school of the class differs from my default school, my school access
  authority (SGM527) is checked and the unauthorised error appears when it fails.
- Cmd 05 opens the class detail view (SGM601); Cmd 03 (school contact selection) and
  Cmd 05 become available once a class has been entered.
- On the list screen the class header shows the school name, course unit, actual
  commencement/end dates, the scheduled day and start/end time, and the teacher.

### US-005 | Be validated on the holiday From/To dates
As a **school administration user**, I want invalid holiday dates rejected with a
clear message, so that students are never informed about an impossible holiday period.
Acceptance criteria:
- The School Holiday From date is mandatory, a valid DD/MM/YYYY date within the
  allowed year range, and on or after today.
- The School Holiday To date is mandatory, a valid DD/MM/YYYY date within the allowed
  year range, and on or after the From date.
- Both dates are looked up in the inventory calendar for the day-of-week text shown in
  the message; a date missing from the calendar degrades that text to the placeholder
  'DAT' without stopping the module.
- The holiday dates are not bounded by the class's actual commencement/end dates.

### US-006 | Choose the school contact that appears in the SMS
As a **school administration user**, I want the school contact (name and number) that
appears in the SMS to be correct, so that students see who the message is from.
Acceptance criteria:
- If my school has exactly one contact of type 'S' in the school contact file, it is
  filled in automatically.
- Cmd 03 opens the school contact selection (SST862) to change or pick the contact.
- Both the contact phone number and the contact/store name are mandatory; missing
  values produce the corresponding errors.
- When I switch to a different class school, the contact default is re-evaluated.

### US-007 | See the full message that will be sent
As a **school administration user**, I want to read the complete assembled message
before accepting, so that I can verify the holiday dates and the sender name.
Acceptance criteria:
- The preview combines the template text parts with the holiday period ("From
  DD/MM/YYYY day To DD/MM/YYYY day"), the contact name and the contact phone.
- The preview is shown on the entry screen once all validations pass, and again on the
  list screen.
- The screen reminds me that all sent SMS are logged and that I am responsible for the
  message contents.

### US-008 | See the list of class students in the holiday window with their mobile numbers
As a **school administration user**, I want a list of the class students whose
enrolments fall within the holiday period, with the mobile number that will be used,
so that I can judge who can actually receive the SMS.
Acceptance criteria:
- The list is built from the class's enrolments; students are skipped when their
  enrolment is a single-day enrolment already past, when the enrolment ended before
  the system date, when the enrolment end date is before the holiday start date, or
  when the enrolment start date is after the holiday end date.
- Each row shows student number, name, enrolment start and end dates, the mobile
  number to be used, and the phone source (Student, Father, Mother or Guardian).
- A row is selectable only if a valid mobile number was found: the student's own
  number (with '+65' prefix, prefix stripped before use) or, failing that, the first
  valid household number; the number must pass the mobile validity check.
- A student without a detail record is shown but not selectable.
- Rows without a valid number are shown but not selectable.

### US-009 | Have young students informed via a parent or guardian
As a **school administration user**, I want students below the household age limit to
be informed through a parent or guardian number, so that young students are reached
by their adults.
Acceptance criteria:
- The student's age is calculated from the birth date when present.
- The household age limit is taken from system option 8220 (zero when the option
  record is absent).
- A student younger than the limit bypasses the student's own phone and is offered
  only through the household phone path; the phone source is labelled Father, Mother
  or Guardian.

### US-010 | Select the students to be informed
As a **school administration user**, I want to mark exactly which students receive the
SMS, so that I can limit the batch.
Acceptance criteria:
- The selection column accepts 'X' (select) or blank only; any other character
  produces the selection error and is cleared.
- Cmd 03 on the list screen can re-open the class detail view.
- If no student is present in the list, or none is selected, the "no record selected"
  message is shown and acceptance is not possible.

### US-011 | Have the SMS balance checked before sending
As a **school administration user**, I want the batch size checked against the
available SMS count, so that sending is not attempted when the count is insufficient.
Acceptance criteria:
- If the number of selectable students exceeds the available SMS count, the
  insufficient-balance message is shown and I return to the entry screen.
- The available count is the control-queue value (offset 103) when system option
  0183 is present; it is zero (all sends blocked) when the record is absent.

### US-012 | Accept the batch and hand it to the SMS sender
As a **school administration user**, I want one Accept action to prepare and hand over
the whole batch, so that sending is a single controlled step.
Acceptance criteria:
- Cmd 07 (Accept) on the list screen writes, for every 'X' student, a batch detail
  record (student, name, phone used, class, school, teacher, class times) and a
  per-student final message text (template parts with the student's name and the
  holiday period, plus the contact parts).
- The program returns status 'OK' and the class school to the controller.
- The controller then calls the SMS sender program (SST895) with the message header
  and cleans up the temporary files. The sender's internal behaviour is "Unable to
  determine from source code." (SST895 is not staged).

### US-013 | Cancel out without sending anything
As a **school administration user**, I want to leave the module at any point without
sending, so that a mistaken entry cannot be dispatched.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the run with a non-'OK' status; no SMS is
  prepared or sent and the controller skips the sender call.
- Cmd 01 (Return) on the list screen goes back to the entry screen without sending.

## 9A. Embedded ERD (Business View)

(Full content of `SST952-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Class Master | SGMCLS | Class number | The class being informed; must exist |
| Class Schedule | SGMCLJ (lookup SGMCLJL1) | Class number | Scheduled day/time/teacher for the list header |
| Course Unit | SGMCCU | Course unit code | Course unit code/description on the list header |
| Teacher Master | STCMSX | Teacher number | Teacher name on the list header |
| Student Master | SSTMSX | Student number | Student name |
| Student Detail | SSTMST | Student number | Birth date, student phone, household number |
| Student Enrolment | SSTMTML2 | Class number | Which students are in the class (start/end dates) |
| Household Phone | SSTHHYL1 | Household number | Fallback phone numbers (Father/Mother/Guardian) |
| SMS Template | MKTSMT | Template number (60 fixed) | Message wording |
| School Contact | MKTSTE | School number | Sender name/number shown in the SMS |
| School Master | TBLSTR | School number | School name on the list header |
| Inventory Calendar | INVCAL | Century + date | Day-of-week text for the holiday dates |
| Menu Control | MENUCTL | Control key 1 | Control values; SMS balance source |
| System Options | OPTIONE / OPTIONS | Option key 0183 / 8220 | Balance switch; household age limit |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | Student number | Per-student batch detail written on acceptance |
| SMS Batch Text | WRKFIL | Student number | Per-student final message text written on acceptance |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ CLASS_MASTER : "has classes"
    CLASS_MASTER ||--o{ CLASS_SCHEDULE : "scheduled by"
    CLASS_MASTER ||--o| COURSE_UNIT : "belongs to"
    CLASS_MASTER ||--o{ STUDENT_ENROLLMENT : "enrols"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "taught by"
    CLASS_SCHEDULE }o--o| INVENTORY_CALENDAR : "day of week from"
    STUDENT_ENROLLMENT }o--|| STUDENT_MASTER : "for student"
    STUDENT_MASTER ||--o| STUDENT_DETAIL : "profiled in"
    STUDENT_DETAIL ||--o{ HOUSEHOLD_PHONE : "household phones"
    SCHOOL_MASTER ||--o{ SCHOOL_CONTACT : "contacted via"
    SMS_TEMPLATE ||--o{ SMS_BATCH_TEXT : "words the message"
    SCHOOL_CONTACT ||--o{ SMS_BATCH_TEXT : "signed by"
    STUDENT_MASTER ||--o{ SMS_BATCH_LIST : "receives"
    CLASS_MASTER ||--o{ SMS_BATCH_LIST : "holiday lesson of"
    SMS_BATCH_LIST ||--|| SMS_BATCH_TEXT : "texted with"
    SYSTEM_CONTROL ||--o{ SMS_BATCH_LIST : "balances the batch"
    SYSTEM_CONTROL ||--o| STUDENT_DETAIL : "age limit for"
    INVENTORY_CALENDAR ||--o{ SMS_BATCH_TEXT : "dates appear as"

    SCHOOL_MASTER {
        string SchoolName
        string SchoolNumber
    }
    CLASS_MASTER {
        string ClassNumber
        date ActualCommencementDate
        date ActualEndDate
        string CourseUnitCode
    }
    CLASS_SCHEDULE {
        string ClassNumber
        date ScheduleStartDate
        date ScheduleEndDate
        string ScheduledDay
        time StartTime
        time EndTime
        string TeacherNumber
    }
    COURSE_UNIT {
        string CourseUnitCode
        string CourseUnitName
        string CourseUnitDescription
    }
    TEACHER_MASTER {
        string TeacherNumber
        string TeacherName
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
        string TeacherName
        time ClassStartTime
        time ClassEndTime
    }
    SMS_BATCH_TEXT {
        string StudentNumber
        string MessagePrefix
        string MessageSuffix
    }
    SYSTEM_CONTROL {
        string SmsBalanceValue
        string HouseholdAgeLimit
        string BalanceSwitch
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Class Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | The class being informed (key) |
| SCLASD | Date | Actual commencement date (display only on the list header) |
| SCLAED | Date | Actual end date (display only on the list header) |
| STRNUM | Numeric | School of the class (drives the SGM527 re-check and contact default) |
| SGUNUM | Char | Course unit the class belongs to |

Note: the class status field is not read by this module; no active-status check is
performed.

#### 9A.3.2 Class Schedule (SGMCLJ, lookup SGMCLJL1)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Schedule rows for a class (key) |
| SCJSDT / SCJEDT | Date | Scheduled start/end of a schedule row; the row straddling the system date is used for the header |
| SCJSTI | Time | Scheduled start time (display on the list header) |
| SCJETI | Time | Scheduled end time (display on the list header) |
| SCJTCH | Numeric | Teacher number (also recovered via the SGMCLJL1 lookup when no dated row qualifies) |
| SCJDAY | Char | Day of week (translated via the day table) |

#### 9A.3.3 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | Char | Course unit code (key) |
| SGUSNM | Char | Course unit code/name shown on the list header |
| SGUDSC | Char | Course unit description shown on the list header |

#### 9A.3.4 Teacher Master (STCMSX)

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric | Teacher (key) |
| STASNM | Char | Teacher name shown on the list header |

#### 9A.3.5 Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | Numeric | Student number (key) |
| SSNAME | Char | Student name inserted into the per-student message |

#### 9A.3.6 Student Detail (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | Numeric | Student number (key) |
| SSBDAT | Date | Birth date (age calculation via SST509; feeds the household age-limit rule) |
| SSPAGR | Char | Student/parent phone number (must start with +65 to be usable) |
| SSHHDN | Char | Household number (links to household phones) |

A student whose detail record is missing is shown in the list but not selectable.

#### 9A.3.7 Student Enrolment (SSTMTML2)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Class the student is enrolled in (key) |
| SSNUMB | Numeric | Student number |
| SSMCSD | Date | Enrolment start date (students starting after the holiday end date are skipped) |
| SSMCED | Date | Enrolment end date (ended enrolments and enrolments ending before the holiday start date are skipped) |

#### 9A.3.8 Household Phone (SSTHHYL1)

| Field | Type | Business meaning |
|---|---|---|
| SSHHDN | Char | Household number (key) |
| SHYHPN | Char | Household phone number (must start with +65 to be usable) |
| SHYTYP | Char | Relationship: F = Father, M = Mother, G = Guardian (labelled in the list) |

The old household file (*STHHD) is retired in this module (file spec retained, chain
commented out on 28/11/2022).

#### 9A.3.9 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| SMTNUM | Numeric | Template number; the module hardcodes 60 (key) |
| SMTTXT | Char | Message text (split into parts MSG00..MSG05 and MSG10..MSG12 in the program) |

The program does not read or check a template status field; no status field is
referenced in the staged source.

#### 9A.3.10 School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| STETYP | Char | Contact type; 'S' = school SMS contact |
| STEP HN | Char | Contact phone number (appears in the SMS) |
| STENAM | Char | Contact/store name (appears in the SMS) |

#### 9A.3.11 School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| STRNAM | Char | School name shown on the list header |

#### 9A.3.12 Inventory Calendar (INVCAL)

| Field | Type | Business meaning |
|---|---|---|
| DATCEN + DATBAK | Numeric | Century + YYMMDD date (key; built via DAT512) |
| DATDAY | Char | Day of week for the date; a miss sets the message text to the placeholder 'DAT' (no error) |

#### 9A.3.13 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| CTLQNV | Numeric | Control-queue value; the available SMS count taken when system option 0183 is present (offset 103) |

#### 9A.3.14 System Options (OPTIONE, OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option 0183 (OPTIONE) | Char | When the record exists, the SMS balance is the control-queue value (offset 103); when absent, the balance is forced to zero |
| Option 8220 (OPTIONS) | Char | Household age limit (CTLQNV); students younger than this are sent via the household number (zero when the record is absent) |

#### 9A.3.15 SMS Batch List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| WSNUMB | Numeric | Student number (per-student record) |
| WSNAME | Char | Student name |
| WSADD1 | Char | Phone number used for this student |
| WSPOST | Char | Class number |
| WTRNUM | Numeric | School number |
| WSADD2 | Char | Teacher name |
| WGUNUM / WGCNUM | Time | Class start / end time (from the schedule row shown on the list header) |

#### 9A.3.16 SMS Batch Text (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| WFKYF1 | Char | Student number key |
| WFDAF1 | Char | Message prefix (template parts with the student's name inserted and the holiday period in place of the fourth part) |
| WFDAF2 | Char | Message suffix (template lead-in, contact name, contact phone, closing text) |

### 9A.4 Relationship Descriptions

- **SCHOOL_MASTER -- CLASS_MASTER:** a school has many classes; the class master
  record identifies the class, its school (used for the authority re-check), its
  actual commencement/end dates (display only) and its course unit.
- **CLASS_MASTER -- CLASS_SCHEDULE:** a class has one or more schedule rows carrying
  the day of week, start/end times and teacher; the module displays the row
  straddling the system date in the list header (teacher fallback via SGMCLJL1).
- **CLASS_MASTER -- COURSE_UNIT:** each class belongs to one course unit, looked up
  for the list header.
- **CLASS_SCHEDULE -- TEACHER_MASTER:** the schedule's teacher number resolves to the
  teacher name shown on the list header and written into the batch list on
  acceptance.
- **CLASS_MASTER -- STUDENT_ENROLLMENT -- STUDENT_MASTER:** the class's students come
  from the enrolment rows filtered to the holiday window; each row references a
  student master record for the name.
- **STUDENT_DETAIL -- HOUSEHOLD_PHONE:** a student detail record carries a household
  number; the household phone file holds one or more phone numbers with a
  relationship type; the first valid one is used when the student's own number is
  absent or unusable, or always for students below the household age limit.
- **SCHOOL_MASTER -- SCHOOL_CONTACT:** a school's 'S'-type contacts are the candidates
  for the sender name/number in the SMS; a single contact is auto-filled.
- **INVENTORY_CALENDAR -- SMS_BATCH_TEXT:** both holiday dates resolve to a day of
  week through the calendar; the resolved day text appears in the assembled message.
- **SMS_TEMPLATE -- SMS_BATCH_TEXT:** template 60 supplies the fixed wording of every
  per-student message; its fourth text part is replaced by the holiday period.
- **STUDENT_MASTER -- SMS_BATCH_LIST -- SMS_BATCH_TEXT:** on acceptance, each selected
  student produces one batch detail record and one message text record, paired by
  student number; the controller passes both work files to the SMS sender.
- **SYSTEM_CONTROL -- SMS_BATCH_LIST / STUDENT_DETAIL:** the menu control (with the
  option 0183 switch) balances the batch; the option 8220 age limit steers the
  per-student phone resolution.

### 9A.5 Key Design Notes

- The module is read-only against all master files; the only writes are the two work
  files (batch list and batch text) that carry the accepted batch to the SMS sender.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The household phone entity (SSTHHYL1) replaced the old household file (*STHHD) in
  this module on 28/11/2022; the old chain is commented out in the source.
- The student list is a derived, in-session subfile (display file SCRN3), not a
  stored entity.
- There is no operating-hours entity in this module (no time is entered; only a date
  range), unlike the related class-cancellation module.
- The SMS template entity has no status check in this module: the template is loaded
  by number only, and the dormant error messages for a missing/inactive template are
  never raised.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Class number must not be zero/blank after entry or search | 02 |
| V02 | Class must exist (else error with alphabetic class #) | 03 |
| V03 | User must be authorised for the school of the class (when not the default school) | 01 |
| V04 | Holiday From date not blank | 12 |
| V05 | Holiday From date must be a valid DDMMYYYY date | 13 |
| V06 | Holiday From date within the allowed year range | text from DAT506 |
| V07 | Holiday From date must be on or after the system date | 16 |
| V08 | Holiday To date not blank | 14 |
| V09 | Holiday To date must be a valid DDMMYYYY date | 15 |
| V10 | Holiday To date within the allowed year range | text from DAT506 |
| V11 | Holiday To date must be on or after the From date | 17 |
| V12 | School contact phone and name must be present | 07 / 10 |
| V13 | Batch size must not exceed SMS balance | 05 |
| V14 | At least one student in list; at least one X-selected; Sel only X or blank | 06 / 06 / 08 |

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| School holiday notification request | Entry screen | Class + holiday From/To dates |
| SMS template (60) | MKTSMT | Fixed wording of the message |
| School contact | MKTSTE | Sender name/number in the message |
| Class student (in holiday window) | SSTMTML2 + SSTMSX + SSTMST (+ SSTHHYL1) | Recipient with a usable mobile number |
| Assembled message | in-session | Template + holiday period + contact + student name |
| SMS batch | WRKLBL + WRKFIL | Per-student detail and text handed to SST895 |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SST952FM | Display | read/write | SCRN1 entry, SCRN2/SCRN3 list subfile, SCRN4 exit control |
| MENUCTL | Disk | read (chain) | Control values; SMS balance source (CTLQNV) |
| OPTIONE | Disk | read (chain 0183) | Balance switch |
| OPTIONS | Disk | read (chain 8220) | Household age limit |
| TBLSTR | Disk | read (chain) | School name |
| INVCAL | Disk | read (chain) | Day-of-week text for the holiday dates |
| SGMCLS | Disk | read (chain) | Class master (school, actual dates, course unit) |
| SGMCLJ | Disk | read (setll/read) | Class schedule (day, times, teacher) |
| SGMCLJL1 | Disk | read (chain) | Class schedule lookup (teacher fallback) |
| SGMCCU | Disk | read (chain) | Course unit code/description |
| STCMSX | Disk | read (chain) | Teacher name |
| SSTMSX | Disk | read (chain) | Student name |
| SSTMST | Disk | read (chain) | Student birth date, phone, household number |
| SSTMTML2 | Disk | read (setll/read) | Student enrolments per class |
| SSTHHYL1 | Disk | read (setll/read) | Household phone numbers |
| *STHHD | Disk | (file spec retained; chain commented out, retired 28/11/2022) | Former household file |
| MKTSMT | Disk | read (chain 60) | SMS template text (no status check) |
| MKTSTE | Disk | read (setll/read) | School SMS contacts |
| WRKLBL / WRKLBLL1 | Disk | update / read | Per-student batch detail (logical read on start-up) |
| WRKFIL | Disk | update / read | Per-student message text |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters class #, holiday From date and To date on SCRN1; Cmd02
   (SGM602) feeds the class # and Cmd03 (SST862) feeds the contact; Cmd05/Cmd03
   (SGM601) display class detail.
2. **Derivation:** class master -> course unit + school name + actual dates (display
   only); class schedule -> day/times/teacher for the list header; system date via
   DATE10/DAT507; day-of-week text via DAT512 + INVCAL.
3. **Validation:** date rules (SGM525/DAT506), school authority (SGM527), contact
   (MKTSTE / SST862), balance (MENUCTL/OPTIONE).
4. **List build:** SSTMTML2 (enrolments in the holiday window) -> SSTMSX (name) ->
   SSTMST (birth date via SST509, phone, household) -> age-limit routing -> CHKMBL
   validity -> SSTHHYL1 fallback (GETHHY/GETTYP) -> SCRN3 subfile rows.
5. **Output:** per-student WRKLBL + WRKFIL records -> controller (with the school
   written back) -> SST895 (SMS send; behaviour "Unable to determine from source
   code.") -> work files zapped.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry screen

| Field (business) | Behaviour |
|---|---|
| Date / Time banner | System date and time (display only) |
| Template message preview | Fixed template 60 text (display only); no template number field |
| Class number | Editable; Cmd02 search; Cmd03/Cmd05 enabled once a class is entered |
| School Holiday From date | Editable (DD/MM/YYYY edit word); validated per V04-V07 |
| School Holiday To date | Editable (DD/MM/YYYY edit word); validated per V08-V11 |
| School contact # (Cmd03, after class entered) | Display/auto-filled; auto-filled when the school has one 'S' contact |
| Name appeared in SMS | Display; from the selected contact (highlighted) |
| Error line | Validation messages (section 10) |
| Notice | "all SMS sent will be logged"; user responsible for contents |
| Keys | Cmd01 Return, Cmd02 Search Class #, Cmd03 School Contact #, Cmd05 View Class Detail, Cmd07 Accept |

### 14.2 SCRN2/SCRN3 -- Review/list screen

| Field (business) | Behaviour |
|---|---|
| Class number, school name | Display |
| Course unit code + description | Display |
| Actual commencement / end dates | Display (DD/MM/YYYY) |
| Day, start/end time, teacher #/name | Display (from the class schedule row straddling today; teacher fallback via lookup) |
| Message preview | Full assembled message (display only) |
| Student rows (subfile, 7 per page) | Sel (X/blank, locked when not selectable), student #, name, enrolment start/end dates, mobile number, phone-from (Student/Father/Mother/Guardian) |
| Keys | Cmd01 Return, Cmd03 Class Details, Cmd07 Accept, Roll keys |

### 14.3 SCRN4 -- Exit control screen

Shows Return / Accept / Roll hints behind the list screen.

## 15. Reports

No printer file is used by the staged program; the module produces no printed report.
The display file carries the PRINT keyword, but no print routine is invoked in the
staged source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SST952CL | School user authority check ('SCH', level 1, PRGNM 'SST952') | Available (CTLSRC) |
| 2 | MBRGET | SST952CL | Free work-file member name | Not found (staged stub only) |
| 3 | ADDMBR | SST952CL | Add members to WRKLBL, WRKFIL | Not found (staged stub only) |
| 4 | ADDLFMBR | SST952CL | Add logical member WRKLBLL1 | Not found (staged stub only) |
| 5 | SST952 | SST952CL | Main program | Available (staged) |
| 6 | SST895 | SST952CL | SMS sender (status 'OK' only) | Not found |
| 7 | ZAPMBR | SST952CL | Zap work-file members (x3) | Not found (staged stub only) |
| 8 | DATE10 | SST952 | System date (DDMMYYYY) | Available (CTLSRC) |
| 9 | DAT507 | SST952 | DMY/YMD date conversion | Available (CTLSRC) |
| 10 | SGM525 | SST952 | DDMMYYYY calendar-date validation | Not found |
| 11 | DAT506 | SST952 | Date year-range validation | Not found |
| 12 | DAT512 | SST952 | Date to century/YYMMDD conversion | Available |
| 13 | SST862 | SST952 | School contact selection | Not found |
| 14 | SGM602 | SST952 | Class number search | Available |
| 15 | SGM601 | SST952 | Class detail view | Available |
| 16 | SGM527 | SST952 | User school access authority check | Available |
| 17 | SST509 | SST952 | Age calculation | Not found |
| 18 | CHKMBL | SST952 | Mobile number validity check | Not found |
| 19 | GETALP | SST952 | Numeric class # to alpha | Available (CTLSRC) |
| 20 | TBLF04 | SST952 | Day-table lookup (SZDAYC) | Available (MMSRC) |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SST952FM | SCRN1, SCRN2 (SFLCTL), SCRN3 (SFL), SCRN4 | SST952 |

## 17. Error Handling

- All validation failures raise a numbered message (01-17, listed in section 10 of the
  wiki) on the error line and return the user to the current screen (GOTO SCR01 /
  SCR02); no data is lost on re-entry.
- The entry-point KA command exits with a blank (non-'OK') status; the controller
  treats any non-'OK' status as "do not send" (it skips the SST895 call) and still
  performs cleanup.
- There is no explicit error handling around the controller's utility calls
  (MBRGET/ADDMBR/ZAPMBR); their failure modes are "Unable to determine from source
  code." (programs not staged).
- There is no template existence/status guard: the dormant messages 09 and 11 are
  never raised (see BR-004).
- The SMS balance and empty-list checks act as pre-flight guards before the review
  screen is offered.

## 18. Security

- Entry gate: SGM580 ('SCH', minimum level 1, PRGNM 'SST952' -- matching the main
  program name; no program-name mismatch). The user's internal number and school
  number are passed into the program; a failed check ends the run at once.
- School scope: SGM527 re-check when the class school differs from the default school.
- No user-identifiable authorisation is embedded in the message; the sender identity
  is the school contact chosen on screen.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S617 To Inform School Holiday - By Cls] --> L2[Level 2: SST952CL controller]
    L2 --> L3a[SGM580 auth gate]
    L2 --> L3b[MBRGET member name]
    L2 --> L3c[ADDMBR work members]
    L2 --> L3d[ADDLFMBR logical member]
    L2 --> L3e[SST952 main program]
    L2 --> L3f[SST895 SMS sender, on OK only]
    L2 --> L3g[ZAPMBR cleanup]
    L3e --> L4a[DATE10 system date]
    L3e --> L4b[DAT507 date convert]
    L3e --> L4c[SGM602 class search]
    L3e --> L4d[SGM601 class detail]
    L3e --> L4e[SGM527 school authority]
    L3e --> L4f[SGM525 date format]
    L3e --> L4g[DAT506 year range]
    L3e --> L4h[DAT512 date convert]
    L3e --> L4i[SST862 contact select]
    L3e --> L4j[SST509 age calc]
    L3e --> L4k[CHKMBL mobile check]
    L3e --> L4l[GETALP alpha convert]
    L3e --> L4m[TBLF04 table lookup]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S617 | 1 |
| 2 | SST952CL | 1 |
| 3 | SGM580, MBRGET, ADDMBR, ADDLFMBR, SST952, SST895, ZAPMBR | 7 |
| 4 | DATE10, DAT507, SGM602, SGM601, SGM527, SGM525, DAT506, DAT512, SST862, SST509, CHKMBL, GETALP, TBLF04 | 13 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S617] --> CLP[SST952CL controller]
    CLP --> A1[SGM580 auth]
    CLP --> A2[MBRGET]
    CLP --> A3[ADDMBR]
    CLP --> A4[ADDLFMBR]
    CLP --> P[SST952 main program]
    CLP --> A5[SST895 SMS sender]
    CLP --> A6[ZAPMBR]
    P --> B1[SGM602 class search]
    P --> B2[SGM601 class detail]
    P --> B3[SGM527 school authority]
    P --> B4[SGM525 date format check]
    P --> B5[DAT506 year range check]
    P --> B6[DATE10 system date]
    P --> B7[DAT507 date convert]
    P --> B8[DAT512 date to century-date]
    P --> B9[SST862 contact select]
    P --> B10[SST509 age calc]
    P --> B11[CHKMBL mobile check]
    P --> B12[GETALP alpha convert]
    P --> B13[TBLF04 table lookup]
    P --> F1[SST952FM display file]
    P --> F2[work files WRKLBL, WRKFIL]
```

## 21. Logical Architecture

- **Presentation:** 5250 display screens (SCRN1 entry; SCRN2/3 overlay list with 7-row
  subfile; SCRN4 control).
- **Business logic:** single OPM RPG program (SST952) implementing validation, list
  build, phone-number resolution (including the household age-limit rule), message
  assembly and batch preparation.
- **Control/orchestration:** OPM CL controller (SST952CL) owning authorisation,
  session work-file lifecycle, and the hand-off to the SMS sender.
- **Data:** read-only master data (class, schedule, students, households, contacts,
  template, calendar) plus two session work files as the hand-off payload.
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

- 949-line fixed-format OPM RPG with a long single main loop (GOTO/TAG based) plus 5
  subroutines; control flow is tag-based (SCR01/SCR02 loops) rather than subroutine
  decomposed.
- The repeated From/To validation blocks are near-duplicates (separate error numbers,
  same SGM525/DAT506/DAT512/INVCAL sequence).
- The student list build (LDSFLE) interleaves enrolment-window filtering, age-limit
  routing, phone resolution and household fallback with multiple tags and
  indicators.

### 23.2 Notable Patterns

- Controller-managed session work files (MBRGET/ADDMBR/OVRDBF...ZAPMBR) as the
  hand-off payload to the SMS sender -- a shared pattern across the SST SMS family.
- Hardcoded SMS template number (60) with no existence or status guard, in contrast to
  the class-cancellation module which validates template 15's active status.
- The class school is written back to the controller (output parameter) and reused as
  the sender's school argument.
- Indicator-driven screen field enablement (Cmd03/Cmd05 and highlights only after a
  class has been entered).
- Day-table lookups via TBLF04 (table SZDAYC) for day-of-week descriptions.
- Message header codes fixed at start-up: source '1 ' (by class number), type 'SCH'
  (from school), reference 'C' (student).

### 23.3 Missing Documentation

- SST895, SST862, SGM525, DAT506, SST509, CHKMBL, MBRGET, ADDMBR, ADDLFMBR, ZAPMBR:
  not staged -- interfaces documented from call sites only.
- Business meaning of system option 0183 (present: the SMS balance is the
  control-queue value at offset 103; absent: the balance is forced to zero) and
  option 8220 (household age limit) is not documented in source beyond the call
  sites.
- Physical file layouts (key fields, lengths) are not staged; they are documented
  only where referenced in the staged RPG.

### 23.4 Modification History (commented-out / removed code)

Program header change log:

| Date | Author | Change |
|---|---|---|
| 18/07/2012 | JANICE TAY (TAYLH) | Program written |
| 210812 | TAYLH | Initialise MSG08 and WMHTX1 |
| 250815 | TAYLH | Skip students whose enrolment end date is before the holiday start date; skip future start dates after the holiday end date |
| 281122 | TAYLH | Change household phone read from *STHHY/*STHHD to SSTHHYL1 |
| 210125 | TAYLH | If age is below the household limit, send to parent or guardian; student without a detail record is not selectable |
| 120225 | TAYLH | Change message template number to 60 |

Commented-out code (column 7 = '*'):

| Lines | Change marker | What was removed |
|---|---|---|
| CLP line 10 | (unmarked) | Earlier 160-length message text variable (&MSGTXT); superseded by the 256 and 203 text variables |
| 794-797 | 281122 | Direct chain to the old household file (*STHHD); replaced by the GETHHY subroutine over SSTHHYL1 |
| 426 | (unmarked) | Alternate contact-phone check conditioned on the default flag (WFIRST ANDEQ 'N'); the mandatory check now always applies |
| 760 | (unmarked) | Alternate phone copy to a scratch field before validation; superseded by the direct copy used today |

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SST952FM | Display file (staged) | Available |
| SGMCLS | Class master | Available (SCSRC family, read-only use) |
| SGMCLJ / SGMCLJL1 | Class schedule | Available (SCSRC family, read-only use) |
| SGMCCU | Course unit | Available (SCSRC family, read-only use) |
| STCMSX | Teacher master | Available (SCSRC family, read-only use) |
| SSTMSX | Student master | Available (SCSRC family, read-only use) |
| SSTMST | Student detail | Available (SCSRC family, read-only use) |
| SSTMTML2 | Student class schedule | Available (SCSRC family, read-only use) |
| SSTHHYL1 | Household phone lookup | Available (SCSRC family, read-only use) |
| *STHHD | Retired household file | Not used (chain commented out) |
| MKTSMT | SMS template master | Available (SCSRC family, read-only use) |
| MKTSTE | School SMS contact | Available (SCSRC family, read-only use) |
| TBLSTR | School master | Available |
| INVCAL | Inventory calendar | Available (read-only use) |
| MENUCTL | Menu control | Available (CTLSRC) |
| OPTIONE / OPTIONS | System options | Available (read-only use) |
| WRKLBL / WRKLBLL1 / WRKFIL | Session work files | Available (work files) |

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
| SST952 | Available (staged) |
| SST895 | Not found |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| SGM525 | Not found |
| DAT506 | Not found |
| DAT512 | Available |
| SST862 | Not found |
| SGM602 | Available |
| SGM601 | Available |
| SGM527 | Available |
| SST509 | Not found |
| CHKMBL | Not found |
| GETALP | Available (CTLSRC) |
| TBLF04 | Available (MMSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SST952FM | Available (staged) |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 20 external program calls: 10 Available (SGM580, SST952, DATE10, DAT507, DAT512,
  SGM602, SGM601, SGM527, GETALP, TBLF04) and 10 Not found (MBRGET, ADDMBR, ADDLFMBR,
  ZAPMBR, SST895, SGM525, DAT506, SST862, SST509, CHKMBL).
- 1 display file staged; 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST952CL.CLP | 54 | 01_SOURCE_FILE/SST952CL_To_Inform_School_Holiday_By_Cls/SST952CL.CLP |
| SST952.RPG | 949 | 01_SOURCE_FILE/SST952CL_To_Inform_School_Holiday_By_Cls/SST952.RPG |
| SST952FM.DSPF | 210 | 01_SOURCE_FILE/SST952CL_To_Inform_School_Holiday_By_Cls/SST952FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SST952CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, 'SST952') | CTLSRC (confirmed available) |
| MBRGET | Free member name | Not found (staged stub only) |
| ADDMBR | Add WRKLBL/WRKFIL members | Not found (staged stub only) |
| ADDLFMBR | Add WRKLBLL1 logical member | Not found (staged stub only) |
| SST952 | Main program (10 parameters incl. returned status and school) | This module folder |
| SST895 | SMS sender (only when status 'OK') | Not found |
| ZAPMBR | Remove the 3 work-file members | Not found (staged stub only) |

### D.2 SST952 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date (DDMMYYYY) | CTLSRC (confirmed available) |
| DAT507 | DMY/YMD date conversions | CTLSRC (confirmed available) |
| SGM602 | Class number search (Cmd02) | Available (SCSRC family) |
| SGM601 | Class detail view (Cmd05 / list Cmd03) | Available (SCSRC family) |
| SGM527 | School access authority check | Available (SCSRC family) |
| SGM525 | DDMMYYYY format validation | Not found |
| DAT506 | Year-range validation | Not found |
| DAT512 | Date to century/YYMMDD | Available |
| SST862 | School contact selection | Not found |
| SST509 | Age from birth date | Not found |
| CHKMBL | Mobile number validity | Not found |
| GETALP | Numeric class # to alpha | CTLSRC (confirmed available) |
| TBLF04 | Day-table lookup (SZDAYC) | MMSRC (confirmed available) |
