# SST990 -- To Remind Trial Lesson
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 (and BR wiki section 5) |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.x) |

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

**To Remind Trial Lesson** (menu S611) allows a school administration user to send an
SMS reminder for an upcoming trial lesson to a manually entered list of candidate
mobile numbers. The user enters the trial lesson date and start time, confirms the
school contact that signs the message, adds the candidate mobile numbers one at a
time (each validated and checked against the available SMS count), reviews the
resulting list and the full message preview, removes any number that should not be
included, and accepts. On acceptance the module calls the SMS sending program
(MKT660) directly with the assembled message; the batch of numbers is carried in a
per-session work file that the controller sets up and cleans up.

The message wording comes from a fixed SMS template (number 37). Unlike the
class-based SMS modules (for example To Inform Class Cancel), the recipient list is
NOT built automatically from enrolled students -- it is entered manually, which
matches the trial-lesson context where the candidates are not yet students in the
system. The module always runs for the user's default school; there is no school
selection. All SMS sent are logged, and the user is reminded on screen that they are
responsible for the message contents.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST990CL.CLP | 46 | Controller: auth, work-file setup, call chain, cleanup |
| SST990.RPG | 588 | Main program: entry screen, validation, recipient management, send |
| SST990FM.DSPF | 190 | Display file: SCRN1 (entry), SCRN2 (list control), SCRN3 (subfile), SCRN4 (exit control), SCRN5 (handphone entry) |

### 1.2 Scope

In scope: the controller call chain, entry / list / handphone-entry screens, all
validations, recipient add/delete rules, mobile-number validation, SMS count check,
work-file batch build, and the hand-off to the SMS sender (MKT660).
Out of scope / not traceable: the internal behaviour of MKT660 (SMS sender), SST862
(school contact search), CHKMBL (mobile validity), and the member utilities
(MBRGET/ADDMBR/ADDLFMBR/ZAPMBR) -- "Unable to determine from source code."

## 2. Program Overview

### 2.1 SST990CL (CLP, controller)

1. Retrieves the signed-in user profile (RTVUSRPRF).
2. Calls SGM580 with group 'SCH', the user profile, minimum level 1 (MINLVL variable
   initialised to 1), and program name 'SST990'. On a non-'OK' cancel code the program
   jumps to ENDALL and ends (nothing has been set up yet, so no cleanup is required).
3. On 'OK': obtains a free work-file member name (MBRGET), adds a member to the
   recipient work file WRKLBL (ADDMBR) and a logical member WRKLBLL1 over WRKLBL
   (ADDLFMBR), and overrides both files to the member with SHARE(*YES).
4. Calls SST990 with nine parameters: internal user number, default school number,
   message source, message type, reference type, school, message text 1 (256), message
   text 2 (203), and a two-character cancel code (returned).
5. After SST990 returns (regardless of status), removes all file overrides (DLTOVR
   *ALL) and zaps the two work-file members (ZAPMBR x2), then ends.
6. There is NO post-send call in the controller: the SMS sending is performed inside
   SST990 itself via the MKT660 call.

### 2.2 SST990 (RPG, main program)

A fixed-format OPM display program. It:

- initialises the message header fields (source '1 ', type 'SCH', reference 'C' =
  student) and the cancel code to blank;
- loads control values: the menu control record (SMS count source), the system option
  0183 (count switch -- if present the count is forced to zero), and the system date
  (via DATE10/DAT507, converted to YMD);
- takes the run school from the default-school parameter and requires it to exist in
  the school master (not-found ends the program silently);
- hardcodes and loads SMS template 37 (the message text);
- runs the entry screen loop (SCRN1) with all date/time/contact validation;
- on a valid entry, assembles the final message and loads the recipient list;
- drives the handphone entry screen (SCRN5, subroutine ADDREC) to add mobile numbers,
  each validated (CHKMBL) and checked against the SMS count;
- runs the list screen loop (SCRN2 + subfile SCRN3) where the user adds (Cmd09) or
  deletes (Sel 'D') numbers;
- on final Accept (Cmd07 on the list screen) returns status 'OK' and calls MKT660 with
  the message header and text; the run then ends.

Subroutines: LDSFLE (load recipient subfile from the work file), GETPHN (default
single school contact), CHKOPN (trial lesson time within operating hours), ADDREC
(handphone entry / add a recipient).

### 2.3 SST990FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Entry (title 'SST990-1'): trial lesson date + day of week, trial lesson start time, school contact #, name appeared in SMS, template message preview, error line. Keys: Cmd01 (Return), Cmd03 (School Contact#), Cmd07 (Accept), Roll key |
| SCRN3 | Subfile (SFLSIZ 11 / SFLPAG 10): Sel (D = delete), Mobile # |
| SCRN2 | Subfile control / list screen (title 'SST990-2'): date/time banner, message preview, recipient subfile, error line. Keys: Cmd01 (Return to entry), Cmd07 (Accept), Cmd09 (Add Rec), Roll keys |
| SCRN4 | Exit control screen shown behind the list screen (Return / Accept / Add Rec / Roll hints) |
| SCRN5 | Handphone entry (title 'SST990-3'): Handphone field, message preview, error line. Keys: Cmd01 (Return -- ends run), Cmd07 (Accept -- adds the number) |

## 3. Functional Specification

### 3.1 Entry Screen (SCRN1)

The screen shows the system date/time, the fixed SMS template preview, and input
fields: trial lesson date (with day of week shown automatically), trial lesson start
time, school contact # (output), and the name that appears in the SMS (output). A
notice states that all SMS sent are logged and that the user is responsible for the
message contents.

Sequence per screen entry:

1. Cmd01 (Return): end with status 'NK'; nothing is sent.
2. Template check: template 37 must exist (else error 01) and be active, status 'A'
   (else error 02).
