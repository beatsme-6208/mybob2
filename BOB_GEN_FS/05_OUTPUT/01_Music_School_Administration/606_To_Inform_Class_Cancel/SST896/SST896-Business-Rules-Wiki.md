# To Inform Class Cancel
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S606 | Primary Program: SST896 | Controller: SST896CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **To Inform Class Cancel**
module (menu S606). The module lets a school user compose and dispatch an SMS to the
students (or their parents/guardians) of a class whose lesson is being cancelled,
informing them of the cancelled lesson and the date and time when the lesson will be
resumed (replacement lesson).

The content is derived strictly from the staged source:

- `SST896CL.CLP` (controller, 49 lines)
- `SST896.RPG` (main program, 1,343 lines)
- `SST896FM.DSPF` (display file, 4 record formats: SCRN1, SCRN2, SCRN3, SCRN4)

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

**To Inform Class Cancel** is an SMS dispatch module of the Music School Administration
System. When a class lesson is cancelled, the school administration user:

1. Enters the class number and the date/time of the cancelled lesson.
2. Enters the date/time of the replacement lesson (when the class resumes).
3. Confirms the SMS recipient contact (the school contact name and phone number that
   appears in the outgoing message).
4. Reviews the system-generated list of students in the class with a valid mobile phone
   number, and selects which students are to be informed.
5. Accepts the batch. The per-student message texts are written to work files and the
   controller hands over to the SMS sender program to send the messages.

A screen notice reminds the user: "Please be reminded that all SMS sent will be logged.
You are responsible for the message contents sent."

The message wording comes from a **fixed SMS template (template number 15)** stored in
the SMS template file. The user cannot change the template number; the system inserts the
cancel date/time, the resume date/time, the school contact name and number, and each
student's name into the template to build the final message, which is shown in full on
screen before the user accepts.

## 2. How to Access This Module

- Menu S606 "To Inform Class Cancel" calls controller program **SST896CL**.
- The controller first runs the standard school-user authorisation check (program SGM580,
  group 'SCH', minimum access level 1, program name 'SST896'). If the user is not
  authorised, the controller ends without running the module.
- The controller then sets up temporary work-file members (one per session) and runs
  program **SST896**, which presents the entry screen, performs all validation, builds
  the student list, and on final acceptance returns status 'OK' with the work files
  filled.
