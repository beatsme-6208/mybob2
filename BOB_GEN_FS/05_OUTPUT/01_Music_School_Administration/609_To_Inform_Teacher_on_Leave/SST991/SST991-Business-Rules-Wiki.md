# To Inform Teacher on Leave
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the To Inform
Teacher on Leave module (SST991, menu item S609) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code
(`01_SOURCE_FILE\SST991CL_To_Inform_Teacher_on_Leave`). Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised school user compose and submit an SMS to the students
(student/parent/guardian) of a class whose teacher is on leave, informing them that the
class is cancelled at a given date and time and when the class will resume, together with
the leave type. The controller prepares per-run work files, and -- on success -- hands the
batch to the SMS sending program SST895.

**DDS screen references:** SCRN1 (main input screen, "Send SMS To Inform Teacher On
Leave"), SCRN2 (student subfile control screen, "Send SMS Message"), SCRN3 (subfile rows),
SCRN4 (overlay: command keys and error line) -- confirmed from local read of
`SST991FM.DSPF`.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The To Inform Teacher on Leave module (screen title "Send SMS To Inform Teacher On
Leave") allows an authorised school user to:

1. Identify a class (by number, or via the class number search Cmd02) and confirm the
   class is active.
2. Enter the class cancel date and time (when the class is cancelled because the teacher
   is on leave) and the class resume date and time (when the class resumes). Sensible
   defaults are derived automatically from the class schedule.
3. Select the teacher leave type (Cmd04 search) and the school SMS contact number and
   name (Cmd03 search).
4. Review the assembled SMS text (built from hard-coded template number 38 with the
   teacher name, leave type, cancel date/day/time, and resume date/day/time filled in).
5. Review the class student list (only current enrolments), where each student's mobile
   number is resolved (student's own number first, then household history numbers), and
   select the recipients.
6. Accept (Cmd07): the selected recipients and their SMS text are written to per-run work
   files, and the controller calls the SMS sending program SST895 to dispatch the batch.

The screen carries a standing notice that all SMS sent will be logged and the user is
responsible for the message contents.

| Property | Value |
|---|---|
| Module Name | To Inform Teacher on Leave (menu S609) |
| Primary Program | SST991 |
| Controller | SST991CL |
| Screen File | SST991FM (record formats SCRN1, SCRN2, SCRN3, SCRN4) |
| Primary Database Files | SGMCLS (class master), SGMCLJ/SGMCLJL1 (class schedule), STCLVT (leave type), SSTMTML2 (student enrolment), MKTSMT (SMS template) |
| Related Files | TBLSTR, SGMOPN/SGMOPD, SGMCCU, STCMSX, SSTMSX, SSTMST, SSTHHYL1, MKTSTE, INVCAL, MENUCTL, OPTIONE, OPTIONS, WRKLBL/WRKLBLL1/WRKFIL |
| Business Area | Music School Administration -- Teacher Leave / SMS Notification |

---

## 2. How to Access This Module

This module is accessed from the menu item S609 "To Inform Teacher on Leave". The menu
calls the CL controller SST991CL.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers To Inform Teacher on Leave (S609) |
| 3 | Select the option |
| 4 | The controller retrieves the IBM i user profile (RTVUSRPRF) and calls SGM580 with user group 'SCH', minimum access level 1, program name 'SST991' |
| 5 | If the check fails (cancel code not 'OK'), the program ends silently with no message and no screen |
| 6 | If authorised, the controller creates per-run work-file members, overrides the work files, and launches SST991 (screen 1 opens) |

Access requires a registered School User account with access level 1 or higher for
program 'SST991' (SGM580 reads the school user, access level, and program access level
files). An additional per-school authority check (SGM527) is applied inside the program
when the class belongs to a school other than the user's default school (see BR-007).

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SST991-User-Stories.md.

- **US-001:** Secure access via school user authority
- **US-002:** Identify and validate the class
- **US-003:** View class details
- **US-004:** Select the teacher leave type
- **US-005:** Receive automatic defaults from the class schedule
- **US-006:** Plan the cancel date and time with full validation
- **US-007:** Plan the resume date and time after the cancel
- **US-008:** Choose the school SMS contact
- **US-009:** Review the assembled SMS message
- **US-010:** Select students with resolvable mobile numbers
- **US-011:** Accept, write the SMS batch, and dispatch via the controller

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account at access level 1 or higher
for this program can open the module.

**Detail:** The CL controller (SST991CL) retrieves the IBM i user profile
(RTVUSRPRF) and calls SGM580 with user group 'SCH', minimum level 1, and program name
'SST991'. SGM580 resolves the school user, checks the user's access level against the
program access level (or minimum level where no program record exists), and returns the
school user ID and access level. If the cancel code is not 'OK', the controller jumps to
ENDALL and ends the program silently -- no message is shown.

Source: SST991CL.CLP lines 25-29; SGM580.rpg (staged, _SUBPROGRAMS).

### BR-002: Per-Run Work File Members with Guaranteed Cleanup

**Rule:** Each run of the module works against dedicated work-file members that are
created at start and always removed at end.

**Detail:** The controller calls MBRGET to obtain a roll member name, then ADDMBR to add
that member to the WRKLBL and WRKFIL physical files and ADDLFMBR to add it to the WRKLBLL1
logical file. It overrides all three files to the new member with sharing allowed. On any
exit path (success, user cancel, or failure) the controller removes all file overrides
(DLTOVR FILE(*ALL)) and deletes the members with ZAPMBR for WRKLBLL1, WRKLBL, and WRKFIL.

Source: SST991CL.CLP lines 32-48.

### BR-003: SMS Dispatch Only on Successful Accept

**Rule:** The SMS batch is handed to the sending program only when the user completes the
module and returns success; a user cancel sends nothing.

**Detail:** After SST991 returns, the controller checks the cancel code. Only if it is
'OK' does the controller call SST895 with the message variables (message source '1 ',
message type 'SCH', school number, source type 'C', and the two SMS text parts). On 'NK'
(Cmd01 Return at screen 1) the controller skips SST895 and proceeds directly to cleanup.
The internal behaviour of SST895 is Unable to determine from source code (SST895 is not
staged).

Source: SST991CL.CLP lines 39-43; SST991.RPG lines 226-227 (Cmd01 sets 'NK'), 943 (accept
sets 'OK').

### BR-004: Fixed SMS Template Number 38

**Rule:** The message is always assembled from SMS template number 38; the template number
is hard-coded and is not user-selectable.

**Detail:** On start-up the program hard-codes template number 38, loads the template
text, and displays it on screen 1. At every validation pass the template is re-chained:
if the template record does not exist, the error line shows error 01 and the
"message not active" display flag is raised; if the template status is not 'A' (active),
error 14 "Template Message is not active, not allow to send." is shown and the screen
redraws. The program header comment records the change history note "Hard code message
template number 38" and a 18/12/2024 change "Chg msg text request by EDU/MD".

Source: SST991.RPG lines 200-217, 230-244, 732-746; header lines 14-15.

### BR-005: SMS Balance Controls the Send

**Rule:** The number of selectable recipients cannot exceed the available SMS balance, and
at least one recipient is required.

**Detail:** On start-up the program reads the SMS balance from the option record keyed
'0183' in the OPTIONE file (value taken from the CTLQNV field of that record); if the
option record is absent the balance is zero. After the student subfile is built, if the
count of selectable (valid-mobile) students exceeds the balance, error 08 "SMS bal qty is
not sufficient for this class to send message." is shown. If the count is zero, error 09
"There is no record selected for SMS to be sent." is shown. The same checks repeat on the
subfile screen for the finally selected rows.

Source: SST991.RPG lines 155-157, 797-808, 863-867, 891-895, 938-942.

### BR-006: Class Must Exist and Be Active

**Rule:** The entered class number must exist in the class master and the class must be
active before anything else is accepted.

**Detail:** A blank or zero class number produces error 02. If the class master record is
not found (the program also converts the numeric class number to its alphabetic form to
build a specific message), error 03 "Class # ... does not exist !" is shown. If the class
status is not 'A', error 20 "Class is not active, not allow to send message." is shown.

Source: SST991.RPG lines 280-305; error table lines 1346, 1347, 1364.

### BR-007: Cross-School Authority Check

**Rule:** Sending an SMS for a class whose school differs from the user's default school
requires the user to hold school access authority for that school.

**Detail:** When the class's school number differs from the default-school parameter
passed by the controller, the program calls SGM527 with the school user ID and the
class's school number. SGM527 returns 'Y' only if a school user access record exists for
that user and school pair; otherwise error 01 "You are not authorised to send sms for
this class." is shown. Note: the controller's default-school variable is initialized to
zero and is not set by SGM580 (which does not modify it), so in practice the comparison
"school of class <> default school" is true for every class and the SGM527 check is
applied for every class entered.

Source: SST991.RPG lines 306-319; SST991CL.CLP lines 14, 39; SGM527.rpg (staged,
_SUBPROGRAMS) lines 44-60.

### BR-008: Defaults Derived from the Class Schedule

**Rule:** The cancel and resume date/time fields are pre-filled from the class schedule
whenever the schedule provides them.

**Detail:** The program finds the class schedule period covering the entered cancel date
(start date on/before and end date on/after that date). When found: if the class number
was changed, the cancel time defaults to the scheduled start time and the cancel date
defaults (via the GETCDT routine, using the calendar) to the next occurrence on or after
today of the class's scheduled day of week. If the resume date is still zero (untouched),
the resume date is set to the next scheduled occurrence after the cancel date (NXTLES
routine: the second upcoming occurrence of the class day in the calendar) and the resume
time defaults to the scheduled start time. The scheduled day of week, start/end times,
and teacher (number from the schedule; name from the teacher master) are displayed on
both screens. If no schedule period covers the date, the teacher number is obtained from
the schedule logical file (SGMCLJL1) for the class instead.

Source: SST991.RPG lines 326-388, 1174-1209 (GETCDT), 1210-1262 (NXTLES).

### BR-009: Leave Type Must Be Entered, Valid, and Active

**Rule:** A teacher leave type is mandatory and must exist and be active in the leave type
master.

**Detail:** If the leave type field is blank, error 33 "Leave type must be entered." If
the type code is not found in the leave type master, error 34 "Leave type is not
valid." If the record status is not 'A', error 35 "Leave type is not active." The leave
type description is displayed beside the field and is embedded in the SMS. Cmd04 opens
the leave type search program STC841 (initial value '88').

Source: SST991.RPG lines 269-277, 396-417; error table lines 1377-1379.

### BR-010: Cancel Date Rules

**Rule:** The class cancel date must be a valid future-or-today date inside the class's
actual teaching period and must be a teaching day in the calendar.

**Detail:** The cancel date must not be blank (error 05), must be in DDMMYYYY format
(error 06, checked by SGM525), must be within the allowed year range (error from DAT506),
must be on or after the system date (error 07), must fall between the class's actual
start date and actual end date inclusive (error 11), and the date must be found in the
inventory calendar, from which the day of week is derived and displayed (error 13 if not
found).

Source: SST991.RPG lines 419-505; error table lines 1349-1351, 1355, 1357.

### BR-011: Cancel Time Rules

**Rule:** The class cancel time must be a valid time, in the future if the date is today,
inside the school's operating hours, and consistent with the scheduled class day and
time (the last check is a prompt the user can acknowledge).

**Detail:** The time must not be blank, must be between 0000 and 2359, and its minutes
portion must not exceed 59 (error 17 in all three cases). If the cancel date equals the
system date, the time must be after the system time (error 16). The time must fall inside
an operating period of the class's school for that day (CHKOPN routine: school operating
periods SGMOPN, day slots SGMOPD; error 18 if no covering period/slot is found). If the
cancel day or time differs from the class master schedule day/time, error 19 is shown the
first time; once acknowledged (indicator 69), the mismatch is not repeated.

Source: SST991.RPG lines 506-552, 1111-1139 (CHKOPN); error table lines 1359-1363.

### BR-012: Resume Date and Time Rules

**Rule:** The class resume date and time follow the same validation pattern as the cancel
date and time, with the additional rule that the resume date must be strictly after the
cancel date.

**Detail:** Resume date: not blank (error 21), DDMMYYYY format (error 22, SGM525), valid
year range (DAT506), on or after the system date (error 23), not earlier than or equal
to the cancel date (error 31 "Resume Date cannot be earlier/same as Cancel Date, please
check."), and within the class actual start/end dates (error 24). Resume day must be
found in the inventory calendar (error 25). Resume time: not blank (error 26), between
0000 and 2359 with minutes not exceeding 59 (error 27), after the system time if the
date is today (error 28), inside the school operating hours for that day (CHKNXT
routine; error 29), and a day/time mismatch with the schedule prompts error 30 once,
acknowledgeable like BR-011.

Source: SST991.RPG lines 556-698, 1140-1172 (CHKNXT); error table lines 1365-1375.

### BR-013: School SMS Contact Is Mandatory

**Rule:** A school SMS contact number and the name to appear in the SMS are both required
before the send can proceed.

**Detail:** On the first validation pass (and whenever a different class/school is
loaded), the GETPHN routine scans the school contact file for contacts of type 'S' (SMS);
if the school has exactly one such contact, its phone number and name are filled in
automatically. Otherwise the user can open the school SMS contact search (Cmd03, program
SST862), which returns a phone number and contact name. If no contact phone is
available, error 10 "Contact phone number not found.Pls check SMS school contact file."
If a phone exists but the name is blank, error 32 "Store Name is blank, check School
Contac# !". The contact name ("Name Appeared in SMS") and phone are embedded in the
message.

Source: SST991.RPG lines 257-266, 320-324, 700-728, 1078-1099 (GETPHN); error table
lines 1354, 1376.

### BR-014: Recipient Population Is Current Class Enrolments Only

**Rule:** The student list contains only students whose enrolment for this class is
current as of the cancel date.

**Detail:** The subfile is populated from the student-class enrolment file keyed by the
class number. A row is skipped when the enrolment start equals the enrolment end (no
period), or when the enrolment end is non-zero and earlier than the system date
(finished), or when the enrolment start is later than the cancel date (the student joins
after the cancelled lesson -- added by the change code 25085). The enrolment start and
end dates are displayed per row (DDMMYYYY).

Source: SST991.RPG lines 963-974, 976-987.

### BR-015: Mobile Number Resolution -- Student First, Then Household

**Rule:** Each student is sent to the best available valid mobile number: the student's
own number if present and valid, otherwise the first valid number on the student's
household history, labeled by household member type.

**Detail:** If the student's own mobile number is blank, the student is not selectable.
A usable number must begin with '+' and then '+65' (Singapore format); in that case the
leading '+65' is stripped before validation. Numbers with any other prefix make the
student not selectable. The (stripped) number is validated by the mobile check program
CHKMBL; a failure makes the student not selectable (displayed phone shown for reference,
selection column locked). If the student's own number is unusable, or the student's
computed age is below the household age limit (BR-018), the program falls through to
the GETHHY routine: it reads the household phone history (SSTHHYL1) for the student's
household in order, taking the first number that starts with +65 and passes CHKMBL;
the contact type label is set from the household member type (F = Father, M = Mother,
G = Guardian, per the source's SRC table; students default to Student). A student with
no usable number anywhere is not selectable and cannot be included in the send: when
the household lookup resolves no number, the row is de-selected and flagged not
selectable.

Source: SST991.RPG lines 999-1010, 1011-1063, 1277-1321 (GETHHY), 1322-1337 (GETTYP);
SRC table lines 1339-1343. CHKMBL is not staged -- its exact validation rules are
Unable to determine from source code.

### BR-016: Selection Model on the Subfile

**Rule:** Recipients are chosen row by row by keying 'X'; at least one recipient is
required to accept.

**Detail:** On screen 2 the Sel column accepts 'X' (select) or blank. Any other value
raises error 12 "Pls use 'X' to select student." Selections are validated on each key,
then cleared before acceptance so the user can re-select. If the subfile has no rows,
error 04 "There is no record in the browse list. Please check." If no selectable rows
exist or none are selected, error 09 is shown. Cmd01 on screen 2 returns to screen 1
(with the student list rebuilt); Cmd03 re-opens the class detail popup.

Source: SST991.RPG lines 846-905, 869-895; error table lines 1348, 1353, 1356.

### BR-017: SMS Content Assembly and Personalization

**Rule:** The SMS text is built from the four main parts of template 38 with the teacher
name, leave type description, cancel date/day/time, and resume date/day/time filled in,
plus a closing part carrying the contact name and phone; each recipient's copy is
personalized with the student's name.

**Detail:** Template 38 text is split into four parts (positions 1-49, 51-106, 108-148,
149-254 of the template) and a fifth part (up to 204 characters). Filled values: teacher
name into part 2 (characters 6-49); leave type description into part 3 (characters 7-41);
cancel date as DD/MM/YYYY plus day abbreviation plus HH:MM into part 4 (characters 1-48);
resume date as DD/MM/YYYY plus day abbreviation plus HH:MM into part 4 (characters 73-92);
contact name ("Name Appeared in SMS") into part 5 (characters 43-50) and contact phone
into part 5 (characters 52-59). Part 1 (up to 256 characters) and part 2 (up to 203
characters) are returned to the controller. For each accepted student, the student's name
is placed in the teacher-name position of the personal copy, and the two parts are written
to the SMS text work file keyed by student number; the recipient detail work file records
the student number/name, recipient phone, class number, school, teacher name, and the
scheduled start/end times.

Source: SST991.RPG lines 738-793 (assembly), 900-942 (per-recipient writes); subfield
definitions lines 83-127.

### BR-018: Age-Below-Limit Students Route to the Parent/Guardian Number

**Rule:** When a student's computed age is below the configured household age limit, the
message is sent to a household (parent/guardian) number instead of the student's own
number.

**Detail:** On start-up the program reads the "age limit" value from the OPTIONS file
record keyed '8220' (CTLQNV field; code comment "AgeLimit"); when the record is absent
the limit holds zero. The 18/12/2024 header change note says "If age < household limit
will send to Parent or guardian". Inside the student loop, if the student's date of
birth is non-zero, the age is calculated by program SST509 (birth date, system date);
otherwise the age holds zero. The comparison "age < age limit" is active in the staged
source: when true, the program forces the household path (skipping the student's
own-number processing) and the recipient number is then taken from the household phone
history (GETHHY, BR-015), labeled by household member type (F/M/G). Because the age
test sits outside the birth-date check, a student with no birth date (age zero) also
enters the household path whenever the configured limit is greater than zero; when the
limit is zero (option absent) no student is age-routed.

Source: SST991.RPG lines 159-161 (limit load), 997-1010 (age branch), 1045-1058
(household entry); 18-12 (header note).

### BR-019: All SMS Are Logged; User Is Accountable

**Rule:** The system records that every SMS sent from this module is logged, and the user
is responsible for the message content.

**Detail:** Screen 1 displays the notice "Please be reminded that all SMS sent will be
logged. You are responsible for the message contents sent." The program tags the message
with source '1 ' (comment "By Class#"), type 'SCH' (comment "Frm School"), and source
type 'C' (comment "C=Student"), and returns the school number and both text parts to the
controller for the logging/send chain (the logging itself is performed downstream, by
SST895, whose source is not staged).

Source: SST991FM.DSPF lines 41-46; SST991.RPG lines 147-149, 813-816, 943.

### BR-020: Work Files Are Cleared of Leftover Records at Start

**Rule:** Any records left in the run's work files from a previous session are deleted
before the student list is built.

**Detail:** On start-up the program sequentially scans both the WRKLBLL1 and WRKFIL work
files and deletes every record found, so a crashed or abandoned previous run cannot leak
recipients into the current batch.

Source: SST991.RPG lines 179-192.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start: SST991CL controller] --> B[Retrieve IBM i user profile]
    B --> C[SGM580 school user authority check, group SCH, minimum level 1, program SST991]
    C --> D{Check passed}
    D -- no --> E[End silently, no message]
    D -- yes --> F[Create and override work file members WRKLBL, WRKLBLL1, WRKFIL]
    F --> G[Load SMS balance, age limit, control info, system date]
    G --> H[Delete any leftover work file records]
    H --> I[Load SMS template 38 text for display]
    I --> J[Screen 1: class, leave type, cancel date/time, resume date/time, contact]
    J --> K{Command key}
    K -- Cmd01 Return --> Z[Cancel: return NK, cleanup work files, end]
    K -- Cmd02 Search Class --> L[SGM602 class number search]
    K -- Cmd03 School Contact --> M[SST862 school SMS contact search]
    K -- Cmd04 Leave Type --> N[STC841 teacher leave type search]
    K -- Cmd05 View Class Detail --> O[SGM601 class detail popup]
    L --> J
    M --> J
    N --> J
    O --> J
    K -- Cmd07 Accept --> P{Class exists and active, school authority OK}
    P -- fail --> J
    P -- pass --> Q{Leave type, cancel, resume, contact validations pass}
    Q -- fail --> J
    Q -- pass --> R[Build SMS text from template 38 with class details]
    R --> S[Load current student subfile and resolve mobile numbers]
    S --> T{SMS balance sufficient and at least one recipient}
    T -- no --> J
    T -- yes --> U[Screen 2: mark recipients with X, Cmd07 Accept]
    U --> V[Write selected students and personalized text to WRKLBL and WRKFIL]
    V --> W[Return OK and message parts to controller]
    W --> X[SST895 processes the SMS batch]
    X --> Y[Remove file overrides, delete work file members, end]
```

---

## 6. Validation Rules

| Field / Check | Rule | Error (message table no.) |
|---|---|---|
| Class number | Not blank / not zero | 02 |
| Class master | Record must exist | 03 |
| Class status | Must be active ('A') | 20 |
| School authority | SGM527 must return 'Y' for user + class school | 01 |
| SMS template | Template 38 must exist and be active | 01 (missing) / 14 (inactive) |
| Leave type | Entered | 33 |
| Leave type | Must exist in leave type master | 34 |
| Leave type | Must be active | 35 |
| Cancel date | Not blank | 05 |
| Cancel date | DDMMYYYY format (SGM525) | 06 |
| Cancel date | Allowed year range (DAT506) | (DAT506 message) |
| Cancel date | On/after system date | 07 |
| Cancel date | Between class actual start and end dates | 11 |
| Cancel date | Found in inventory calendar (day of week) | 13 |
| Cancel time | Not blank, 0000-2359, minutes <= 59 | 17 |
| Cancel time | After system time when date is today | 16 |
| Cancel time | Within school operating hours for that day | 18 |
| Cancel day/time | Matches class schedule day/time (one-time prompt) | 19 |
| Resume date | Not blank | 21 |
| Resume date | DDMMYYYY format (SGM525) | 22 |
| Resume date | Allowed year range (DAT506) | (DAT506 message) |
| Resume date | On/after system date | 23 |
| Resume date | Strictly after cancel date | 31 |
| Resume date | Between class actual start and end dates | 24 |
| Resume date | Found in inventory calendar | 25 |
| Resume time | Not blank, 0000-2359, minutes <= 59 | 26 / 27 |
| Resume time | After system time when date is today | 28 |
| Resume time | Within school operating hours for that day | 29 |
| Resume day/time | Matches class schedule day/time (one-time prompt) | 30 |
| Contact phone | Must exist (school contact or search) | 10 |
| Contact name | Must exist | 32 |
| Recipients | At least one student in list | 04 / 09 |
| Recipients | Selection must be 'X' or blank | 12 |
| Recipients | Count must not exceed SMS balance | 08 |

---

## 7. Data Entities

Business names; physical file names in parentheses. Full definitions in SST991-ERD.md.

| Business Entity | Physical File | Role in this module |
|---|---|---|
| Class Master | SGMCLS | Class existence, status, school, course unit, actual dates |
| Class Schedule | SGMCLJ / SGMCLJL1 | Scheduled day, start/end times, teacher; defaults |
| Teacher Leave Type | STCLVT | Leave type code, description, status |
| Teacher Master | STCMSX | Teacher name for display and SMS |
| Course Unit | SGMCCU | Course unit name/description display |
| School | TBLSTR | School name display |
| School Operating Hours | SGMOPN / SGMOPD | Time-window validation for cancel/resume times |
| Student Master | SSTMSX | Student name |
| Student Extended Master | SSTMST | Birth date, own mobile number, household number |
| Student Class Enrolment | SSTMTML2 | Builds the recipient subfile |
| Household Phone History | SSTHHYL1 | Fallback recipient numbers (Father/Mother/Guardian) |
| SMS Template | MKTSMT | Template 38 text and status |
| School Contact | MKTSTE | School SMS contact number and name |
| Inventory Calendar | INVCAL | Day-of-week lookup for entered dates |
| Menu Control | MENUCTL | Control centre / screen identifiers displayed |
| School Option | OPTIONE (key 0183) | SMS balance quantity |
| System Option | OPTIONS (key 8220) | Household age limit (BR-018 age routing) |
| SMS Recipient Detail (work file) | WRKLBL / WRKLBLL1 | Per-recipient run data, written on accept |
| SMS Text Work File | WRKFIL | Per-recipient personalized text, written on accept |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Called From | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST991CL | School user authority check (group 'SCH', level 1, program 'SST991'); returns school user ID and access level | Available (staged) |
| MBRGET | SST991CL | Next available work-file roll member name | Available (CTLSRC, staged) |
| ADDMBR | SST991CL | Add member to WRKLBL and WRKFIL | Available (CTLSRC, staged) |
| ADDLFMBR | SST991CL | Add member to WRKLBLL1 logical file | Available (CTLSRC, staged) |
| SST895 | SST991CL | Processes/dispatches the SMS batch (only on 'OK') | Not found (not staged) |
| ZAPMBR | SST991CL | Delete work-file members on exit | Available (CTLSRC, staged) |
| DATE10 | SST991 | System date with century | Available (CTLSRC, staged) |
| DAT507 | SST991 | Date format conversion (DMY/YMD) | Available (CTLSRC, staged) |
| SGM602 | SST991 | Class number search popup (Cmd02) | Available (staged) |
| SST862 | SST991 | School SMS contact search (Cmd03) | Not found (not staged) |
| STC841 | SST991 | Teacher leave type search (Cmd04) | Not found (not staged) |
| SGM527 | SST991 | School access authority check for the class school | Available (staged) |
| GETALP | SST991 | Numeric class number to alpha conversion (error message) | Available (MMSRC, staged) |
| TBLF04 | SST991 | Day-of-week code to description (table 'SZDAYC') | Available (MMSRC, staged) |
| SGM601 | SST991 | Class detail popup (Cmd05 / screen 2 Cmd03) | Available (staged) |
| SGM525 | SST991 | DDMMYYYY date format validation | Available (staged) |
| DAT506 | SST991 | Date year-range validation | Available (CTLSRC, staged) |
| DAT512 | SST991 | Date to century + YYMMDD (calendar key) | Available (CTLSRC, staged) |
| SST509 | SST991 | Student age calculation from birth date | Available (staged) |
| CHKMBL | SST991 | Mobile number format validation | Not found (not staged) |

### Database Files Used

| File | Access | Purpose |
|---|---|---|
| SST991FM | Workstation | SCRN1 input, SCRN2/SCRN3 subfile, SCRN4 overlay |
| MENUCTL | Input (chained) | Control centre and screen identifiers |
| OPTIONE | Input (chained, key 0183) | SMS balance |
| OPTIONS | Input (chained, key 8220) | Household age limit |
| TBLSTR | Input (chained) | School name |
| INVCAL | Input (chained) | Calendar / day of week |
| SGMOPN | Input (set/read) | School operating periods |
| SGMOPD | Input (set/read) | Operating day time slots |
| STCLVT | Input (chained) | Leave type master |
| SGMCLS | Input (chained) | Class master |
| SGMCLJ | Input (set/read) | Class schedule periods |
| SGMCLJL1 | Input (chained) | Schedule logical (teacher fallback) |
| SGMCCU | Input (chained) | Course unit name/description |
| SSTMSX | Input (chained) | Student name |
| SSTMST | Input (chained) | Birth date, mobile, household number |
| SSTMTML2 | Input (set/read) | Student-class enrolment (subfile source) |
| SSTHHYL1 | Input (set/read) | Household phone history |
| MKTSMT | Input (chained) | SMS template 38 |
| MKTSTE | Input (set/read) | School contacts (type 'S' = SMS) |
| WRKLBLL1 | Output (write) | Recipient detail work file (logical) |
| WRKFIL | Output (write) | Recipient text work file |

---

## 9. Security and Authorization

- **Entry authorization (controller):** SST991CL calls SGM580 with user group 'SCH',
  minimum access level 1, and program name 'SST991'. SGM580 resolves the school user from
  the user's IBM i profile, checks the user access level (SCHUAL) and the program access
  level (SCHPAL; falls back to the minimum level when no program record exists), and
  returns the school user ID and access level. Any failure ends the program silently
  (no message, no screen).
- **Per-school authorization (program):** Before accepting a class, the program verifies
  via SGM527 that the school user holds access authority for the class's school (a
  user+school record in the school user access list). Because the default-school parameter
  arrives as zero (see BR-007), this check effectively applies to every class entered.
- **Data-level control:** The recipient subfile is built only from enrolments of the
  validated class; work-file content is confined to per-run members that are deleted on
  exit (BR-002).
- **Accountability:** All SMS are logged (screen notice, BR-019); the message-source/type
  tags ('1 ' / 'SCH' / 'C') identify this module as the origin in downstream logging.

---

## 10. Error Messages

Message table as defined in the program source (SRC/ERR table):

| No. | Message text (as in source) | Raised by |
|---|---|---|
| 01 | You are not authorised to send sms for this class. | SGM527 failure (screen 1); also shown when template 38 is not found |
| 02 | Please enter a valid class number. | Class number blank/zero |
| 03 | Class #       does not exist ! | Class master not found |
| 04 | There is no record in the browse list. Please check. | Subfile has no rows on screen 2 |
| 05 | Cancel Date must not be blank ! | Cancel date missing |
| 06 | Cancel Date must be in DDMMYYYY format. | SGM525 format check |
| 07 | Class Cancel Date must be >= System Date. | Cancel date in the past |
| 08 | SMS bal qty is not sufficient for this class to send message. | Recipient count > SMS balance |
| 09 | There is no record selected for SMS to be sent. | No selectable or no selected recipients |
| 10 | Contact phone number not found.Pls check SMS school contact file. | No school SMS contact |
| 11 | Class Cancel Date must be between actual start and actual end Date. | Cancel date outside class actual period |
| 12 | Pls use 'X' to select student. | Invalid selection value |
| 13 | Class cancel date not found in inventory calendar. | Cancel date missing from INVCAL |
| 14 | Template Message is not active, not allow to send. | Template 38 status not 'A' |
| 15 | Replacement time must not be blank. | Defined in table; not referenced by active code |
| 16 | Time must be > system time, if is replacement date is today. | Cancel time not after system time (same day) |
| 17 | Invalid replacement time entered. | Cancel time blank / out of 0000-2359 / minutes > 59 |
| 18 | Replacement lesson time not within operation hour. | Cancel time outside operating hours (CHKOPN) |
| 19 | Cancel day/time <> Class master schedule day/Time. | Schedule mismatch prompt (acknowledgeable) |
| 20 | Class is not active, not allow to send message. | Class status not 'A' |
| 21 | Class Resume Date must not be blank ! | Resume date missing |
| 22 | Class Resume Date must be in DDMMYYYY format. | SGM525 format check (resume) |
| 23 | Class Resume Date must be >= System Date. | Resume date in the past |
| 24 | Class Resume Date must be between actual start and actual end Date. | Resume date outside class actual period |
| 25 | Class Resume date not found in inventory calendar. | Resume date missing from INVCAL |
| 26 | Class Resume Time must not be blank ! | Resume time missing |
| 27 | Invalid Class Resume time entered. | Resume time out of 0000-2359 / minutes > 59 |
| 28 | Time must be > system time, if is Class Resume date is today. | Resume time not after system time (same day) |
| 29 | Class Resume lesson time not within operation hour. | Resume time outside operating hours (CHKNXT) |
| 30 | Class Resume day/time <> Class master schedule day/Time. | Resume schedule mismatch prompt (acknowledgeable) |
| 31 | Resume Date cannot be earlier/same as Cancel Date, please check. | Resume date not strictly after cancel date |
| 32 | Store Name is blank, check School Contac# ! | Contact phone found but name blank |
| 33 | Leave type must be entered. | Leave type blank |
| 34 | Leave type is not valid. | Leave type not found |
| 35 | Leave type is not active. | Leave type status not 'A' |

---

## 11. Known Gaps and Business Risks

| # | Gap / Risk | Detail | Affected |
|---|---|---|---|
| 1 | SST895 not staged | The program that actually processes/dispatches (and logs) the SMS batch is not in staging. Send mechanics, logging, and failure handling are Unable to determine from source code. | BR-003, BR-019, US-011 |
| 2 | SST862 / STC841 / CHKMBL / DAT513 not staged | The school contact search, leave type search, mobile number validator, and next-day calendar helper are not in staging; their internal rules are Unable to determine from source code. | BR-009, BR-011, BR-013, BR-015, BR-008 |
| 3 | System-time comparison is effectively against zero | The "time must be after system time when the date is today" checks (errors 16 and 28) compare against a field that is only computed later in the accept processing (after the validation point). As the staged source stands, the comparison uses the field's initial zero value, so past times today are not reliably rejected at entry. | BR-011, BR-012 |
| 4 | Age-limit threshold is live option data | The 18/12/2024 age-based parent/guardian routing (BR-018) is active in code, but the effective threshold is the live value of option 8220, which is not fixed in source; with a zero or absent option the rule never fires, and a student with no birth date is age-routed whenever the limit is positive. | BR-018 |
| 5 | Default-school parameter is always zero | The controller's school variable is never set by SGM580, so the cross-school branch (BR-007) always executes; the SGM602 class search also receives a zero school. Not necessarily a defect, but the documented intent ("if different school") never behaves as written. | BR-007 |
| 6 | Work file physical definitions not staged | WRKLBL/WRKFIL field layouts are inferred from program usage; the physical file sources are not in staging. | BR-002, BR-017 |
| 7 | Hard-coded template 38 | Template content changes require EDU/MD maintenance of template 38 itself; there is no in-module template selection and no per-school template override. | BR-004 |

---

## 12. Considerations for Modernisation

1. **Centralize SMS dispatch:** replace the CLP work-file hand-off (MBRGET/ADDMBR/OVRDBF/
   SST895/ZAPMBR) with a transactional message-outbox table and a managed queue, so
   sending, logging, and failure retry are visible and auditable in one place.
2. **Fix the same-day time check:** compute the current time once at entry (or compare
   against the true system time) so past times on the day are actually rejected.
3. **Make the age-limit rule testable:** the 18/12/2024 age-based routing to
   parent/guardian is active (BR-018); the threshold is live option 8220 data, and a
   student with no birth date is age-routed whenever the limit is positive -- cover
   both cases in rebuild tests.
4. **Make the template selectable/configurable:** externalize template 38 (per school or
   per leave type) and version it, instead of hard-coding the number in RPG.
5. **Normalize phone handling:** centralize the +65 stripping and mobile validation
   (CHKMBL) into one service with explicit, tested rules; capture the recipient contact
   type (Student/Father/Mother/Guardian) as a proper attribute in the log.
6. **Replace indicator-driven flow with explicit state:** the two screens, many
   indicators, and repeated full re-validation loops are a prime candidate for a standard
   form/step model with per-field validation.
7. **Restore the default-school semantics:** populate the default school from the user
   profile (as SGM580 appears designed to) so the cross-school authority branch behaves
   as documented.
