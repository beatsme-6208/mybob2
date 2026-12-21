# To Inform School Holiday - By Cls
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S617 | Primary Program: SST952 | Controller: SST952CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **To Inform School
Holiday - By Cls** module (menu S617). The module lets a school user compose and
dispatch an SMS to the students (or their parents/guardians) of a class, informing them
that the school is on holiday for a given period (holiday start date and holiday end
date).

The content is derived strictly from the staged source:

- `SST952CL.CLP` (controller, 54 lines)
- `SST952.RPG` (main program, 949 lines)
- `SST952FM.DSPF` (display file, 4 record formats: SCRN1, SCRN2, SCRN3, SCRN4)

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
13. Modification History

## 1. System Overview

**To Inform School Holiday - By Cls** is an SMS dispatch module of the Music School
Administration System. When the school is going on holiday, the school administration
user:

1. Enters the class number and the holiday period (School Holiday From date and To
   date).
2. Confirms the SMS recipient contact (the school contact name and phone number that
   appears in the outgoing message).
3. Reviews the system-generated list of students in the class with a deliverable mobile
   phone number, and selects which students are to be informed.
4. Accepts the batch. The per-student message texts are written to work files and the
   controller hands over to the SMS sender program to send the messages.

A screen notice reminds the user: "Please be reminded that all SMS sent will be
logged. You are responsible for the message contents sent."

The message wording comes from a **fixed SMS template (template number 60)** stored in
the SMS template file. The template number is hardcoded in the program (changed to 60
on 12/02/2025). The system inserts the holiday period (From date with day of week,
To date with day of week), the school contact name and number, and each student's name
into the template to build the final message, which is shown in full on screen before
the user accepts.

Unlike the related "To Inform Class Cancel" module (S606/SST896), this module takes
only a date range (no times), performs no operating-hours check, and applies no
bounds on the holiday dates from the class actual commencement/end dates.

## 2. How to Access This Module

- Menu S617 "To Inform School Holiday - By Cls" calls controller program **SST952CL**.
- The controller first runs the standard school-user authorisation check (program
  SGM580, group 'SCH', minimum access level 1, program name 'SST952'). If the check
  does not return 'OK', the controller ends without running the module.
- The controller then sets up temporary work-file members (one per session: a detail
  member on the batch list file, a logical member over it, and a member on the message
  text file, all overridden with share access) and runs program **SST952**, which
  presents the entry screen, performs all validation, builds the student list, and on
  final acceptance returns status 'OK' with the work files filled.
