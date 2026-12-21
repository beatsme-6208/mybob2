# To Remind TEACHER on Trial Lesson
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S612 | Primary Program: SST110 | Controller: SST110CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **To Remind TEACHER on
Trial Lesson** module (menu S612). The module lets a school user send an SMS to the
students of a teacher whose trial lesson is coming up: the user enters the teacher
number, the trial lesson date and start time, confirms the school contact that signs the
message, reviews the system-built list of the teacher's students with valid mobile
numbers, selects the recipients, and accepts. The accepted batch is written to a session
work file and the program itself calls the SMS dispatch program (MKT660) to send the
messages.

The content is derived strictly from the staged source:

- `SST110CL.CLP` (controller, 46 lines)
- `SST110.RPG` (main program, 677 lines)
- `SST110FM.DSPF` (display file, 4 record formats: SCRN1, SCRN2, SCRN3, SCRN4)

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

**To Remind TEACHER on Trial Lesson** is an SMS dispatch module of the Music School
Administration System. When a trial lesson with a teacher is coming up, the school
administration user:

1. Enters the teacher number (typed or searched) and the trial lesson date and start
   time.
2. Confirms the school contact (the contact name and phone number that appear in the
   outgoing message).
3. Reviews the system-generated list of the teacher's students with a valid mobile phone
   number, and selects which students are to be reminded.
4. Accepts the batch. The selected per-student records are written to a work file and
   the program calls the SMS dispatch program (MKT660) to send the messages.

A screen notice reminds the user: "Please be reminded that all SMS sent will be logged.
You are responsible for the message contents sent."

The message wording comes from a **fixed SMS template (template number 59, hardcoded in
the program header and code)**. The system inserts the teacher name, the trial lesson
date/time, the school contact phone number and the contact name into the template to
build the final message, which is shown in full on screen before the user accepts.

The trial lesson time is constrained to the business window 08:00 to 20:59 and must fall
within the school's configured operating hours for that day of the week.

## 2. How to Access This Module

- Menu S612 "To Remind TEACHER on Trial Lesson" calls controller program **SST110CL**.
- The controller first runs the standard school-user authorisation check (program SGM580,
  group 'SCH', minimum access level 1, program name 'SST110'). If the user is not
  authorised, the controller ends without running the module.
- The controller then sets up a temporary per-session work-file member (work list file
  and its logical) and runs program **SST110**, which presents the entry screen, performs
  all validation, builds the student list, and on final acceptance writes the batch to
  the work file, calls the SMS dispatch program (MKT660), and returns.
- After SST110 returns (whether accepted or cancelled), the controller removes all file
  overrides and zaps the work-file members, so the session leaves no residue.

## 3. User Stories

Full stories with acceptance criteria are in `SST110-User-Stories.md`.

- US-001 | Be authorised as a school user before the module runs
- US-002 | Get a clean temporary workspace for every session
- US-003 | See the fixed SMS template and its wording before entering anything
- US-004 | Pick the teacher by number or by searching
- US-005 | Be validated on the trial lesson date
- US-006 | Be validated on the trial lesson start time
- US-007 | Choose the school contact that appears in the SMS
- US-008 | See the full message that will be sent
- US-009 | See the list of the teacher's students with their mobile numbers
- US-010 | Select the students to be reminded
- US-011 | Accept the batch and have the SMS sent
- US-012 | Cancel out without sending anything

## 4. Business Rules

### BR-001: School User Authentication Required
Before any module processing, the controller checks the signed-in user profile against
the school user authority table using the 'SCH' group at minimum access level 1 for
program name 'SST110'. If the check does not return 'OK', the controller exits
immediately and the module never runs.
Source: SST110CL.CLP lines 24-31 (RTVUSRPRF; CALL SGM580 PARM 'SCH', &ASUSR, MINLVL 1,
&INNBR, &USRLVL, PRGNM 'SST110', &CANCOD, &STRNUM, &SPELVL; IF &CANCOD *NE 'OK' GOTO
ENDALL).

### BR-002: A Temporary Per-Session Workspace Is Created and Removed
The controller creates a new work-file member for each session (via MBRGET/ADDMBR/
ADDLFMBR) and overrides the work list file (WRKLBL) and its logical (WRKLBLL1) to that
member with share access. After the program returns, all overrides are removed
(DLTOVR *ALL) and the two members are zapped (ZAPMBR), so every session starts clean and
leaves no residue.
Source: SST110CL.CLP lines 34-38 (setup) and 42-44 (cleanup).

