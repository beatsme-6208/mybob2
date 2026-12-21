# SST896 -- To Inform Class Cancel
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

**To Inform Class Cancel** (menu S606) allows a school administration user to send an SMS
to the students (or parents/guardians) of a class whose lesson is being cancelled. The
user enters the class, the cancel date/time and the replacement (resume) date/time,
confirms the school contact that signs the message, reviews the system-built list of
students with valid mobile numbers, selects the recipients, and accepts. The accepted
batch (per-student detail plus per-student message text) is written to temporary work
files and handed to the SMS sender program by the controller.

The message wording comes from a fixed SMS template (number 15). All SMS sent are
logged, and the user is reminded on screen that they are responsible for the message
contents.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST896CL.CLP | 49 | Controller: auth, work-file setup, call chain, cleanup |
| SST896.RPG | 1,343 | Main program: entry screen, validation, student list, batch build |
| SST896FM.DSPF | 241 | Display file: SCRN1 (entry), SCRN2 (list), SCRN3 (subfile), SCRN4 (exit control) |

### 1.2 Scope

In scope: the controller call chain, entry and list screens, all validations, student
list build rules, phone-number selection rules, SMS balance check, work-file batch
build, and the hand-off to the SMS sender.
Out of scope / not traceable: the internal behaviour of SST895 (SMS sender) and of the
un-staged support programs (SST862, SGM525, DAT506, DAT513, SST509, CHKMBL, MBRGET,
ADDMBR, ADDLFMBR, ZAPMBR) -- "Unable to determine from source code."

## 2. Program Overview

### 2.1 SST896CL (CLP, controller)

1. Retrieves the signed-in user profile (RTVUSRPRF).
2. Calls SGM580 with group 'SCH', the user profile, minimum level 1 (MINLVL variable
   initialised to 1), and program name 'SST896'. On a non-'OK' cancel code the program
   jumps to ENDALL and ends.
3. Creates a session work-file member (MBRGET), adds members to WRKLBL and WRKFIL
   (ADDMBR x2), adds a logical member WRKLBLL1 over WRKLBL (ADDLFMBR), and overrides
   all three files to the member with SHARE(*YES).
4. Calls SST896 with nine parameters: internal user number, school number, message
   source, message type, reference type, school, message text 1 (256), message text 2
   (203), and a two-character cancel code (returned).
5. If SST896 returns 'OK', calls SST895 with the message header fields (source, type,
   school, reference, and the two message text fields) so the accepted batch in the
   overridden work files is sent.
6. Removes all file overrides (DLTOVR *ALL) and zaps the three work-file members
   (ZAPMBR x3), then ends.

### 2.2 SST896 (RPG, main program)

A fixed-format OPG display program. It:

- initialises message header fields ('1 ' source, 'SCH' type, 'C' reference = student)
  and loads control values (menu control record, system options, system date via
  DATE10/DAT507, fixed template 15);
- runs the entry screen loop (SCRN1) with all input validation (sections 3.1, 6, 10);
- builds the class student list into subfile SCRN3 (subroutine LDSFLE);
- on acceptance builds the review screen (SCRN2 + SCRN3), validates the selection, and
  on final Accept (Cmd07) writes per-student records to WRKLBL and WRKFIL and returns
  'OK'.

Subroutines: GETPHN (default single school contact), GETALP (numeric class # to
alpha), CHKOPN (cancel time within operating hours), CHKNXT (resume time within
operating hours), GETCDT (default cancel date = next occurrence of the class day),
NXTLES (default resume date = following occurrence of the same day), INTDTL
(initialise subfile row), GETHHY (household phone from SSTHHYL1), GETTYP (household
relationship label).

### 2.3 SST896FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Entry: class #, cancel date/time + day, resume date/time + day, school contact # and name, template message preview, error line. Keys: Cmd01, Cmd02 (search class #), Cmd03 (school contact #, after class found), Cmd05 (view class detail, after class found), Cmd07 (Accept -> review screen) |
| SCRN3 | Subfile (SFLSIZ 9 / SFLPAG 8): Sel (X/check), student #, student name, enrolment start/end dates, mobile number, phone-from label |
| SCRN2 | Subfile control (overlay): class #, school name, course unit code + description, actual comm/end dates, day, start/end time, teacher #/name, message preview, error line. Keys: Cmd01 (Return to entry), Cmd03 (Class Details), Cmd07 (Accept, when list present), Roll keys |
| SCRN4 | Exit control screen shown behind the list screen (Return / Accept / Roll hints) |

## 3. Functional Specification

### 3.1 Entry Screen (SCRN1)

The screen shows the system date/time, the fixed SMS template preview, and input
fields: class number, class cancel date (with day of week), class cancel time, class
resume date (with day of week), class resume time, school contact number, and the name
that appears in the SMS. A notice states that all SMS sent are logged and that the user
is responsible for the message contents.

Sequence per screen entry:

