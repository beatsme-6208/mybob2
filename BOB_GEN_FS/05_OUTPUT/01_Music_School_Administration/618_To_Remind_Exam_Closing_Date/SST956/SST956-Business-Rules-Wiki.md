# To Remind Exam Closing Date
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S618 | Primary Program: SST956 | Controller: SST956CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **To Remind Exam
Closing Date** module (menu S618). The module lets a school user compose and dispatch
an SMS to the students (or their parents/guardians) of a class, reminding them of the
exam closing date for that class.

The content is derived strictly from the staged source:

- `SST956CL.CLP` (controller, 52 lines)
- `SST956.RPG` (main program, 852 lines)
- `SST956FM.DSPF` (display file, 4 record formats: SCRN1, SCRN2, SCRN3, SCRN4)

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
12. Modification History (Commented-Out Code)
13. Considerations for Modernisation

## 1. System Overview

**To Remind Exam Closing Date** is an SMS dispatch module of the Music School
Administration System. When the closing date for an exam is approaching, the school
administration user:

1. Enters (or searches) the class number.
2. Enters the exam closing date for that class; the day of week is looked up and
   shown.
3. Enters (or searches) the exam grade; the grade description is shown.
4. Confirms the school contact (name and phone number) that appears as the sender in
   the outgoing message.
5. Reviews the full assembled message and the system-generated list of students in
   the class with a valid mobile phone number, and selects which students are to be
   reminded.
6. Accepts the batch. The per-student message texts are written to work files and the
   controller hands over to the SMS sender program to send the messages.

A screen notice reminds the user: "Please be reminded that all- SMS sent will be
logged. You are responsible for the message contents sent."

The message wording comes from a **fixed SMS template (template number 27)** stored
in the SMS template file. The user cannot change the template number; the system
inserts each student's name, the exam grade description, the closing date (with day
of week), and the school contact name and number into the template to build the final
message, which is shown in full on screen before the user accepts.

## 2. How to Access This Module

- Menu S618 "To Remind Exam Closing Date" calls controller program **SST956CL**.
- The controller first runs the standard school-user authorisation check (program
  SGM580, group 'SCH', minimum access level 1, program name 'SST956'). If the user is
  not authorised, the controller ends without running the module.
- The controller then sets up temporary work-file members (one per session) and runs
  program **SST956**, which presents the entry screen, performs all validation, builds
  the student list, and on final acceptance returns status 'OK' with the work files
  filled.