3. Cmd03 (School Contact#): opens the school contact search (SST862) for the run
   school and fills the contact phone and name.
4. Date validation: not blank (03), valid DDMMYYYY format (04), within the allowed
   year range (message supplied by DAT506), on or after the system date (05), and
   present in the inventory calendar (06). The day of week is derived and shown.
5. Time validation: not blank (07), a valid HHMM between 0000 and 2359 with minutes
   00-59 (08), later than the current time if the date is today (09), and within the
   school operating hours for that day (10, subroutine CHKOPN).
6. School contact check: on the first pass the school contact is auto-defaulted when
   the school has exactly one 'S' contact (subroutine GETPHN); otherwise the user must
   pick one via Cmd03. Both the contact phone number (15) and the contact/store name
   (13) are mandatory.
7. On the accept pass (Cmd07) with all of the above valid, the final message is
   assembled (template text with date/day, time, store name and phone inserted) and
   the message preview is turned on.
8. The recipient list is loaded. If it is empty, the user is taken to the handphone
   entry screen (SCRN5) to add numbers; otherwise the list screen (SCRN2) is shown.
   (A defensive re-check for an empty list at this point reuses error 09; see section
   23.)

### 3.2 Handphone Entry (SCRN5, subroutine ADDREC)

Shown automatically when the recipient list is empty, and re-openable any time from
the list screen with Cmd09 (Add Rec). The user enters a handphone number:

1. Cmd01 (Return): ends the WHOLE run with status 'NK' (nothing sent, all numbers
   added so far discarded).
2. On Cmd07 (Accept): the planned total (numbers already in the list plus the new one)
   is checked against the available SMS count; if it would exceed the count, error 11
   is shown and the number is not added.
3. The number is validated as a mobile number (CHKMBL); if invalid, error 16 is shown
   and the entry stays.
4. A valid number is written to the recipient work file and the count is incremented;
   control returns to the list screen with the list reloaded.

### 3.3 Recipient List Screen (SCRN2 + SCRN3)

Shows the date/time banner, the full message preview, and the recipient subfile
(Sel / Mobile # columns).

- Cmd01 (Return): back to the entry screen (nothing sent).
- Cmd09 (Add Rec): open the handphone entry screen (subroutine ADDREC); the list is
  reloaded afterwards.
- Selection 'D' on a row: that number is removed from the recipient work file and the
  list is reloaded.
- Cmd07 (Accept): only valid when the list is not empty (empty list shows error 11).
  On success the program returns status 'OK' and calls MKT660 (section 3.4).

### 3.4 Acceptance and Sending

On final acceptance the program:

- sets the cancel code to 'OK';
- calls the SMS sending program MKT660 with the message header (source '3', type
  'SCH', the run school number, source type blank) and the assembled message text;
- ends (the run terminates after the send call).

MKT660 sends the message to every number held in the session work file (the file is
overridden for the whole job, so the sender sees the same batch). The sending, logging
and failure-handling behaviour inside MKT660 is "Unable to determine from source
code." (MKT660 is not staged). The controller then removes the overrides and zaps the
work-file members.

## 4. Logical Application Structure

```
Menu S611
  +-- SST990CL (controller)
      +-- SGM580 ............ school user authority gate
      +-- MBRGET/ADDMBR/ADDLFMBR .... session work-file member setup
      +-- SST990 ............ main program
      |     +-- DATE10, DAT507 ...... system date handling
      |     +-- SST862 .............. school contact search (Cmd03 / prompt)
      |     +-- SGM525, DAT506 ...... date format / year-range checks
      |     +-- DAT512, TBLF04 ...... calendar conversion / day-table lookup
      |     +-- CHKMBL ................ mobile number validity check
      |     +-- MKT660 ................ SMS sender (called on final Accept)
      +-- ZAPMBR x2 ......... work-file member cleanup
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school authority
check. Only an authorised user gets a session work-file member and the module. The run
school is the user's default school and must exist in the school master. The user
enters the trial lesson date and time; each is validated for blank, format, year
range, not-in-past, calendar existence, future-if-today, and (for the time) school
operating hours. The day of week is derived and shown. The school contact is
auto-defaulted when unique or chosen via the contact search; the phone and store name
must be present. On a valid entry the final message is assembled and previewed. The
recipient list is then managed: when empty the user is taken to the handphone entry
screen; each added number is validated and checked against the available SMS count;
numbers can be added (Cmd09) or removed (Sel 'D') on the list screen. Acceptance
requires a non-empty list; it returns 'OK' and calls the SMS sender (MKT660), then
the controller cleans up. Returning from the entry or list screen at any point ends
the run (entry) or goes back (list) with 'NK' and sends nothing; returning from the
handphone entry screen ends the whole run with 'NK'.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S611 To Remind Trial Lesson] --> B[Controller SST990CL]
    B --> C[SGM580 school user auth, level 1, program SST990]
    C --> D{Auth OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[Create and override per-session work file member]
    E --> F[Run SST990, clear old work file rows]
    F --> G[Load fixed SMS template number 37]
    G --> H[Screen 1: enter trial lesson date and time]
    H --> I{Cmd 01 Return}
    I -- yes --> K[End with status NK, nothing sent]
    I -- no --> J{Template exists and active}
    J -- no --> H
    J -- yes --> L{Date valid, time valid and in operating hours}
    L -- no --> H
    L -- yes --> M{School contact phone and name present}
    M -- no --> H
    M -- yes --> N{Recipient list already has numbers}
    N -- no --> O[Screen 3: enter handphone number]
    N -- yes --> P[Screen 2: recipient list with message preview]
    O --> Q{Cmd 01 Return}
    Q -- yes --> K
    Q -- no --> R{Number valid and within SMS count}
    R -- no --> O
    R -- yes --> P
    P --> S{Cmd 09 Add Rec}
    S -- yes --> O
    P --> T{Sel D removes a number from the batch}
    T -- yes --> P
    P --> U{Cmd 01 Return}
    U -- yes --> H
    P --> V{Cmd 07 Accept with at least one number}
    V -- no --> P
    V -- yes --> W[Call MKT660 with assembled message and work file]
    W --> X[Return status OK, end program]
    X --> Y[Controller removes overrides, zaps member, end]
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Auth check returns 'OK' | SGM580 cancel code | controller ends (ENDALL) |
| D2 | Run school exists in school master | TBLSTR chain | program ends silently |
| D3 | Template 37 exists and status 'A' | MKTSMT chain + status field | error 01 / 02, re-enter |
| D4 | Cmd01 Return on entry screen | command key | end with 'NK', nothing sent |
| D5 | Trial lesson date non-blank, valid format, year range, >= system date, in inventory calendar | SGM525/DAT506/system date/INVCAL | errors 03/04/(DAT506)/05/06, re-enter |
| D6 | Trial lesson time non-blank, 0000-2359, minutes 00-59 | user input | errors 07/08, re-enter |
| D7 | Time later than current time if date is today | system time | error 09, re-enter |
| D8 | Time within operating hours | SGMOPN + SGMOPD (CHKOPN) | error 10, re-enter |
| D9 | School contact phone and name present | GETPHN / SST862 result | errors 15 / 13, re-enter |
| D10 | Recipient list non-empty (else go to handphone entry) | work-file row count | route to SCRN5 |
| D11 | Cmd01 Return on list screen | command key | back to entry (nothing sent) |
| D12 | Cmd09 Add Rec on list screen | command key | open SCRN5 |
| D13 | Sel 'D' on a list row | subfile selection | delete work-file row, reload |
| D14 | New handphone number within SMS count | planned total vs count | error 11, not added |
| D15 | New handphone number is a valid mobile | CHKMBL | error 16, re-enter |
| D16 | List non-empty at final Accept | work-file row count | error 11, re-enter |
| D17 | Final Accept (Cmd07 on list screen) | command key | re-enter |
| D18 | Status 'OK' returned to controller | cancel code | controller proceeds to cleanup (no send step in CLP) |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 not 'OK' | Ended (no module run) |
| Authorising | SGM580 'OK' | Entry screen (work file prepared) |
| Entry screen | school not in master | Ended silently (no screen) |
| Entry screen | Cmd01 Return | Ended with 'NK' (nothing sent) |
| Entry screen | any validation failure | Entry screen (error shown) |
| Entry screen | all validations pass + Cmd07, list empty | Handphone entry screen |
| Entry screen | all validations pass + Cmd07, list has numbers | List screen |
| Handphone entry | Cmd01 Return | Ended with 'NK' (nothing sent) |
| Handphone entry | number over SMS count | Handphone entry (error 11 shown) |
| Handphone entry | number invalid | Handphone entry (error 16 shown) |
| Handphone entry | valid Cmd07 | List screen (number added) |
| List screen | Cmd01 Return | Entry screen |
| List screen | Cmd09 Add Rec | Handphone entry screen |
| List screen | Sel 'D' on a row | List screen (row deleted, reloaded) |
| List screen | Cmd07 Accept, empty list | List screen (error 11 shown) |
| List screen | Cmd07 Accept, non-empty | Batch sent (MKT660 called, 'OK') |
| Batch sent | controller cleanup | Ended (overrides removed, members zapped) |

## 8. Business Rules

(Embedded in full from `SST990-Business-Rules-Wiki.md`.)

### BR-001: School User Authentication Required
Before any module processing, the controller checks the signed-in user profile against
the school user authority table using the 'SCH' group at minimum access level 1 for
program name 'SST990'. If the check does not return 'OK', the controller exits
immediately and the module never runs.
Source: SST990CL.CLP lines 27-31 (RTVUSRPRF; CALL SGM580 'SCH', MINLVL 1, PRGNM 'SST990'; IF not OK GOTO ENDALL).

### BR-002: A Temporary Per-Session Workspace Is Created and Removed
The controller obtains a free work-file member name for each session (MBRGET), adds
members for the recipient work file (ADDMBR) and for its logical view (ADDLFMBR), and
overrides both to that member with sharing allowed. After processing, all overrides are
removed and the two members are zapped, so every session starts clean and leaves no
residue.
Source: SST990CL.CLP lines 34-38 (setup) and 42-44 (cleanup: DLTOVR *ALL, ZAPMBR x2).

### BR-003: Leftover Records From A Previous Session Are Cleared
On start-up the program deletes all remaining records in the session work file before
the first screen is displayed, so a previously interrupted session cannot contaminate
the new batch.
Source: SST990.RPG lines 98-104 (SETLL/READ/DELETR loop on the logical work file).

### BR-004: The Module Operates For The User's Default School Only
The school for the run is the user's default school as returned by the
authorisation check; it is passed into the program and there is no school field on any
screen. If that school cannot be found in the school master file, the program ends
silently without showing any screen.
Source: SST990CL.CLP line 39 (default school passed as second parameter); SST990.RPG lines 108-110 (school taken from the default-school parameter; school master chain, not-found ends program).

### BR-005: SMS Template Number 37 Is Hardcoded
The module always uses SMS template number 37. The template must exist in the SMS
template file and must have status 'A' (active); otherwise the module shows the
corresponding error and nothing can be sent. There is no user-selectable template
number.
Source: SST990.RPG header note line 10 ("Hard code message template number 37"), lines 112-118 (template 37 loaded) and lines 136-149 (exists/active check on every entry pass).

### BR-006: The Available SMS Count Is Derived From System Control Values
The available SMS count is derived from system control records: if a specific system
option record (option 0183) exists, the available count is treated as zero (blocking
all adds); otherwise the count equals the value held in the menu control record.
Source: SST990.RPG lines 78-80 (menu control chain for the count value; system option chain 0183 -- present forces count to zero).

### BR-007: Trial Lesson Date Is Required And Date-Rule Validated
The trial lesson date must not be blank, must be a valid DDMMYYYY calendar date, must
be within the allowed year range, must be on or after the system date, and must exist
in the inventory calendar. Each failed rule shows its specific error and returns to
entry.
Source: SST990.RPG lines 164-202 (errors 03, 04; date-format check; year-range check whose message is supplied by the utility; date >= system date error 05) and lines 204-239 (inventory calendar lookup, error 06).

### BR-008: Trial Lesson Time Is Required, In Range, And In The Future If Today
The trial lesson start time must not be blank and must be a valid HHMM time between
0000 and 2359 (minutes 00-59). If the trial lesson date is today, the time must be
later than the current system time.
Source: SST990.RPG lines 242-272 (errors 07, 08; minutes check; same-day time check error 09).

### BR-009: Trial Lesson Time Must Fall Within School Operating Hours
The trial lesson start time must fall within the school's operating hours for that day
of week, as defined in the school operating-day master (valid date range) and the
operating-hour detail (day of week, start and end time, start inclusive and end
exclusive). If no matching operating window exists, sending is blocked.
Source: SST990.RPG lines 274-280 and subroutine CHKOPN (lines 488-522; operating-day master and operating-hour detail; error 10).

### BR-010: The Day Of Week Is Derived From The Inventory Calendar
The day of week for the entered trial lesson date is derived from the inventory
calendar and translated to its description via the day-of-week table; it is displayed
next to the date on the entry screen and inserted into the message.
Source: SST990.RPG lines 204-234 (calendar lookup, table lookup, day description built).

### BR-011: School SMS Contact Must Exist And Be Confirmed
The message is attributed to a school contact (name and phone number shown in the SMS
as the sender). If the school has exactly one contact of type 'S' in the school
contact file, it is filled in automatically; otherwise the user selects one (Cmd 03,
via the school contact search program SST862). Both the contact phone number and the
contact/store name are mandatory -- if either is blank the module stops with the
corresponding error.
Source: SST990.RPG lines 151-161 (Cmd 03 search call), lines 282-311 (auto-default via subroutine GETPHN, lines 462-484; search prompt; errors 15 and 13).

### BR-012: Recipients Are Manual Mobile Number Entries
The recipient list is not derived from students or enrolments. The user adds mobile
numbers one at a time on the handphone entry screen (Cmd 09 "Add Rec" on the list
screen, or the screen appears automatically when the list is empty). Each accepted
number is validated as a mobile number (CHKMBL); an invalid number is rejected with
"Invalid mobile number entered." and stays on the entry screen. Accepted numbers are
written to the session work file and shown on the list screen.
Source: SST990.RPG subroutine ADDREC (lines 526-570: screen 3 loop, CHKMBL call, error 16, write to work file) and lines 340-348, 450-453 (list screen entry; empty list leads into the add screen).

### BR-013: The Available SMS Count Limits The Batch
When a new number is added, the program checks the planned total (numbers already in
the list plus the new one) against the available SMS count (BR-006). If the planned
total would exceed the count, the add is rejected with "SMS bal qty is not sufficient
for send message." and the number is not written. The batch can therefore never grow
past the available count.
Source: SST990.RPG lines 543-548 (planned-total check in the add routine, error 11).

### BR-014: Acceptance Requires A Non-Empty Recipient List
The final Accept on the list screen is only possible when the recipient list is not
empty. Accepting with an empty list shows the message "SMS bal qty is not sufficient
for send message." (the program reuses the SMS-count message text for this case; the
message text defined for "no record selected" is not actually used).
Source: SST990.RPG lines 397-401 (empty-list check on the accept pass, error 11; error text 12 defined but not referenced).

### BR-015: The Final SMS Text Is Built From The Template With Inserted Data
On acceptance from the entry screen the outgoing message is assembled from the
template text with the trial lesson date (DD/MM/YYYY plus the day of week), the start
time (HH:MM), the school contact name, and the school contact phone number inserted
into fixed positions in the template. The contact phone is inserted truncated to the
first 8 characters (the template's phone position holds 8 characters). The complete
assembled message is displayed on screen (message preview) on the entry and list
screens.
Source: SST990.RPG lines 315-338 (date/time/store/phone insertions into the template text; preview turned on).

### BR-016: On Final Acceptance The SMS Sending Program Is Called Directly
When the user presses Accept on the list screen, the program returns status 'OK' to
the controller and calls the SMS sending program MKT660 with the message header
(message source '3', message type 'SCH', the run's school number, source type blank)
and the assembled message text. MKT660 sends the message to every number held in the
session work file (the file is overridden for the whole run, so the sender sees the
same batch). The sending, logging and failure-handling behaviour inside MKT660 is
"Unable to determine from source code." (MKT660 is not staged), but the screen notice
confirms that all sent SMS are logged.
Source: SST990.RPG lines 402-418 (status OK; MKT660 call; end); SST990CL.CLP (no post-send call -- sending is inside SST990); SST990FM.DSPF lines 58-62 (logging notice).

### BR-017: Returning At Any Point Cancels Without Sending
Cmd 01 (Return) on the entry screen ends the run with status 'NK'; nothing is sent.
Cmd 01 (Return) on the list screen goes back to the entry screen without sending.
Cmd 01 (Return) on the handphone entry screen ends the WHOLE run with status 'NK'
(not just back to the list); any numbers already added are discarded with the session
work file and nothing is sent.
Source: SST990.RPG lines 130-133 (entry screen Return), lines 354-358 (list screen Return), lines 538-541 (handphone entry Return ends program).

### BR-018: A Number Can Be Removed From The Batch Before Sending
On the list screen the user marks a row "D" in the selection column to delete that
number from the batch. The marked number is removed from the session work file and
the list is reloaded. Any remaining numbers are all sent on acceptance (there is no
"select only some" mechanism -- every remaining row is a recipient).
Source: SST990.RPG lines 367-395 (selection "D" processing, work-file delete, reload); SST990FM.DSPF line 147 ("Sel: D = Delete Rec").

## 9. User Stories

(Embedded in full from `SST990-User-Stories.md`.)

### Epic 1: Entry, Security and Session Setup

#### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can send trial-lesson reminder
SMS.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, 'SCH', minimum level 1, program 'SST990').
- If the check does not return 'OK', the controller ends immediately and no screen is
  shown.
- On success, my internal user number and default school number are available to the
  program.

#### US-002 | Get a clean temporary workspace for every session
As a **school administration user**, I want each run to use its own temporary work
file that is cleared afterwards, so that a previous or interrupted run can never mix
numbers into my batch.
Acceptance criteria:
- The controller obtains a free member name, creates members for the recipient work
  file and its logical view, and overrides both to that member before the program
  runs.
- The program deletes any leftover records in the work file before the first screen.
- After the run (whether accepted or cancelled), the overrides are removed and the
  members are zapped.

#### US-003 | Have the module run for my default school without a school choice
As a **school administration user**, I want the module to use my own default school
automatically, so that I cannot send a reminder against another school.
Acceptance criteria:
- The run school is taken from the default school returned by the authorisation
  check; there is no school field on any screen.
- If that school cannot be found in the school master file, the program ends silently
  without showing a screen.
- The school contact search and the operating-hours checks all use this same school.

### Epic 2: Composing the Reminder

#### US-004 | See the fixed SMS template and its wording
As a **school administration user**, I want to see the exact message wording that
will be used, so that I know what the candidates will receive.
Acceptance criteria:
- The module always loads SMS template number 37 (the number is not user-editable).
- If template 37 does not exist, or its status is not active, an error is shown and
  nothing can be sent.
- The template preview text is displayed on the entry screen and again on the list
  and handphone-entry screens.

#### US-005 | Enter a valid trial lesson date and time
As a **school administration user**, I want invalid trial-lesson date/time entries
rejected with a clear message, so that candidates are never reminded about an
impossible lesson time.
Acceptance criteria:
- The trial lesson date is mandatory, a valid DDMMYYYY date within the allowed year
  range, on or after today, and a day that exists in the inventory calendar.
- The day of week for the date is shown automatically next to the date.
- The trial lesson time is mandatory, between 0000 and 2359, with minutes 00-59.
- If the date is today, the time must be later than the current time.
- The time must fall within the school's operating hours for that day.

#### US-006 | Have the school contact filled in or selected
As a **school administration user**, I want the school contact (name and number) that
appears in the SMS to be correct, so that candidates see who the message is from.
Acceptance criteria:
- If my school has exactly one contact of type 'S' in the school contact file, it is
  filled in automatically.
- Cmd 03 opens the school contact search (SST862) to change or pick the contact.
- Both the contact phone number and the contact/store name are mandatory; missing
  values produce "Contact phone number not found.Pls check SMS school contact file."
  or "Store Name is blank, check School Contac# !".

### Epic 3: Managing Recipients

#### US-007 | Add the mobile numbers of the trial-lesson candidates
As a **school administration user**, I want to add the mobile numbers of the
candidates who are attending the trial lesson, so that the reminder reaches the right
people.
Acceptance criteria:
- The recipient list is not derived from students; I enter each mobile number one at
  a time on the handphone entry screen.
- The handphone entry screen opens automatically when the list is empty, and can be
  re-opened any time from the list screen with Cmd 09 (Add Rec).
- Each accepted number is added to the list shown on the list screen.

#### US-008 | Have each mobile number validated
As a **school administration user**, I want each number I type to be checked as a
valid mobile number, so that the batch does not contain numbers that cannot receive
SMS.
Acceptance criteria:
- A handphone number that fails the mobile validity check is rejected with "Invalid
  mobile number entered." and stays on the entry screen.
- Only numbers that pass the check are written to the batch list.

#### US-009 | Have the SMS count guard the batch size
As a **school administration user**, I want the batch size checked against the
available SMS count as I add numbers, so that I never build a batch that cannot be
sent.
Acceptance criteria:
- When I add a number, the planned total (numbers already listed plus the new one) is
  checked against the available count.
- If the planned total would exceed the count, the message "SMS bal qty is not
  sufficient for send message." is shown and the number is not added.
- The batch can therefore never grow past the available count.

#### US-010 | Remove a number from the batch before sending
As a **school administration user**, I want to remove a number I added by mistake, so
that the batch contains only the intended recipients.
Acceptance criteria:
- On the list screen I mark a row "D" in the selection column to delete that number.
- The marked number is removed from the batch and the list is reloaded.
- Every number remaining in the list is a recipient on acceptance (there is no
  select-only-some mechanism).

### Epic 4: Preview and Send

#### US-011 | See the full message that will be sent
As a **school administration user**, I want to read the complete assembled message
before accepting, so that I can verify the date, time and the sender name.
Acceptance criteria:
- The preview combines the template text with the trial lesson date (DD/MM/YYYY plus
  day of week), the start time (HH:MM), the contact phone number and the contact name.
- The preview is shown on the entry screen once the date/time and contact are valid,
  and again on the list and handphone-entry screens.
- The screen reminds me that all sent SMS are logged and that I am responsible for
  the message contents.

#### US-012 | Accept and send the reminder batch
As a **school administration user**, I want one Accept action to send the whole
batch, so that sending is a single controlled step.
Acceptance criteria:
- Acceptance is only possible when the recipient list is not empty; accepting an empty
  list shows "SMS bal qty is not sufficient for send message."
- Cmd 07 (Accept) on the list screen returns status 'OK' and calls the SMS sending
  program (MKT660) with the assembled message and the work file of numbers.
- The sending, logging and failure handling inside MKT660 is "Unable to determine
  from source code." (MKT660 is not staged).
- The controller then removes the overrides and zaps the work-file members.

#### US-013 | Cancel out without sending anything
As a **school administration user**, I want to leave the module at any point without
sending, so that a mistaken entry cannot be dispatched.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the run with status 'NK'; no SMS is sent.
- Cmd 01 (Return) on the list screen goes back to the entry screen without sending.
- Cmd 01 (Return) on the handphone entry screen ends the whole run with status 'NK';
  any numbers added so far are discarded and nothing is sent.

## 9A. Embedded ERD (Business View)

(Embedded in full from `SST990-ERD.md`.)

> **Module:** To Remind Trial Lesson (SST990CL / SST990)
> **System:** Yamaha Music (Asia) AS/400
> **Physical Files:** TBLSTR, MKTSMT, MKTSTE, INVCAL, SGMOPN, SGMOPD, MENUCTL, OPTIONE, WRKLBL, WRKLBLL1, SST990FM

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Master | TBLSTR | School number | The run school must exist here; not-found ends silently |
| SMS Template | MKTSMT | Template number (37 fixed) | Message wording of the reminder |
| School Contact | MKTSTE | School number | Sender name/number shown in the SMS (type 'S') |
| Inventory Calendar | INVCAL | Century + date | Day-of-week existence check for the trial lesson date |
| School Operation Day | SGMOPN | School number | Operating days with valid date range |
| Operation Hour | SGMOPD | School code + day of week | Opening start/end time per day |
| Menu Control | MENUCTL | Control key 1 | Source of the SMS count value |
| System Options | OPTIONE | Option key 0183 | If present, the SMS count is forced to zero |
| SMS Recipient List | WRKLBL (logical WRKLBLL1) | Mobile number | The numbers in the batch, written during the session |
| Display File | SST990FM | (screen layout) | Entry, list, subfile, exit and handphone-entry screens |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ SCHOOL_CONTACT : "has SMS contacts"
    SCHOOL_MASTER ||--o{ SCHOOL_OPERATION_DAY : "operates on"
    SCHOOL_OPERATION_DAY ||--o{ OPERATION_HOUR : "hour window per day"
    INVENTORY_CALENDAR }o--o| DAY_TABLE : "day code resolved via"
    SMS_TEMPLATE ||--o{ SMS_RECIPIENT_LIST : "words the reminder for"
    SCHOOL_CONTACT ||--o{ SMS_RECIPIENT_LIST : "signs the reminder to"
    SYSTEM_CONTROL ||--o{ SMS_RECIPIENT_LIST : "balances the batch"
    SYSTEM_OPTIONS ||--o| SYSTEM_CONTROL : "overrides the count"

    SCHOOL_MASTER {
        string SchoolNumber
        string SchoolName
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
    SYSTEM_CONTROL {
        string ControlKey
        numeric SmsCountValue
    }
    SYSTEM_OPTIONS {
        string OptionKey
    }
    SMS_RECIPIENT_LIST {
        string MobileNumber
    }
    DAY_TABLE {
        string DayCode
        string DayDescription
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | The run school (key); taken from the user's default school |
| School name | Char | School name (not displayed by this module) |

#### 9A.3.2 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| Template number | Numeric | Template identifier; the module hardcodes 37 (key) |
| Message text | Char | The fixed wording; date, time, store name and phone are inserted into fixed positions |
| Status | Char | Must be 'A' (active) for the module to run |

#### 9A.3.3 School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| Contact type | Char | 'S' = school SMS contact |
| Contact phone | Char | The phone number shown in the SMS (inserted truncated to 8 characters) |
| Contact/store name | Char | The name that appears in the SMS as the sender |

#### 9A.3.4 Inventory Calendar (INVCAL)

| Field | Type | Business meaning |
|---|---|---|
| Century + date | Numeric | Calendar day key (century and YYMMDD) |
| Day of week | Char | The day-of-week code for the date (translated via the day table) |

#### 9A.3.5 School Operation Day (SGMOPN)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| Valid-from date | Date | Operating-day valid-from date |
| Valid-to date | Date | Operating-day valid-to date (zero = open-ended) |

#### 9A.3.6 Operation Hour (SGMOPD)

| Field | Type | Business meaning |
|---|---|---|
| School code + day of week | Char | Operating-hour key (day of week from the calendar) |
| Start time | Time | Opening start time (inclusive) |
| End time | Time | Opening end time (exclusive) |

#### 9A.3.7 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| Control value | Numeric | The value used as the available SMS count when system option 0183 is absent |

#### 9A.3.8 System Options (OPTIONE)

| Field | Type | Business meaning |
|---|---|---|
| Option 0183 | Char | If the record exists, the available SMS count is treated as zero (blocks all adds) |

#### 9A.3.9 SMS Recipient List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| Mobile number | Char 20 | One row per candidate number added during the session; the whole list is sent on acceptance |

### 9A.4 Relationship Descriptions

- **SCHOOL_MASTER -- SCHOOL_CONTACT:** a school's 'S'-type contacts are the candidates
  for the sender name/number in the SMS; if exactly one exists it is auto-filled,
  otherwise the user selects one.
- **SCHOOL_MASTER -- SCHOOL_OPERATION_DAY -- OPERATION_HOUR:** operating days carry a
  date range; each operating day references hour windows per day of week, used to
  check that the trial lesson time falls within opening hours.
- **INVENTORY_CALENDAR -- DAY_TABLE:** the trial lesson date must resolve to a
  day-of-week code through the calendar; the code is translated to its description
  for the screen and the message.
- **SMS_TEMPLATE -- SMS_RECIPIENT_LIST:** template 37 supplies the fixed wording of
  the message sent to every number in the recipient list.
- **SCHOOL_CONTACT -- SMS_RECIPIENT_LIST:** the chosen school contact's name and
  phone are inserted into the message addressed to each recipient.
- **SYSTEM_CONTROL -- SYSTEM_OPTIONS -- SMS_RECIPIENT_LIST:** the menu control value
  (or zero when system option 0183 is present) is the available SMS count that caps
  the size of the recipient list.
- **WRKLBL / WRKLBLL1:** the physical work file holds one row per mobile number; the
  logical view is the one the program reads and the SMS sender program (MKT660)
  consumes. Both are overridden to a per-session member by the controller.

### 9A.5 Key Design Notes

- The module is read-only against all master files; the only writes are the
  recipient work file rows added during the session.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The recipient list is a per-session work file, not a stored master entity; it is
  created, filled and removed within a single run.
- The display file (SST990FM) is included for completeness; it is the layout of the
  entry, list, subfile, exit and handphone-entry screens.

### 9A.6 Known Gaps and Migration Notes

- The SMS sender program MKT660 and its target files are not staged; the destination
  of the work file after acceptance is "Unable to determine from source code."
- The internal layout of WRKLBL/WRKLBLL1 beyond the field written (the mobile
  number) is not fully documented in the staged source.
- The day table (SZDAYC) looked up via TBLF04 is a table file not staged in this
  folder; its content (day codes to names) is standard.
- The school-code key field of the operating-hour entity (SGMOPD) is not explicitly
  populated in the staged code; its runtime value is "Unable to determine from
  source code."

## 10. Validation Rules

| # | Rule | What happens if it fails |
|---|---|---|
| V01 | SMS template 37 must exist | "Template Message is does not exist." |
| V02 | SMS template 37 must be active (status A) | "Template Message is not active, not allow to send." |
| V03 | Trial lesson date must not be blank | "Trial Lesson Date must not be blank." |
| V04 | Trial lesson date must be a valid DDMMYYYY date | "Trial Lesson Date must be in DDMMYYYY format." |
| V05 | Trial lesson date must be within the allowed year range | Message supplied by the year-range utility (DAT506) |
| V06 | Trial lesson date must be on or after the system date | "Trial Lesson Date must be >= system date." |
| V07 | Trial lesson date must exist in the inventory calendar | "Trial Lesson Date not found in inventory calendar." |
| V08 | Trial lesson time must not be blank | "Trial Lesson Time must not be blank." |
| V09 | Trial lesson time must be between 0000 and 2359 | "Invalid Trial Lesson Time entered." |
| V10 | Trial lesson time minutes must be 00-59 | "Invalid Trial Lesson Time entered." |
| V11 | If the date is today, time must be after the current time | "Time must be > system time, if Trial lesson date is today." |
| V12 | Trial lesson time must fall within the school operating hours | "Trial Lesson Time not within operation hour." |
| V13 | School contact phone number must be present | "Contact phone number not found.Pls check SMS school contact file." |
| V14 | School contact / store name must be present | "Store Name is blank, check School Contac# !" |
| V15 | Each entered handphone number must be a valid mobile number | "Invalid mobile number entered." |
| V16 | Planned total (list + new number) must not exceed the available SMS count | "SMS bal qty is not sufficient for send message." |
| V17 | Recipient list must not be empty at final acceptance | "SMS bal qty is not sufficient for send message." (reused message text; see BR-014) |

## 11. Business Objects

- **Trial Lesson Reminder (entry aggregate):** the in-screen collection of the trial
  lesson date, the derived day of week, the start time, the school contact (phone and
  store name), and the assembled message preview. It exists only in the session.
- **Reminder Message:** the fixed template 37 text with the date/day, time, store name
  and phone inserted at their fixed positions. It is previewed on screen and passed to
  the SMS sender on acceptance.
- **Recipient Row:** one mobile number entered by the user, carried in the recipient
  work file, shown on the list screen, and individually deletable (Sel 'D').
- **SMS Batch:** the complete set of recipient rows at acceptance. The whole batch is
  sent to the SMS sender; there is no per-row selection.
- **SMS Count (available):** the maximum batch size, derived from the menu control
  value (or zero when system option 0183 is present).

## 12. Database Analysis

### 12.1 SMS Recipient Work File (WRKLBL, logical WRKLBLL1)

The only file the module writes. One row per candidate mobile number added during the
session; the whole list is read back into the subfile and consumed by the SMS sender
(MKT660). The controller creates and overrides a per-session member and zaps it at the
end.

| Field | Type | Meaning |
|---|---|---|
| Mobile number | Char 20 | One candidate number (the only field written by this program) |

### 12.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See the full diagram in section 9A.2.

### 12.3 Read-Only Master Files

| File | Key | Fields used in this module |
|---|---|---|
| TBLSTR | School number | School existence check (not-found ends silently) |
| MKTSMT | Template number | Template 37 text and status |
| MKTSTE | School number | 'S'-type contact phone and store name |
| INVCAL | Century + date | Day-of-week code for the entered date |
| SGMOPN | School number | Operating-day valid-from / valid-to dates |
| SGMOPD | School code + day of week | Operating start / end times |

### 12.4 Control Files

| File | Key | Fields used |
|---|---|---|
| MENUCTL | Control key 1 | The control value used as the available SMS count |
| OPTIONE | Option 0183 | Presence forces the available SMS count to zero |

### 12.5 Display File

SST990FM provides the entry (SCRN1), list (SCRN2 + subfile SCRN3), exit control
(SCRN4) and handphone entry (SCRN5) layouts; see section 14.

## 13. Data Flow

```
User profile (SGM580)
   |  internal number, default school, user level, cancel code
   v
SST990CL  --  work file member name (MBRGET) + members (ADDMBR/ADDLFMBR)
   |          overrides WRKLBL and WRKLBLL1 to that member
   v
SST990
   |  reads: MENUCTL (SMS count), OPTIONE (0183 switch),
   |         TBLSTR (school exists), MKTSMT (template 37),
   |         MKTSTE (contact), INVCAL (day), SGMOPN/SGMOPD (operating hours)
   |  writes: WRKLBL (one row per accepted mobile number)
   |  builds: Reminder Message (template + date/day + time + store + phone)
   v
MKT660  --  receives message header and message text;
            reads WRKLBL/WRKLBLL1 (overridden in this job) and sends the
            message to every number in the list
   |
   v
SST990CL  --  removes all overrides (DLTOVR *ALL), zaps the two members (ZAPMBR x2)
```

## 14. User Interface Analysis

### 14.1 Entry Screen (record format SCRN1)

`(green-screen title: 'SST990-1', heading "Send SMS To Remind Trial Lesson")`

| Area | Field | Mode | Notes |
|---|---|---|---|
| Banner | System date | Output | Top of screen |
| Banner | System time | Output | Top of screen |
| Preview | Message text | Output | "The following message will be sent:"; blank until a valid entry |
| Input | Trial lesson date | Entry | DDMMYYYY; day of week shown automatically beside it |
| Input | Trial lesson start time | Entry | HH:MM |
| Output | School contact # | Output | Filled by auto-default or Cmd 03 |
| Output | Name appeared in SMS | Output | The contact/store name |
| Notice | Logging notice | Output | "all SMS sent will be logged... responsible for the message contents" |
| Error | Error line | Output | Line 20, red |

Action keys: Cmd 01 = Return; Cmd 03 = School Contact#; Cmd 07 = Accept; Roll key to
page.

### 14.2 Recipient List Screen (record formats SCRN2 + SCRN3)

`(green-screen title: 'SST990-2')`

| Area | Field | Mode | Notes |
|---|---|---|---|
| Banner | System date / time | Output | Top of screen |
| Preview | Message text | Output | Full assembled message |
| Subfile | Sel | Entry | 'D' = delete the number from the batch |
| Subfile | Mobile # | Output | The recipient number (8 characters shown) |
| Error | Error line | Output | Line 21 |

Subfile size 11 / page 10, roll-up to 3 rows. Action keys: Cmd 01 = Return;
Cmd 07 = Accept; Cmd 09 = Add Rec; "Sel: D = Delete Rec"; Roll keys to page. The exit
control screen (SCRN4) sits behind it with the same key hints.

### 14.3 Handphone Entry Screen (record format SCRN5)

`(green-screen title: 'SST990-3')`

| Area | Field | Mode | Notes |
|---|---|---|---|
| Banner | System date / time | Output | Top of screen |
| Preview | Message text | Output | The assembled message |
| Input | Handphone | Entry | 8 characters; one number per entry |
| Error | Error line | Output | Line 20 |

Action keys: Cmd 01 = Return (ends the whole run with status 'NK'); Cmd 07 = Accept
(adds the number and returns to the list); Roll key to page.

## 15. Reports

None. The module is an interactive SMS dispatch; it produces no printed report.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST990CL | School user authority check ('SCH', level 1, PRGNM 'SST990') | Available (SCSRC) |
| MBRGET | SST990CL | Obtain a free work-file member name | Not found (staged stub only) |
| ADDMBR | SST990CL | Add work-file member (WRKLBL) | Not found (staged stub only) |
| ADDLFMBR | SST990CL | Add logical file member (WRKLBLL1) | Not found (staged stub only) |
| SST990 | SST990CL | Main program (this module) | Available (SCSRC) |
| ZAPMBR | SST990CL | Remove work-file members after run (x2) | Not found (staged stub only) |
| DATE10 | SST990 | Get system date (DDMMYYYY) | Available (CTLSRC) |
| DAT507 | SST990 | Date format conversion (DMY to YMD), x2 | Available (CTLSRC) |
| SST862 | SST990 | School SMS contact search (Cmd 03 and contact prompt) | Not found |
| SGM525 | SST990 | Validate DDMMYYYY calendar date format | Available (staged in _SUBPROGRAMS) |
| DAT506 | SST990 | Validate date within allowed year range (writes its own message) | Available (staged in _SUBPROGRAMS) |
| DAT512 | SST990 | Convert date to century/YYMMDD for calendar lookups | Available (CTLSRC) |
| TBLF04 | SST990 | Table lookup (day-of-week descriptions, table SZDAYC) | Available (MMSRC) |
| CHKMBL | SST990 | Mobile number validity check | Not found |
| MKT660 | SST990 | SMS sending program, called on final acceptance | Not found |

### 16.2 Display Files

| File | Formats |
|---|---|
| SST990FM | SCRN1 (entry), SCRN2 (list control), SCRN3 (subfile), SCRN4 (exit control), SCRN5 (handphone entry) |

## 17. Error Handling

- Errors are shown on the screen error line (line 20 on SCRN1/SCRN5, line 21 on
  SCRN2) in red, via the screen error field. The failing field is highlighted or
  underlined by the corresponding display attribute indicator, and the entry loop
  re-displays the screen so the user can correct the value.
- The year-range check (V05) carries no message of its own in this program; the
  utility (DAT506) writes its message text into the screen error field.
- A full program-level error message table (16 entries) is maintained at the foot of
  the program; message 01-16 texts are listed in section 18 of the Business Rules
  Wiki and in the table below. Messages 12 and 14 are defined but not referenced;
  messages 09 and 11 are each reused for a second, unrelated condition (see section
  23).

| # | Text |
|---|---|
| 01 | Template Message is does not exist. |
| 02 | Template Message is not active, not allow to send. |
| 03 | Trial Lesson Date must not be blank. |
| 04 | Trial Lesson Date must be in DDMMYYYY format. |
| 05 | Trial Lesson Date must be >= system date. |
| 06 | Trial Lesson Date not found in inventory calendar. |
| 07 | Trial Lesson Time must not be blank. |
| 08 | Invalid Trial Lesson Time entered. |
| 09 | Time must be > system time, if Trial lesson date is today. |
| 10 | Trial Lesson Time not within operation hour. |
| 11 | SMS bal qty is not sufficient for send message. |
| 12 | There is no record selected for SMS to be sent. |
| 13 | Store Name is blank, check School Contac# ! |
| 14 | Invalid mobile number. |
| 15 | Contact phone number not found.Pls check SMS school contact file. |
| 16 | Invalid mobile number entered. |

## 18. Security

- Entry authorisation: controller SST990CL retrieves the signed-in user profile and
  calls SGM580 with group 'SCH', the user profile, minimum access level 1, and program
  name 'SST990' (the main program's name -- no mismatch). The internal user number and
  default school number returned by SGM580 are passed into SST990. A non-'OK' cancel
  code ends the program at once (jump to the end label).
- There is no cross-school re-check (no SGM527 call): the module is locked to the
  user's default school; no school can be selected or entered.
- There is no additional control visible in the staged source; access is enforced by
  the calling menu, the SGM580 check, and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu S611 To Remind Trial Lesson] --> CLP[SST990CL]
    CLP --> SGM580[SGM580]
    CLP --> MBRGET[MBRGET]
    CLP --> ADDMBR[ADDMBR]
    CLP --> ADDLFMBR[ADDLFMBR]
    CLP --> SST990[SST990]
    CLP --> ZAPMBR[ZAPMBR x2]
    SST990 --> DATE10[DATE10]
    SST990 --> DAT507[DAT507 x2]
    SST990 --> SST862[SST862]
    SST990 --> SGM525[SGM525]
    SST990 --> DAT506[DAT506]
    SST990 --> DAT512[DAT512]
    SST990 --> TBLF04[TBLF04]
    SST990 --> CHKMBL[CHKMBL]
    SST990 --> MKT660[MKT660]
```

| Level | Program | Notes |
|---|---|---|
| 0 | Menu S611 | Calls the controller |
| 1 | SST990CL | Controller |
| 2 | SGM580, MBRGET, ADDMBR, ADDLFMBR, SST990, ZAPMBR | Auth, member setup, main program, cleanup |
| 3 | DATE10, DAT507, SST862, SGM525, DAT506, DAT512, TBLF04, CHKMBL, MKT660 | Date utilities, contact search, validity checks, day table, SMS sender |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SST990CL controller] --> AUTH[SGM580 school user auth]
    CLP --> MBR[MBRGET, ADDMBR, ADDLFMBR member setup]
    CLP --> MAIN[SST990 main program]
    CLP --> ZAP[ZAPMBR x2 member cleanup]
    MAIN --> D1[DATE10, DAT507 system date]
    MAIN --> D2[SGM525, DAT506, DAT512 date checks]
    MAIN --> D3[TBLF04 day table lookup]
    MAIN --> D4[SST862 school contact search]
    MAIN --> D5[CHKMBL mobile number check]
    MAIN --> D6[MKT660 SMS sender]
    MAIN --> F1[TBLSTR, MKTSMT, MKTSTE, INVCAL, SGMOPN, SGMOPD]
    MAIN --> F2[MENUCTL, OPTIONE]
    MAIN --> F3[WRKLBL, WRKLBLL1]
    MAIN --> DSP[SST990FM display file]
```

## 21. Logical Architecture

- **Presentation:** the display file SST990FM (five record formats) driven by the
  indicator-based entry loops in SST990 (entry SCR01, list SCR02, handphone entry
  SCR05) and its subroutines.
- **Application:** SST990 holds all business rules (validation, template assembly,
  recipient management, SMS count guard) and makes the single send call (MKT660).
- **Control / session:** SST990CL gates authorisation (SGM580), creates and cleans up
  the per-session work-file member, and owns the call chain.
- **Data:** read-only master/control files plus the per-session recipient work file
  (WRKLBL/WRKLBLL1) that carries the batch to the SMS sender.
- **External service:** MKT660 performs the actual SMS dispatch (behaviour outside the
  staged source).

## 22. Diagram Index

| Figure | Title | Section | File (to be rendered separately) |
|---|---|---|---|
| Figure 1 | Process Flow | 5.2 | diagrams/fig1_process_flow.jpg |
| Figure 2 | Component Dependency | 20 | diagrams/fig2_component_graph.jpg |
| Figure 3 | Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| Figure 4 | ERD | 9A.2 / 12.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity
A single display program with three tagged screen loops (entry SCR01, list SCR02,
handphone entry SCR05) and four subroutines (LDSFLE, GETPHN, CHKOPN, ADDREC).
Fixed-format OPM RPG with indicator-driven navigation; moderate complexity -- the
validation is linear and the recipient management is a small work-file loop.

### 23.2 Notable Patterns
- Shared SMS family pattern: the same controller skeleton (SGM580 auth, MBRGET/ADDMBR/
  ADDLFMBR member setup, override, call, DLTOVR/ZAPMBR cleanup) as the sibling SMS
  modules (for example SST896 To Inform Class Cancel).
- Hardcoded SMS template number (37), with the wording fixed in the template file.
- Work-file hand-off: the controller overrides the recipient work file for the whole
  job; SST990 fills it and the SMS sender (MKT660) consumes the same overridden file.
  The controller has no post-send call.
- The available SMS count is derived from a menu control value, forced to zero when
  system option 0183 is present (a kill-switch or balance flag; business intent is
  "Unable to determine from source code.").

### 23.3 Missing Documentation
- MKT660 (SMS sender), SST862 (school contact search) and CHKMBL (mobile validity) are
  not staged; their internal behaviour is "Unable to determine from source code."
- The physical file definition of WRKLBL/WRKLBLL1 is not staged; only the field
  written (the mobile number) is documented.
- The operating-hour lookup key (SGMOPD) is built from the file's school-code field
  and the day-of-week code, but the staged code does not show where the school-code
  field is set; its runtime value is "Unable to determine from source code."

### 23.4 Commented-out / removed code
- **Controller:** the message-text variable declaration (160 characters) is
  commented out (a `/* ... */` block) and replaced by the two-part message text fields
  (256 + 203 characters). This is the only commented-out code in the staged CLP.
- **RPG:** no column-7 minus commented-out lines were found in the staged SST990.RPG.
- **Dead message entries:** error texts 12 ("There is no record selected for SMS to be
  sent.") and 14 ("Invalid mobile number.") are defined in the message table but never
  referenced. The empty-list accept case reuses message 11 (SMS count), and the
  defensive empty-list check after entry reuses message 09 (same-day time).
- **Unused second template part:** the second template text field (163 characters) is
  cleared but never populated or used.
- **Unused entry header fields:** the message header fields set at entry (source '1 ',
  type 'SCH', reference 'C') are returned to the controller but are not passed to
  MKT660 (which is called with literal source '3', type 'SCH', source type blank); the
  controller does not use the returned header fields.
- **Unused parameter:** the sixth entry parameter (a 3-digit school numeric passed by
  the controller, never assigned a value) is received but not used by the program.
- **Indicator 81:** set (message display on) and reset (message display off) in the
  program, but no display file field references it; the message area is simply blank
  until the text is assembled.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SST990FM | Display file (staged) | Available (staged) |
| TBLSTR | School master (existence check) | Available (SCSRC family, read-only use) |
| MKTSMT | SMS template master (template 37) | Available (SCSRC family, read-only use) |
| MKTSTE | School SMS contact | Available (SCSRC family, read-only use) |
| INVCAL | Inventory calendar (day-of-week) | Available (read-only use) |
| SGMOPN / SGMOPD | School operating hours | Available (SCSRC family, read-only use) |
| MENUCTL | Menu control (SMS count source) | Available (CTLSRC) |
| OPTIONE | System options (0183 switch) | Available (read-only use) |
| WRKLBL / WRKLBLL1 | Session recipient work file | Available (work file) |

(Physical file definitions are not staged in this folder; availability marks reflect
the program family and staged staging. File layouts documented only where fields are
referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (SCSRC) |
| SST990 | Available (SCSRC, staged) |
| MBRGET | Not found (staged stub only) |
| ADDMBR | Not found (staged stub only) |
| ADDLFMBR | Not found (staged stub only) |
| ZAPMBR | Not found (staged stub only) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| SST862 | Not found |
| SGM525 | Available (staged in _SUBPROGRAMS) |
| DAT506 | Available (staged in _SUBPROGRAMS) |
| DAT512 | Available (CTLSRC) |
| TBLF04 | Available (MMSRC) |
| CHKMBL | Not found |
| MKT660 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST990FM | Available (staged) |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 14 external program calls: 7 Available (SGM580, DATE10, DAT507, SGM525, DAT506,
  DAT512, TBLF04) and 7 Not found (MBRGET, ADDMBR, ADDLFMBR, ZAPMBR -- staged stub
  only -- plus SST862, CHKMBL, MKT660).
- 1 display file staged; 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST990CL.CLP | 46 | 01_SOURCE_FILE/SST990CL_To_Remind_Trial_Lesson/SST990CL.CLP |
| SST990.RPG | 588 | 01_SOURCE_FILE/SST990CL_To_Remind_Trial_Lesson/SST990.RPG |
| SST990FM.DSPF | 190 | 01_SOURCE_FILE/SST990CL_To_Remind_Trial_Lesson/SST990FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SST990CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, 'SST990') | _SUBPROGRAMS (SGM580.rpg) |
| MBRGET | Free work-file member name | Not found (staged stub only) |
| ADDMBR | Add WRKLBL member | Not found (staged stub only) |
| ADDLFMBR | Add WRKLBLL1 logical member | Not found (staged stub only) |
| SST990 | Main program (9 parameters incl. returned status) | This module folder |
| ZAPMBR | Remove the two work-file members | Not found (staged stub only) |

### D.2 SST990 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date (DDMMYYYY) | CTLSRC (confirmed available) |
| DAT507 | DMY/YMD date conversion (system date and entry date) | CTLSRC (confirmed available) |
| SST862 | School SMS contact search (Cmd 03 and contact prompt) | Not found |
| SGM525 | DDMMYYYY format validation | _SUBPROGRAMS (SGM525.rpg) |
| DAT506 | Year-range validation (writes its own message) | _SUBPROGRAMS (DAT506.rpg) |
| DAT512 | Date to century/YYMMDD | CTLSRC (confirmed available) |
| TBLF04 | Day-table lookup (SZDAYC) | MMSRC (confirmed available) |
| CHKMBL | Mobile number validity | Not found |
| MKT660 | SMS sender (called on final Accept) | Not found |