1. Cmd01 (Return): end with status 'NK'; nothing is sent.
2. Template check: template 15 must exist and be active (status 'A'); otherwise error.
3. Cmd02 (Search Class #): opens the class number search (SGM602) for the user's
   school; the returned number fills the class field.
4. Class validation: non-zero, must exist (else error with alphabetic class #), must be
   active; school authority re-check (SGM527) when the run school differs from the
   default school.
5. On a newly selected class: cancel time defaults to the class start time, cancel date
   defaults to the next occurrence of the class day (GETCDT), and -- unless the user has
   entered a resume date -- the resume date defaults to the following occurrence of the
   same day (NXTLES) and resume time to the class start time.
6. Cmd03 (School Contact #, enabled once a class is found): opens the school contact
   selection (SST862) and fills the contact phone and name.
7. Cmd05 (View Class Detail, enabled once a class is found): opens the class detail
   view (SGM601).
8. Cancel date/time validation (section 10, V04-V08).
9. Resume date/time validation (V09-V12).
10. School contact check: auto-default when the school has exactly one 'S' contact
    (GETPHN), otherwise user selection; phone and name mandatory (V13).
11. Message assembly: template parts + cancel date/time + resume date/time + contact
    number + contact name; preview displayed.
12. Student list build (section 3.2) and balance/presence checks (V15-V16).
13. Cmd07 (Accept): proceed to the review screen.

### 3.2 Class Student List Build (subroutine LDSFLE)

For the selected class, the program reads the student class schedule (SSTMTML2) and,
per student:

- skips enrolments that have ended (end date before the system date, or start = end);
- skips enrolments whose start date is after the cancel date (future-start students);
- looks up the student name (SSTMSX) and the student detail (SSTMST); the birth date
  feeds an age calculation (SST509);
- determines the mobile number to be used:
  - students below the age limit (system option 8220, read at start-up and zero when
    the option record is absent) skip their own number entirely and go straight to the
    household phone lookup (active code, change markers 06124/13124, column 7 blank);
  - if the student's own phone is present it must start with '+65' (the prefix is
    stripped) and pass the mobile validity check (CHKMBL); otherwise the row is not
    selectable and the original value is shown;
  - if the student's phone is blank or unusable, the household phone file (SSTHHYL1)
    is walked in sequence; the first household number that starts with '+65' and
    passes the validity check is used, labelled by relationship (Father / Mother /
    Guardian); if none qualifies, the row is not selectable;
- marks the row selectable ('X') or locked, and writes it to the subfile.

The total count of usable students is used for the SMS balance check (V15) and the
non-empty-list check (V16).

### 3.3 Review / List Screen (SCRN2 + SCRN3)

Shows the class header (class #, school name, course unit, actual dates, day, times,
teacher), the full message preview, and the student subfile.

- Cmd01 (Return): back to the entry screen (nothing sent).
- Cmd03 (Class Details): re-open class detail (SGM601).
- Entry validation of the list: the subfile must have records (error 04), at least one
  student must be selectable (error 09), the Sel column must be 'X' or blank only
  (error 12, invalid values cleared), and at least one 'X' must remain (error 09).
- Cmd07 (Accept): for each 'X' row, writes a batch detail record to WRKLBL (student
  #, name, phone used, class #, school #, teacher name, class start/end times) and a
  message text record to WRKFIL (student # key, prefix with the student's name,
  suffix with all dates and contact details), then returns 'OK' to the controller.

### 3.4 Controller Hand-Off

On 'OK' the controller calls SST895 (SMS sender) with the message header and the
overridden work files; sending/logging detail is "Unable to determine from source
code." (SST895 not staged). The controller then removes overrides and zaps the work
file members.

## 4. Logical Application Structure

```
Menu S606
  +-- SST896CL (controller)
      +-- SGM580 ............ school user authority gate
      +-- MBRGET/ADDMBR/ADDLFMBR .... session work-file member setup
      +-- SST896 ............ main program
      |     +-- DATE10, DAT507 ...... system date handling
      |     +-- SGM602 .............. class number search (Cmd02)
      |     +-- SGM601 .............. class detail view (Cmd05 / list Cmd03)
      |     +-- SGM527 .............. school access authority check
      |     +-- SGM525, DAT506 ...... date format / year-range checks
      |     +-- DAT512, DAT513 ...... calendar conversions / next-date-on-day
      |     +-- SST862 .............. school contact selection (Cmd03)
      |     +-- SST509 .............. age calculation
      |     +-- CHKMBL ................ mobile number validity check
      |     +-- GETALP, TBLF04 ...... alpha convert / day-table lookup
      +-- SST895 ............ SMS sender (only when status OK)
      +-- ZAPMBR x3 ......... work-file member cleanup
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school authority check.
Only an authorised user gets a session work-file member and the entry screen. The user
selects a class (typed or searched); the system validates the class and re-checks
school authority where applicable, and fills defaults for the cancel and resume
date/time from the class schedule. The cancel and resume date/time are validated for
format, year range, not-in-past, actual-date bounds (cancel only), calendar existence,
future-if-today, and school operating hours; a difference between the cancel
day/time and the class schedule day/time is a soft prompt. The school contact is
auto-defaulted when unique or chosen via the contact selection; it must be present.
The final message is assembled and previewed. The student list is built from active
enrolments with a deliverable mobile number (student's own, else household). If the
batch fits the SMS balance and at least one student is present, Cmd07 opens the review
screen, where the user marks students 'X' and accepts. Acceptance writes the per-student
batch and message-text records and returns 'OK'; the controller then calls the SMS
sender and cleans up. Returning from the entry screen at any point ends the run with
'NK' and sends nothing.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S606 To Inform Class Cancel] --> B[Controller SST896CL]
    B --> C[SGM580 school user auth, level 1, program SST896]
    C --> D{Auth OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[Create and override per-session work file members]
    E --> F[Run SST896, clear old work file records]
    F --> G[Load fixed SMS template number 15]
    G --> H[Screen 1: enter class, cancel date/time, resume date/time]
    H --> I{Cmd 01 Return}
    I -- yes --> K[End with status NK, nothing sent]
    I -- no --> J{Template exists and active}
    J -- no --> H
    J -- yes --> L{Class valid, active and authorised}
    L -- no --> H
    L -- yes --> M{Cancel date and time valid and in operating hours}
    M -- no --> H
    M -- yes --> N{Resume date and time valid and in operating hours}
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
    U -- yes --> V[Cmd 07 Accept: write per-student batch list and message text records]
    V --> W[Return status OK to controller]
    W --> X[Controller calls SST895 to send the SMS batch]
    X --> Y[Remove overrides, zap work file members, end]
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Auth check returns 'OK' | SGM580 cancel code | controller ends (ENDALL) |
| D2 | Template 15 exists and status 'A' | MKTSMT chain + status field | error (01 / 14), re-enter |
| D3 | Class # non-zero | user/search input | error 02, re-enter |
| D4 | Class exists and active | SGMCLS chain + status | error 03 / 20, re-enter |
| D5 | User authorised for school | SGM527 (only when run school differs from default) | error 01, re-enter |
| D6 | Cancel date non-blank, valid format, year range, >= system date, between actual dates | SGM525/DAT506/system date/class dates | errors 05/06/07/11, re-enter |
| D7 | Cancel date in inventory calendar | DAT512 + INVCAL + TBLF04 | error 13, re-enter |
| D8 | Cancel time non-blank, 0000-2359, > system time if today | user input / system time | errors 17/16, re-enter |
| D9 | Cancel time within operating hours | SGMOPN + SGMOPD (CHKOPN) | error 18, re-enter |
| D10 | Cancel day/time differs from schedule (prompt only) | class schedule vs input | error 19 once, then acknowledged |
| D11 | Resume date non-blank, valid, >= system date, after cancel date | SGM525/DAT506/dates | errors 21/22/23/31, re-enter |
| D12 | Resume date in inventory calendar | DAT512 + INVCAL + TBLF04 | error 25, re-enter |
| D13 | Resume time non-blank, 0000-2359, > system time if today, in operating hours | input / system time / SGMOPN+SGMOPD (CHKNXT) | errors 26/27/28/29, re-enter |
| D14 | School contact phone and name present | GETPHN / SST862 result | errors 10 / 32, re-enter |
| D15 | Batch count <= SMS balance | count vs WBALN | error 08, re-enter |
| D16 | At least one student in list / selected | count checks | error 09, re-enter |
| D17 | Sel column is 'X' or blank only | subfile rows | error 12, value cleared |
| D18 | Final Accept (Cmd07 on list screen) | command key | re-enter |
| D19 | Status 'OK' returned to controller | CANCOD | controller skips SST895 |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 not 'OK' | Ended (no module run) |
| Authorising | SGM580 'OK' | Entry screen (work files prepared) |
| Entry screen | Cmd01 Return | Ended with 'NK' (nothing sent) |
| Entry screen | any validation failure | Entry screen (error shown) |
| Entry screen | all validations pass + Cmd07 | Review/list screen |
| Review/list screen | Cmd01 Return | Entry screen |
| Review/list screen | validation failure | Review/list screen (error shown) |
| Review/list screen | Cmd07 Accept | Batch prepared ('OK') |
| Batch prepared | controller calls SST895 | Sent (behaviour: Unable to determine from source code.) |
| Sent / Ended | controller cleanup | Ended (overrides removed, members zapped) |

## 8. Business Rules

(Embedded in full from `SST896-Business-Rules-Wiki.md`.)

### BR-001: School User Authentication Required
Before any module processing, the controller checks the signed-in user profile against
the school user authority table using the 'SCH' group at minimum access level 1 for
program name 'SST896'. If the check does not return 'OK', the controller exits
immediately and the module never runs.
Source: SST896CL.CLP lines 24-28.

### BR-002: A Temporary Per-Session Workspace Is Created and Removed
The controller creates a new work-file member for each session (via MBRGET/ADDMBR/
ADDLFMBR) and overrides the two work files (student batch list and message text) to that
member. After processing, all overrides are removed and the member is zapped, so every
session starts clean and leaves no residue.
Source: SST896CL.CLP lines 31-37 and 44-47.

### BR-003: Leftover Records From A Previous Session Are Cleared
On start-up the program deletes all remaining records in the work-file member before
the first screen is displayed, so a previously interrupted session cannot contaminate
the new batch.
Source: SST896.RPG lines 174-187.

### BR-004: SMS Template Number 15 Is Hardcoded
The module always uses SMS template number 15. The template number entry field is not
active on screen (it is commented out in the display file) and the program hardcodes 15.
The template must exist in the SMS template file and must have status 'A' (active);
otherwise the module stops with an error and nothing can be sent.
Source: SST896.RPG lines 195-206; SST896FM.DSPF lines 48-56 (commented-out field).

### BR-005: Class Must Exist and Be Active
The class number must resolve to a class master record. If it cannot be found, the user
is shown the error with the class number converted to its alphabetic form. If the class
status is not 'A' (active), sending is not allowed for that class.
Source: SST896.RPG lines 251-269.

### BR-006: School Authorisation Is Re-checked For The Selected Class
If the school resolved by the entry authorisation differs from the user's default
school, an explicit school access authority check (program SGM527) is run for the user
against that school. If the user is not authorised, the error "You are not authorised to
send sms for this class." is shown and the class cannot be used.
Source: SST896.RPG lines 270-283.

### BR-007: Cancel Date And Time Default From The Class Schedule
When a new class is selected, the cancel time defaults to the class's scheduled start
time and the cancel date defaults to the next occurrence of the class's scheduled day of
the week (computed from the inventory calendar). If the resume date has not been entered
by the user, the resume date defaults to the following occurrence of the same day of the
week and the resume time defaults to the class start time.
Source: SST896.RPG lines 317-331; subroutines GETCDT and NXTLES; header 27/01/2011.

### BR-008: The Cancelled Lesson Is Fetched From The Class Schedule
The program looks up the class schedule for the selected class to obtain the day of the
week, start/end time and teacher. The schedule row is narrowed by the cancel date window
once a cancel date has been entered; if no dated row qualifies, the first schedule row
(for the class) is used, and the teacher number is also recoverable via a secondary
schedule lookup file.
Source: SST896.RPG lines 290-315.

### BR-009: Cancel Date Required And Date-Rule Validated
The class cancel date must not be blank, must be a valid DDMMYYYY calendar date, must be
within the allowed year range, must be on or after the system date, and must fall between
the class's actual commencement date and actual end date.
Source: SST896.RPG lines 372-420.

### BR-010: Cancel Date Must Be An Inventory Calendar Day
The cancel date must resolve to a day of week in the inventory calendar; otherwise the
module reports "Class cancel date not found in inventory calendar."
Source: SST896.RPG lines 421-458.

### BR-011: Cancel Time Required, In Range, And In The Future If Today
The class cancel time must not be blank and must be a valid HHMM time between 0000 and
2359. If the cancel date is today, the cancel time must be later than the current system
time.
Source: SST896.RPG lines 459-486.

### BR-012: Cancel (Replacement) Time Must Fall Within School Operating Hours
The cancel/replacement time must fall within the school's operating hours for that day,
as defined in the school operating-day master (valid date range) and the operating-hour
detail (day of week, start and end time). If no matching operating window exists, sending
is blocked.
Source: SST896.RPG lines 488-494 and subroutine CHKOPN (lines 1064-1094).

### BR-013: Cancel Day/Time Different From Schedule Is A Soft Prompt
If the entered cancel time or day of week differs from the class master schedule
day/time, the user is warned, but after acknowledging (re-entering) processing may
continue. This is a prompt, not a hard stop.
Source: SST896.RPG lines 496-505.

### BR-014: Resume Date Required And Date-Rule Validated
The class resume date must not be blank, must be a valid DDMMYYYY date within the allowed
year range, must be on or after the system date, and must be strictly after the cancel
date. The earlier rule that the resume date be between the actual start and end dates was
removed on 27/10/2017.
Source: SST896.RPG lines 506-552; lines 556-561 commented out (header 271017).

### BR-015: Resume Date Must Be An Inventory Calendar Day
The resume date must resolve to a day of week in the inventory calendar; otherwise the
module reports "Class Resume Date not found in inventory calendar."
Source: SST896.RPG lines 563-603.

### BR-016: Resume Time Required, In Range, In The Future If Today, And In Operating Hours
The class resume time must not be blank, must be a valid HHMM time between 0000 and 2359;
if the resume date is today it must be later than the current system time; and it must
fall within the school operating hours for that day. (The earlier prompt comparing resume
day/time with the class schedule was removed on 31/07/2015.)
Source: SST896.RPG lines 604-640; lines 642-651 commented out (header 310715).

### BR-017: School SMS Contact Must Exist And Be Confirmed
The message is attributed to a school contact (name shown in the SMS as the sender name).
If the school has exactly one contact of type 'S' in the school contact file, it is
auto-filled; otherwise the user must select one (Cmd 03, via program SST862). Both the
contact phone number and the contact/store name are mandatory.
Source: SST896.RPG lines 654-682; subroutine GETPHN (lines 1030-1049).

### BR-018: The Final SMS Text Is Built From Template Pieces Plus Transaction Data
The outgoing message is assembled from the template's text parts plus the cancel
date/time, the resume date/time, the school contact phone number and the contact name.
The student's name is inserted into the template per student. The complete assembled
message is displayed on screen before the user can accept.
Source: SST896.RPG lines 684-742; header notes 021213 and 131224.

### BR-019: The Student List Is Built From Active Enrolments Only
The class student list is built from the student class schedule file for the selected
class. Students whose enrolment period has already finished are skipped, and students
whose enrolment start date is after the cancel date (future start) are skipped.
Source: SST896.RPG lines 913-924; header 250815.

### BR-020: A Student Is Selectable Only If A Valid Mobile Number Is Found
For each student the program looks for a deliverable mobile number:
- Students below the age limit use the household number. At start-up the program reads
  the student age limit from system option 8220 (the value is zero when the option
  record is absent). For each student, the age is computed from the birth date (SST509)
  and, if it is below the limit, the student's own number is bypassed entirely and the
  household phone lookup below is used instead. This rule is ACTIVE code (change
  markers 06124/13124 in columns 1-5; column 7 is blank, so the lines are not
  commented out).
- If the student's own phone number exists, it must carry the '+65' country prefix and
  pass the mobile number validity check; the '+65' prefix is stripped before use. A
  student number that does not qualify makes the row non-selectable.
- If the student's number is blank or unusable, the program walks the student's
  household phone records (SSTHHYL1) in sequence and uses the first household number
  that carries '+65' and passes the validity check; the contact source is labelled by
  relationship (Student / Father / Mother / Guardian).
- If no valid number is found, the row is shown but not selectable.
Source: SST896.RPG lines 154-156 (age limit from option 8220), 948-960 (age check and jump to the household path), 961-1013; subroutines GETHHY and GETTYP; header 241122.

### BR-021: SMS Balance Must Cover The Batch
The number of students in the batch must not exceed the available SMS count. The
available count is derived from the system control records: if a specific system option
record (option 0183) exists, the available count is treated as zero (blocking all
sends); otherwise the count equals the value held in the menu control record.
Source: SST896.RPG lines 146-152 and 746-751.

### BR-022: At Least One Student Must Be Present And Selected
If no student qualifies for the class, the module reports "There is no record selected
for SMS to be sent." Before final acceptance at least one student row must be marked.
The selection column accepts only 'X' or blank; any other entry produces the error
"Pls use 'X' to select student." and is cleared.
Source: SST896.RPG lines 753-757 and 819-845.

### BR-023: On Final Acceptance, Per-Student Records Are Written To The Work Files
When the user presses Accept on the list screen, for every student marked 'X' the
program writes a student detail record (student number, name, phone used, class number,
school number, teacher name, class start/end times) to the batch list file, and a
per-student message text record (student number key, prefix with the student's name,
suffix with all dates) to the message text file. The program then returns status 'OK'.
Source: SST896.RPG lines 847-896.

### BR-024: The Controller Hands An Accepted Batch To The SMS Sender
Only when SST896 returns 'OK' does the controller call program SST895 with the message
header fields (source '1 ', type 'SCH', reference 'C' = student) and the two work files
containing the batch. The sending/logging behaviour inside SST895 is "Unable to
determine from source code." (SST895 is not staged), but the screen notice confirms that
all sent SMS are logged.
Source: SST896CL.CLP lines 40-42; SST896.RPG lines 140-144; SST896FM.DSPF lines 40-44.

### BR-025: Returning From Entry Cancels Without Sending
Cmd 01 (Return) on the entry screen ends the session with status 'NK'; no SMS is
prepared or sent. Cmd 01 from the list screen returns to the entry screen without
sending.
Source: SST896.RPG lines 213-216 and 796-798.

## 9. User Stories

(Embedded in full from `SST896-User-Stories.md`.)

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can send class-cancellation SMS.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, 'SCH', minimum level 1, program 'SST896').
- If the check does not return 'OK', the controller ends immediately and no screen is
  shown.
- On success, my internal user number and default school number are available to the
  program.

### US-002 | Get a clean temporary workspace for every session
As a **school administration user**, I want each run to use its own temporary work
files that are cleared afterwards, so that a previous or interrupted run can never mix
data into my batch.
Acceptance criteria:
- The controller creates a new work-file member and overrides the batch list and
  message text files to it before the program runs.
- The program deletes any leftover records in those files before the first screen.
- After the run (whether accepted or cancelled), overrides are removed and the member
  is zapped.

### US-003 | See the fixed SMS template and its wording before entering anything
As a **school administration user**, I want to see the exact message wording that will
be used, so that I know what students will receive.
Acceptance criteria:
- The module always loads SMS template number 15 (the number field is not user-editable).
- If template 15 does not exist, or its status is not active, an error is shown and
  nothing can be sent.
- The template preview text is displayed on the entry screen and again on the list
  screen.

### US-004 | Pick a class by number or by searching
As a **school administration user**, I want to enter or search the class number, so
that I can target the correct class quickly.
Acceptance criteria:
- Cmd 02 opens the class number search (SGM602) for my school and fills the class field.
- The class must exist; otherwise the error shows the class number in alphabetic form.
- The class must be active; an inactive class cannot be used.
- If the school of the run differs from my default school, my school access authority
  (SGM527) is checked and the unauthorised error appears.
- Cmd 05 opens the class detail view (SGM601).
- Once a class is accepted, the screen shows the class's day, start/end time and
  teacher on the list screen.

### US-005 | Have sensible defaults for the cancel and resume date/time
As a **school administration user**, I want the cancel and resume date/time to default
from the class schedule, so that I only correct what actually changes.
Acceptance criteria:
- On selecting a new class, the cancel time defaults to the class start time and the
  cancel date defaults to the next occurrence of the class's scheduled day of the week.
- If I have not entered a resume date, the resume date defaults to the following
  occurrence of the same day of the week and the resume time defaults to the class
  start time; my entered values are never overwritten.

### US-006 | Be validated on the cancel date and time
As a **school administration user**, I want invalid cancel date/time entries rejected
with a clear message, so that students are never informed about an impossible lesson
time.
Acceptance criteria:
- The cancel date is mandatory, a valid DDMMYYYY date within the allowed year range,
  on or after today, and between the class's actual commencement and actual end dates.
- The cancel date must be a day that exists in the inventory calendar.
- The cancel time is mandatory, between 0000 and 2359; if the cancel date is today the
  time must be later than the current time.
- The cancel/replacement time must fall within the school's operating hours for that
  day.
- If the cancel day/time differs from the class master schedule day/time, I am warned,
  but I may continue after acknowledging.

### US-007 | Be validated on the resume (replacement) date and time
As a **school administration user**, I want the replacement lesson date/time validated
the same way, so that the resumption I communicate is feasible.
Acceptance criteria:
- The resume date is mandatory, a valid DDMMYYYY date within the allowed year range,
  on or after today, and strictly after the cancel date.
- The resume date must be a day that exists in the inventory calendar.
- The resume time is mandatory, between 0000 and 2359; if the resume date is today the
  time must be later than the current time.
- The resume time must fall within the school's operating hours for that day.

### US-008 | Choose the school contact that appears in the SMS
As a **school administration user**, I want the school contact (name and number) that
appears in the SMS to be correct, so that students see who the message is from.
Acceptance criteria:
- If my school has exactly one contact of type 'S' in the school contact file, it is
  filled in automatically.
- Cmd 03 opens the school contact selection (SST862) to change or pick the contact.
- Both the contact phone number and the contact/store name are mandatory; missing
  values produce the corresponding error.

### US-009 | See the full message that will be sent
As a **school administration user**, I want to read the complete assembled message
before accepting, so that I can verify all dates, times and the sender name.
Acceptance criteria:
- The preview combines the template text parts with the cancel date/time, the resume
  date/time, the contact phone number and the contact name.
- The preview is shown on the entry screen once all validations pass, and again on the
  list screen.
- The screen reminds me that all sent SMS are logged and that I am responsible for the
  message contents.

### US-010 | See the list of class students with their mobile numbers
As a **school administration user**, I want a list of the class students with the
mobile number that will be used, so that I can judge who can actually receive the SMS.
Acceptance criteria:
- The list is built from the class's enrolments; students whose enrolment has ended are
  excluded, and students whose enrolment starts after the cancel date (future start)
  are excluded.
- Each row shows student number, name, enrolment start and end dates, the mobile
  number to be used, and the phone source (Student, Father, Mother or Guardian).
- A row is selectable only if a valid mobile number was found: the student's own number
  (with '+65' prefix, prefix stripped before use) or, failing that, the first valid
  household number; the number must pass the mobile validity check.
- Students below the system age limit (option 8220) skip their own number and use the
  household number lookup directly; the rule is inactive only when the option record is
  absent (limit zero).
- Rows without a valid number are shown but not selectable.

### US-011 | Select the students to be informed
As a **school administration user**, I want to mark exactly which students receive the
SMS, so that I can limit the batch.
Acceptance criteria:
- The selection column accepts 'X' (select) or blank only; any other character produces
  the selection error and is cleared.
- The list screen (Cmd 03) can re-open the class detail view.
- If no student is present in the list, or none is selected, the "no record selected"
  message is shown and acceptance is not possible.

### US-012 | Have the SMS balance checked before sending
As a **school administration user**, I want the batch size checked against the
available SMS count, so that sending is not attempted when the count is insufficient.
Acceptance criteria:
- If the number of students in the batch exceeds the available SMS count, the
  insufficient-balance message is shown and the user returns to entry.

### US-013 | Accept the batch and hand it to the SMS sender
As a **school administration user**, I want one Accept action to prepare and hand over
the whole batch, so that sending is a single controlled step.
Acceptance criteria:
- Cmd 07 (Accept) on the list screen writes, for every 'X' student, a batch detail
  record and a per-student final message text.
- The program returns status 'OK' to the controller.
- The controller then calls the SMS sender program (SST895) with the batch and cleans
  up the temporary files. The sender's internal behaviour is "Unable to determine from
  source code." (SST895 is not staged).

### US-014 | Cancel out without sending anything
As a **school administration user**, I want to leave the module at any point without
sending, so that a mistaken entry cannot be dispatched.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the run with status 'NK'; no SMS is
  prepared or sent.
- Cmd 01 (Return) on the list screen goes back to the entry screen without sending.

## 9A. Embedded ERD (Business View)

(Full content of `SST896-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Class Master | SGMCLS | Class number | The class being cancelled; must be active |
| Class Schedule | SGMCLJ (lookup SGMCLJL1) | Class number | Scheduled day/time/teacher; source of defaults |
| Course Unit | SGMCCU | Course unit code | Course unit name/description shown on list screen |
| Teacher Master | STCMSX | Teacher number | Teacher name shown on list screen |
| Student Master | SSTMSX | Student number | Student name for the message |
| Student Detail | SSTMST | Student number | Birth date, student phone, household number |
| Student Enrolment | SSTMTML2 | Class number | Which students are in the class (start/end dates) |
| Household Phone | SSTHHYL1 | Household number | Fallback phone numbers (Father/Mother/Guardian) |
| SMS Template | MKTSMT | Template number (15 fixed) | Message wording |
| School Contact | MKTSTE | School number | Sender name/number shown in the SMS |
| School Master | TBLSTR | School number | School name on the list screen |
| School Operating Day | SGMOPN | School number | Operating days with valid date range |
| Operating Hour | SGMOPD | School + day of week | Opening start/end time per day |
| Inventory Calendar | INVCAL | Century + date | Day-of-week existence check for dates |
| Menu Control | MENUCTL | Control key 1 | Source of the SMS balance value |
| System Options | OPTIONE / OPTIONS | Option key 0183 / 8220 | Balance switch; student age limit (applied) |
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
    SCHOOL_MASTER ||--o{ SCHOOL_OPERATION_DAY : "operates on"
    SCHOOL_OPERATION_DAY ||--o{ OPERATION_HOUR : "hour window per day"
    SMS_TEMPLATE ||--o{ SMS_BATCH_TEXT : "words the message"
    SCHOOL_CONTACT ||--o{ SMS_BATCH_TEXT : "signed by"
    STUDENT_MASTER ||--o{ SMS_BATCH_LIST : "receives"
    CLASS_MASTER ||--o{ SMS_BATCH_LIST : "cancelled lesson of"
    SMS_BATCH_LIST ||--|| SMS_BATCH_TEXT : "texted with"
    SYSTEM_CONTROL ||--o{ SMS_BATCH_LIST : "balances the batch"

    SCHOOL_MASTER {
        string SchoolName
        string SchoolNumber
    }
    CLASS_MASTER {
        string ClassNumber
        string Status
        date ActualCommencementDate
        date ActualEndDate
        string CourseUnitCode
    }
    CLASS_SCHEDULE {
        string ClassNumber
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
    SCHOOL_OPERATION_DAY {
        string SchoolNumber
        date ValidFrom
        date ValidTo
    }
    OPERATION_HOUR {
        string DayOfWeek
        time StartTime
        time EndTime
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
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Class Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | The class being cancelled (key) |
| SCLSTS | Char 1 | Class status; only 'A' (active) classes may be used |
| SCLASD | Date | Actual commencement date (bounds the cancel/resume dates) |
| SCLAED | Date | Actual end date (bounds the cancel date) |
| SGUNUM | Char | Course unit the class belongs to |

#### 9A.3.2 Class Schedule (SGMCLJ, lookup SGMCLJL1)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Schedule rows for a class (key) |
| SCJSDT / SCJEDT | Date | Scheduled start/end of a schedule row (zero = open-ended) |
| SCJSTI | Time | Scheduled start time (default for cancel time and resume time) |
| SCJETI | Time | Scheduled end time |
| SCJTCH | Numeric | Teacher number |
| SCJDAY | Char | Day of week (translated via the day table) |

#### 9A.3.3 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | Char | Course unit code (key) |
| SGUSNM | Char | Course unit name/code shown on the list screen |
| SGUDSC | Char | Course unit description shown on the list screen |

#### 9A.3.4 Teacher Master (STCMSX)

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric | Teacher (key) |
| STASNM | Char | Teacher name shown on the list screen |

#### 9A.3.5 Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | Numeric | Student number (key) |
| SSNAME | Char | Student name inserted into the message |

#### 9A.3.6 Student Detail (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | Numeric | Student number (key) |
| SSBDAT | Date | Birth date (age calculation via SST509) |
| SSPAGR | Char | Student/parent phone number (must start with +65 to be usable) |
| SSHHDN | Char | Household number (links to household phones) |

#### 9A.3.7 Student Enrolment (SSTMTML2)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Class the student is enrolled in (key) |
| SSNUMB | Numeric | Student number |
| SSMCSD | Date | Enrolment start date (future-start students are skipped) |
| SSMCED | Date | Enrolment end date (ended enrolments are skipped) |

#### 9A.3.8 Household Phone (SSTHHYL1)

| Field | Type | Business meaning |
|---|---|---|
| SSHHDN | Char | Household number (key) |
| SHYHPN | Char | Household phone number (must start with +65 to be usable) |
| SHYTYP | Char | Relationship: F = Father, M = Mother, G = Guardian (labelled in the list) |

#### 9A.3.9 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| SMTNUM | Numeric | Template number; the module hardcodes 15 (key) |
| SMTTXT | Char | Message text (split into parts MSG00..MSG04 in the program) |
| SMTSTS | Char | Status; must be 'A' (active) for the module to run |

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
| STRNAM | Char | School name shown on the list screen |

#### 9A.3.12 School Operating Day (SGMOPN)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| STREDT | Date | Operating-day valid-from date |
| STRNDT | Date | Operating-day valid-to date (zero = open-ended) |

#### 9A.3.13 Operating Hour (SGMOPD)

| Field | Type | Business meaning |
|---|---|---|
| SOPCOD + day of week | Char | School code + day of week (key) |
| SOPSTI | Time | Opening start time (inclusive) |
| SOPETI | Time | Opening end time (exclusive) |

#### 9A.3.14 Inventory Calendar (INVCAL)

| Field | Type | Business meaning |
|---|---|---|
| DATCEN + DATBAK | Numeric | Century + YYMMDD date (key) |
| DATDAY | Char | Day of week for the date (translated via the day table) |

#### 9A.3.15 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| CTLQNV | Numeric | Value used as the SMS balance count when system option 0183 is absent |

#### 9A.3.16 System Options (OPTIONE, OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option 0183 (OPTIONE) | Char | If the record exists, the SMS balance is treated as zero |
| Option 8220 (OPTIONS) | Char | Student age limit -- read at start-up (zero when the record is absent); a student whose age is below the limit uses the household number |

#### 9A.3.17 SMS Batch List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| WSNUMB | Numeric | Student number (per-student record) |
| WSNAME | Char | Student name |
| WSADD1 | Char | Phone number used for this student |
| WSPOST | Char | Class number |
| WTRNUM | Numeric | School number |
| WSADD2 | Char | Teacher name |
| WGUNUM / WGCNUM | Time | Class start / end time |

#### 9A.3.18 SMS Batch Text (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| WFKYF1 | Char | Student number key |
| WFDAF1 | Char | Message prefix (template with the student's name inserted) |
| WFDAF2 | Char | Message suffix (dates, times, contact details) |

### 9A.4 Relationship Descriptions

- **SCHOOL_MASTER -- CLASS_MASTER:** a school has many classes; the class master record
  identifies the class and its actual commencement/end dates and course unit.
- **CLASS_MASTER -- CLASS_SCHEDULE:** a class has one or more schedule rows carrying the
  day of week, start/end times and teacher; the module uses them for defaults and for
  the soft "differs from schedule" prompt.
- **CLASS_MASTER -- COURSE_UNIT:** each class belongs to one course unit, looked up for
  the list-screen header.
- **CLASS_SCHEDULE -- TEACHER_MASTER:** the schedule's teacher number resolves to the
  teacher name.
- **CLASS_MASTER -- STUDENT_ENROLLMENT -- STUDENT_MASTER:** the class's enrolled
  students come from the enrolment rows; each row references a student master record.
- **STUDENT_DETAIL -- HOUSEHOLD_PHONE:** a student detail record carries a household
  number; the household phone file holds one or more household numbers with a
  relationship type; the first valid one is used as the fallback message number.
- **SCHOOL_MASTER -- SCHOOL_CONTACT:** a school's 'S'-type contacts are the candidates
  for the sender name/number in the SMS.
- **SCHOOL_MASTER -- SCHOOL_OPERATION_DAY -- OPERATION_HOUR:** operating days carry a
  date range; each operating day references hour windows per day of week, used to check
  the cancel and resume times.
- **CLASS_SCHEDULE -- INVENTORY_CALENDAR:** both the cancel and resume dates must
  resolve to a day of week through the calendar (also used to compute default dates).
- **SMS_TEMPLATE -- SMS_BATCH_TEXT:** template 15 supplies the fixed wording of every
  per-student message.
- **STUDENT_MASTER -- SMS_BATCH_LIST -- SMS_BATCH_TEXT:** on acceptance, each selected
  student produces one batch detail record and one message text record, paired by
  student number; the controller passes both work files to the SMS sender.

### 9A.5 Key Design Notes

- The module is read-only against all master files; the only writes are the two work
  files (batch list and batch text) that carry the accepted batch to the SMS sender.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The household phone entity (SSTHHYL1) replaced the older household file (*STHHD) on
  24/11/2022; the old file is retired in this module.
- The student list is a derived, in-session subfile (display file SCRN3), not a stored
  entity.
- The age limit option (8220) and its dependent rule (under-age student is routed to the
  household number) are active in the staged source (RPG lines 154-156 and 956-960,
  which carry 13124/06124 change markers in columns 1-5 but have column 7 blank, so
  they are not commented out); the rule is inactive only when the option record is
  absent.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Class number must not be zero/blank after entry or search | 02 |
| V02 | Class must exist (else error with alphabetic class #) and be active | 03 / 20 |
| V03 | User must be authorised for the school of the class | 01 |
| V04 | Cancel date not blank; DDMMYYYY format; valid year range; >= system date; between actual start and end dates | 05 / 06 / 07 / 11 |
| V05 | Cancel date must exist in inventory calendar | 13 |
| V06 | Cancel time not blank; 0000-2359; > system time if today | 17 / 16 |
| V07 | Cancel time within school operating hours | 18 |
| V08 | Cancel day/time different from class schedule (soft prompt) | 19 |
| V09 | Resume date not blank; DDMMYYYY; valid year range; >= system date; after cancel date | 21 / 22 / 23 / 31 |
| V10 | Resume date must exist in inventory calendar | 25 |
| V11 | Resume time not blank; 0000-2359; > system time if today | 26 / 27 / 28 |
| V12 | Resume time within school operating hours | 29 |
| V13 | School contact phone and name must be present | 10 / 32 |
| V14 | Template 15 must exist and be active | 01* / 14 |
| V15 | Batch size must not exceed SMS balance | 08 |
| V16 | At least one student in list; at least one X-selected; Sel only X or blank | 09 / 09 / 12 |

\* Template-missing branch reuses message 01's text slot in the code.

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Class cancellation request | Entry screen | Class + cancel date/time + resume date/time |
| SMS template (15) | MKTSMT | Fixed wording of the message |
| School contact | MKTSTE | Sender name/number in the message |
| Class student | SSTMTML2 + SSTMSX + SSTMST (+ SSTHHYL1) | Recipient with a usable mobile number |
| Assembled message | in-session | Template + transaction data + student name |
| SMS batch | WRKLBL + WRKFIL | Per-student detail and text handed to SST895 |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SST896FM | Display | read/write | SCRN1 entry, SCRN2/SCRN3 list subfile, SCRN4 exit control |
| MENUCTL | Disk | read (chain) | Control values; SMS balance source (CTLQNV) |
| OPTIONE | Disk | read (chain 0183) | Balance switch |
| OPTIONS | Disk | read (chain 8220) | Student age limit (applied to phone selection) |
| TBLSTR | Disk | read (chain) | School name |
| INVCAL | Disk | read (chain) | Day-of-week lookup for cancel/resume dates |
| SGMOPN | Disk | read (setll/read) | Operating-day date range per school |
| SGMOPD | Disk | read (setll/read) | Operating hours per day of week |
| SGMCLS | Disk | read (chain) | Class master (status, actual dates, course unit) |
| SGMCLJ | Disk | read (setll/read) | Class schedule (day, times, teacher) |
| SGMCLJL1 | Disk | read (chain) | Class schedule lookup (teacher fallback) |
| SGMCCU | Disk | read (chain) | Course unit name/description |
| STCMSX | Disk | read (chain) | Teacher name |
| SSTMSX | Disk | read (chain) | Student name |
| SSTMST | Disk | read (chain) | Student birth date, phone, household number |
| SSTMTML2 | Disk | read (setll/read) | Student enrolments per class |
| SSTHHYL1 | Disk | read (setll/read) | Household phone numbers |
| *STHHD | Disk | (commented out, retired 24/11/2022) | Former household file |
| MKTSMT | Disk | read (chain 15) | SMS template text and status |
| MKTSTE | Disk | read (setll/read) | School SMS contacts |
| WRKLBL / WRKLBLL1 | Disk | update / read | Per-student batch detail (logical read on start-up) |
| WRKFIL | Disk | update / read | Per-student message text |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters class #, cancel date/time, resume date/time on SCRN1; Cmd02
   (SGM602) and Cmd03 (SST862) feed class # and contact; Cmd05/Cmd03 (SGM601) display
   class detail.
2. **Derivation:** class master -> course unit + school name + actual dates; class
   schedule -> day/times/teacher (and defaults); system date via DATE10/DAT507.
3. **Validation:** date rules (SGM525/DAT506/DAT512 + INVCAL + TBLF04), operating hours
   (SGMOPN/SGMOPD), school authority (SGM527), template (MKTSMT), contact (MKTSTE /
   SST862), balance (MENUCTL/OPTIONE).
4. **List build:** SSTMTML2 (enrolments) -> SSTMSX (name) -> SSTMST (birth date via
   SST509, phone, household) -> CHKMBL validity -> SSTHHYL1 fallback (GETHHY/GETTYP)
   -> SCRN3 subfile rows.
5. **Output:** per-student WRKLBL + WRKFIL records -> controller -> SST895 (SMS send;
   behaviour "Unable to determine from source code.") -> work files zapped.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry screen

| Field (business) | Behaviour |
|---|---|
| Date / Time banner | System date and time (display only) |
| Template message preview | Fixed template 15 text (display only); number field not editable |
| Class number | Editable; Cmd02 search; Cmd05 view detail (after class found) |
| Class cancel date (+ day of week) | Editable; day-of-week shown; defaults from class schedule |
| Class cancel time | Editable; defaults from class schedule |
| Class resume date (+ day of week) | Editable; day-of-week shown; defaults from class schedule |
| Class resume time | Editable; defaults from class schedule |
| School contact # (Cmd03, after class found) | Editable; auto-filled when the school has one 'S' contact |
| Name appeared in SMS | Display; from the selected contact |
| Error line | Validation messages (section 10 of the wiki) |
| Notice | "all SMS sent will be logged"; user responsible for contents |
| Keys | Cmd01 Return, Cmd02 Search Class #, Cmd03 School Contact #, Cmd05 View Class Detail, Cmd07 Accept |

### 14.2 SCRN2/SCRN3 -- Review/list screen

| Field (business) | Behaviour |
|---|---|
| Class number, school name | Display |
| Course unit code + description | Display |
| Actual commencement / end dates | Display (DD/MM/YYYY) |
| Day, start/end time, teacher #/name | Display (from class schedule) |
| Message preview | Full assembled message (display only) |
| Student rows (subfile, 9 per page) | Sel (X/blank, locked when not selectable), student #, name, enrolment start/end dates, mobile number, phone-from (Student/Father/Mother/Guardian) |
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
| 1 | SGM580 | SST896CL | School user authority check ('SCH', level 1, PRGNM 'SST896') | Available |
| 2 | MBRGET | SST896CL | Free work-file member name | Not found |
| 3 | ADDMBR | SST896CL | Add members to WRKLBL, WRKFIL | Not found |
| 4 | ADDLFMBR | SST896CL | Add logical member WRKLBLL1 | Not found |
| 5 | SST896 | SST896CL | Main program | Available (staged) |
| 6 | SST895 | SST896CL | SMS sender (status 'OK' only) | Not found |
| 7 | ZAPMBR | SST896CL | Zap work-file members | Not found |
| 8 | DATE10 | SST896 | System date (DDMMYYYY) | Available (CTLSRC) |
| 9 | DAT507 | SST896 | Date format conversion | Available (CTLSRC) |
| 10 | SGM525 | SST896 | DDMMYYYY calendar-date validation | Not found |
| 11 | DAT506 | SST896 | Date year-range validation | Not found |
| 12 | DAT512 | SST896 | Date to century/YYMMDD conversion | Available |
| 13 | DAT513 | SST896 | Next date on a given day of week | Not found |
| 14 | SST862 | SST896 | School contact selection | Not found |
| 15 | SGM602 | SST896 | Class number search | Available |
| 16 | SGM601 | SST896 | Class detail view | Available |
| 17 | SGM527 | SST896 | User school access authority check | Available |
| 18 | SST509 | SST896 | Age calculation | Not found |
| 19 | CHKMBL | SST896 | Mobile number validity check | Not found |
| 20 | GETALP | SST896 | Numeric to alphabetic conversion | Available (CTLSRC) |
| 21 | TBLF04 | SST896 | Day-table lookup (SZDAYC) | Available (MMSRC) |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SST896FM | SCRN1, SCRN2 (SFLCTL), SCRN3 (SFL), SCRN4 | SST896 |

## 17. Error Handling

- All validation failures raise a numbered message (01-32, listed in the wiki section
  10) on the error line and return the user to the current screen (GOTO SCR01 / SCR02);
  no data is lost on re-entry.
- The entry-point KA command exits with status 'NK'; the controller treats any
  non-'OK' status as "do not send" (it skips the SST895 call) and still performs
  cleanup.
- There is no explicit error handling around the controller's utility calls
  (MBRGET/ADDMBR/ZAPMBR); their failure modes are "Unable to determine from source
  code." (programs not staged).
- The SMS balance and empty-list checks act as pre-flight guards before the review
  screen is offered.

## 18. Security

- Entry gate: SGM580 ('SCH', minimum level 1, PRGNM 'SST896' -- the controller's own
  name; no program-name mismatch). The user's internal number and school number are
  passed into the program; a failed check ends the run at once.
- School scope: SGM527 re-check when the run school differs from the default school.
- No user-identifiable authorisation is embedded in the message; the sender identity is
  the school contact chosen on screen.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S606 To Inform Class Cancel] --> L2[Level 2: SST896CL controller]
    L2 --> L3a[SGM580 auth gate]
    L2 --> L3b[MBRGET member name]
    L2 --> L3c[ADDMBR work members]
    L2 --> L3d[ADDLFMBR logical member]
    L2 --> L3e[SST896 main program]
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
    L3e --> L4i[DAT513 next date on day]
    L3e --> L4j[SST862 contact select]
    L3e --> L4k[SST509 age calc]
    L3e --> L4l[CHKMBL mobile check]
    L3e --> L4m[GETALP alpha convert]
    L3e --> L4n[TBLF04 table lookup]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S606 | 1 |
| 2 | SST896CL | 1 |
| 3 | SGM580, MBRGET, ADDMBR, ADDLFMBR, SST896, SST895, ZAPMBR | 7 |
| 4 | DATE10, DAT507, SGM602, SGM601, SGM527, SGM525, DAT506, DAT512, DAT513, SST862, SST509, CHKMBL, GETALP, TBLF04 | 14 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S606] --> CLP[SST896CL controller]
    CLP --> A1[SGM580 auth]
    CLP --> A2[MBRGET]
    CLP --> A3[ADDMBR]
    CLP --> A4[ADDLFMBR]
    CLP --> P[SST896 main program]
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
    P --> B9[DAT513 next date on day]
    P --> B10[SST862 contact select]
    P --> B11[SST509 age calc]
    P --> B12[CHKMBL mobile check]
    P --> B13[GETALP alpha convert]
    P --> B14[TBLF04 table lookup]
    P --> F1[SST896FM display file]
    P --> F2[work files WRKLBL, WRKFIL]
```

## 21. Logical Architecture

- **Presentation:** 5250 display screens (SCRN1 entry; SCRN2/3 overlay list with 9-row
  subfile; SCRN4 control).
- **Business logic:** single OPM RPG program (SST896) implementing validation, list
  build, phone-number resolution, message assembly and batch preparation.
- **Control/orchestration:** OPM CL controller (SST896CL) owning authorisation,
  session work-file lifecycle, and the hand-off to the SMS sender.
- **Data:** read-only master data (class, schedule, students, households, contacts,
  templates, operating hours, calendar) plus two session work files as the hand-off
  payload.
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

- 1,343-line fixed-format OPM RPG with a long single main loop (GOTO/TAG based) plus 9
  subroutines; control flow is tag-based (SCR01/SCR02 loops) rather than subroutine
  decomposed.
- Repeated validation blocks for cancel and resume date/time are near-duplicates
  (separate error numbers, separate subroutine calls CHKOPN/CHKNXT).
- The student list build (LDSFLE) interleaves enrolment filtering, phone resolution and
  household fallback with multiple tags and indicators.

### 23.2 Notable Patterns

- Controller-managed session work files (MBRGET/ADDMBR/OVRDBF...ZAPMBR) as the
  hand-off payload to the SMS sender -- a shared pattern across the SST SMS family.
- Hardcoded SMS template number (15) with the on-screen template number field
  commented out.
- Indicator-driven screen field enablement (e.g. Cmd03/Cmd05 and the class field
  highlight only after a class is found).
- Soft-prompt pattern: the "differs from schedule" warning is set-and-suppressed via a
  one-shot indicator rather than a dialog.
- Day-table lookups via TBLF04 (table SZDAYC) for all day-of-week descriptions.

### 23.3 Missing Documentation

- SST895, SST862, SGM525, DAT506, DAT513, SST509, CHKMBL, MBRGET, ADDMBR, ADDLFMBR,
  ZAPMBR: not staged -- interfaces documented from call sites only.
- Business meaning of system option 0183 (zeroes the SMS balance when present) is not
  documented in source.
- Parameter naming in the entry PARM list (school parameter) does not fully reconcile
  with the names used in the code (OUTSTR vs STRNUM); the mapping is documented
  behaviourally, not field-by-field.

### 23.4 Commented-out / removed code

| Lines | Change marker | What was removed |
|---|---|---|
| 556-561 | 271017 | Resume date must be between actual start/end dates (error 24 retired) |
| 642-651 | 310715 | Resume day/time differs-from-schedule prompt (error 30 retired) |
| 323 | (unmarked) | Pre-change resume time default line (superseded 27/01/2011: default only when the user has not entered a resume date) |
| 40 | 24112 | *STHHD household file open (replaced by SSTHHYL1) |
| 1003-1005 | 24112 | Direct *STHHD household chain (replaced by GETHHY) |
| 969 | (unmarked) | Alternate phone copy to PHONE before validation |
| 1185, 1188 | (unmarked) | Alternate exit path in NXTLES calendar walk |
| 1206-1217 | (unmarked) | Alternate DAT512/DAT513 calls in NXTLES |
| DSPF 48-56 | (unmarked) | On-screen message number field (template number hardcoded instead) |

All lines in this table have column 7 = '*' in the staged source (verified). RPG lines
52, 154-156 and 949-960 carry 13124/06124 change markers in columns 1-5 but are
ACTIVE code (column 7 blank or a record-name character): the OPTIONS 8220 age-limit
read and the under-age-to-household routing are in force, not removed.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SST896FM | Display file (staged) | Available |
| SGMCLS | Class master | Available (SCSRC family, read-only use) |
| SGMCLJ / SGMCLJL1 | Class schedule | Available (SCSRC family, read-only use) |
| SGMCCU | Course unit | Available (SCSRC family, read-only use) |
| STCMSX | Teacher master | Available (SCSRC family, read-only use) |
| SSTMSX | Student master | Available (SCSRC family, read-only use) |
| SSTMST | Student detail | Available (SCSRC family, read-only use) |
| SSTMTML2 | Student class schedule | Available (SCSRC family, read-only use) |
| SSTHHYL1 | Household phone lookup | Available (SCSRC family, read-only use) |
| *STHHD | Retired household file | Not used (commented out) |
| MKTSMT | SMS template master | Available (SCSRC family, read-only use) |
| MKTSTE | School SMS contact | Available (SCSRC family, read-only use) |
| TBLSTR | School master | Available |
| SGMOPN / SGMOPD | School operating hours | Available (SCSRC family, read-only use) |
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
| SGM580 | Available |
| MBRGET | Not found |
| ADDMBR | Not found |
| ADDLFMBR | Not found |
| SST896 | Available (staged) |
| SST895 | Not found |
| ZAPMBR | Not found |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| SGM525 | Not found |
| DAT506 | Not found |
| DAT512 | Available |
| DAT513 | Not found |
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
| SST896FM | Available (staged) |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 21 external program calls: 10 Available (SGM580, SST896, DATE10, DAT507, DAT512,
  SGM602, SGM601, SGM527, GETALP, TBLF04) and 11 Not found (MBRGET, ADDMBR, ADDLFMBR,
  ZAPMBR, SST895, SGM525, DAT506, DAT513, SST862, SST509, CHKMBL).
- 1 display file staged; 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST896CL.CLP | 49 | 01_SOURCE_FILE/SST896CL_To_Inform_Class_Cancel/SST896CL.CLP |
| SST896.RPG | 1,343 | 01_SOURCE_FILE/SST896CL_To_Inform_Class_Cancel/SST896.RPG |
| SST896FM.DSPF | 241 | 01_SOURCE_FILE/SST896CL_To_Inform_Class_Cancel/SST896FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SST896CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, 'SST896') | _SUBPROGRAMS (SGM580.rpg) |
| MBRGET | Free member name | Not found |
| ADDMBR | Add WRKLBL/WRKFIL members | Not found |
| ADDLFMBR | Add WRKLBLL1 logical member | Not found |
| SST896 | Main program (9 parameters incl. returned status) | This module folder |
| SST895 | SMS sender (only when status 'OK') | Not found |
| ZAPMBR | Remove the 3 work-file members | Not found |

### D.2 SST896 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date (DDMMYYYY) | CTLSRC (confirmed available) |
| DAT507 | DMY/YMD date conversions | CTLSRC (confirmed available) |
| SGM602 | Class number search (Cmd02) | 01_SOURCE_FILE/SGM602_Class_Master_Enquiry |
| SGM601 | Class detail view (Cmd05 / list Cmd03) | _SUBPROGRAMS (SGM601.rpg) |
| SGM527 | School access authority check | _SUBPROGRAMS (SGM527.rpg) |
| SGM525 | DDMMYYYY format validation | Not found |
| DAT506 | Year-range validation | Not found |
| DAT512 | Date to century/YYMMDD | _SUBPROGRAMS (DAT512.rpg) |
| DAT513 | Next date on a given day of week | Not found |
| SST862 | School contact selection | Not found |
| SST509 | Age from birth date | Not found |
| CHKMBL | Mobile number validity | Not found |
| GETALP | Numeric class # to alpha | CTLSRC (confirmed available) |
| TBLF04 | Day-table lookup (SZDAYC) | MMSRC (confirmed available) |
