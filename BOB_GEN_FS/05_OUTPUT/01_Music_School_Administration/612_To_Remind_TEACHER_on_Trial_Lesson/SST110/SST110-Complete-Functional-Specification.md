# SST110 -- To Remind TEACHER on Trial Lesson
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

**To Remind TEACHER on Trial Lesson** (menu S612) allows a school administration user to
send an SMS to the students of a teacher whose trial lesson is coming up. The user
enters the teacher number and the trial lesson date and start time, confirms the school
contact that signs the message, reviews the system-built list of the teacher's students
with valid mobile numbers, selects the recipients, and accepts. The accepted batch is
written to a per-session work file and the program itself calls the SMS dispatch program
(MKT660) to send the messages; the controller only owns authorisation, work-file
lifecycle, and cleanup.

The message wording comes from a fixed SMS template (number 59, hardcoded). The trial
lesson time is restricted to 08:00-20:59 and to the school's configured operating hours.
All SMS sent are logged, and the user is reminded on screen that they are responsible
for the message contents.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST110CL.CLP | 46 | Controller: auth, work-file setup, call, cleanup |
| SST110.RPG | 677 | Main program: entry screen, validation, student list, batch build, SMS dispatch call |
| SST110FM.DSPF | 163 | Display file: SCRN1 (entry), SCRN2 (list control), SCRN3 (subfile), SCRN4 (exit control) |

### 1.2 Scope

In scope: the controller call chain, entry and list screens, all validations, student
list build rules, phone-number selection rules, work-file batch build, and the hand-off
to the SMS dispatch program (MKT660 call parameters).
Out of scope / not traceable: the internal behaviour of MKT660 (SMS dispatch) and of the
un-staged support programs (SST862, SGM525, DAT506, DAT512 internals, STC501 internals,
CHKMBL, MBRGET, ADDMBR, ADDLFMBR, ZAPMBR) -- "Unable to determine from source code."

## 2. Program Overview

### 2.1 SST110CL (CLP, controller)

1. Retrieves the signed-in user profile (RTVUSRPRF).
2. Calls SGM580 with group 'SCH', the user profile, minimum level 1 (MINLVL variable
   initialised to 1), and program name 'SST110'. On a non-'OK' cancel code the program
   jumps to ENDALL and ends.
3. Creates a session work-file member (MBRGET), adds a member to the work list file
   WRKLBL (ADDMBR), adds a logical member WRKLBLL1 over WRKLBL (ADDLFMBR), and overrides
   both files to the member with SHARE(*YES).
4. Calls SST110 with nine parameters: internal user number, default school number,
   message source, message type, reference type, school number, message text 1 (256),
   message text 2 (203), and a two-character cancel code (returned).
5. Removes all file overrides (DLTOVR *ALL) and zaps the two work-file members
   (ZAPMBR x2), then ends. Note: the controller performs no SMS sending of its own --
   the RPG program calls the dispatch program directly.

### 2.2 SST110 (RPG, main program)

A fixed-format OPM display program. It:

- initialises message header fields ('1 ' source = by teacher number, 'SCH' type = from
  school, 'E' reference = teacher), loads control values (menu control record, system
  option 0183 balance switch, system date via DATE10/DAT507, fixed template 59), and
  resolves the school from the user's default school number (school master chain);
- clears any leftover records in the session work-file member;
- runs the entry screen loop (SCRN1) with all input validation (sections 3.1, 6, 10);
- builds the teacher's student list into subfile SCRN3 (subroutine LDSFLE);
- on acceptance (Cmd07 on the list screen) writes one batch record per selected student
  to WRKLBL, calls MKT660 (SMS dispatch) with the assembled message, and ends (LR).

Subroutines: GETPHN (auto-default single school contact of type 'S'), CHKOPN (trial
lesson time within school operating hours), LDSFLE (load the student list subfile),
INTDTL (initialise subfile row).