### BR-003: Leftover Records From A Previous Session Are Cleared
On start-up the program deletes all remaining records in the work-file member before the
first screen is displayed, so a previously interrupted session cannot contaminate the
new batch.
Source: SST110.RPG lines 116-121 (SETLL *LOVAL / DELETR loop on WRKLBLL1).

### BR-004: SMS Template Number 59 Is Hardcoded
The module always uses SMS template number 59 (header note: "Hard code message template
number 59"). There is no on-screen template number field. The template must exist in the
SMS template file and must have status 'A' (active); otherwise the module stops with an
error and nothing can be sent.
Source: SST110.RPG lines 129-138 (Z-ADD 59 WMTNUM; CHAIN MKTSMT; load template text),
lines 153-167 (template existence and status checks, errors 01/02); header note line 10.

### BR-005: The Module Runs Against The User's Default School
The default school number returned by the authorisation check is passed into the program
and used to resolve the school record and to drive all school-scoped lookups (school
contact, operating hours, message header school). The staged source provides no
cross-school selection and contains no cross-school authority re-check; the module is
bound to the user's default school.
Source: SST110CL.CLP line 39 (STRNUM passed as parameter 2); SST110.RPG lines 125-127
(chain school master on the default school number).

### BR-006: The Teacher Must Exist
The teacher number entered (or returned by the teacher search) must resolve to a teacher
master record; otherwise the error "Please enter valid teacher number." is shown and the
user must re-enter. When found, the teacher name is displayed on screen and is later
inserted into the message text.
Source: SST110.RPG lines 191-197 (CHAIN teacher master; error 18) and line 197 (teacher
name to display field).

### BR-007: Trial Lesson Date Required, Formatted, Year-Range Checked, And Not In The Past
The trial lesson date must not be blank, must be a valid DDMMYYYY calendar date (format
check by program SGM525), must be within the allowed year range (check by program
DAT506, which supplies its own message text), and must be on or after the system date.
The system date is taken as the current date and converted to century-inclusive form for
comparison.
Source: SST110.RPG lines 199-238 (errors 03, 04; SGM525 and DAT506 calls; system date
comparison).

### BR-008: Trial Lesson Date Must Be An Inventory Calendar Day
The trial lesson date must resolve to a day of week in the inventory calendar; otherwise
the module reports "Trial Lesson Date not found in inventory calendar." The resolved day
of week is translated to its 3-letter description via the day table (table SZDAYC,
lookup TBLF04) and shown on screen.
Source: SST110.RPG lines 240-275 (DAT512 century/date conversion, CHAIN inventory
calendar, TBLF04 day lookup, error 06).

### BR-009: Trial Lesson Time Required And Restricted To 08:00-20:59
The trial lesson time must not be blank and must be a valid HHMM time: it must be at
least 08:00 and earlier than 21:00, and the minute part must not exceed 59. Any
violation shows "Invalid Trial Lesson Time entered."
Source: SST110.RPG lines 277-299 (errors 07 and 08; HHMM range and minute checks).

### BR-010: If The Trial Lesson Date Is Today, The Time Must Be In The Future
If the trial lesson date equals the system date, the trial lesson time must be strictly
later than the current system time; otherwise the module shows the "Time must be >
system time, if Trial lesson date is today." message.
Source: SST110.RPG lines 301-308 (system time from the TIME keyword, hours compared;
error 09).

### BR-011: Trial Lesson Time Must Fall Within School Operating Hours
The trial lesson time must fall within the school's operating hours for that day of the
week, as defined in the school operating-day master (valid date range must include the
trial lesson date; a zero valid-to date is treated as open-ended) and the operating-hour
detail (day of week, start time inclusive, end time exclusive). If no matching operating
window exists, the error "Trial Lesson Time not within operation hour." is shown.
Source: SST110.RPG lines 310-316 and subroutine CHKOPN (lines 614-648; operating-day and
operating-hour files).

### BR-012: School SMS Contact Must Exist And Be Confirmed
The message is attributed to a school contact (name shown in the SMS as the sender name,
phone included in the text). On the first entry pass the system auto-fills the contact
when the school has exactly one contact of type 'S' in the school contact file; the user
can also (re)select via Cmd 03, which opens the school contact selection (program
SST862). Both the contact phone number and the contact/store name are mandatory -- a
missing phone shows "Contact phone number not found.Pls check SMS school contact file."
and a missing name shows "Store Name is blank, check School Contac# !".
Source: SST110.RPG lines 177-187 (Cmd03), lines 318-347 (auto-default and mandatory
checks, errors 15/13); subroutine GETPHN (lines 588-610; counts type 'S' rows in the
school contact file, auto-fill only when the count is exactly 1).

### BR-013: The Final SMS Text Is Built From Template 59 Pieces Plus Transaction Data
The outgoing message is assembled from the template's text parts plus the teacher name,
the trial lesson date (DD/MM/YYYY with day of week), the start time (HH:MM), the school
contact phone number and the contact name. The complete assembled message is displayed
on screen (message preview) before the user can accept. A second message text field is
prepared but left blank for this module.
Source: SST110.RPG lines 350-382 (template parts, date/time/phone/name inserts into the
message template field; preview concatenation; SETON 81 message display on).

### BR-014: The Student List Is Built From The Teacher's Student Schedule
The student list is built by reading the student schedule rows of the entered teacher
(file STCMST, read from the teacher's first row in key order). The read terminates at the
first row whose primary schedule date is after the system date, and also terminates at
the first row whose secondary schedule date (when present) is before the system date.
Each remaining row is shown with the student number, student name and the student's
phone number.
Source: SST110.RPG lines 505-584, subroutine LDSFLE (SETLL/READ loop on the student
schedule file; date-bound checks at lines 521-528). The exact meaning of the two
schedule date fields and the file key layout are "Unable to determine from source
code." (file definition not staged).

### BR-015: A Student Row Is Selectable Only If A Valid Mobile Number Is Found
For each student row the phone number is checked: it must start with the country prefix
'+65'; the prefix is then stripped and the remaining number must pass the mobile number
validity check (program CHKMBL). Rows with a blank, wrongly-prefixed, or invalid number
are shown but not selectable (the select flag is locked to blank).
Source: SST110.RPG lines 530-566 (prefix checks, CHKMBL call, selectable flag) and line
570 (valid number copied to the row's phone field).

### BR-016: At Least One Student Must Be Present In The List
After the list is built, if no student row was produced for the teacher, the module
displays an error and the user must re-enter (the message text shown is the one stored
at message number 09 in the program; see section 10 note on error-text reuse). On the
list screen, a list with no rows at all shows "There is no record in the browse list.
Please check." and a list with no selectable rows shows "There is no record selected for
SMS to be sent."
Source: SST110.RPG lines 387-391 (empty list after build) and lines 407-416 (list-screen
presence checks, errors 17/12).

### BR-017: List Screen Selection Rules
On the list screen the selection column accepts 'X' (select) or blank only; any other
entry produces the "no record selected" error and the invalid value is cleared. At least
one student row must be marked 'X' before acceptance is allowed.
Source: SST110.RPG lines 418-444 and 449-453 (SEL value check, cleared when invalid;
count of 'X' rows; error 12).

### BR-018: On Final Acceptance, One Batch Record Is Written Per Selected Student
When the user presses Accept on the list screen, for every student marked 'X' the
program checks the work list file for an existing record with the same student number;
if none exists it writes a batch record carrying the student number, student name, the
phone number to be used, and the school number (twice, in the record's two school
fields). A student number already present in the work file is skipped (and its select
flag cleared). If, after this pass, no record was written, the "no record selected"
error is shown.
Source: SST110.RPG lines 458-485 (subfile scan, chain check on the work logical, batch
record write, error 12).

### BR-019: The Accepted Batch Is Sent By The Program Calling MKT660 Directly
After the batch records are written, the program calls the SMS dispatch program MKT660
with: message source '3', message type 'SCH' (from school), the school number, source
type 'E' (teacher), the assembled message text (256 characters) and a blank second
message text (203 characters). The program then ends. The internal send/log behaviour of
MKT660 is "Unable to determine from source code." (MKT660 is not staged), but the screen
notice confirms that all sent SMS are logged. Note the difference from sibling modules:
the controller does not call an SMS sender; the RPG performs the send itself.
Source: SST110.RPG lines 487-500 (MKT660 call; END tag sets end-of-program); the
controller (SST110CL.CLP) contains no SMS sender call.

### BR-020: The SMS Balance Is Loaded But Not Enforced In The Staged Program
On start-up the program loads the available SMS count: if a system option record
(option 0183) exists, the available count is treated as zero; otherwise the count equals
the value held in the menu control record. However, the staged program contains no
comparison of the batch size against this count, and the "SMS bal qty is not sufficient
for send message." message (number 11) is defined but never raised. It is "Unable to
determine from source code." whether the balance is enforced elsewhere (for example
inside MKT660, which is not staged).
Source: SST110.RPG lines 94-97 (balance load; system option 0183 zeroes it); error text
11 at line 670; no balance comparison found in the staged source.

### BR-021: Returning From Entry Cancels Without Sending
Cmd 01 (Return) on the entry screen ends the run with status 'NK'; nothing is written or
sent. Cmd 01 (Return) on the list screen sets the status to 'NK' and returns to the
entry screen without sending; if the user later re-accepts, the status is reset to
'OK'.
Source: SST110.RPG lines 146-151 (entry Cmd01) and 401-405 (list Cmd01).

### BR-022: All Sent SMS Are Logged And The User Is Responsible
The entry screen carries the standing notice: "Please be reminded that all SMS sent will
be logged. You are responsible for the message contents sent."
Source: SST110FM.DSPF lines 57-64 (notice text on SCRN1).

## 5. Process Flow

The menu runs the controller, which gates the user through the school authority check.
Only an authorised user gets a session work-file member and the entry screen. On
start-up the program clears any leftover work-file records, resolves the school from the
user's default school number, loads the fixed template 59, and opens the entry screen.

On the entry screen the user enters the teacher number (typed or via the teacher search,
Cmd 02) and the trial lesson date and start time; the school contact can be picked via
Cmd 03 (it auto-defaults when the school has a single 'S' contact). Every pass is
validated: template existence and active status; teacher existence; date not blank,
DDMMYYYY format, allowed year range, not before the system date, and present in the
inventory calendar; time not blank, within 08:00-20:59, in the future if the date is
today, and within the school's operating hours for that day; and school contact phone
and name present. When all checks pass, the final message is assembled (template 59
plus teacher name, date/time, contact phone and name) and previewed, and the teacher's
student list is built with selectability determined by mobile number validity. If no
student row exists, an error is shown and the user re-enters.

Cmd 07 (Accept) opens the list screen. There, the user must have a non-empty list with
at least one selectable row, may only mark rows 'X' or blank, and must select at least
one student. Final Accept writes one work-file record per selected student (skipping
duplicates) and then the program calls the SMS dispatch program MKT660 and ends. The
controller removes overrides and zaps the work-file members regardless of outcome.
Returning from the entry screen at any point ends the run with 'NK' and sends nothing.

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

## 6. Validation Rules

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

## 7. Data Entities

| Business Entity | Physical File | Role |
|---|---|---|
| Teacher Master | STCMSX | Teacher existence check; teacher name for message |
| Teacher Student Schedule | STCMST | The teacher's students (number, name, phone, schedule dates) |
| School Master | TBLSTR | School resolved from the user's default school number |
| SMS Template | MKTSMT | Fixed wording of the message (template 59) |
| School Contact | MKTSTE | Sender name/number shown in the SMS ('S' type) |
| School Operating Day | SGMOPN | Operating days with valid date range per school |
| Operating Hour | SGMOPD | Opening start/end time per day of week |
| Inventory Calendar | INVCAL | Day-of-week existence check for the trial lesson date |
| Menu Control | MENUCTL | Source of the SMS balance value |
| System Option | OPTIONE | Option 0183: zeroes the SMS balance when present |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | Per-student batch records written on acceptance |

Full definitions: see `SST110-ERD.md`.

## 8. External Interfaces

### Programs Called

| # | Target | Caller | Purpose |
|---|---|---|---|
| 1 | SGM580 | SST110CL | School user authority check ('SCH', level 1, PRGNM 'SST110') |
| 2 | MBRGET | SST110CL | Free work-file member name |
| 3 | ADDMBR | SST110CL | Add member to the work list file |
| 4 | ADDLFMBR | SST110CL | Add logical member over the work list file |
| 5 | SST110 | SST110CL | Main program (9 parameters incl. returned status) |
| 6 | ZAPMBR | SST110CL | Zap work-file members (x2) |
| 7 | DATE10 | SST110 | System date (DDMMYYYY) |
| 8 | DAT507 | SST110 | Date format conversion (DDMMYYYY to YYYYMMDD) |
| 9 | SGM525 | SST110 | DDMMYYYY calendar-date validation |
| 10 | DAT506 | SST110 | Date year-range validation (supplies its own message) |
| 11 | DAT512 | SST110 | Date to century/YYMMDD conversion |
| 12 | TBLF04 | SST110 | Day-table lookup (SZDAYC) for day-of-week description |
| 13 | STC501 | SST110 | Teacher number search (Cmd 02) |
| 14 | SST862 | SST110 | School contact selection (Cmd 03; called twice) |
| 15 | CHKMBL | SST110 | Mobile number validity check |
| 16 | MKT660 | SST110 | SMS dispatch (message source '3', type 'SCH', source type 'E') |

### Files Used

| File | Access | Use |
|---|---|---|
| SST110FM | Display | SCRN1 entry, SCRN2/SCRN3 list subfile, SCRN4 exit control |
| MENUCTL | read (chain) | Control values; SMS balance source |
| OPTIONE | read (chain 0183) | Balance switch |
| TBLSTR | read (chain) | School resolution from default school number |
| INVCAL | read (chain) | Day-of-week lookup for the trial lesson date |
| STCMSX | read (chain) | Teacher existence and name |
| STCMST | read (setll/read) | Teacher's student schedule rows |
| SGMOPN | read (setll/read) | Operating-day date range per school |
| SGMOPD | read (setll/read) | Operating hours per day of week |
| MKTSMT | read (chain 59) | SMS template text and status |
| MKTSTE | read (setll/read) | School SMS contacts |
| WRKLBL / WRKLBLL1 | update / read | Per-student batch records (logical read on start-up and on acceptance) |

## 9. Security and Authorization

- Entry gate: SGM580 (group 'SCH', minimum level 1, PRGNM 'SST110' -- the called
  program's own name; no program-name mismatch). The user's internal number, access
  level, default school number and spell level are returned by SGM580 and passed into
  the program; a failed check ends the run at once.
- No cross-school authority check (program SGM527) is present in the staged source; the
  module runs against the user's default school only.
- No user-identifiable authorisation is embedded in the message; the sender identity is
  the school contact confirmed on screen.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 10. Error Messages

Messages are held in a table inside the program and shown on the on-screen error line;
the user returns to the current screen and can re-enter (no data is lost).

| # | Message text (as in source) |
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
| 17 | There is no record in the browse list. Please check. |
| 18 | Please enter valid teacher number. |

Notes:

- Message 09's text is also displayed when the built student list contains no students
  at all (RPG line 389) -- an error-text reuse, not a time-validation failure.
- Messages 11, 14 and 16 are defined in the source table but are never raised by the
  staged program. Mobile validity failures instead lock the row to non-selectable
  (BR-015); the insufficient-balance condition is not checked (BR-020).
- The year-range check (V04) lets program DAT506 supply its own message text, so the
  exact wording is "Unable to determine from source code."

## 11. Known Gaps and Business Risks

- **SMS dispatch internals unknown:** MKT660 is not staged. Whether it sends one message
  per selected student from the work file, how it logs, and whether it enforces the SMS
  balance are "Unable to determine from source code."
- **Balance loaded but not checked:** the available SMS count is loaded (menu control
  value, zeroed by system option 0183) but no comparison with the batch size occurs in
  the staged program; risk of attempting a send with insufficient balance (mitigated
  only if MKT660 checks, which is unverifiable).
- **Student schedule file layout unknown:** STCMST is not staged. The two schedule date
  fields' business meaning, and why the read terminates (rather than skips) at the first
  out-of-window row, are "Unable to determine from source code."
- **No cross-school scope:** the module is locked to the user's default school; a user
  authorised for several schools cannot target another school's teacher list from this
  module.
- **Error-text reuse:** message 09 (a time rule) is shown for the "no students in list"
  condition, which may mislead the operator.
- **Unused messages:** messages 11, 14 and 16 are defined but never raised in the staged
  source.
- **Controller parameters partly vestigial:** the controller passes message header and
  text parameters into the program and receives them back, but the controller performs
  no further action with them (the RPG sends via MKT660 itself).

## 12. Considerations for Modernisation

- Move the SMS dispatch call (MKT660) and the balance enforcement to one shared service
  so that every SMS module enforces the balance consistently; expose the balance check
  as a visible pre-flight validation.
- Replace the hardcoded template number (59) with a configurable, per-module template
  reference, or at least a configuration table entry.
- Add a proper "no students found" message distinct from the time-validation message.
- Document or refactor the student-schedule read termination logic (BR-014): it reads
  like a range-bound that stops at the first out-of-window row; a skip/filter would be
  more maintainable and provably correct if the intent is "all qualifying rows".
- Reuse the shared SMS module pattern of the sibling modules (controller calls the SMS
  sender after 'OK') instead of calling the dispatch program from inside the RPG, to
  keep session work-file ownership in one place.
- Modernise the tag/GOTO control flow (two screen loops plus subroutines) into a
  structured entry/list workflow.