- Only when SST896 returns 'OK' does the controller call program **SST895** (SMS sender
  -- source not staged; its internal behaviour is "Unable to determine from source
  code."), then removes the temporary work-file members and ends.

## 3. User Stories

Full stories with acceptance criteria are in `SST896-User-Stories.md`.

- US-001 | Be authorised as a school user before the module runs
- US-002 | Get a clean temporary workspace for every session
- US-003 | See the fixed SMS template and its wording before entering anything
- US-004 | Pick a class by number or by searching
- US-005 | Have sensible defaults for the cancel and resume date/time
- US-006 | Be validated on the cancel date and time
- US-007 | Be validated on the resume (replacement) date and time
- US-008 | Choose the school contact that appears in the SMS
- US-009 | See the full message that will be sent
- US-010 | See the list of class students with their mobile numbers
- US-011 | Select the students to be informed
- US-012 | Have the SMS balance checked before sending
- US-013 | Accept the batch and hand it to the SMS sender
- US-014 | Cancel out without sending anything

## 4. Business Rules

### BR-001: School User Authentication Required
Before any module processing, the controller checks the signed-in user profile against
the school user authority table using the 'SCH' group at minimum access level 1 for
program name 'SST896'. If the check does not return 'OK', the controller exits
immediately and the module never runs.
Source: SST896CL.CLP lines 24-28 (RTVUSRPRF; CALL SGM580 'SCH', MINLVL 1, PRGNM 'SST896').

### BR-002: A Temporary Per-Session Workspace Is Created and Removed
The controller creates a new work-file member for each session (via MBRGET/ADDMBR/
ADDLFMBR) and overrides the two work files (student batch list and message text) to that
member. After processing, all overrides are removed and the member is zapped, so every
session starts clean and leaves no residue.
Source: SST896CL.CLP lines 31-37 (setup) and 44-47 (cleanup, ZAPMBR x3).

### BR-003: Leftover Records From A Previous Session Are Cleared
On start-up the program deletes all remaining records in the work-file member before
the first screen is displayed, so a previously interrupted session cannot contaminate
the new batch.
Source: SST896.RPG lines 174-187 (SETLL/DELETR loops on WRKLBLL1 and WRKFIL).

### BR-004: SMS Template Number 15 Is Hardcoded
The module always uses SMS template number 15. The template number entry field is not
active on screen (it is commented out in the display file) and the program hardcodes 15.
The template must exist in the SMS template file and must have status 'A' (active);
otherwise the module stops with an error and nothing can be sent.
Source: SST896.RPG lines 195-206 (Z-ADD 15 WMTNUM; CHAIN MKTSMT; SMTSTS IFNE 'A'); header comment line 22; SST896FM.DSPF lines 48-56 (commented-out message number field).

### BR-005: Class Must Exist and Be Active
The class number must resolve to a class master record. If it cannot be found, the user
is shown the error with the class number converted to its alphabetic form. If the class
status is not 'A' (active), sending is not allowed for that class.
Source: SST896.RPG lines 251-269 (CHAIN SGMCLS; GETALP; SCLSTS IFNE 'A').

### BR-006: School Authorisation Is Re-checked For The Selected Class
If the school resolved by the entry authorisation differs from the user's default
school, an explicit school access authority check (program SGM527) is run for the user
against that school. If the user is not authorised, the error "You are not authorised to
send sms for this class." is shown and the class cannot be used.
Source: SST896.RPG lines 270-283 (SGM527 call; OUTCD1 IFNE 'Y' -> error 01).

### BR-007: Cancel Date And Time Default From The Class Schedule
When a new class is selected, the cancel time defaults to the class's scheduled start
time and the cancel date defaults to the next occurrence of the class's scheduled day of
the week (computed from the inventory calendar). If the resume date has not been entered
by the user, the resume date defaults to the following occurrence of the same day of the
week and the resume time defaults to the class start time.
Source: SST896.RPG lines 317-331 (first-pass defaults); subroutines GETCDT (lines 1131-1164) and NXTLES (lines 1168-1229); header note 27/01/2011 (do not overwrite user-entered resume date/time).

### BR-008: The Cancelled Lesson Is Fetched From The Class Schedule
The program looks up the class schedule for the selected class to obtain the day of the
week, start/end time and teacher. The schedule row is narrowed by the cancel date window
once a cancel date has been entered; if no dated row qualifies, the first schedule row
(for the class) is used, and the teacher number is also recoverable via a secondary
schedule lookup file.
Source: SST896.RPG lines 290-315 (SETLL/READ SGMCLJ with SCJSDT/SCJEDT window; CHAIN SGMCLJL1).

### BR-009: Cancel Date Required And Date-Rule Validated
The class cancel date must not be blank, must be a valid DDMMYYYY calendar date, must be
within the allowed year range, must be on or after the system date, and must fall between
the class's actual commencement date and actual end date.
Source: SST896.RPG lines 372-420 (errors 05, 06, 07, 11; SGM525 format check; DAT506 year-range check; SCLASD/SCLAED bounds).

### BR-010: Cancel Date Must Be An Inventory Calendar Day
The cancel date must resolve to a day of week in the inventory calendar; otherwise the
module reports "Class cancel date not found in inventory calendar."
Source: SST896.RPG lines 421-458 (DAT512 conversion, CHAIN INVCAL, TBLF04 day lookup, error 13).

### BR-011: Cancel Time Required, In Range, And In The Future If Today
The class cancel time must not be blank and must be a valid HHMM time between 0000 and
2359. If the cancel date is today, the cancel time must be later than the current system
time.
Source: SST896.RPG lines 459-486 (errors 17, 16).

### BR-012: Cancel (Replacement) Time Must Fall Within School Operating Hours
The cancel/replacement time must fall within the school's operating hours for that day,
as defined in the school operating-day master (valid date range) and the operating-hour
detail (day of week, start and end time). If no matching operating window exists, sending
is blocked.
Source: SST896.RPG lines 488-494 and subroutine CHKOPN (lines 1064-1094; SGMOPN/SGMOPD; error 18).

### BR-013: Cancel Day/Time Different From Schedule Is A Soft Prompt
If the entered cancel time or day of week differs from the class master schedule
day/time, the user is warned ("Cancel day/time <> Class master schedule day/Time."), but
after acknowledging (re-entering) processing may continue. This is a prompt, not a hard
stop.
Source: SST896.RPG lines 496-505 (WCANCT IFNE YCJSTI / WDAYC ORNE YCJDAY; SETON 69 to suppress on next pass).

### BR-014: Resume Date Required And Date-Rule Validated
The class resume date must not be blank, must be a valid DDMMYYYY date within the allowed
year range, must be on or after the system date, and must be strictly after the cancel
date ("Resume Date cannot be earlier/same as Cancel Date"). The earlier rule that the
resume date be between the actual start and end dates was removed on 27/10/2017.
Source: SST896.RPG lines 506-552 (errors 21, 22, 23, 31; ZCANCD IFGE TCANCD -> error 31); lines 556-561 commented out per header 271017.

### BR-015: Resume Date Must Be An Inventory Calendar Day
The resume date must resolve to a day of week in the inventory calendar; otherwise the
module reports "Class Resume Date not found in inventory calendar."
Source: SST896.RPG lines 563-603 (DAT512, CHAIN INVCAL, TBLF04, error 25).

### BR-016: Resume Time Required, In Range, In The Future If Today, And In Operating Hours
The class resume time must not be blank, must be a valid HHMM time between 0000 and 2359;
if the resume date is today it must be later than the current system time; and it must
fall within the school operating hours for that day. (The earlier prompt comparing resume
day/time with the class schedule was removed on 31/07/2015.)
Source: SST896.RPG lines 604-640 (errors 26, 27, 28, 29; subroutine CHKNXT lines 1098-1127); lines 642-651 commented out per header 310715.

### BR-017: School SMS Contact Must Exist And Be Confirmed
The message is attributed to a school contact (name shown in the SMS as the sender name).
If the school has exactly one contact of type 'S' in the school contact file, it is
auto-filled; otherwise the user must select one (Cmd 03, via program SST862). Both the
contact phone number and the contact/store name are mandatory -- if either is blank the
module stops with the corresponding error.
Source: SST896.RPG lines 654-682 (GETPHN subroutine lines 1030-1049; SST862 call; errors 10 and 32); subroutine GETPHN counts STETYP='S' rows in MKTSTE.

### BR-018: The Final SMS Text Is Built From Template Pieces Plus Transaction Data
The outgoing message is assembled from the template's text parts plus the cancel
date/time, the resume date/time, the school contact phone number and the contact name.
The student's name is inserted into the template per student. The complete assembled
message is displayed on screen (message preview) before the user can accept.
Source: SST896.RPG lines 684-742 (MSG00..MSG04 template parts; date/time field builds; WMHTX1/WMHTX2 concatenation; SETON 81 message display on); header notes 021213 (add YAMAHA in front of school name) and 131224 (change message text).

### BR-019: The Student List Is Built From Active Enrolments Only
The class student list is built from the student class schedule file for the selected
class. Students whose enrolment period has already finished (end date before the system
date, or start equal to end) are skipped, and students whose enrolment start date is
after the cancel date (future start) are skipped so that students who have not yet
started the class are not informed of a cancellation.
Source: SST896.RPG lines 913-924 (SETLL SSTMTML2; SSMCSD/SSMCED filters; header 250815 "Skip future start date students").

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
  pass the mobile number validity check; a '+65' prefix is stripped before use. A student
  number that does not qualify makes the row non-selectable.
- If the student's number is blank or unusable, the program walks the student's
  household phone records (household phone lookup file) in sequence and uses the first
  household number that carries '+65' and passes the validity check; the contact source
  is labelled by relationship (Student / Father / Mother / Guardian).
- If no valid number is found, the row is shown but not selectable (selection box locked).
Source: SST896.RPG lines 154-156 (age limit from option 8220), 948-960 (age check and jump to the household path), 961-1013 (phone handling, CHKMBL call); subroutines GETHHY (lines 1247-1288) and GETTYP (lines 1292-1304); header 241122 "Chg read from *STHHY for household HP#".

### BR-021: SMS Balance Must Cover The Batch
The number of students in the batch must not exceed the available SMS count. The
available count is derived from the system control records: if a specific system option
record (option 0183) exists, the available count is treated as zero (blocking all sends);
otherwise the count equals the value held in the menu control record. If the batch is
larger than the count, the module reports "SMS bal qty is not sufficient for this class
to send message." and returns to entry.
Source: SST896.RPG lines 146-152 (MENUCTL chain for CTLQNV; OPTIONE chain 0183) and 746-751 (WCNT IFGT WBALN -> error 08).

### BR-022: At Least One Student Must Be Present And Selected
If no student qualifies for the class, the module reports "There is no record selected
for SMS to be sent." Before final acceptance at least one student row must be marked for
selection. The selection column accepts only 'X' or blank; any other entry produces the
error "Pls use 'X' to select student." and is cleared.
Source: SST896.RPG lines 753-757 (WCNT IFEQ 0 -> error 09), 819-845 (Sel validation loop, error 12, ZCNT IFEQ 0 -> error 09).

### BR-023: On Final Acceptance, Per-Student Records Are Written To The Work Files
When the user presses Accept on the list screen, for every student marked 'X' the
program writes two work-file records: a student detail record (student number, name,
phone used, class number, school number, teacher name, class start/end times) to the
batch list file, and a per-student message text record (student number key, message
prefix with the student's name inserted, and the message suffix with all dates) to the
message text file. The program then returns status 'OK' to the controller.
Source: SST896.RPG lines 847-896 (Cmd07 processing; WRITER WRKLBL / WRITER WRKFIL; MOVEL 'OK' CANCOD).

### BR-024: The Controller Hands An Accepted Batch To The SMS Sender
Only when SST896 returns 'OK' does the controller call program SST895 with the message
header fields (message source '1 ', type 'SCH', reference 'C' = student) and the two
work files containing the batch. The sending/logging behaviour inside SST895 is "Unable
to determine from source code." (SST895 is not staged), but the screen notice confirms
that all sent SMS are logged.
Source: SST896CL.CLP lines 40-42 (IF CANCOD 'OK' CALL SST895); SST896.RPG lines 140-144 (WMHSRC '1 ', WMHTYP 'SCH', WMDSRC 'C'); SST896FM.DSPF lines 40-44 (logging notice).

### BR-025: Returning From Entry Cancels Without Sending
Cmd 01 (Return) on the entry screen ends the session with status 'NK'; no SMS is
prepared or sent. Cmd 01 from the list screen returns to the entry screen without
sending.
Source: SST896.RPG lines 213-216 (KA -> MOVEL 'NK' CANCOD, GOTO END) and 796-798 (list screen KA -> GOTO SCR01).

## 5. Process Flow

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

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Class number must not be zero/blank after entry or search | 02 "Please enter a valid class number." |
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
| V14 | Template 15 must exist and be active | 01* / 14 (*same message text as V03, template-missing branch) |
| V15 | Batch size must not exceed SMS balance | 08 |
| V16 | At least one student in list; at least one X-selected; Sel only X or blank | 09 / 09 / 12 |

## 7. Data Entities

Business names; physical file names in parentheses:

- Class Master (SGMCLS) -- class number, status, actual start/end dates, course unit, school
- Class Schedule (SGMCLJ, lookup SGMCLJL1) -- scheduled day, start/end time, teacher, schedule date window
- Course Unit Master (SGMCCU) -- course unit code, name, description
- Teacher Master (STCMSX) -- teacher number, teacher name
- Student Master (SSTMSX) -- student number, student name
- Student Detail (SSTMST) -- birth date, phone number, household number
- Student Class Schedule (SSTMTML2) -- per-student enrolment in a class with start/end dates
- Household Phone Lookup (SSTHHYL1) -- household number, household phone number, relationship (F/M/G)
- SMS Template Master (MKTSMT) -- template number (15 fixed), message text, active status
- School SMS Contact (MKTSTE) -- contact type 'S', phone number, contact/store name
- School Master (TBLSTR) -- school number, school name
- School Operating Day Master (SGMOPN) -- operating-day records with effective/end dates
- Operating Hour Detail (SGMOPD) -- day of week, start time, end time
- Inventory Calendar (INVCAL) -- calendar days with day-of-week code
- Menu Control (MENUCTL) -- control values including the SMS balance source
- System Options (OPTIONE, OPTIONS) -- option 0183 (balance switch), option 8220 (student age limit, applied)
- Day Table (via TBLF04, table SZDAYC) -- day-of-week codes to descriptions
- SMS Batch List (WRKLBL, logical WRKLBLL1) -- per-student batch detail written on acceptance
- SMS Batch Text (WRKFIL) -- per-student final message text written on acceptance

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST896CL | School user authority check ('SCH', level 1, PRGNM 'SST896') | Available |
| MBRGET | SST896CL | Obtain a free work-file member name | Not found |
| ADDMBR | SST896CL | Add work-file members (WRKLBL, WRKFIL) | Not found |
| ADDLFMBR | SST896CL | Add logical file member (WRKLBLL1) | Not found |
| SST896 | SST896CL | Main program (this module) | Available (staged) |
| SST895 | SST896CL | SMS sender, called only when status is 'OK' | Not found |
| ZAPMBR | SST896CL | Remove work-file members after run | Not found |
| DATE10 | SST896 | Get system date (DDMMYYYY) | Available |
| DAT507 | SST896 | Date format conversion (DMY/YMD) | Available |
| SGM525 | SST896 | Validate DDMMYYYY calendar date format | Not found |
| DAT506 | SST896 | Validate date within allowed year range | Not found |
| DAT512 | SST896 | Convert date to century/YYMMDD for calendar lookups | Available |
| DAT513 | SST896 | Compute next date on a given day of week | Not found |
| SST862 | SST896 | School SMS contact selection (Cmd 03 and contact prompt) | Not found |
| SGM602 | SST896 | Class number search (Cmd 02) | Available |
| SGM601 | SST896 | Class detail view (Cmd 05 / Cmd 03 on list screen) | Available |
| SGM527 | SST896 | User school access authority check | Available |
| SST509 | SST896 | Age calculation from birth date | Not found |
| CHKMBL | SST896 | Mobile number validity check | Not found |
| GETALP | SST896 | Convert numeric class # to alphabetic form | Available |
| TBLF04 | SST896 | Table lookup (day-of-week descriptions, table SZDAYC) | Available |

### Database Files Used

| File | Use in this module |
|---|---|
| MENUCTL | Read (menu control values, SMS balance source) |
| OPTIONE | Read (option 0183, balance switch) |
| OPTIONS | Read (option 8220, student age limit -- applied to phone selection) |
| TBLSTR | Read (school name) |
| INVCAL | Read (day-of-week lookup for cancel/resume dates) |
| SGMOPN | Read (school operating days, date range) |
| SGMOPD | Read (operating hours per day of week) |
| SGMCLS | Read (class master) |
| SGMCLJ / SGMCLJL1 | Read (class schedule and lookup) |
| SGMCCU | Read (course unit name/description) |
| STCMSX | Read (teacher name) |
| SSTMSX | Read (student name) |
| SSTMST | Read (student birth date, phone, household number) |
| SSTMTML2 | Read (student enrolment per class) |
| SSTHHYL1 | Read (household phone numbers) |
| *STHHD | Read -- commented out (replaced by SSTHHYL1 on 24/11/2022) |
| MKTSMT | Read (SMS template 15) |
| MKTSTE | Read (school SMS contacts) |
| WRKLBL (logical WRKLBLL1) | Update (per-student batch detail, on acceptance) |
| WRKFIL | Update (per-student message text, on acceptance) |
| SST896FM | Display (SCRN1 entry, SCRN2 list, SCRN3 subfile, SCRN4 exit) |

## 9. Security and Authorization

- Entry authorisation: controller SST896CL calls SGM580 with group 'SCH', the signed-in
  user profile, minimum access level 1, and program name 'SST896' (the controller's own
  program name -- no mismatch). The user's internal number and default school number
  returned by SGM580 are passed into SST896. A non-'OK' result ends the program at once.
- School-level re-check: if the authorised school differs from the default school,
  program SGM527 is called with the user and school number; only 'Y' (authorised)
  continues; otherwise error 01 is shown.
- There is no additional menu-level or object-level control visible in the staged
  source; access is enforced by the calling menu and the SGM580/SGM527 checks above.

## 10. Error Messages

Messages as defined in the program (number, text, typical trigger):

| # | Text |
|---|---|
| 01 | You are not authorised to send sms for this class. |
| 02 | Please enter a valid class number. |
| 03 | Class # ____ does not exist. |
| 04 | There is no record in the browse list. Please check. |
| 05 | Cancel Date must not be blank. |
| 06 | Cancel Date must be in DDMMYYYY format. |
| 07 | Class Cancel Date must be >= System Date. |
| 08 | SMS bal qty is not sufficient for this class to send message. |
| 09 | There is no record selected for SMS to be sent. |
| 10 | Contact phone number not found. Pls check school SMS contact file. |
| 11 | Class Cancel Date must be between actual start and actual end Date. |
| 12 | Pls use 'X' to select student. |
| 13 | Class cancel date not found in inventory calendar. |
| 14 | Template Message is not active, not allow to send. |
| 15 | Replacement time must not be blank. (text defined; code uses 17 for blank time) |
| 16 | Time must be > system time, if is replacement date is today. |
| 17 | Invalid replacement time entered. |
| 18 | Replacement lesson time not within operation hour. |
| 19 | Cancel day/time <> Class master schedule day/Time. |
| 20 | Class is not active, not allow to send message. |
| 21 | Class Resume Date must not be blank. |
| 22 | Class Resume Date must be in DDMMYYYY format. |
| 23 | Class Resume Date must be >= System Date. |
| 24 | Class Resume Date must be between actual start and actual end Date. (text defined; check removed 27/10/2017) |
| 25 | Class Resume Date not found in inventory calendar. |
| 26 | Class Resume Time must not be blank. |
| 27 | Invalid Class Resume time entered. |
| 28 | Time must be > system time, if is Class Resume date is today. |
| 29 | Class resumes lesson time not within operation hour. |
| 30 | Class resumes day/time <> Class master schedule day/Time. (text defined; check removed 31/07/2015) |
| 31 | Resume Date cannot be earlier/same as Cancel Date, please check. |
| 32 | Store Name is blank, check school SMS contact file. |

Phone source labels: 01 Student, 02 Father, 03 Mother, 04 Guardian.

## 11. Known Gaps and Business Risks

- **SST895 (SMS sender) is not staged.** The sending mechanism, logging format and
  failure handling are "Unable to determine from source code."
- **SST862 (school contact selection), SGM525 (date format), DAT506 (year range),
  DAT513 (next-date-on-day), SST509 (age calculation) and CHKMBL (mobile validity) are
  not staged.** Their internal logic is "Unable to determine from source code."; their
  roles are documented from the call sites.
- **MBRGET, ADDMBR, ADDLFMBR and ZAPMBR are not staged** (known utility gap). Their
  behaviour is inferred from the controller flow only.
- **Template 15 is hardcoded.** If template 15 is deleted or deactivated, the module is
  unusable and no alternative template can be selected. Message wording changes require
  a program or template maintenance action, not user action.
- **Age limit applied via system option 8220.** The student age limit option (option
  8220) is read at start-up and applied: a student whose age is below the limit bypasses
  the student's own number and is routed to the household phone lookup. The limit is
  zero (rule inactive) only when the option record is absent. The relevant lines
  (154-156, 949-960) carry 13124/06124 change markers in columns 1-5 but are active
  code (column 7 is blank); they are not commented out.
- **SMS balance derivation is unusual.** If system option record 0183 exists the
  available count is forced to zero, otherwise it equals a menu control value; the
  business intent (switch vs balance storage) is "Unable to determine from source code."
- **Field naming inconsistency:** the entry parameter list names the school parameter
  OUTSTR, while the code also references STRNUM (3-digit) for the authorised school;
  the mapping cannot be fully reconciled from the staged listing.
- **Commented-out code** (never silently ignored): resume-date-between-actual-dates check
  (removed 27/10/2017, lines 556-561), resume-day/time-vs-schedule prompt (removed
  31/07/2015, lines 642-651), pre-change resume-time default line (line 323, superseded
  27/01/2011), *STHHD household read (replaced by SSTHHYL1 24/11/2022, lines 40 and
  1003-1005), student-number copy to PHONE before validation (line 969), message number
  field on screen (hardcoded instead, display file lines 48-56). All listed lines have
  column 7 = '*'; the age-limit lines (154-156, 949-960) are NOT in this list because
  they are active code.

## 12. Considerations for Modernisation

- Replace the fixed template number 15 with a configurable template per message type,
  and allow the user to preview and, where policy allows, edit the final text.
- Centralise the work-file member lifecycle (MBRGET/ADDMBR/ZAPMBR) into a shared
  utility with error handling; the controller currently assumes the calls succeed.
- The per-student message is duplicated into two work files (detail + text); a single
  batch record with an embedded text field would simplify the hand-off to SST895.
- Phone-number validation (+65 prefix and CHKMBL) is Singapore-specific; a
  country-aware format check would make the module portable.
- The operating-hours checks (CHKOPN/CHKNXT) assume the cancel/resume time itself must
  fall inside opening hours; modernising to validate the full lesson window (start to
  end) against the operating hours would be stricter and more accurate.
- The "all SMS sent will be logged" assurance depends on SST895, which is not in the
  staged source; confirming its logging behaviour is a prerequisite for any audit
  claim.