### 2.3 SST110FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Entry: teacher # (+ name display), trial lesson date (+ day of week), trial lesson start time, school contact # (display), name appeared in SMS (display), template message preview, error line. Keys: Cmd01 (Return), Cmd02 (Search Teacher #), Cmd03 (Search SMS School Contact #), Cmd07 (Accept) |
| SCRN3 | Subfile (SFLSIZ 9 / SFLPAG 8): Sel (X/check), student #, student name, mobile phone |
| SCRN2 | Subfile control (overlay): message preview, list column headers (Sel / # / Name / Phone), error line. Keys: Cmd01 (Return), Cmd07 (Accept, shown when the list has rows) |
| SCRN4 | Exit control screen shown behind the list screen (Return / Accept hints) |

## 3. Functional Specification

### 3.1 Entry Screen (SCRN1)

The screen shows the system date/time, the fixed SMS template preview, and input fields:
teacher number (with name display once found), trial lesson date (with day of week),
trial lesson start time, school contact #, and the name that appears in the SMS. A
notice states that all SMS sent are logged and that the user is responsible for the
message contents.

Sequence per screen entry:

1. Cmd01 (Return): end with status 'NK'; nothing is sent.
2. Template check: template 59 must exist and be active (status 'A'); otherwise error
   (01/02).
3. Cmd02 (Search Teacher #): opens the teacher number search (STC501); the returned
   number fills the teacher field.
4. Cmd03 (Search SMS School Contact #): opens the school contact selection (SST862) for
   the school; the returned contact phone and name fill the contact fields.
5. Teacher validation: the teacher number must exist (error 18); the teacher name is
   then displayed.
6. Date validation: not blank (03), DDMMYYYY format via SGM525 (04), year range via
   DAT506 (message from DAT506), on or after the system date (05).
7. Calendar check: the date must exist in the inventory calendar (06); the day of week
   is resolved and shown.
8. Time validation: not blank (07); between 08:00 and 20:59 with minutes <= 59 (08);
   later than the current system time if the date is today (09); within the school
   operating hours for that day (10).
9. School contact check: auto-defaulted when the school has exactly one 'S' contact
   (GETPHN) or chosen via Cmd03; phone (15) and name (13) are mandatory.
10. Message assembly: template 59 parts + teacher name + trial lesson date/time +
    contact phone + contact name; preview displayed.
11. Student list build (section 3.2); if the list has no rows, an error is shown
    (message 09 text reused) and the user re-enters.
12. Cmd07 (Accept): proceed to the list screen.

### 3.2 Teacher Student List Build (subroutine LDSFLE)

For the selected teacher, the program reads the teacher student schedule (STCMST) from
the teacher's first row in key order and, per student:

- terminates the read at the first row whose primary schedule date is after the system
  date, and also terminates at the first row whose secondary schedule date (when
  present) is before the system date;
- looks at the student's phone number: it must be present, must start with the '+65'
  country prefix (the prefix is stripped), and the remaining number must pass the
  mobile validity check (CHKMBL);
- marks the row selectable ('X') when a valid number is found (the stripped number is
  kept for the batch), or locks the row to non-selectable (select flag blank)
  otherwise.

Each row is written to the subfile with student number, student name and phone number.
The row count and the selectable count are carried forward to the list-screen checks.
(The exact business meaning of the two schedule date fields is "Unable to determine
from source code.")

### 3.3 Review / List Screen (SCRN2 + SCRN3)

Shows the full message preview and the student subfile (Sel / # / Name / Phone).

- Cmd01 (Return): back to the entry screen (status set to 'NK'; nothing sent yet).
- Entry validation of the list: the subfile must have records (error 17), at least one
  student must be selectable (error 12), the Sel column must be 'X' or blank only
  (error 12, invalid values cleared), and at least one 'X' must remain (error 12).
- Cmd07 (Accept): for each 'X' row, the program checks the work list file for an
  existing record with the same student number; if none exists it writes a batch record
  (student number, student name, phone used, school number), otherwise the row's select
  flag is cleared. If nothing was written, error 12 is shown. Otherwise the program
  calls MKT660 (message source '3', type 'SCH', the school number, source type 'E'
  (teacher), the assembled message text (256) and a blank second text (203)) and ends
  with status 'OK'.

### 3.4 Controller Hand-Off

After SST110 returns, the controller removes all overrides and zaps the two work-file
members, regardless of 'OK' or 'NK'. The controller contains no SMS sender call; the
dispatch (MKT660) is performed inside the RPG. The sending/logging detail inside
MKT660 is "Unable to determine from source code." (MKT660 not staged).

## 4. Logical Application Structure

```
Menu S612
  +-- SST110CL (controller)
      +-- SGM580 ............ school user authority gate
      +-- MBRGET/ADDMBR/ADDLFMBR .... session work-file member setup
      +-- SST110 ............ main program
      |     +-- DATE10, DAT507 ...... system date handling
      |     +-- STC501 .............. teacher number search (Cmd02)
      |     +-- SST862 .............. school contact selection (Cmd03, called twice)
      |     +-- SGM525, DAT506 ...... date format / year-range checks
      |     +-- DAT512, TBLF04 ...... calendar conversion / day-table lookup
      |     +-- CHKMBL ................ mobile number validity check
      |     +-- MKT660 ................ SMS dispatch (called by the RPG, not the CLP)
      +-- ZAPMBR x2 ......... work-file member cleanup
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school authority check.
Only an authorised user gets a session work-file member and the entry screen. The
program clears leftover work-file records, resolves the school from the user's default
school number, and loads the fixed template 59. On the entry screen the user selects a
teacher (typed or searched); the system validates the teacher, the trial lesson date
(format, year range, not in the past, inventory calendar day) and time (not blank,
08:00-20:59, future-if-today, within operating hours), and the school contact (phone
and name). The final message is assembled and previewed, and the teacher's student list
is built with selectability determined by mobile number validity. If no student row
exists, an error is shown and the user re-enters. Cmd07 opens the list screen, where
the user marks students 'X' and accepts. Acceptance writes one work-file record per
selected student (skipping duplicates) and the program calls the SMS dispatch program
MKT660 and ends. The controller then removes overrides and zaps the work-file members.
Returning from the entry screen at any point ends the run with 'NK' and sends nothing.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S612 To Remind TEACHER on Trial Lesson] --> B[Controller SST110CL]
    B --> C[SGM580 school user auth, level 1, program SST110]
    C --> D{Auth OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[Create and override per-session work file members]
    E --> F[Run SST110, clear old work file records]
    F --> G[Resolve school from default school number, load fixed SMS template 59]
    G --> H[Screen 1: enter teacher, trial lesson date and time]
    H --> I{Cmd 01 Return}
    I -- yes --> K[End with status NK, nothing sent]
    I -- no --> J{Template 59 exists and active}
    J -- no --> H
    J -- yes --> L{Teacher exists}
    L -- no --> H
    L -- yes --> M{Date valid, in calendar, not in past}
    M -- no --> H
    M -- yes --> N{Time 08:00-20:59, in future if today, in operating hours}
    N -- no --> H
    N -- yes --> O{School contact phone and name present}
    O -- no --> H
    O -- yes --> P[Build final SMS text and show preview]
    P --> Q[Build student list from teacher student schedule, mark selectable rows]
    Q --> R{At least one student in list}
    R -- no --> H
    R -- yes --> S[Screen 2: review message and student list]
    S --> T{Cmd 01 Return}
    T -- yes --> H
    T -- no --> U{List present, at least one selectable, at least one X selected}
    U -- no --> S
    U -- yes --> V[Cmd 07 Accept: write one batch record per selected student]
    V --> W[Program calls MKT660 to send the SMS batch and ends with OK]
    W --> X[Remove overrides, zap work file members, end]
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Auth check returns 'OK' | SGM580 cancel code | controller ends (ENDALL) |
| D2 | Template 59 exists and status 'A' | MKTSMT chain + status field | error 01 / 02, re-enter |
| D3 | Teacher number exists | teacher master chain | error 18, re-enter |
| D4 | Trial lesson date non-blank, valid format, year range, >= system date | user input / SGM525 / DAT506 / system date | errors 03 / 04, re-enter |
| D5 | Trial lesson date in inventory calendar | DAT512 + INVCAL + TBLF04 | error 06, re-enter |
| D6 | Trial lesson time non-blank, 08:00-20:59, minutes <= 59 | user input | errors 07 / 08, re-enter |
| D7 | If date is today, time later than system time | system time (TIME) | error 09, re-enter |
| D8 | Trial lesson time within operating hours | SGMOPN + SGMOPD (CHKOPN) | error 10, re-enter |
| D9 | School contact phone and name present | GETPHN / SST862 result | errors 15 / 13, re-enter |
| D10 | At least one student row in built list | row count after LDSFLE | error (09 text reused), re-enter |
| D11 | List screen: subfile has records | indicator 51 | error 17, re-enter |
| D12 | List screen: at least one selectable row | selectable count | error 12, re-enter |
| D13 | Sel column is 'X' or blank only | subfile rows | error 12, value cleared |
| D14 | At least one student marked 'X' | count of X rows | error 12, re-enter |
| D15 | Student number not already in work file | work logical chain | row skipped (SEL cleared) |
| D16 | Final Accept (Cmd07 on list screen) | command key | re-enter |
| D17 | Status 'OK'/'NK' returned to controller | CANCOD | controller cleanup only (no sender call either way) |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 not 'OK' | Ended (no module run) |
| Authorising | SGM580 'OK' | Entry screen (work files prepared, cleared) |
| Entry screen | Cmd01 Return | Ended with 'NK' (nothing sent) |
| Entry screen | any validation failure | Entry screen (error shown) |
| Entry screen | all validations pass + Cmd07 | Review/list screen |
| Review/list screen | Cmd01 Return | Entry screen (status 'NK') |
| Review/list screen | validation failure | Review/list screen (error shown) |
| Review/list screen | Cmd07 Accept | Batch prepared ('OK'), MKT660 called |
| Batch prepared | program ends (LR) | Controller cleanup (overrides removed, members zapped) |
| Any end path | controller cleanup | Ended |

## 8. Business Rules

(Embedded in full from `SST110-Business-Rules-Wiki.md`, section 4.)

### BR-001: School User Authentication Required
Before any module processing, the controller checks the signed-in user profile against
the school user authority table using the 'SCH' group at minimum access level 1 for
program name 'SST110'. If the check does not return 'OK', the controller exits
immediately and the module never runs.
Source: SST110CL.CLP lines 24-31.

### BR-002: A Temporary Per-Session Workspace Is Created and Removed
The controller creates a new work-file member for each session (via MBRGET/ADDMBR/
ADDLFMBR) and overrides the work list file (WRKLBL) and its logical (WRKLBLL1) to that
member with share access. After the program returns, all overrides are removed
(DLTOVR *ALL) and the two members are zapped (ZAPMBR), so every session starts clean and
leaves no residue.
Source: SST110CL.CLP lines 34-38 and 42-44.

### BR-003: Leftover Records From A Previous Session Are Cleared
On start-up the program deletes all remaining records in the work-file member before the
first screen is displayed, so a previously interrupted session cannot contaminate the
new batch.
Source: SST110.RPG lines 116-121.

### BR-004: SMS Template Number 59 Is Hardcoded
The module always uses SMS template number 59 (header note: "Hard code message template
number 59"). There is no on-screen template number field. The template must exist in the
SMS template file and must have status 'A' (active); otherwise the module stops with an
error and nothing can be sent.
Source: SST110.RPG lines 129-138 and 153-167; header note line 10.

### BR-005: The Module Runs Against The User's Default School
The default school number returned by the authorisation check is passed into the program
and used to resolve the school record and to drive all school-scoped lookups (school
contact, operating hours, message header school). The staged source provides no
cross-school selection and contains no cross-school authority re-check; the module is
bound to the user's default school.
Source: SST110CL.CLP line 39; SST110.RPG lines 125-127.

### BR-006: The Teacher Must Exist
The teacher number entered (or returned by the teacher search) must resolve to a teacher
master record; otherwise the error "Please enter valid teacher number." is shown and the
user must re-enter. When found, the teacher name is displayed on screen and is later
inserted into the message text.
Source: SST110.RPG lines 191-197.

### BR-007: Trial Lesson Date Required, Formatted, Year-Range Checked, And Not In The Past
The trial lesson date must not be blank, must be a valid DDMMYYYY calendar date (format
check by program SGM525), must be within the allowed year range (check by program
DAT506, which supplies its own message text), and must be on or after the system date.
Source: SST110.RPG lines 199-238.

### BR-008: Trial Lesson Date Must Be An Inventory Calendar Day
The trial lesson date must resolve to a day of week in the inventory calendar; otherwise
the module reports "Trial Lesson Date not found in inventory calendar." The resolved day
of week is translated to its 3-letter description via the day table (table SZDAYC,
lookup TBLF04) and shown on screen.
Source: SST110.RPG lines 240-275.

### BR-009: Trial Lesson Time Required And Restricted To 08:00-20:59
The trial lesson time must not be blank and must be a valid HHMM time: it must be at
least 08:00 and earlier than 21:00, and the minute part must not exceed 59. Any
violation shows "Invalid Trial Lesson Time entered."
Source: SST110.RPG lines 277-299.

### BR-010: If The Trial Lesson Date Is Today, The Time Must Be In The Future
If the trial lesson date equals the system date, the trial lesson time must be strictly
later than the current system time; otherwise the module shows the "Time must be >
system time, if Trial lesson date is today." message.
Source: SST110.RPG lines 301-308.

### BR-011: Trial Lesson Time Must Fall Within School Operating Hours
The trial lesson time must fall within the school's operating hours for that day of the
week, as defined in the school operating-day master (valid date range must include the
trial lesson date; a zero valid-to date is treated as open-ended) and the operating-hour
detail (day of week, start time inclusive, end time exclusive). If no matching operating
window exists, the error "Trial Lesson Time not within operation hour." is shown.
Source: SST110.RPG lines 310-316 and subroutine CHKOPN (lines 614-648).

### BR-012: School SMS Contact Must Exist And Be Confirmed
The message is attributed to a school contact (name shown in the SMS as the sender name,
phone included in the text). On the first entry pass the system auto-fills the contact
when the school has exactly one contact of type 'S' in the school contact file; the user
can also (re)select via Cmd 03, which opens the school contact selection (program
SST862). Both the contact phone number and the contact/store name are mandatory.
Source: SST110.RPG lines 177-187, 318-347; subroutine GETPHN (lines 588-610).

### BR-013: The Final SMS Text Is Built From Template 59 Pieces Plus Transaction Data
The outgoing message is assembled from the template's text parts plus the teacher name,
the trial lesson date (DD/MM/YYYY with day of week), the start time (HH:MM), the school
contact phone number and the contact name. The complete assembled message is displayed
on screen (message preview) before the user can accept. A second message text field is
prepared but left blank for this module.
Source: SST110.RPG lines 350-382.

### BR-014: The Student List Is Built From The Teacher's Student Schedule
The student list is built by reading the student schedule rows of the entered teacher
(file STCMST, read from the teacher's first row in key order). The read terminates at the
first row whose primary schedule date is after the system date, and also terminates at
the first row whose secondary schedule date (when present) is before the system date.
Each remaining row is shown with the student number, student name and the student's
phone number.
Source: SST110.RPG lines 505-584 (subroutine LDSFLE). The exact meaning of the two
schedule date fields and the file key layout are "Unable to determine from source
code." (file definition not staged).

### BR-015: A Student Row Is Selectable Only If A Valid Mobile Number Is Found
For each student row the phone number is checked: it must start with the country prefix
'+65'; the prefix is then stripped and the remaining number must pass the mobile number
validity check (program CHKMBL). Rows with a blank, wrongly-prefixed, or invalid number
are shown but not selectable.
Source: SST110.RPG lines 530-566 and 570.

### BR-016: At Least One Student Must Be Present In The List
After the list is built, if no student row was produced for the teacher, the module
displays an error and the user must re-enter (the message text shown is the one stored
at message number 09 in the program; see section 23.4 and the wiki section 10 note on
error-text reuse). On the list screen, a list with no rows at all shows "There is no
record in the browse list. Please check." and a list with no selectable rows shows
"There is no record selected for SMS to be sent."
Source: SST110.RPG lines 387-391 and 407-416.

### BR-017: List Screen Selection Rules
On the list screen the selection column accepts 'X' (select) or blank only; any other
entry produces the "no record selected" error and the invalid value is cleared. At least
one student row must be marked 'X' before acceptance is allowed.
Source: SST110.RPG lines 418-444 and 449-453.

### BR-018: On Final Acceptance, One Batch Record Is Written Per Selected Student
When the user presses Accept on the list screen, for every student marked 'X' the
program checks the work list file for an existing record with the same student number;
if none exists it writes a batch record carrying the student number, student name, the
phone number to be used, and the school number (twice, in the record's two school
fields). A student number already present in the work file is skipped (and its select
flag cleared). If, after this pass, no record was written, the "no record selected"
error is shown.
Source: SST110.RPG lines 458-485.

### BR-019: The Accepted Batch Is Sent By The Program Calling MKT660 Directly
After the batch records are written, the program calls the SMS dispatch program MKT660
with: message source '3', message type 'SCH' (from school), the school number, source
type 'E' (teacher), the assembled message text (256 characters) and a blank second
message text (203 characters). The program then ends. The internal send/log behaviour of
MKT660 is "Unable to determine from source code." (MKT660 is not staged), but the screen
notice confirms that all sent SMS are logged. Note the difference from sibling modules:
the controller does not call an SMS sender; the RPG performs the send itself.
Source: SST110.RPG lines 487-500; SST110CL.CLP (no sender call).

### BR-020: The SMS Balance Is Loaded But Not Enforced In The Staged Program
On start-up the program loads the available SMS count: if a system option record
(option 0183) exists, the available count is treated as zero; otherwise the count equals
the value held in the menu control record. However, the staged program contains no
comparison of the batch size against this count, and the "SMS bal qty is not sufficient
for send message." message (number 11) is defined but never raised. It is "Unable to
determine from source code." whether the balance is enforced elsewhere (for example
inside MKT660, which is not staged).
Source: SST110.RPG lines 94-97; error text 11 at line 670.

### BR-021: Returning From Entry Cancels Without Sending
Cmd 01 (Return) on the entry screen ends the run with status 'NK'; nothing is written or
sent. Cmd 01 (Return) on the list screen sets the status to 'NK' and returns to the
entry screen without sending; if the user later re-accepts, the status is reset to
'OK'.
Source: SST110.RPG lines 146-151 and 401-405.

### BR-022: All Sent SMS Are Logged And The User Is Responsible
The entry screen carries the standing notice: "Please be reminded that all SMS sent will
be logged. You are responsible for the message contents sent."
Source: SST110FM.DSPF lines 57-64.

## 9. User Stories

(Embedded in full from `SST110-User-Stories.md`.)

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can send trial-lesson reminder SMS.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, group 'SCH', minimum level 1, program name 'SST110').
- If the check does not return 'OK', the controller ends immediately and no screen is
  shown.
- On success, my internal user number, access level, default school number and spell
  level are available to the program.

### US-002 | Get a clean temporary workspace for every session
As a **school administration user**, I want each run to use its own temporary work file
that is cleared afterwards, so that a previous or interrupted run can never mix data
into my batch.
Acceptance criteria:
- The controller creates a new work-file member and overrides the work list file (and
  its logical) to it before the program runs.
- The program deletes any leftover records in that file before the first screen.
- After the run (whether accepted or cancelled), overrides are removed and the member
  is zapped.

### US-003 | See the fixed SMS template and its wording before entering anything
As a **school administration user**, I want to see the exact message wording that will
be used, so that I know what students will receive.
Acceptance criteria:
- The module always loads SMS template number 59 (hardcoded; there is no on-screen
  template number field).
- If template 59 does not exist, an error is shown; if it exists but is not active
  (status other than 'A'), an error is shown; in both cases nothing can be sent.
- The template preview text is displayed on the entry screen and again on the list
  screen.

### US-004 | Pick the teacher by number or by searching
As a **school administration user**, I want to enter or search the teacher number, so
that I can target the correct teacher quickly.
Acceptance criteria:
- Cmd 02 opens the teacher number search (program STC501) and fills the teacher field.
- The teacher number must exist in the teacher master; otherwise "Please enter valid
  teacher number." is shown.
- Once a valid teacher is entered, the teacher name is displayed on screen.
- The module runs against my default school (no cross-school selection is provided).

### US-005 | Be validated on the trial lesson date
As a **school administration user**, I want invalid trial lesson date entries rejected
with a clear message, so that students are never reminded about an impossible lesson
date.
Acceptance criteria:
- The trial lesson date is mandatory; blank shows "Trial Lesson Date must not be
  blank."
- The date must be a valid DDMMYYYY calendar date and within the allowed year range
  (format check by SGM525, year-range check by DAT506 which supplies its own message).
- The date must be on or after the system date.
- The date must exist in the inventory calendar; otherwise "Trial Lesson Date not found
  in inventory calendar." is shown.
- The day of week of the date is shown on screen.

### US-006 | Be validated on the trial lesson start time
As a **school administration user**, I want invalid trial lesson time entries rejected,
so that the reminder I send is feasible.
Acceptance criteria:
- The trial lesson time is mandatory; blank shows "Trial Lesson Time must not be
  blank."
- The time must be between 08:00 and 20:59 (inclusive); otherwise "Invalid Trial Lesson
  Time entered." is shown.
- If the trial lesson date is today, the time must be later than the current system
  time; otherwise the "Time must be > system time, if Trial lesson date is today."
  message is shown.
- The time must fall within the school's operating hours for that day of the week
  (operating-day valid range must cover the date; time within the start/end window);
  otherwise "Trial Lesson Time not within operation hour." is shown.

### US-007 | Choose the school contact that appears in the SMS
As a **school administration user**, I want the school contact (name and number) that
appears in the SMS to be correct, so that students see who the message is from.
Acceptance criteria:
- If my school has exactly one contact of type 'S' in the school contact file, it is
  filled in automatically on the first pass.
- Cmd 03 opens the school contact selection (program SST862) to change or pick the
  contact.
- Both the contact phone number and the contact/store name are mandatory; a missing
  phone shows "Contact phone number not found.Pls check SMS school contact file." and a
  missing name shows "Store Name is blank, check School Contac# !".

### US-008 | See the full message that will be sent
As a **school administration user**, I want to read the complete assembled message
before accepting, so that I can verify the teacher, dates, time and the sender name.
Acceptance criteria:
- The preview combines the template 59 text parts with the teacher name, the trial
  lesson date (DD/MM/YYYY with day of week), the start time (HH:MM), the school
  contact phone number and the contact name.
- The preview is shown on the entry screen once all validations pass, and again on the
  list screen.
- The screen reminds me that all sent SMS are logged and that I am responsible for the
  message contents.

### US-009 | See the list of the teacher's students with their mobile numbers
As a **school administration user**, I want a list of the teacher's students with the
mobile number that will be used, so that I can judge who can actually receive the SMS.
Acceptance criteria:
- The list is built from the teacher's student schedule rows (file STCMST), starting at
  the teacher's first row in key order; the read stops at the first row whose primary
  schedule date is after the system date, or whose secondary schedule date (when
  present) is before the system date.
- Each row shows the student number, student name and the student's phone number.
- A row is selectable only if the phone number starts with '+65' (the prefix is
  stripped before use) and the remaining number passes the mobile validity check
  (CHKMBL).
- Rows without a usable number are shown but not selectable (select flag locked to
  blank).
- If no student row is produced, an error is shown and I must re-enter (the displayed
  message text is the one stored at message number 09 in the program).

### US-010 | Select the students to be reminded
As a **school administration user**, I want to mark exactly which students receive the
SMS, so that I can limit the batch.
Acceptance criteria:
- The list screen must contain at least one row; otherwise "There is no record in the
  browse list. Please check." is shown.
- The list must contain at least one selectable row; otherwise "There is no record
  selected for SMS to be sent." is shown.
- The selection column accepts 'X' (select) or blank only; any other character produces
  the selection error and is cleared.
- If no student is marked 'X', acceptance is blocked with the same selection error.
- Cmd 01 (Return) from the list screen goes back to the entry screen without sending.

### US-011 | Accept the batch and have the SMS sent
As a **school administration user**, I want one Accept action to prepare and dispatch
the whole batch, so that sending is a single controlled step.
Acceptance criteria:
- Cmd 07 (Accept) on the list screen writes, for every 'X' student, a batch record to
  the session work file carrying the student number, student name, the phone number to
  be used, and the school number.
- A student number already present in the work file is skipped (its select flag is
  cleared); if nothing is written, the selection error is shown.
- The program then calls the SMS dispatch program MKT660 (message source '3', type
  'SCH', the school number, source type 'E' (teacher), the assembled message text, and
  a blank second text field) and ends.
- The dispatch program's internal send/logging behaviour is "Unable to determine from
  source code." (MKT660 is not staged).
- The controller then removes overrides and zaps the work-file members.

### US-012 | Cancel out without sending anything
As a **school administration user**, I want to leave the module at any point without
sending, so that a mistaken entry cannot be dispatched.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the run with status 'NK'; no SMS is prepared
  or sent.
- Cmd 01 (Return) on the list screen sets status 'NK' and returns to the entry screen
  without sending; a later Accept resets the status to 'OK' and proceeds.

## 9A. Embedded ERD (Business View)

(Full content of `SST110-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Teacher Master | STCMSX | Teacher number | Teacher existence check; teacher name for the message |
| Teacher Student Schedule | STCMST | Teacher number (then per-student rows) | The teacher's students: number, name, phone, schedule dates |
| School Master | TBLSTR | School number | School resolved from the user's default school number |
| SMS Template | MKTSMT | Template number (59 fixed) | Message wording |
| School Contact | MKTSTE | School number | Sender name/number shown in the SMS ('S' type) |
| School Operating Day | SGMOPN | School number | Operating days with valid date range |
| Operating Hour | SGMOPD | School + day of week | Opening start/end time per day |
| Inventory Calendar | INVCAL | Century + date | Day-of-week existence check for the trial lesson date |
| Menu Control | MENUCTL | Control key | Source of the SMS balance value |
| System Option | OPTIONE | Option key (0183) | Zeroes the SMS balance when the record exists |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | Student number | Per-student batch records written on acceptance |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ SCHOOL_CONTACT : "contacted via"
    SCHOOL_MASTER ||--o{ SCHOOL_OPERATION_DAY : "operates on"
    SCHOOL_OPERATION_DAY ||--o{ OPERATION_HOUR : "hour window per day"
    TEACHER_MASTER ||--o{ TEACHER_STUDENT_SCHEDULE : "has students"
    TEACHER_STUDENT_SCHEDULE }o--o| INVENTORY_CALENDAR : "dates checked against"
    SMS_TEMPLATE ||--o{ SMS_BATCH_LIST : "words the message"
    SCHOOL_CONTACT ||--o{ SMS_BATCH_LIST : "signs the message"
    SCHOOL_MASTER ||--o{ SMS_BATCH_LIST : "school of the batch"
    SYSTEM_CONTROL ||--o{ SMS_BATCH_LIST : "balances the batch"

    SCHOOL_MASTER {
        string SchoolNumber
        string SchoolName
    }
    TEACHER_MASTER {
        string TeacherNumber
        string TeacherName
    }
    TEACHER_STUDENT_SCHEDULE {
        string TeacherNumber
        string StudentNumber
        string StudentName
        string MobilePhone
        date PrimaryScheduleDate
        date SecondaryScheduleDate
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
        string SchoolCode
        string DayOfWeek
        time StartTime
        time EndTime
    }
    INVENTORY_CALENDAR {
        string Century
        string Date
        string DayOfWeek
    }
    SYSTEM_CONTROL {
        string SmsBalanceValue
        string BalanceSwitchOption
    }
    SMS_BATCH_LIST {
        string StudentNumber
        string StudentName
        string PhoneUsed
        string SchoolNumber
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Teacher Master (STCMSX)

| Field | Type | Business meaning |
|---|---|---|
| WTCNUM | Numeric | Teacher number (key, entered or searched on screen) |
| STASNM | Char | Teacher name; displayed on screen and inserted into the message |

#### 9A.3.2 Teacher Student Schedule (STCMST)

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric | Read starts at the teacher's first row in key order |
| STCNUM | Numeric | Student number on the row (copied to the subfile and to the batch record) |
| STASNM | Char | Student name on the row |
| STPAGR | Char | Student's phone number (must start with '+65' to be usable; prefix stripped) |
| STJDAT | Date | Primary schedule date; a row after the system date terminates the read |
| STQDAT | Date | Secondary schedule date (zero = absent); a row before the system date terminates the read |

The exact key layout and business meaning of the two schedule date fields are "Unable to
determine from source code." (file definition not staged).

#### 9A.3.3 School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| YTRNUM | Numeric | School number (key; the user's default school is chained here) |
| STRNAM | Char | School name (looked up at start-up; not shown on screen in this module) |

#### 9A.3.4 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| SMTNUM | Numeric | Template number; the module hardcodes 59 (key) |
| SMTTXT | Char | Message text (split into parts in the program: first 49 chars, remainder) |
| SMTSTS | Char | Status; must be 'A' (active) for the module to run |

#### 9A.3.5 School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| STETYP | Char | Contact type; 'S' = school SMS contact |
| STEP HN | Char | Contact phone number (inserted into the message) |
| STENAM | Char | Contact/store name (appears in the message as the sender name) |

#### 9A.3.6 School Operating Day (SGMOPN)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key for the read) |
| STREDT | Date | Operating-day valid-from date |
| STRNDT | Date | Operating-day valid-to date (zero is treated as open-ended, 99999999) |

#### 9A.3.7 Operating Hour (SGMOPD)

| Field | Type | Business meaning |
|---|---|---|
| SOPCOD + day of week | Char | School code + day of week (key) |
| SOPSTI | Time | Opening start time (inclusive) |
| SOPETI | Time | Opening end time (exclusive) |

#### 9A.3.8 Inventory Calendar (INVCAL)

| Field | Type | Business meaning |
|---|---|---|
| DATCEN + date | Numeric | Century + YYMMDD date (key) |
| DATDAY | Char | Day of week for the date (translated via the day table SZDAYC) |

#### 9A.3.9 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | Control record (chained at start-up) |
| CTLQNV | Numeric | Value used as the SMS balance count when system option 0183 is absent |

#### 9A.3.10 System Option (OPTIONE)

| Field | Type | Business meaning |
|---|---|---|
| Option 0183 | Char | If the record exists, the SMS balance is treated as zero |

#### 9A.3.11 SMS Batch List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| WSNUMB | Numeric | Student number (per-student record; chain key) |
| WSNAME | Char | Student name |
| WSADD1 | Char | Phone number to be used for this student |
| WSPOST | Char | School number |
| WTRNUM | Numeric | School number (second school field on the record) |

### 9A.4 Relationship Descriptions

- **SCHOOL_MASTER -- SCHOOL_CONTACT:** a school's 'S'-type contacts are the candidates
  for the sender name/phone in the SMS; when exactly one exists it is auto-filled.
- **SCHOOL_MASTER -- SCHOOL_OPERATION_DAY -- OPERATION_HOUR:** operating days carry a
  date range; each operating day references hour windows per day of week, used to check
  the trial lesson time.
- **TEACHER_MASTER -- TEACHER_STUDENT_SCHEDULE:** a teacher has many student schedule
  rows; the module reads them from the teacher's first row in key order until a
  date-bound row is reached.
- **TEACHER_STUDENT_SCHEDULE -- INVENTORY_CALENDAR:** the entered trial lesson date
  (not a row field) must resolve to a day of week through the calendar before the list
  is built.
- **SCHOOL_MASTER -- SMS_BATCH_LIST:** each batch record carries the school number of
  the run (the user's default school).
- **SMS_TEMPLATE -- SMS_BATCH_LIST:** template 59 supplies the fixed wording of the
  message sent for every selected student (the assembled text is passed to the dispatch
  program; the work file carries the per-student recipients).
- **SCHOOL_CONTACT -- SMS_BATCH_LIST:** the confirmed contact name and phone are
  embedded in the message text sent to every selected student.
- **SYSTEM_CONTROL -- SMS_BATCH_LIST:** the menu control balance value (zeroed by system
  option 0183) is loaded at start-up; no batch-size comparison is present in the staged
  program.

### 9A.5 Key Design Notes

- The module is read-only against all master files; the only write is the work list
  file (WRKLBL), which carries the accepted batch to the dispatch program MKT660.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The student list itself is a derived, in-session subfile (display file SCRN3), not a
  stored entity.
- Unlike the sibling class-cancellation module, there is no per-student message text
  work file: every selected student receives the same assembled message, and only one
  work file (WRKLBL) exists in this module.
- The SMS dispatch call (MKT660) is made by the RPG itself, not by the controller; the
  controller's message text parameters are effectively vestigial.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Teacher number must exist in the teacher master | 18 |
| V02 | Trial lesson date must not be blank | 03 |
| V03 | Trial lesson date must be in DDMMYYYY format (SGM525) | 04 |
| V04 | Trial lesson date must be within the allowed year range (DAT506; message supplied by DAT506) | (from DAT506) |
| V05 | Trial lesson date must be on or after the system date | 05 |
| V06 | Trial lesson date must exist in the inventory calendar | 06 |
| V07 | Trial lesson time must not be blank | 07 |
| V08 | Trial lesson time must be between 08:00 and 20:59 (minute part <= 59) | 08 |
| V09 | If the trial lesson date is today, the time must be later than the current system time | 09 |
| V10 | Trial lesson time must fall within the school operating hours for that day | 10 |
| V11 | School contact phone number must be present | 15 |
| V12 | School contact name must be present | 13 |
| V13 | Template 59 must exist and be active | 01 / 02 |
| V14 | At least one student row must exist in the built list | 09 (text reused) / 17 |
| V15 | At least one student selectable; selection column only 'X' or blank; at least one 'X' | 12 |

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Trial lesson reminder request | Entry screen | Teacher + trial lesson date/time + school contact |
| SMS template (59) | MKTSMT | Fixed wording of the message |
| School contact | MKTSTE | Sender name/phone in the message |
| Teacher student | STCMST rows | Recipient with a usable mobile number |
| Assembled message | in-session | Template + teacher name + date/time + contact details |
| SMS batch | WRKLBL | Per-student records handed to MKT660 |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SST110FM | Display | read/write | SCRN1 entry, SCRN2/SCRN3 list subfile, SCRN4 exit control |
| MENUCTL | Disk | read (chain) | Control values; SMS balance source (CTLQNV) |
| OPTIONE | Disk | read (chain 0183) | Balance switch |
| TBLSTR | Disk | read (chain) | School resolution from default school number |
| INVCAL | Disk | read (chain) | Day-of-week lookup for the trial lesson date |
| STCMSX | Disk | read (chain) | Teacher existence and name |
| STCMST | Disk | read (setll/read) | Teacher's student schedule rows |
| SGMOPN | Disk | read (setll/read) | Operating-day date range per school |
| SGMOPD | Disk | read (setll/read) | Operating hours per day of week |
| MKTSMT | Disk | read (chain 59) | SMS template text and status |
| MKTSTE | Disk | read (setll/read) | School SMS contacts |
| WRKLBL / WRKLBLL1 | Disk | update / read | Per-student batch records (logical read on start-up and on acceptance) |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters teacher #, trial lesson date/time on SCRN1; Cmd02 (STC501)
   feeds the teacher number; Cmd03 (SST862) feeds the school contact phone and name.
2. **Derivation:** school master from the default school number; system date via
   DATE10/DAT507; day of week via DAT512 + INVCAL + TBLF04.
3. **Validation:** date rules (SGM525/DAT506/DAT512 + INVCAL), operating hours
   (SGMOPN/SGMOPD), teacher (STCMSX), template (MKTSMT), contact (MKTSTE / SST862),
   balance load (MENUCTL/OPTIONE, not enforced).
4. **List build:** STCMST rows for the teacher -> name/phone per row -> '+65' prefix
   check -> CHKMBL validity -> SCRN3 subfile rows (selectable or locked).
5. **Output:** per-student WRKLBL records + assembled message -> MKT660 (SMS send;
   behaviour "Unable to determine from source code.") -> controller removes overrides
   and zaps the work-file members.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry screen

| Field (business) | Behaviour |
|---|---|
| Date / Time banner | System date and time (display only) |
| Teacher # (+ name) | Editable; Cmd02 search; name displayed once the teacher is found (highlighted until found) |
| Trial lesson date (+ day of week) | Editable; day-of-week shown once the date is valid |
| Trial lesson start time | Editable; must be 08:00-20:59 |
| School contact # | Display; auto-filled when the school has one 'S' contact; Cmd03 to select |
| Name appeared in SMS | Display; from the selected contact |
| Template message preview | Fixed template 59 text plus transaction data (display only) |
| Error line | Validation messages (section 10 of the wiki) |
| Notice | "all SMS sent will be logged"; user responsible for contents |
| Keys | Cmd01 Return, Cmd02 Search Teacher #, Cmd03 Search SMS School Contact #, Cmd07 Accept |

### 14.2 SCRN2/SCRN3 -- Review/list screen

| Field (business) | Behaviour |
|---|---|
| Message preview | Full assembled message (display only) |
| Student rows (subfile, 9 per page) | Sel (X/blank, locked when not selectable), student #, student name, mobile phone |
| Error line | Validation messages |
| Keys | Cmd01 Return, Cmd07 Accept (shown when the list has rows), Roll keys |

### 14.3 SCRN4 -- Exit control screen

Shows Return / Accept hints behind the list screen.

## 15. Reports

No printer file is used by the staged program; the module produces no printed report.
The display file carries the PRINT keyword, but no print routine is invoked in the
staged source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SST110CL | School user authority check ('SCH', level 1, PRGNM 'SST110') | Available (subprogram, staged) |
| 2 | MBRGET | SST110CL | Free work-file member name | Not found (staged stub only) |
| 3 | ADDMBR | SST110CL | Add member to WRKLBL | Not found (staged stub only) |
| 4 | ADDLFMBR | SST110CL | Add logical member WRKLBLL1 | Not found (staged stub only) |
| 5 | SST110 | SST110CL | Main program | Available (staged) |
| 6 | ZAPMBR | SST110CL | Zap work-file members (x2) | Not found (staged stub only) |
| 7 | DATE10 | SST110 | System date (DDMMYYYY) | Available (CTLSRC) |
| 8 | DAT507 | SST110 | Date format conversion | Available (CTLSRC) |
| 9 | SGM525 | SST110 | DDMMYYYY calendar-date validation | Not found |
| 10 | DAT506 | SST110 | Date year-range validation (supplies its own message) | Not found |
| 11 | DAT512 | SST110 | Date to century/YYMMDD conversion | Available (subprogram, staged) |
| 12 | TBLF04 | SST110 | Day-table lookup (SZDAYC) | Available (MMSRC) |
| 13 | STC501 | SST110 | Teacher number search (Cmd02) | Available (subprogram, staged) |
| 14 | SST862 | SST110 | School contact selection (Cmd03) | Not found |
| 15 | CHKMBL | SST110 | Mobile number validity check | Not found |
| 16 | MKT660 | SST110 | SMS dispatch (source '3', type 'SCH', source type 'E') | Not found |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SST110FM | SCRN1, SCRN2 (SFLCTL), SCRN3 (SFL), SCRN4 | SST110 |

## 17. Error Handling

- All validation failures raise a numbered message (01-18, listed in the wiki section
  10) on the error line and return the user to the current screen; no data is lost on
  re-entry.
- The entry-point Cmd01 exits with status 'NK'; the controller performs the same
  cleanup on every exit path (it has no sender call to skip or make).
- There is no explicit error handling around the controller's utility calls
  (MBRGET/ADDMBR/ZAPMBR); their failure modes are "Unable to determine from source
  code." (programs not staged beyond stubs).
- The empty-list and selection checks act as pre-flight guards before acceptance and
  the dispatch call.
- Duplicate student numbers in the work file are handled by skipping the write (select
  flag cleared) rather than by an error.

## 18. Security

- Entry gate: SGM580 (group 'SCH', minimum level 1, PRGNM 'SST110' -- the called
  program's own name; no program-name mismatch). The user's internal number, access
  level, default school number and spell level are passed into the program; a failed
  check ends the run at once.
- No cross-school authority check (program SGM527) is present in the staged source; the
  module is bound to the user's default school.
- No user-identifiable authorisation is embedded in the message; the sender identity is
  the school contact chosen on screen.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S612 To Remind TEACHER on Trial Lesson] --> L2[Level 2: SST110CL controller]
    L2 --> L3a[SGM580 auth gate]
    L2 --> L3b[MBRGET member name]
    L2 --> L3c[ADDMBR work member]
    L2 --> L3d[ADDLFMBR logical member]
    L2 --> L3e[SST110 main program]
    L2 --> L3f[ZAPMBR cleanup x2]
    L3e --> L4a[DATE10 system date]
    L3e --> L4b[DAT507 date convert]
    L3e --> L4c[STC501 teacher search]
    L3e --> L4d[SST862 contact select]
    L3e --> L4e[SGM525 date format]
    L3e --> L4f[DAT506 year range]
    L3e --> L4g[DAT512 date convert]
    L3e --> L4h[TBLF04 day table lookup]
    L3e --> L4i[CHKMBL mobile check]
    L3e --> L4j[MKT660 SMS dispatch]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S612 | 1 |
| 2 | SST110CL | 1 |
| 3 | SGM580, MBRGET, ADDMBR, ADDLFMBR, SST110, ZAPMBR | 6 |
| 4 | DATE10, DAT507, STC501, SST862, SGM525, DAT506, DAT512, TBLF04, CHKMBL, MKT660 | 10 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S612] --> CLP[SST110CL controller]
    CLP --> A1[SGM580 auth]
    CLP --> A2[MBRGET]
    CLP --> A3[ADDMBR]
    CLP --> A4[ADDLFMBR]
    CLP --> P[SST110 main program]
    CLP --> A5[ZAPMBR cleanup]
    P --> B1[STC501 teacher search]
    P --> B2[SST862 contact select]
    P --> B3[SGM525 date format check]
    P --> B4[DAT506 year range check]
    P --> B5[DATE10 system date]
    P --> B6[DAT507 date convert]
    P --> B7[DAT512 date to century-date]
    P --> B8[TBLF04 day table lookup]
    P --> B9[CHKMBL mobile check]
    P --> B10[MKT660 SMS dispatch]
    P --> F1[SST110FM display file]
    P --> F2[work files WRKLBL, WRKLBLL1]
```

## 21. Logical Architecture

- **Presentation:** 5250 display screens (SCRN1 entry; SCRN2/3 overlay list with 9-row
  subfile; SCRN4 control).
- **Business logic:** single OPM RPG program (SST110) implementing validation, list
  build, phone-number resolution, message assembly, batch preparation and the SMS
  dispatch call.
- **Control/orchestration:** OPM CL controller (SST110CL) owning authorisation and the
  session work-file lifecycle; it does not perform the SMS dispatch.
- **Data:** read-only master data (teacher, student schedule, school, contacts,
  templates, operating hours, calendar) plus one session work file as the hand-off
  payload.
- **External:** SMS delivery performed by MKT660 (not staged; logging asserted by the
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

- 677-line fixed-format OPM RPG with a long single main loop (GOTO/TAG based: SCR01 /
  SCR02) plus 4 subroutines (GETPHN, CHKOPN, LDSFLE, INTDTL); control flow is
  tag-based rather than subroutine decomposed.
- The list build (LDSFLE) interleaves schedule reading, phone resolution and
  selectability with multiple tags and indicators.
- The program is smaller than its sibling SST896 because there is no second work file,
  no per-student message text build, and no class-default derivation.

### 23.2 Notable Patterns

- Controller-managed session work file (MBRGET/ADDMBR/OVRDBF ... DLTOVR/ZAPMBR) as the
  hand-off payload to the SMS dispatch -- a shared pattern across the SST SMS family,
  but here the dispatch call (MKT660) is made inside the RPG rather than by the
  controller.
- Hardcoded SMS template number (59) with no on-screen template number field at all.
- Indicator-driven screen field highlighting for the failing input field on each
  validation error.
- Day-table lookups via TBLF04 (table SZDAYC) for the day-of-week description.
- One assembled message for all recipients (no per-student text), unlike the sibling
  modules that build per-student texts.

### 23.3 Missing Documentation

- MKT660, SST862, SGM525, DAT506, CHKMBL: not staged -- interfaces documented from call
  sites only.
- STCMST file definition not staged: key layout and the business meaning of the two
  schedule date fields (and why the read terminates at the first out-of-window row) are
  "Unable to determine from source code."
- Business meaning of system option 0183 (zeroes the SMS balance when present) is not
  documented in source.
- The sixth program parameter (a school number, 30-character field in the RPG) is
  received but not visibly used in the staged flow beyond parameter receipt; the school
  actually used is the default school passed as parameter 2.

### 23.4 Modification History

Comment lines verified byte-by-byte against the column-7 convention (a line is a
comment only when column 7 is '-' or '*'; characters in columns 1-5 are the
sequence-number area, never a comment marker). No staged file contains a
column-7 '-' comment line; the 146 column-7 '*' lines in SST110.RPG and the
comment lines in SST110FM.DSPF are header/comment banners only. Commented-out
or retired logic found:

| Location | Change marker | What is commented out |
|---|---|---|
| SST110.RPG header line 10 | (header note, col 7 '*') | Note that the message template number 59 is hardcoded (documents BR-004) |

Active line previously misread as commented out:

- SST110CL.CLP line 10 is an ACTIVE line (column 7 = space; the '/*' characters
  sit in columns 1-2 of the sequence-number area and are not a comment marker).
  The line declares variable &MSGTXT (char 160); the controller references only
  &MSGTX1/&MSGTX2 in its call to SST110, so the runtime effect of this
  declaration is "Unable to determine from source code."

Other source observations (not commented-out code):

- Error message 09's text is reused for the "no student in list" condition (line 389);
  messages 11, 14 and 16 are defined in the message table but never raised.
- The selectable-row counter is incremented both when a row is marked selectable and
  once more when any row is written, so the counter overcounts rows; it is only used in
  zero/not-zero tests, so behaviour is unaffected.
- The program was written 21/11/2024 by JANICE TAY (program header).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SST110FM | Display file (staged) | Available (staged) |
| STCMSX | Teacher master | Available (SCSRC family, read-only use) |
| STCMST | Teacher student schedule | Available (SCSRC family, read-only use; definition not staged) |
| TBLSTR | School master | Available (read-only use) |
| MKTSMT | SMS template master | Available (SCSRC family, read-only use) |
| MKTSTE | School SMS contact | Available (SCSRC family, read-only use) |
| SGMOPN / SGMOPD | School operating hours | Available (SCSRC family, read-only use) |
| INVCAL | Inventory calendar | Available (read-only use) |
| MENUCTL | Menu control | Available (CTLSRC) |
| OPTIONE | System options (0183) | Available (read-only use) |
| WRKLBL / WRKLBLL1 | Session work files | Available (work files) |

(Physical file definitions are not staged in this folder; availability marks reflect
the program family and staged staging. File layouts documented only where fields are
referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (subprogram, staged) |
| MBRGET | Not found (staged stub only) |
| ADDMBR | Not found (staged stub only) |
| ADDLFMBR | Not found (staged stub only) |
| SST110 | Available (staged) |
| ZAPMBR | Not found (staged stub only) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| SGM525 | Not found |
| DAT506 | Not found |
| DAT512 | Available (subprogram, staged) |
| TBLF04 | Available (MMSRC) |
| STC501 | Available (subprogram, staged) |
| SST862 | Not found |
| CHKMBL | Not found |
| MKT660 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST110FM | Available (staged) |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 16 external program calls: 6 Available (SGM580, SST110, DATE10, DAT507, DAT512,
  TBLF04, STC501) and 9 Not found (MBRGET, ADDMBR, ADDLFMBR, ZAPMBR -- staged stubs
  only; SGM525, DAT506, SST862, CHKMBL, MKT660).
- 1 display file staged; 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST110CL.CLP | 46 | 01_SOURCE_FILE/SST110CL_To_Remind_TEACHER_on_Trial_Lesson/SST110CL.CLP |
| SST110.RPG | 677 | 01_SOURCE_FILE/SST110CL_To_Remind_TEACHER_on_Trial_Lesson/SST110.RPG |
| SST110FM.DSPF | 163 | 01_SOURCE_FILE/SST110CL_To_Remind_TEACHER_on_Trial_Lesson/SST110FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SST110CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, 'SST110') | _SUBPROGRAMS (SGM580.rpg) |
| MBRGET | Free member name | Not found (staged stub only) |
| ADDMBR | Add WRKLBL member | Not found (staged stub only) |
| ADDLFMBR | Add WRKLBLL1 logical member | Not found (staged stub only) |
| SST110 | Main program (9 parameters incl. returned status) | This module folder |
| ZAPMBR | Remove the 2 work-file members | Not found (staged stub only) |

### D.2 SST110 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date (DDMMYYYY) | CTLSRC (confirmed available) |
| DAT507 | DMY/YMD date conversions | CTLSRC (confirmed available) |
| STC501 | Teacher number search (Cmd02) | _SUBPROGRAMS (STC501.rpg) |
| SST862 | School contact selection (Cmd03) | Not found |
| SGM525 | DDMMYYYY format validation | Not found |
| DAT506 | Year-range validation (supplies own message) | Not found |
| DAT512 | Date to century/YYMMDD | _SUBPROGRAMS (DAT512.rpg) |
| TBLF04 | Day-table lookup (SZDAYC) | MMSRC (confirmed available) |
| CHKMBL | Mobile number validity | Not found |
| MKT660 | SMS dispatch (source '3', type 'SCH', source type 'E') | Not found |