- Only when SST952 returns 'OK' does the controller call program **SST895** (SMS
  sender -- source not staged; its internal behaviour is "Unable to determine from
  source code.") with the message header fields and the school number written back by
  SST952, then removes all file overrides and zaps the three work-file members and
  ends.

## 3. User Stories

Full stories with acceptance criteria are in `SST952-User-Stories.md`.

## 4. Business Rules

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

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school authority check.
Only an authorised user gets a session work-file member and the entry screen. The
program clears any leftover work-file records, loads the hardcoded template 60 text,
and displays the entry screen. The user enters the class number (typed or via Cmd 02
search) and the holiday From/To dates. The dates are validated for format, year range,
ordering (From on or after today; To on or after From) and looked up in the inventory
calendar for the day-of-week text (a missing calendar day degrades the text to 'DAT'
without an error). The class must exist; if its school differs from the user's
default school, the user's school access authority is re-checked. The school contact
is auto-defaulted when unique or chosen via the contact selection (Cmd 03); it must be
present (phone and name). The final message is assembled (template parts, holiday
period, contact name/phone) and previewed. The student list is built from the
class's enrolments inside the holiday window, with a deliverable mobile number
(student's own, else household; under-age students go straight to the household
path). If the batch fits the SMS balance and at least one student is present, Cmd 07
opens the review screen, where the class header and message preview are shown and the
user marks students 'X' and accepts. Acceptance writes the per-student batch and
message-text records and returns 'OK'; the controller then calls the SMS sender with
the school written back, and cleans up. Returning from the entry screen at any point
ends the run without sending.

### 5.2 Process Flow Diagram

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

## 6. Validation Rules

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

## 7. Data Entities

| Business Entity | Physical File | Role in this module |
|---|---|---|
| Class Master | SGMCLS | The class being informed; must exist |
| Class Schedule | SGMCLJ (lookup SGMCLJL1) | Scheduled day/time/teacher for the list header |
| Course Unit | SGMCCU | Course unit code/description on the list header |
| Teacher Master | STCMSX | Teacher name on the list header |
| Student Master | SSTMSX | Student name |
| Student Detail | SSTMST | Birth date, student phone, household number |
| Student Enrolment | SSTMTML2 | Which students are in the class (start/end dates) |
| Household Phone | SSTHHYL1 | Fallback phone numbers (Father/Mother/Guardian) |
| SMS Template | MKTSMT | Message wording (template 60 hardcoded) |
| School Contact | MKTSTE | Sender name/number shown in the SMS |
| School Master | TBLSTR | School name on the list header |
| Inventory Calendar | INVCAL | Day-of-week text for the holiday dates (display only) |
| Menu Control | MENUCTL | Control values; SMS balance source |
| System Options | OPTIONE / OPTIONS | Option 0183 (balance switch); option 8220 (household age limit) |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | Per-student batch detail written on acceptance |
| SMS Batch Text | WRKFIL | Per-student final message text written on acceptance |

## 8. External Interfaces

### Programs Called by This Module

| # | Program | Called by | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SST952CL | School user authority check ('SCH', level 1, PRGNM 'SST952') | Available (CTLSRC) |
| 2 | MBRGET | SST952CL | Free work-file member name | Not found (staged stub only) |
| 3 | ADDMBR | SST952CL | Add members to WRKLBL, WRKFIL | Not found (staged stub only) |
| 4 | ADDLFMBR | SST952CL | Add logical member WRKLBLL1 | Not found (staged stub only) |
| 5 | SST952 | SST952CL | Main program (10 parameters) | Available (staged) |
| 6 | SST895 | SST952CL | SMS sender (status 'OK' only) | Not found |
| 7 | ZAPMBR | SST952CL | Zap work-file members (x3) | Not found (staged stub only) |
| 8 | DATE10 | SST952 | System date (DDMMYYYY) | Available (CTLSRC) |
| 9 | DAT507 | SST952 | DMY/YMD date conversions | Available (CTLSRC) |
| 10 | SGM525 | SST952 | DDMMYYYY calendar-date validation | Not found |
| 11 | DAT506 | SST952 | Date year-range validation | Not found |
| 12 | DAT512 | SST952 | Date to century/YYMMDD conversion | Available |
| 13 | SST862 | SST952 | School contact selection | Not found |
| 14 | SGM602 | SST952 | Class number search (Cmd 02) | Available |
| 15 | SGM601 | SST952 | Class detail view (Cmd 05 / list Cmd 03) | Available |
| 16 | SGM527 | SST952 | User school access authority check | Available |
| 17 | SST509 | SST952 | Age calculation from birth date | Not found |
| 18 | CHKMBL | SST952 | Mobile number validity check | Not found |
| 19 | GETALP | SST952 | Numeric class # to alphabetic | Available (CTLSRC) |
| 20 | TBLF04 | SST952 | Day-table lookup (SZDAYC) | Available (MMSRC) |

### Database Files Used

| File | Access | Use |
|---|---|---|
| SST952FM | Display | SCRN1 entry, SCRN2/SCRN3 list subfile, SCRN4 exit control |
| MENUCTL | Disk read (chain) | Control values; SMS balance source |
| OPTIONE | Disk read (chain 0183) | Balance switch (present: balance is the control-queue value; absent: zero) |
| OPTIONS | Disk read (chain 8220) | Household age limit |
| TBLSTR | Disk read (chain) | School name |
| INVCAL | Disk read (chain) | Day-of-week text for the holiday dates |
| SGMCLS | Disk read (chain) | Class master |
| SGMCLJ / SGMCLJL1 | Disk read (setll/read, chain) | Class schedule (day, times, teacher; fallback lookup) |
| SGMCCU | Disk read (chain) | Course unit code/description |
| STCMSX | Disk read (chain) | Teacher name |
| SSTMSX | Disk read (chain) | Student name |
| SSTMST | Disk read (chain) | Student birth date, phone, household number |
| SSTMTML2 | Disk read (setll/read) | Student enrolments per class |
| SSTHHYL1 | Disk read (setll/read) | Household phone numbers |
| *STHHD | Disk (commented out, retired 28/11/2022) | Former household file, replaced by SSTHHYL1 |
| MKTSMT | Disk read (chain 60) | SMS template text (no status check) |
| MKTSTE | Disk read (setll/read) | School SMS contacts |
| WRKLBL / WRKLBLL1 | Disk update / read | Per-student batch detail |
| WRKFIL | Disk update / read | Per-student message text |

## 9. Security and Authorization

- Entry gate: SGM580 called by the controller with group 'SCH', the signed-in user
  profile, minimum access level 1, and program name 'SST952' (matching the main
  program name). The user's internal number and school number are returned and passed
  into SST952; a non-'OK' result ends the run at once.
- School scope: SGM527 re-check when the class's school differs from the user's
  default school (returned by SGM580).
- No user-identifiable authorisation is embedded in the message; the sender identity
  is the school contact chosen on screen.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 10. Error Messages

| # | Message (as defined in the program) | Raised when |
|---|---|---|
| 01 | You are not authorised to send sms for this class. | SGM527 re-check fails for the class school |
| 02 | Please enter a valid class number. | Class number is zero/blank |
| 03 | Class # ... does not exist ! | Class not found (alphabetic class # shown) |
| 04 | There is no record in the browse list. Please check. | Subfile empty on the list screen |
| 05 | SMS bal qty is not sufficient for this class to send message. | Selectable student count exceeds SMS balance |
| 06 | There is no record selected for SMS to be sent. | No selectable student, or no 'X' selection |
| 07 | Contact phone number not found.Pls check SMS school contact file. | Contact phone missing |
| 08 | Pls use 'X' to select student. | Selection column value is neither 'X' nor blank |
| 09 | Template Message is not active, not allow to send. | Defined but never raised (no template status check in code) |
| 10 | Store Name is blank, check School Contac# ! | Contact name missing |
| 11 | Template Message does not exist. | Defined but never raised (no template existence check in code) |
| 12 | Date from must not be blank ! | Holiday From date blank |
| 13 | Date from must be in DD/MM/YYYY format. | Holiday From date invalid calendar date |
| 14 | Date to must not be blank ! | Holiday To date blank |
| 15 | Date to must be in DD/MM/YYYY format. | Holiday To date invalid calendar date |
| 16 | Date from must be >= system date. | Holiday From date in the past |
| 17 | Date to must be >= date from. | Holiday To date before the From date |

Year-range violations show the message text returned by program DAT506 (source not
staged; wording "Unable to determine from source code.").

## 11. Known Gaps and Business Risks

- **No template guard:** template 60 is loaded without an existence or active-status
  check (errors 09 and 11 are defined but unused). A missing or deactivated template
  would produce an effectively empty SMS that the module can still dispatch.
- **No class status check:** unlike the class-cancellation module, any existing class
  record can be selected, including classes that are no longer active.
- **No date bounds from the class:** the holiday dates are not bounded by the class's
  actual commencement/end dates; a holiday period outside the class life can be sent.
- **Calendar miss is silent:** a holiday date absent from the inventory calendar only
  degrades the day-of-week text to 'DAT'; the message is sent with that text.
- **Sender not staged:** SST895 (and SST862, SGM525, DAT506, SST509, CHKMBL, MBRGET,
  ADDMBR, ADDLFMBR, ZAPMBR) are not staged; their internal behaviour is "Unable to
  determine from source code."
- **Balance semantics:** when the 0183 record exists, the SMS balance is the
  control-queue value (offset 103); when it is absent, the balance is forced to
  zero (all sends blocked). The business meaning of option 0183 is "Unable to
  determine from source code."

## 12. Considerations for Modernisation

- Replace the hardcoded template number with a validated, selectable or
  configuration-driven template, and enforce the (currently dormant) existence and
  active-status checks (error messages 09/11 are already defined).
- Add the class status check and class-date bounds used by the related class-cancel
  module, so both SMS modules share one guard set.
- Consolidate the shared session work-file pattern (MBRGET/ADDMBR/OVRDBF/ZAPMBR) and
  the +65/CHKMBL mobile validation into shared services.
- Centralise the household age limit (option 8220) and SMS balance (menu control +
  option 0183) reads, which are duplicated across the SST SMS family.
- Move the day-of-week placeholder 'DAT' case to an explicit validation or warning.

## 13. Modification History

### 13.1 Program header change log (SST952.RPG)

| Date | Author | Change |
|---|---|---|
| 18/07/2012 | JANICE TAY (TAYLH) | Program written |
| 210812 | TAYLH | Initialise MSG08 and WMHTX1 |
| 250815 | TAYLH | Skip students whose enrolment end date is before the holiday start date; skip future start dates after the holiday end date |
| 281122 | TAYLH | Change household phone read from *STHHY/*STHHD to SSTHHYL1 |
| 210125 | TAYLH | If age is below the household limit, send to parent or guardian; student without a detail record is not selectable |
| 120225 | TAYLH | Change message template number to 60 |

### 13.2 Commented-out code (column 7 = '*')

| Location | Change marker | What was removed / retired |
|---|---|---|
| CLP line 10 | (unmarked) | Earlier 160-length message text variable (&MSGTXT); superseded by the 256 and 203 text variables |
| RPG lines 794-797 | 281122 | Direct chain to the old household file (*STHHD); replaced by the GETHHY subroutine over SSTHHYL1 |
| RPG line 426 | (unmarked) | Alternate contact-phone check conditioned on the default flag (WFIRST ANDEQ 'N'); the mandatory check now always applies |
| RPG line 760 | (unmarked) | Alternate phone copy to a scratch field before validation; superseded by the direct copy used today |