- Only when SST956 returns 'OK' does the controller call program **SST895** (SMS
  sender -- source not staged; its internal behaviour is "Unable to determine from
  source code."), then removes the temporary work-file members and ends.

## 3. User Stories

Full stories with acceptance criteria are in `SST956-User-Stories.md`.

- US-001 | Be authorised as a school user before the module runs
- US-002 | Get a clean temporary workspace for every session
- US-003 | See the fixed SMS template and its wording before entering anything
- US-004 | Pick a class by number or by searching
- US-005 | Choose the exam grade for the reminder
- US-006 | Be validated on the exam closing date
- US-007 | Choose the school contact that appears in the SMS
- US-008 | See the full message that will be sent
- US-009 | See the list of class students with their mobile numbers
- US-010 | Select the students to be reminded
- US-011 | Have the SMS balance checked before sending
- US-012 | Accept the batch and hand it to the SMS sender
- US-013 | Cancel out without sending anything

## 4. Business Rules

### BR-001: School User Authentication Required
Before any module processing, the controller retrieves the signed-in user profile and
checks it against the school user authority table using the 'SCH' group at minimum
access level 1 for program name 'SST956' (SGM580, nine parameters including the
program name). If the check does not return 'OK', the controller exits immediately and
the module never runs.
Source: SST956CL.CLP lines 24-31 (RTVUSRPRF; CALL SGM580 'SCH', MINLVL 1, PRGNM
'SST956'; IF &CANCOD *NE 'OK' GOTO ENDALL).

### BR-002: A Temporary Per-Session Workspace Is Created and Removed
The controller creates a new work-file member for each session (via MBRGET), adds
members to the batch list file (ADDMBR), adds a logical member over the batch list
(ADDLFMBR), and adds a member to the message text file (ADDMBR). All three files are
then overridden to the session member (OVRDBF, SHARE(*YES)). After processing, all
overrides are removed (DLTOVR *ALL) and the three members are zapped (ZAPMBR x3), so
every session starts clean and leaves no residue.
Source: SST956CL.CLP lines 34-40 (setup) and 47-50 (cleanup).

### BR-003: Leftover Records From A Previous Session Are Cleared
On start-up the program deletes all remaining records in the session work-file member
(the logical batch list and the message text file) before the first screen is
displayed, so a previously interrupted session cannot contaminate the new batch.
Source: SST956.RPG lines 140-153 (SETLL/READ/DELETR loops on WRKLBLL1 and WRKFIL).

### BR-004: SMS Template Number 27 Is Hardcoded
The module always uses SMS template number 27 (program header note: "Hard code
message template number 27"). The template number is not user-editable. The template
must exist in the SMS template file and must have status 'A' (active); otherwise the
module stops with an error and nothing can be sent.
Source: SST956.RPG lines 159-178 (Z-ADD 27 WMTNUM; CHAIN MKTSMT; SMTSTS IFNE 'A' at
lines 202-208); header lines 15 and 159-160.

### BR-005: The Class Must Exist
The class number must be non-zero and must resolve to a class master record. If it
cannot be found, the user is shown the error with the class number converted to its
alphabetic form (GETALP). The staged program does not apply a class status check;
existence only is verified.
Source: SST956.RPG lines 210-239 (Cmd 02 search via SGM602; WCLNUM IFEQ *ZERO error
02; CHAIN SGMCLS; GETALP sub; error 03).

### BR-006: Cross-School Authorisation Is Re-checked
When a class is found, if the school resolved by the entry authorisation differs from
the user's default school, an explicit school access authority check (program SGM527)
is run for the user against that school. Only a 'Y' (authorised) result continues;
otherwise the error "You are not authorised to send sms for this class." is shown and
the class cannot be used. (See Known Gaps: the school comparison field is not
assigned in the staged listing.)
Source: SST956.RPG lines 242-256 (STRNUM IFNE INSTR#; CALL SGM527; OUTCD1 IFNE 'Y'
-> error 01).

### BR-007: The School SMS Contact Must Exist And Be Confirmed
The message is attributed to a school contact (name shown in the SMS as the sender
name, together with the contact phone number). On the first validation pass, if the
school has exactly one contact of type 'S' in the school contact file, it is
auto-filled (subroutine GETPHN). Otherwise the user must select one (Cmd 03, via
program SST862). Both the contact phone number and the contact/store name are
mandatory -- if either is blank the module stops with the corresponding error.
Source: SST956.RPG lines 389-415 (WFIRST='Y' path; EXSR GETPHN; SST862 call; errors
10 and 20); subroutine GETPHN lines 721-739.

### BR-008: The Exam Grade Is Required And Must Be Valid
The exam grade code must be entered and must not be blank (error 12). The code must
resolve to a record in the exam grade master (error 13 if not found). Cmd 04 opens
the exam grade enquiry/search (program SXM508) to pick the grade; the grade
description is looked up in the exam grade master and displayed.
Source: SST956.RPG lines 276-287 (Cmd 04, CALL SXM508, CHAIN SGMGRDL1) and 375-387
(WXMGNM IFEQ *BLANK error 12; CHAIN SGMGRDL1 error 13).

### BR-009: The Closing Date Is Required And Date-Rule Validated
The exam closing date must not be blank (zero), must be a valid DDMMYYYY calendar
date (SGM525), must be within the allowed year range (DAT506), and must be on or
after the system date. The date is converted from DDMMYYYY to YYYYMMDD internally.
Source: SST956.RPG lines 295-334 (WCLSDT IFEQ *ZERO error 05; DAT507 conversion;
SGM525 error 06; DAT506 error 07; ZCLSDT IFLT WSYSD error 07).

### BR-010: The Closing Date Must Be An Inventory Calendar Day
The closing date must resolve to a day of week in the inventory calendar (DAT512
century/YYMMDD conversion plus chain); otherwise the module reports "Closing date not
found in inventory calendar." The resolved day code is translated to a day-of-week
description via the day table (TBLF04, table SZDAYC) and is both displayed on screen
and inserted into the message.
Source: SST956.RPG lines 336-373 (DAT512; CHAIN INVCAL; TBLF04; error 16; WDAYT/WDAYC
built).

### BR-011: The Final SMS Text Is Built From Template 27 Plus Transaction Data
On the first successful validation pass the outgoing message is assembled from the
template's text parts plus: the exam grade description (inserted into the template),
the closing date formatted DD/MM/YY with the day-of-week abbreviation, the school
contact name, and the school contact phone number. A per-student version substitutes
the student's name into the template. The complete assembled message is displayed on
screen (message preview) before the user can accept.
Source: SST956.RPG lines 417-453 (MSG04 = grade description; MSG50 = date + day;
MSG11 = contact name; MSG12 = contact phone; WMHTX1/WMHTX2/WMHTXT concatenation;
SETON 81 message display on); header note 181224 (message text change by EDU/MD).

### BR-012: The Student List Is Built From Active Enrolments Only
The class student list is built from the student class enrolment file for the
selected class. Students whose enrolment period has already finished (end date before
the system date, or enrolment start date equal to enrolment end date) are skipped.
Enrolment start and end dates are converted to DDMMYYYY for display.
Source: SST956.RPG lines 593-625 (subroutine LDSFLE; SETLL/READ SSTMTML2;
SSMCSD/SSMCED filter; DAT507 display-date conversion).

### BR-013: A Student Is Selectable Only If A Valid Mobile Number Is Found
For each student the program looks for a deliverable mobile number:
- If the student is below the household age limit (BR-014), the student's own number
  is not used at all; the household walk below is run directly.
- If the student's own phone number (student detail file) exists, it must carry the
  '+65' country prefix (the prefix is stripped before use) and pass the mobile number
  validity check (CHKMBL). A student number that does not qualify makes the row
  non-selectable; the phone column is then shown blank.
- If the student's number is blank or unusable, the program walks the student's
  household phone records (household phone lookup file) in sequence and uses the
  first household number that carries '+65' and passes the validity check; the row
  becomes selectable and the contact source is labelled by relationship (Father /
  Mother / Guardian).
- If no valid number is found, the row is shown but not selectable (see Known
  Gaps for an observation on the walk loop in this case).
Source: SST956.RPG lines 636-649 (age rule, active) and 650-686 (student number
handling, +65 check, CHKMBL), lines 692-703 (household walk loop and no-number
handling, active), subroutine GETHHY lines 768-809 (household walk) and GETTYP
lines 813-825 (relationship label, including the active ENDIF at line 824);
header 011222 "Chg read from *STHHY for household HP#".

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
count is zeroed) and 457-461 (WCNT IFGT WBALN -> error 08).

### BR-016: At Least One Student Must Be Present And Selected
If no student qualifies for the class, the module reports "There is no record
selected for SMS to be sent." Before final acceptance at least one student row must
be marked for selection. The selection column accepts only 'X' or blank; any other
entry produces the error "Pls use 'X' to select student." and is cleared.
Source: SST956.RPG lines 463-467 (WCNT IFEQ 0 -> error 09), 510-536 (selection
validation loop, error 15, ZCNT IFEQ 0 -> error 09).

### BR-017: On Final Acceptance, Per-Student Records Are Written To The Work Files
When the batch is accepted on the review screen, for every student marked 'X' the
program writes two work-file records: a student detail record (student number, name,
phone number used, class number, school number) to the batch list file, and a
per-student message text record (student number key, message prefix with the
student's name inserted, and the message suffix with the contact name and number) to
the message text file. The program then returns status 'OK' to the controller.
Source: SST956.RPG lines 541-586 (accept processing; WRITER WRKLBL / WRITER WRKFIL;
MOVEL 'OK' CANCOD).

### BR-018: The Controller Hands An Accepted Batch To The SMS Sender
Only when SST956 returns 'OK' does the controller call program SST895 with the
message header fields (message source '1 ' = by class, type 'SCH' = from school,
reference 'C' = student) and the assembled text, while the two work files containing
the batch remain overridden for it. The sending/logging behaviour inside SST895 is
"Unable to determine from source code." (SST895 is not staged), but the screen notice
confirms that all sent SMS are logged. The controller then removes all overrides and
zaps the work-file members.
Source: SST956CL.CLP lines 41-50 (IF CANCOD 'OK' CALL SST895; END cleanup);
SST956.RPG lines 105-109 (WMHSRC '1 ', WMHTYP 'SCH', WMDSRC 'C'); SST956FM.DSPF
lines 40-45 (logging notice).

### BR-019: Returning From Entry Cancels Without Sending
Cmd 01 (Return) on the entry screen ends the session with status 'NK'; no SMS is
prepared or sent. Cmd 01 from the review screen returns to the entry screen without
sending. Cmd 03 on the review screen re-opens the class detail view (SGM601).
Source: SST956.RPG lines 189-194 (KA -> MOVEL 'NK' CANCOD, GOTO END), 489 (list
screen KA -> GOTO SCR01), 493-497 (KC -> SGM601).

## 5. Process Flow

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

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Class number must not be zero/blank after entry or search | 02 "Please enter a valid class number." |
| V02 | Class must exist (else error with alphabetic class #) | 03 |
| V03 | User must be authorised for the school of the class | 01 |
| V04 | Closing date not blank; DDMMYYYY format; valid year range; >= system date | 05 / 06 / 07 |
| V05 | Closing date must exist in inventory calendar | 16 |
| V06 | Exam grade not blank; valid exam grade code | 12 / 13 |
| V07 | School contact phone and name must be present | 10 / 20 |
| V08 | Template 27 must exist and be active | 01* / 18 (*template-missing branch reuses message 01's text) |
| V09 | Batch size must not exceed SMS balance | 08 |
| V10 | At least one student in list; at least one X-selected; Sel only X or blank | 09 / 09 / 15 |

## 7. Data Entities

Business names; physical file names in parentheses:

- Class Master (SGMCLS) -- class number, school, course unit, closing date of the
  class
- Course Unit Master (SGMCCU) -- course unit code, name, description
- Exam Grade Master (SGMGRDL1) -- exam grade code, exam grade description
- Student Master (SSTMSX) -- student number, student name
- Student Detail (SSTMST) -- student number, birth date, phone number, household
  number
- Student Enrolment (SSTMTML2) -- per-student enrolment in a class with start/end
  dates
- Household Phone (SSTHHYL1) -- household number, household phone number,
  relationship (F/M/G)
- SMS Template Master (MKTSMT) -- template number (27 fixed), message text, active
  status
- School SMS Contact (MKTSTE) -- contact type 'S', phone number, contact/store name
- Inventory Calendar (INVCAL) -- calendar days with day-of-week code
- Menu Control (MENUCTL) -- control values including the SMS balance source
- System Options (OPTIONE, OPTIONS) -- option 0183 (balance switch), option 8220
  (household age limit, active)
- Day Table (via TBLF04, table SZDAYC) -- day-of-week codes to descriptions
- SMS Batch List (WRKLBL, logical WRKLBLL1) -- per-student batch detail written on
  acceptance
- SMS Batch Text (WRKFIL) -- per-student final message text written on acceptance

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST956CL | School user authority check ('SCH', level 1, PRGNM 'SST956') | Available (CTLSRC) |
| MBRGET | SST956CL | Obtain a free work-file member name | Not found (staged stub only) |
| ADDMBR | SST956CL | Add work-file members (WRKLBL, WRKFIL) | Not found (staged stub only) |
| ADDLFMBR | SST956CL | Add logical file member (WRKLBLL1) | Not found (staged stub only) |
| SST956 | SST956CL | Main program (this module) | Available (staged) |
| SST895 | SST956CL | SMS sender, called only when status is 'OK' | Not found |
| ZAPMBR | SST956CL | Remove work-file members after run | Not found (staged stub only) |
| DATE10 | SST956 | Get system date (DDMMYYYY) | Available (CTLSRC) |
| DAT507 | SST956 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| SGM525 | SST956 | Validate DDMMYYYY calendar date format | Available |
| DAT506 | SST956 | Validate date within allowed year range | Available |
| DAT512 | SST956 | Convert date to century/YYMMDD for calendar lookups | Not found (staged stub only) |
| SXM508 | SST956 | Exam grade enquiry/search (Cmd 04) | Available (SCSRC) |
| SGM602 | SST956 | Class number search (Cmd 02) | Available (SCSRC) |
| SGM601 | SST956 | Class detail view (Cmd 05 / review screen Cmd 03) | Available |
| SGM527 | SST956 | User school access authority check | Available |
| SST862 | SST956 | School SMS contact selection (Cmd 03 and contact prompt) | Not found |
| CHKMBL | SST956 | Mobile number validity check | Not found |
| SST509 | SST956 | Age calculation from birth date + system date -- called when the student's birth date is present (181224) | Available |
| GETALP | SST956 | Convert numeric class # to alphabetic form | Available (CTLSRC) |
| TBLF04 | SST956 | Table lookup (day-of-week descriptions, table SZDAYC) | Available (MMSRC) |

### Database Files Used

| File | Use in this module |
|---|---|
| MENUCTL | Read (menu control values, SMS balance source) |
| OPTIONE | Read (option 0183, balance switch) |
| OPTIONS | Read (chain option 8220; household age limit source, active) |
| INVCAL | Read (day-of-week lookup for the closing date) |
| SGMCLS | Read (class master) |
| SGMGRDL1 | Read (exam grade description) |
| SGMCCU | Read (course unit name/description on the review screen) |
| SSTMSX | Read (student name) |
| SSTMST | Read (student phone, household number, birth date for the age-limit rule) |
| SSTMTML2 | Read (student enrolments per class) |
| SSTHHYL1 | Read (household phone numbers) |
| *STHHD | Read -- commented out (replaced by SSTHHYL1, 24/11/2022) |
| MKTSMT | Read (SMS template 27) |
| MKTSTE | Read (school SMS contacts) |
| WRKLBL (logical WRKLBLL1) | Update (per-student batch detail, on acceptance) |
| WRKFIL | Update (per-student message text, on acceptance) |
| SST956FM | Display (SCRN1 entry, SCRN2 list, SCRN3 subfile, SCRN4 exit) |

## 9. Security and Authorization

- Entry authorisation: controller SST956CL calls SGM580 with group 'SCH', the
  signed-in user profile, minimum access level 1 (variable initialised to 1), and
  program name 'SST956' (the controller's own program name -- no mismatch). The
  returned parameters include the user's internal number, user level, school number,
  and special level. The user's internal number and school number are passed into
  SST956. A non-'OK' cancel code ends the program at once (jump to ENDALL).
- School-level re-check: when the school resolved for the run differs from the user's
  default school, program SGM527 is called with the user and the school number; only
  'Y' (authorised) continues; otherwise error 01 is shown. The field holding the
  authorised school number is not assigned anywhere in the staged listing, so the
  value actually compared is "Unable to determine from source code." (see Known
  Gaps).
- There is no additional menu-level or object-level control visible in the staged
  source; access is otherwise enforced by the calling menu and IBM i object
  authority.

## 10. Error Messages

Messages as defined in the program (number, text, typical trigger):

| # | Text |
|---|---|
| 01 | You are not authorised to send sms for this class. |
| 02 | Please enter a valid class number. |
| 03 | Class # ____ does not exist. |
| 04 | There is no record in the browse list. Please check. |
| 05 | Closing Date must not be blank. |
| 06 | Closing Date must be in DDMMYYYY format. |
| 07 | Closing Date must be >= System Date. |
| 08 | SMS bal qty is not sufficient for this class to send message. |
| 09 | There is no record selected for SMS to be sent. |
| 10 | Contact phone number not found. Pls check SMS school contact file. |
| 11 | Closing Date must be between actual start and actual end Date. |
| 12 | Exam Grade must be not be blank. |
| 13 | Please enter valid exam grade code. |
| 14 | Invalid closing time entered. (text defined; not triggered by the staged code -- this module has no time field) |
| 15 | Pls use 'X' to select student. |
| 16 | Closing date not found in inventory calendar. |
| 17 | closingment lesson time not within operation hour. (text defined; not triggered by the staged code) |
| 18 | Template Message is not active, not allow to send. |
| 19 | Closing Date must be >= Class Actual Start Date. (text defined; the corresponding check is not present in the staged code) |
| 20 | Store Name is blank, check School Contac# ! |

Phone source labels: 01 Student, 02 Father, 03 Mother, 04 Guardian.

## 11. Known Gaps and Business Risks

- **SST895 (SMS sender) is not staged.** The sending mechanism, logging format and
  failure handling are "Unable to determine from source code."
- **SST862 (school contact selection) and CHKMBL (mobile validity) are not staged.**
  Their internal logic is "Unable to determine from source code."; their roles are
  documented from the call sites.
- **MBRGET, ADDMBR, ADDLFMBR, ZAPMBR and DAT512 exist only as staged stub/placeholder
  files.** Their behaviour is inferred from the call sites only.
- **Template 27 is hardcoded.** If template 27 is deleted or deactivated, the module
  is unusable and no alternative template can be selected. Message wording changes
  require a template maintenance action, not user action.
- **Age-based routing is active but conditionally effective.** The age-limit option
  (option 8220), the age calculation call (SST509) and the rule that under-age
  students use the household number are all active code (change dated 18/12/2024;
  the 18124 marks are column 1-5 change markers, not comments). The rule can only
  trigger when the option 8220 record exists (otherwise the limit is zero) and the
  student's birth date is present; otherwise the blank-or-invalid student number
  path is the only route to a household number.
- **Household walk loop termination (potential).** Both the age-limit rule (BR-014)
  and the unusable-student-number path run the household walk loop (lines 692-698)
  with the "cannot select" indicator set. The walk clears the indicator only when a
  valid household number is found; when a student has no valid household number, no
  exit from the loop is visible in the staged code (each pass restarts the walk from
  the start of the household key range). The runtime outcome for that case is
  "Unable to determine from source code."
- **Authorised-school comparison field unassigned.** The school number compared
  against the user's default school to trigger the SGM527 re-check is not assigned
  anywhere in the staged listing; the value actually used at run time is "Unable to
  determine from source code."
- **SMS balance derivation is unusual.** The available count is set by the presence
  of system option record 0183: when the record exists the count is the value held
  in the control queue (offset 103); when it is absent the count is forced to zero
  (all sends blocked); the business intent of these values is "Unable to determine
  from source code."
- **Class status not checked.** Unlike the sibling cancellation module, this module
  verifies only that the class exists; no active-status condition is applied to the
  class master record in the staged code.
- **Unused message texts.** Error texts 11, 14, 17 and 19 are defined in the message
  table but no corresponding check is triggered in the staged code (11, 19 are
  date-bounds checks present in sibling modules; 14 and 17 are time checks not
  applicable here).

## 12. Modification History (Commented-Out Code)

Commented-out code (column 7 '*' in this program; it contains no column 7 '-'
lines), listed so it is never silently ignored:

| Lines | Change marker | What was removed / retired |
|---|---|---|
| CLP line 10 | (unmarked) | DCL &MSGTXT LEN(160) -- replaced by &MSGTX1 (256) and &MSGTX2 (203) |
| RPG line 27 (F spec *STHHD) | 01122 | Old household file *STHHD opened instead of the household phone lookup SSTHHYL1 (24/11/2022) |
| RPG line 658 | (unmarked) | Copy of the student number to a scratch field before validation |
| RPG lines 693-696 | 01122 | Direct *STHHD household chain and its DO/ENDDO pair (replaced by subroutine GETHHY on SSTHHYL1) |

Note: the 18124-marked lines in this program (F spec line 21, lines 39-40,
119-121, 637-649) are NOT comments: the 5-character marker sits in columns 1-5
with column 7 blank, i.e. they are active change-marked code implementing the
age-limit rule (BR-014). Likewise lines 700-703 and line 824 (01122 markers,
column 7 blank) are active code (no-number row handling and the closing ENDIF of
the Guardian branch in GETTYP).

Header change log (as recorded in the program header):

| Date | Name | Description |
|---|---|---|
| 17/09/2012 | JANICE TAY | Program written: Send Message to remind Exam Closing Date |
| 021213 | TAYLH | Add YAMAHA in front of school name since sender name change to sender no. |
| 011222 | TAYLH | Change household phone read to the *STHHY household phone lookup file |
| 181224 | TAYLH | Change message text per EDU/MD request; if age below household limit send to parent or guardian (age branch implemented and active in the staged code, see BR-014) |

## 13. Considerations for Modernisation

- Replace the fixed template number 27 with a configurable template per message
  type, and allow the user to preview and, where policy allows, edit the final text.
- Centralise the work-file member lifecycle (MBRGET/ADDMBR/ADDLFMBR/ZAPMBR) into a
  shared utility with error handling; the controller currently assumes the calls
  succeed.
- Resolve the unassigned authorised-school comparison field (or pass the SGM580
  school explicitly into the program) so the SGM527 cross-school check is
  deterministic.
- Confirm the intended production state of the age-based parent/guardian routing:
  the staged code has it active, but it is effective only while the option 8220
  record is defined and the student's birth date is present. Also resolve the
  household-walk loop-termination case noted in Known Gaps.
- Phone-number validation (+65 prefix and CHKMBL) is Singapore-specific; a
  country-aware format check would make the module portable.
- The per-student message is duplicated into two work files (detail + text); a single
  batch record with an embedded text field would simplify the hand-off to SST895.
- The "all SMS sent will be logged" assurance depends on SST895, which is not in the
  staged source; confirming its logging behaviour is a prerequisite for any audit
  claim.
