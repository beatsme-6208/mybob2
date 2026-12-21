# To Remind New Class Commence
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the To
Remind New Class Commence module (SST876) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised school user send an SMS reminder, built from a fixed SMS
message template (template number 7), to the students/parents/guardians of a class,
reminding them of the class commencement date, day, time, and the school SMS contact
number. The user selects the class, confirms or adjusts the commencement date and time,
confirms the school contact number, reviews the message preview, then selects the
students (by mobile phone number) who should receive the SMS and accepts. The accepted
students and their personalised message texts are stored in per-session work files and
handed to the controller, which calls the SMS sending/logging program.

**DDS screen references:** SCRN1 (control: class, commencement date/time, school
contact, message preview), SCRN2 (subfile control, 8 rows per page, 7 displayed),
SCRN3 (subfile rows: Sel, Student #, Name, dates, Mobile #, phone source), SCRN4
(overlay: footer, command keys, error line) -- confirmed from local read of
01_SOURCE_FILE\SST876CL_To_Remind_New_Class_Commence\SST876FM.DSPF.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The To Remind New Class Commence module ("Send SMS To Remind Class Commencement" on
screen) allows an authorised school user to send an SMS reminder about an upcoming class
commencement to the students/parents/guardians of that class.

The first screen asks for:

- **Class #** -- entered by the user or filled by Cmd02 (Search Class #, opens the class
  search program SGM602 scoped to the user's default school).
- **Commencement Date** (day/month/year) and **Commencement Time** (HH:MM) -- defaulted
  from the class's actual commencement date and the start time of the class schedule that
  covers the current month (or the latest schedule as a fallback), and editable by the
  user, but validated on every Enter (format, year range, calendar existence, new-class
  and future-date rules, time range, operation hours; see BR-007).
- **School Contact #** and **Name Appeared in SMS** -- auto-filled from the school's
  SMS contact records when the school has exactly one 'S' (SMS) contact; otherwise Cmd03
  opens the school contact selection program (SST862) to change or pick one.
- A read-only **message preview** (up to 380 characters) built from the fixed SMS message
  template number 7, showing the course unit description, the commencement
  date/day/time, and the contact number.

Cmd07 (Accept) on the first screen moves to the student selection screen, which lists
every enrolled student of the class (as a subfile of up to 8 rows per page) with the
student's current mobile number and the source of that number (student/father/mother/
guardian). Students whose number is missing or invalid are not selectable. The user keys
'X' in the Sel column to select rows and presses Cmd07 (Accept) again to finalise: one
row per selected student is written to the session work files together with that student's
personalised message text, and the controller calls the SMS sending program.

The screen carries a standing notice: "Please be reminded that all SMS sent will be
logged. You are responsible for the message contents sent."

| Property | Value |
|---|---|
| Module Name | To Remind New Class Commence |
| Primary Program | SST876 |
| Controller | SST876CL |
| Screen File | SST876FM (record formats SCRN1, SCRN2, SCRN3, SCRN4) |
| Primary Database Files | SGMCLS (class master), SGMCLJ/SGMCLJL1 (class schedule), SSTMTML2 (student class enrolment), MKTSMT (SMS template master) |
| Related Files | SGMCCU (course unit), TBLSTR (school master), SSTMSX (student), SSTMST (student profile), SSTHHYL1 (household phone list), STCMSX (teacher), MKTSTE (school SMS contact), SGMOPN/SGMOPD (operation hours), INVCAL (inventory calendar), OPTIONE/OPTIONS (SMS options), WRKLBL/WRKLBLL1/WRKFIL (session work files), MENUCTL (system control) |
| Business Area | Music School Administration -- Student / SMS |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu (menu row S608, "To
Remind New Class Commence", calling program SST876CL). The exact on-screen menu option
number is not confirmed from source code. Access requires a registered School User
account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers To Remind New Class Commence |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, program type 'SCH', minimum level 1, program name 'SST876') |
| 5 | If authorised, session work-file members are created and the class commencement reminder screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SST876-User-Stories.md.

- **US-001:** Secure access to the class commencement reminder
- **US-002:** Select a class and see the SMS contact and message preview
- **US-003:** Confirm or adjust the commencement date and time
- **US-004:** Choose which students receive the reminder
- **US-005:** Accept the selection and hand it to the SMS sending chain
- **US-006:** Leave without sending (safe abort at any screen)

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SST876CL) retrieves the IBM i user profile and calls SGM580
(program type 'SCH', minimum access level 1, program name 'SST876') before launching
SST876. If the check fails, the program ends silently with no message. On success the
controller receives the user's internal user number and the user's default school
number, which it passes to SST876.

**Business Impact:**
- Pass: the controller creates the session work-file members and opens the reminder screen.
- Fail: the program exits silently and the user returns to the calling menu.

Source: SST876CL.CLP lines 28-32 (RTVUSRPRF RTNUSRPRF, CALL SGM580 PARM 'SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL, IF &CANCOD *NE 'OK' GOTO ENDALL).

---

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1, fixed in the
controller program. It cannot be changed without a source code change and recompile.

Source: SST876CL.CLP line 15 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

---

### BR-003: Cross-School Class Access Needs Per-School Authority

**Rule:** The class being reminded is normally in the user's own (default) school. If the
selected class belongs to a different school, the shared authority program SGM527 must
confirm that the user is authorised for that school; otherwise the entry is rejected with
"You are not authorised to send sms for this class."

**Business Impact:**
- Class in the user's default school: accepted without a further check.
- Class in another school and user authorised: accepted; the school contact search and
  the send are done for that other school.
- Class in another school and user not authorised: rejected, Class # field highlighted.

Source: SST876.RPG lines 253-267 (N92 DO: STRNUM IFNE INSTR# -> CALL SGM527 PARM INUSR#, STRNUM, OUTCD1; OUTCD1 IFNE 'Y' -> ERR,1, indicator 22, redisplay).

---

### BR-004: Fixed SMS Message Template Number 7

**Rule:** The SMS text is always built from SMS message template number 7. The template
number is hard-coded in the program (the program header explicitly notes "Hard code
message template number 7"); the user cannot choose a different template. The template
must exist in the SMS template master and must carry status 'A' (active); a missing
template raises "You are not authorised to send sms for this class." (error 1, a
re-used generic error) and an inactive template raises "Template Message is not active,
not allow to send."

**Business Impact:**
- Change the wording by maintaining template 7 in the SMS template master, not in this
  program.
- If template 7 is deleted or deactivated, the module cannot send at all.

Source: SST876.RPG lines 174-188 (Z-ADD7 WMTNUM; CHAIN MKTSMT; SMTTXT -> WMHTXT/MSG00/MSGTX4) and lines 204-219 (CHAIN MKTSMT 91 -> ERR,1; SMTSTS IFNE 'A' -> ERR,18) and program header lines 16-18.

---

### BR-005: A Valid Class Number Is Mandatory

**Rule:** The Class # field must not be blank ("Please enter a valid class number.") and
the class must exist in the class master ("Class # <number> does not exist !", with the
entered number formatted as characters in the message). Cmd02 opens the class search
program SGM602 scoped to the user's default school; a returned class number is placed in
the field automatically.

**Business Impact:**
- Blank or non-existent class: the screen stays on the class entry step.

Source: SST876.RPG lines 222-250 (KB: Z-ADD *ZEROS YCLSNM, CALL SGM602 PARM INSTR# -> XCLNUM; YCLSNM IFEQ *ZERO -> ERR,2; CHAIN SGMCLS 92 -> ERR,3 with GETALP-formatted number in the message).

---

### BR-006: Commencement Date and Time Are Defaulted, Then User-Adjustable

**Rule:** When a class is accepted, the Commencement Date defaults to the class's actual
commencement date and the Commencement Time defaults to the start time of the class
schedule row whose period covers the current month (schedule start month <= current
month <= schedule end month; rows where start equals end are skipped, a blank end date
is treated as open-ended). If no such current schedule row exists, the start time of the
class's latest schedule row is used instead. If the class has no schedule row at all,
"Class Commencement Time is not found, please check the class !" is shown. Since the
01/10/2012 change, the user may freely change both the date and the time after the
defaults are shown; the changed values are validated on every Enter (BR-007).

**Business Impact:**
- A class with no schedule cannot be reminded.
- The user can remind for a date other than the class's actual commencement date
  (for example a re-commencement or a make-up date).

Source: SST876.RPG lines 274-330 (DAT507 SCLASD YMD->DMY -> WCANCD; SETLL/READS SGMCLJ skipping SCJSDT=SCJEDT rows, SCJEDT=0 -> 999999999, XCJSDT/XCJEDT = date/100, CURYM window -> WCANCT/teacher from SCJSTI/SCJTCH; fallback CHAIN SGMCLJL1 -> WCANCT/teacher; 97 -> ERR,12).

---

### BR-007: Commencement Date and Time Must Pass Format, Calendar, Range, and Operation-Hours Checks

**Rule:** On every screen 1 pass in which a valid class has been entered, the entered
Commencement Date and Commencement Time are validated before the message is assembled
and before Accept can be taken. The checks run in this order (lines 353-470, active
code; the '02102'/' | ' strings seen in the leftmost columns are change markers, not
comment characters):

1. The date is converted from day/month/year to year-month-day (DAT507) and must be a
   valid calendar date (SGM525); otherwise "Commencement Date must be in DDMMYYYY
   format." (error 6, date field highlighted).
2. The year must be inside the from/to year range kept in the options master (DAT506);
   otherwise the year-range message supplied by the options file is shown (date field
   highlighted).
3. The date must exist in the inventory calendar (INVCAL, keyed by century plus YYMMDD
   via DAT512); otherwise "Class commencement date not found in inventory calendar."
   (error 16). When found, the calendar row's day code is resolved to a day name
   through the day-code table (TBLF04, table 'SZDAYC'): the full name is shown on
   screen 1 and the 3-character day code is written into the day-of-week slot of the
   message (BR-009).
4. "New classes only": the class's actual commencement date (SGMCLS) must be >= the
   system date, otherwise "Class commencement Date must be >= System Date." (error 7).
5. The Commencement Date must be >= the system date (error 7).
6. The time must not be blank (error 22: "Comme cement lesson time must not be
   blank."), must be within 0000 to 2359 (error 14: "Valid commencement time
   entered.") and the minute part must not exceed 59 (error 14).
7. If the Commencement Date is today, the time must be after the current system time
   (error 13: "Time must be > system time, if is commencement date is today.").
8. The commencement time must fall inside one of the school's operation-hours slots
   for that day (CHKOPN: the SGMOPN operation period whose validity range covers the
   date, then the SGMOPD slot for the school and day code with start time >= slot
   start and < slot end); otherwise "Comme cement lesson time not within operation
   hour." (error 23).

Date failures highlight the date field, time failures the time field; the screen is
redisplayed so the user can correct and re-enter. The user may still adjust the date
and time freely (BR-006); the changed values are re-validated on the next Enter.

**Business Impact:**
- Reminders can only be sent for calendar dates that exist in the inventory calendar,
  are not in the past, and (together with the time) fall inside the school's operation
  hours; the module cannot be used for past dates or out-of-hours lesson times.
- The day-of-week slot in the message is filled from the inventory calendar row
  (BR-009), so the calendar data must be maintained for the dates in use.

Source: SST876.RPG lines 353-470 (active: DAT507 lines 355-359, SGM525 lines 362-370 -> ERR,6, DAT506 lines 372-380, DAT512/INVCAL/TBLF04 lines 384-416 -> ERR,16, SCLASD IFLT WSYSD lines 420-424 -> ERR,7, ZCANCD IFLT WSYSD lines 428-432 -> ERR,7, WCANCT checks lines 435-453 -> ERR,22/ERR,14, same-day time lines 456-462 -> ERR,13, EXSR CHKOPN lines 465-470 -> ERR,23) and subroutine CHKOPN lines 914-948 (SETLL/READS SGMOPN by school number, SETLL/READES SGMOPD keyed by school and day code, SETON 86 when time is inside a slot).

---

### BR-008: A School SMS Contact With Phone and Name Is Required

**Rule:** The module needs a school SMS contact (phone number plus the name that appears
in the SMS). First the contact is auto-filled from the school's SMS contact records
(MKTSTE, subroutine GETPHN): the school's rows are read by school number and the 'S'
(SMS) rows are counted; when exactly one 'S' contact exists, its phone and name are
used. If the contact is still blank, the school contact selection program SST862 is
invoked for the class's school so the user can pick one. After that, a blank contact
phone is rejected with "Contact phone number not found.Pls check SMS school contact
file." and a blank contact name with "Store Name is blank, check School Contac# !".
Cmd03 (available once a class is selected) re-opens SST862 at any time.

**Business Impact:**
- Schools must maintain SMS contact records; without a phone or a name the reminder
  cannot proceed.

Source: SST876.RPG lines 334-344 (KC DO: CALL SST862 PARM YTRNUM, ' ', INPHN, TSNAMX), line 473 (EXSR GETPHN) and subroutine GETPHN lines 860-879 (SETLL/READS MKTSTE by school number, count STETYP='S' rows, exactly one -> fill WTEPHN/TSNAM), lines 476-486 (CALL SST862 if WTEPHN/TSNAM still blank), lines 490-500 (WTEPHN blank -> ERR,10 indicator 24; TSNAM blank -> ERR,20 indicators 24/26). An earlier implementation of GETPHN is preserved in the source as a commented-out block (lines 881-899, marker 11080).

---

### BR-009: The Message Is Assembled From Template 7 Slots With Student and Class Data

**Rule:** The final SMS consists of two text parts. Part 1 (up to 256 characters) is
template 7 re-assembled from its slots: a fixed prefix (5 chars), the student name
(44 chars), a fixed middle (89 chars), the course unit description of the class
(40 chars, looked up from the course unit master via the class's course unit number),
and the date/time block (77 chars) into which the Commencement Date is written as
DD/MM/YYYY, the day-of-week code, the Commencement Time as HH:MM. Part 2 (up to 203
characters) is the template 7 text (first 202 characters) into which the school
contact phone number is written at a fixed slot. The student-name slot in the preview
on screen 1 is blank; each selected student's own name is inserted when the student
rows are written on Accept (screen 2). The day-of-week slot carries the 3-character
day code resolved during date validation (BR-007: the inventory calendar row's day
code, resolved through the day-code table to a day name; the full name is shown on
screen 1).

**Business Impact:**
- Wording changes are made in template 7, keeping the slot layout intact; a badly laid
  out template produces garbled messages.
- Users see the preview but cannot edit the text itself.

Source: SST876.RPG lines 74-98 (template slot layout MSG01 1-5, MSGNM 6-49, MSG03 50-138, MSGCU 139-178, MSG02 180-256; MSGTX2 slots DD/MM/YYYY, day, HH:MM; MSGTX4 slots TSCHM 95-102, MSGTEL 104-111), lines 505-544 (MSGTX2 filled from WCANCD/WCANCT/WTEPHN; WMHTX1 = MSG01+MSGNM+MSG03+MSGCU+MSGTX2; WMHTX2 = MSGTX4; preview WMHTXT = WMHTX1+WMHTX2), lines 716-728 (per student: MSGNM = student name, WRKFIL row with both parts).

---

### BR-010: The SMS Balance Must Cover Every Selectable Student

**Rule:** The options master (OPTIONE) holds the school's remaining SMS balance. After
the student list is loaded, if the number of students with a selectable (valid) phone
number exceeds the remaining balance, "SMS bal qty is not sufficient for this class to
send message." is shown and the reminder cannot proceed.

**Business Impact:**
- SMS purchasing/top-up must happen before a large class can be reminded; the check is
  done on the first screen before the user selects students.

Source: SST876.RPG lines 128-130 (CHAIN OPTIONE -> WBALN = CTLQNV; not found -> 0) and lines 548-553 (WCNT IFGT WBALN -> ERR,8, redisplay).

---

### BR-011: The Student List Covers the Class's Enrolments, Excluding Finished Same-Day Ones

**Rule:** The student selection subfile is built from the student class enrolment
listing (SSTMTML2) positioned at the class number. An enrolment is skipped when its
start date equals its end date, the end date is not blank, and the end date is before
today (a single-day enrolment that has already ended). All other enrolments of the
class appear, with their enrolment start and end dates converted to day/month/year for
display.

**Business Impact:**
- Students still enrolled (or enrolled for a current/future period) are reminded;
  completed one-day entries are excluded. Multi-period enrolments that ended are still
  listed.

Source: SST876.RPG subroutine LDSFLE lines 762-782 (SETLL/READS SSTMTML2 by class; SSMCSD IFEQ SSMCED / SSMCED ORNE 0 / SSMCED ANDLT WSYSD -> skip; DAT507 YMD->DMY for display dates).

---

### BR-012: Each Student's Mobile Number, Then the Household Mobile, Is Resolved and Validated

**Rule:** For every listed student the module resolves a mobile number in this order:
(1) the student's own mobile number (from the student profile) if present and valid
per the mobile-format check CHKMBL; (2) otherwise the household phone list
(SSTHHYL1, by the student's household number, active-flag 'Y' rows): each phone must
start with '+'; numbers with the '+65' prefix are normalised to the local format and
validated with CHKMBL; the first valid household phone is used. Phones that do not
start with '+' or that start with a foreign (non +65) prefix make that row
non-selectable, as do numbers that fail the CHKMBL format check.

**Business Impact:**
- Students without any usable mobile number simply cannot receive the SMS from this
  module (they remain visible but not selectable).
- Only local (+65) numbers are usable for household fallback.

Source: SST876.RPG lines 806-826 (SSPAGR blank -> not selectable; CHKMBL SSPAGR -> YSPAGR, SEL='X') and subroutine GETHHY lines 966-1015 (SETLL/READS SSTHHYL1 by household number + 'Y'; FIRST# IFEQ '+' and INI# IFEQ '+65' -> local, else not selectable, next phone; CHKMBL -> first valid phone selected) and lines 839-842 (no phone found -> row left non-selectable).

---

### BR-013: The Source of the Shown Number Is Displayed Per Row

**Rule:** The subfile shows, per row, which contact the number came from: for the
student's own number, the first character of the phone-source code (01 Student, 02
Father, 03 Mother, 04 Guardian per the source comment); for a household number, a
character derived from the household phone's contact-type flag ('F', 'M', 'G' map to
the 2nd, 3rd, or 4th character position respectively).

Source: SST876.RPG lines 820 (MOVEL SRC,1 YHPTYP), lines 1019-1031 (GETTYP: SHYTYP 'F' -> SRC,2; 'M' -> SRC,3; 'G' -> SRC,4) and source comment lines 1044-1049 (01 Student / 02 Father / 03 Mother / 04 Guardian).

---

### BR-014: Rows Without a Usable Number Are Not Selectable

**Rule:** A subfile row is selectable (the Sel column accepts input) only when a usable
mobile number was resolved for the student (BR-012). Rows without a usable number are
forced to Sel = blank and displayed with a distinct (non-selectable) style; the total
count of selectable rows drives both the SMS balance check (BR-010) and the "no student
selected" validation.

Source: SST876.RPG lines 806-826 and 839-842 (indicator 61 set, SEL = ' ' for non-selectable rows; WCNT incremented only for valid rows), SST876FM.DSPF SCRN3 SEL attribute (N61 normal / 61 protected styling).

---

### BR-015: Sel Column Accepts Only 'X' or Blank; at Least One Student Must Be Selected

**Rule:** On the student selection screen the Sel column accepts 'X' (select this
student) or blank. Any other value is cleared with "Pls use 'X' to select student.".
If the subfile is empty ("There is no record in the browse list. Please check.") or no
row is marked 'X' when Accept is pressed ("There is no student record selected for SMS
to be sent."), the screen stays put.

Source: SST876.RPG lines 655-692 and 737-741 (*IN51 -> ERR,4; WCNT IFEQ 0 -> ERR,9; SEL IFNE 'X' and not blank -> ERR,15 and cleared; ZCNT IFEQ 0 -> ERR,9).

---

### BR-016: Accept Writes One Work-File Row Per Selected Student and Returns OK

**Rule:** Pressing Cmd07 (Accept) on the student screen with at least one 'X' row makes
the program write, for each selected student: (a) a detail row to the session label
work file (WRKLBL) holding the student number, student name, mobile number, class
number, sending school, teacher name, and the lesson start/end times of the
class schedule shown on the screen; and (b) a message row to the session message work
file (WRKFIL) keyed by the student number, holding the two assembled message parts
with that student's own name in the student-name slot. The program then returns
status 'OK' to the controller.

Source: SST876.RPG lines 699-742 (per SEL='X' row: WRITER WRKLBL with YSNUMB/YSNAME/YSPAGR/YCLSNM/YTRNUM/YCJTCT/YCJSTI/YCJETI; MSGNM = student name; WRITER WRKFIL keyed YSNUMB with both text parts; ZCNT = 0 -> ERR,9; MOVEL 'OK' CANCOD).

---

### BR-017: The Controller Sends Only on OK and Always Cleans Up

**Rule:** Before calling SST876 the controller obtains a member name (MBRGET) and
creates that member in the three multi-member session files (WRKLBL, its logical
WRKLBLL1, and WRKFIL) and overrides the files to that member (shared). If SST876
returns status 'OK', the controller calls the SMS sending/logging program SST895,
passing the message-source, message-type, sending-school, source-type, and the two
message text parts. On every exit (send or abort) the controller removes the file
overrides and zeroes the three work members. The internal behaviour of SST895 (how it
uses the work-file rows, how the SMS is actually dispatched and logged) is Unable to
determine from source code (SST895 is not staged).

Source: SST876CL.CLP lines 35-51 (MBRGET, ADDMBR WRKLBL, ADDLFMBR WRKLBLL1, ADDMBR WRKFIL, OVRDBF x3 SHARE(*YES), CALL SST876, IF &CANCOD *NE 'OK' GOTO END, CALL SST895 PARM &MSGSRC &MSGTYP &SCH &REFSRC &MSGTX1 &MSGTX2; END: DLTOVR FILE(*ALL), ZAPMBR x3).

---

### BR-018: Cmd01 (Return) Aborts Without Sending, at Either Screen

**Rule:** Pressing Cmd01 (Return) on the first screen sets the status to 'NK' and ends
SST876; on the student selection screen it returns to the first screen. In both cases
the controller never reaches the SST895 call, so no SMS is sent and no message rows are
created.

Source: SST876.RPG lines 199-202 (KA: MOVEL 'NK' CANCOD, GOTO END) and line 645 (KA on SCRN2 -> GOTO SCR01); SST876CL.CLP line 44 (IF &CANCOD *NE 'OK' skip SST895).

---

### BR-019: The Message Header Carries Source, Type, and Sending School

**Rule:** The message header parameters returned to the controller (and on to SST895)
are fixed: message source '1 ' (meaning "By Class #"), message type 'SCH' (from
school), source type 'C' (customer/student), and the sending school = the class's
school number (the class school, not necessarily the user's default school).

Source: SST876.RPG lines 120-122 (MOVEL '1 ' WMHSRC; MOVEL 'SCH' WMHTYP; MOVEL 'C' WMDSRC) and lines 564-566 (YTRNUM -> OUTSTR, school name from TBLSTR for display).

---

### BR-020: Cmd07 on Screen 1 Adds Class Context and Opens the Student Screen

**Rule:** Accept on the first screen (after all validations pass) resolves the class
context for display and for the Accept processing: the school name, the course unit
code and description, the class actual start/end dates (day/month/year), and the
lesson day, start/end times, and teacher number/name of the class schedule that covers
today's date; when no schedule covers today, the latest schedule row supplies the
teacher number (and times only where it exists). The student selection screen (subfile,
7 visible rows per page) then opens. Cmd05 (screen 1) and Cmd03 (screen 2) open the
class detail program SGM601 for the class at any time.

Source: SST876.RPG lines 563-639 (TBLSTR chain -> school name; SGMCCU chain -> course unit; DAT507 date display; SETLL/READS SGMCLJ for the row with SCJSDT <= WSYSD <= SCJEDT -> day/time/teacher, fallback CHAIN SGMCLJL1 -> teacher; WRITESCRN4, EXFMT SCRN2) and lines 347-350/649-653 (SGM601 calls).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: To Remind New Class Commence] --> B{SGM580 check: type SCH, minimum level 1, program SST876}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Create session work-file members MBRGET/ADDMBR, override WRKLBL, WRKLBLL1, WRKFIL]
    D --> E[SST876: load SMS template 7, resolve user number and default school, current month]
    E --> F[SCRN1: class #, commencement date/time, school contact, message preview]
    F --> G{User action}
    G -- Cmd01 Return --> H[Status NK, no send, controller cleanup]
    G -- Cmd02 Search Class --> I[SGM602 class search scoped to default school] --> F
    G -- Cmd03 or Cmd05 with class --> J[SST862 contact select / SGM601 class detail] --> F
    G -- Enter --> K{Class # present and exists?}
    K -- no --> L[Error 2 or 3, redisplay] --> F
    K -- yes --> M{Class in default school, or user authorised via SGM527?}
    M -- no --> N[Error 1: not authorised for this class] --> F
    M -- yes --> O[Defaults: commencement date from class, time from current-month schedule, fallback latest schedule]
    O --> P1{Date and time pass the format, calendar, range, and operation-hours checks?}
    P1 -- no --> Q1[Error 6, 7, 13, 14, 16, 22, or 23, relevant field highlighted, redisplay] --> F
    P1 -- yes --> P{Template 7 found and active?}
    P -- no --> Q[Error 1 or 18, redisplay] --> F
    P -- yes --> R{School contact phone and name present?}
    R -- no --> S[SST862 contact select, then error 10 or 20 if still missing] --> F
    R -- yes --> T[Build message preview, load student subfile with phone resolution]
    T --> U{Selectable students within SMS balance, and at least one?}
    U -- no --> V[Error 8 balance or 9 no student] --> F
    U -- yes --> W{Cmd07 Accept on screen 1?}
    W -- no --> F
    W -- yes --> X[SCRN2: student selection subfile with class context]
    X -- Cmd01 --> F
    X -- Cmd03 --> Y[SGM601 class detail] --> X
    X -- Enter or Cmd07 --> Z{Sel values only X or blank, list not empty, at least one X?}
    Z -- no --> AA[Error 4, 9, or 15, redisplay] --> X
    Z -- yes and Cmd07 --> AB[Per selected student: WRKLBL detail row + WRKFIL message row, status OK]
    AB --> AC{Controller: status OK?}
    AC -- no --> H
    AC -- yes --> AD[CALL SST895 with message header and texts, then remove overrides and zero work members]
```

Narrative:

1. The user selects the module from the menu. SST876CL performs the SGM580 School User
   check (type 'SCH', minimum level 1). On failure the program ends silently. On success
   it creates the per-session work-file members and overrides the three session files.
2. SST876 loads template 7, opens the first screen. The user enters (or searches) a
   class; the class must exist and, if it is not the user's default school, the user
   must be authorised for it. The commencement date/time default from the class and its
   schedules, and may be changed by the user; every Enter re-validates the values
   (format, year range, calendar existence, new-class and future-date rules, time
   range, same-day time, operation hours; BR-007).
3. The school contact (phone plus name) must exist: it is auto-filled when the school
   has exactly one 'S' SMS contact (MKTSTE), and otherwise the contact selection
   program is offered. The message preview is assembled from template 7. The student
   subfile is loaded with per-student phone resolution; the SMS balance is checked.
4. Cmd07 moves to the student screen. The user marks rows 'X' and presses Cmd07 again:
   one WRKLBL detail row and one WRKFIL message row per selected student are written and
   the status becomes 'OK'. The controller then calls SST895 (send/log) and finally
   removes the overrides and zeroes the work members. Cmd01 at any point aborts without
   sending.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1 | Program ends silently, no screen |
| V-002 | SCRN1 | Class # | Must not be blank | "Please enter a valid class number." |
| V-003 | SCRN1 | Class # | Must exist in the class master | "Class # <number> does not exist !" |
| V-004 | SCRN1 | Class school | If not the default school, SGM527 must authorise the user | "You are not authorised to send sms for this class." |
| V-005 | SCRN1 | Class schedule | At least one schedule row must exist (time default) | "Class Commencement Time is not found, please check the class !" |
| V-006 | SCRN1 | SMS template 7 | Must exist, status 'A' | Error 1 (missing) / "Template Message is not active, not allow to send." |
| V-007 | SCRN1 | School contact phone | Must not be blank (SST862 offered first) | "Contact phone number not found.Pls check SMS school contact file." |
| V-008 | SCRN1 | School contact name | Must not be blank | "Store Name is blank, check School Contac# !" |
| V-009 | SCRN1 | Selectable students | Count must be within the remaining SMS balance (OPTIONE) | "SMS bal qty is not sufficient for this class to send message." |
| V-010 | SCRN1 | Selectable students | At least one student with a usable number | "There is no student record selected for SMS to be sent." |
| V-011 | SCRN2 | Subfile rows | List must not be empty | "There is no record in the browse list. Please check." |
| V-012 | SCRN2 | Sel column | Only 'X' or blank allowed | Row cleared, "Pls use 'X' to select student." |
| V-013 | SCRN2 | Sel column | At least one 'X' on Accept | "There is no student record selected for SMS to be sent." |
| V-014 | SCRN2 | Per-student phone | Student mobile, else household mobile, must pass the mobile format check | Row not selectable (no error text on screen) |
| V-015 | SCRN1 | Commencement Date | Must be a valid calendar date (SGM525, DDMMYYYY) | "Commencement Date must be in DDMMYYYY format." |
| V-016 | SCRN1 | Commencement Date | Year must be within the allowed year range (DAT506; range from the options file) | Year-range message supplied by DAT506 |
| V-017 | SCRN1 | Commencement Date | Must exist in the inventory calendar (INVCAL) | "Class commencement date not found in inventory calendar." |
| V-018 | SCRN1 | Class actual commencement date | Must be >= the system date ("new classes only") | "Class commencement Date must be >= System Date." |
| V-019 | SCRN1 | Commencement Date | Must be >= the system date | "Class commencement Date must be >= System Date." |
| V-020 | SCRN1 | Commencement Time | Must not be blank | "Comme cement lesson time must not be blank." |
| V-021 | SCRN1 | Commencement Time | Must be within 0000-2359 and the minute part <= 59 | "Valid commencement time entered." |
| V-022 | SCRN1 | Commencement Time | If the date is today, the time must be after the current system time | "Time must be > system time, if is commencement date is today." |
| V-023 | SCRN1 | Commencement Time | Must fall within a school operation-hours slot for that day (CHKOPN, SGMOPN/SGMOPD) | "Comme cement lesson time not within operation hour." |
| V-024 | SCRN2 | Student age vs age limit | Age (SST509, 0 without a birth date) below the OPTIONS age limit | No error; the student's own number is bypassed and the household phone list is used (BR-012) |

Note: the commencement date and time fields carry full active validation on every
screen 1 pass (V-015 to V-023, BR-007); date failures highlight the date field and
time failures highlight the time field. The DDS edit words (blank allowed) only gate
input, not the values used.

---

## 7. Data Entities

### Class Master (SGMCLS)

**Purpose:** Register of classes. Read-only. Fields provable from this module's source:
class number (key), class school number, actual commencement date, actual end date,
course unit number. Full layout: Unable to determine from source code (file source is
not staged).

### Class Schedule (SGMCLJ, with latest-row view SGMCLJL1)

**Purpose:** Recurring schedule rows of a class (day, start/end times, teacher, valid
from/to). Read-only. Fields provable from this module's source: class number (key),
schedule start date, schedule end date, start time, end time, teacher number, day code.
The SGMCLJL1 logical supplies the latest row of a class. Full layouts: Unable to
determine from source code.

### Course Unit Master (SGMCCU)

**Purpose:** Register of course units. Read-only. Fields provable: course unit number
(key), course unit code, course unit description. Full layout: Unable to determine from
source code.

### School Master (TBLSTR)

**Purpose:** Register of schools/stores. Read-only. Used to resolve the school name for
display after a class is accepted.

### Student Class Enrolment Listing (SSTMTML2)

**Purpose:** Per-student enrolment rows per class, the source of the student
selection subfile. Read-only. Fields provable: class number (key), student number,
enrolment start date, enrolment end date. Full layout: Unable to determine from
source code.

### Student Master (SSTMSX)

**Purpose:** Student name resolution for listed students. Read-only. Fields provable:
student number (key), student name. Full layout: Unable to determine from source code.

### Student Profile (SSTMST)

**Purpose:** Per-student contact and personal data. Read-only. Fields provable: student
number (key), birth date, student mobile number, phone-source code, household number.
The birth date drives the age used in BR-012 (a student below the OPTIONS age limit is
routed to the household phone list). Full layout: Unable to determine from source code.

### Household Phone List (SSTHHYL1)

**Purpose:** Active phone numbers of a household (fallback when the student's own
number is missing/invalid). Read-only. Fields provable: household number (key with an
active flag), phone number, contact-type flag. Note: an older household master file
(*STHHD) is declared in the source but its file specification is commented out and
replaced by this list (25/11/2022 change). Full layout: Unable to determine from
source code.

### Teacher Master (STCMSX)

**Purpose:** Teacher name resolution for the screen 1 context display. Read-only.
Fields provable: teacher number (key), teacher name. Full layout: Unable to determine
from source code.

### SMS Template Master (MKTSMT)

**Purpose:** SMS message templates. Read-only. Template number 7 is hard-coded as the
text source. Fields provable: template number (key), status ('A' = active), template
text (256 chars with fixed slots). Full layout: Unable to determine from source code.

### School SMS Contact (MKTSTE)

**Purpose:** School-level SMS contact records (phone plus the name appearing in the
SMS). Read by school number (SETLL/READ) in subroutine GETPHN: the 'S' (SMS) rows are
counted and, when exactly one exists, it auto-fills the contact phone and name;
otherwise the SST862 selection program (not staged) resolves the contact. Layout and
content: Unable to determine from source code.

### SMS Options (OPTIONE, OPTIONS)

**Purpose:** OPTIONE (chain key 0183) provides the remaining SMS balance used for the
pre-send check. OPTIONS (chain key 8220, added 24/10/2017) provides the age-limit
value that gates the household phone fallback (BR-012). Full layouts: Unable to
determine from source code.

### Operation Hours (SGMOPN, SGMOPD)

**Purpose:** SGMOPN holds per-school operation periods (validity from/to date, a zero
end date treated as open-ended) and SGMOPD holds the time slots per school and day
code. Read by subroutine CHKOPN during the date/time validation (BR-007, error 23).
Layouts: Unable to determine from source code.

### Inventory Calendar (INVCAL)

**Purpose:** Calendar of valid dates keyed by century plus YYMMDD; each row carries a
day code. Read (CHAIN) during the date validation: the date must exist (BR-007, error
16) and its day code is resolved through the day-code table to the day name shown on
screen 1 and the 3-character code written into the message (BR-009). Layout: Unable to
determine from source code.

### Session Work Files (WRKLBL, WRKLBLL1, WRKFIL)

**Purpose:** Multi-member per-session files. WRKLBL receives one detail row per
selected student; WRKFIL receives one message row per selected student (keyed by
student number, two text parts per row); WRKLBLL1 is the logical over WRKLBL. Created,
overridden, and zeroed by the controller per run. Layouts: Unable to determine from
source code.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on the
screens. Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (type 'SCH', MINLVL=1), called by SST876CL | Available (staged in _SUBPROGRAMS per README) |
| MBRGET | Obtain work-file member name (controller) | Available (staged in _SUBPROGRAMS per README) |
| ADDMBR | Add member to work file (controller) | Available (staged in _SUBPROGRAMS per README) |
| ADDLFMBR | Add member to logical work file (controller) | Available (CTLSRC) |
| ZAPMBR | Zero a work-file member (controller cleanup) | Available (staged in _SUBPROGRAMS per README) |
| SST876 | Main screen program | This module |
| SST895 | SMS sending/logging program (controller, after Accept) | Not found |
| SGM602 | Class search popup (Cmd02, scoped to default school) | Available (staged folder SGM602_Class_Master_Enquiry) |
| SGM601 | Class detail popup (Cmd05 on screen 1, Cmd03 on screen 2) | Available (staged in _SUBPROGRAMS per README) |
| SST862 | School SMS contact selection (Cmd03 screen 1, auto-offer) | Not found |
| SGM527 | School access authority check (cross-school class) | Available (staged in _SUBPROGRAMS per README) |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD<->DMY) | Available (CTLSRC) |
| SGM525 | Calendar-date validity check (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range check (range from the options file) | Available (staged in _SUBPROGRAMS) |
| DAT512 | Century + YYMMDD split for the calendar key | Available (CTLSRC; staged as placeholder) |
| SST509 | Age calculation from birth date (student rows with a birth date) | Available (staged in _SUBPROGRAMS) |
| CHKMBL | Mobile number format validation | Not found |
| GETALP | Numeric-to-alpha conversion (class # in the not-found message) | Available (staged in _SUBPROGRAMS per README) |
| TBLF04 | Table code description lookup (day name of the commencement date, BR-007/BR-009) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMCLS | Read (chain by class number) | Class existence, school, commencement date, course unit; definition not staged |
| SGMCLJ | Read (set/read by class number) | Schedule rows for time default and today's context; definition not staged |
| SGMCLJL1 | Read (chain by class number) | Latest schedule row fallback; definition not staged |
| SGMCCU | Read (chain by course unit number) | Course unit code/description; definition not staged |
| TBLSTR | Read (chain by school number) | School name display; definition not staged |
| STCMSX | Read (chain by teacher number) | Teacher name display; definition not staged |
| SSTMTML2 | Read (set/read by class number) | Student enrolment rows for the subfile; definition not staged |
| SSTMSX | Read (chain by student number) | Student name; definition not staged |
| SSTMST | Read (chain by student number) | Birth date, student mobile, phone source, household number; definition not staged |
| SSTHHYL1 | Read (set/read by household number + flag) | Household phone fallback; definition not staged |
| MKTSMT | Read (chain by template number 7) | SMS text template; definition not staged |
| MKTSTE | Read (set/read by school number, subroutine GETPHN) | School SMS contact; single 'S' contact auto-fills the contact; definition not staged |
| OPTIONE | Read (chain key 0183) | SMS balance; definition not staged |
| OPTIONS | Read (chain key 8220) | Age limit gating the household phone fallback (BR-012); definition not staged |
| SGMOPN / SGMOPD | Read (subroutine CHKOPN) | Operation hours for the time validation (BR-007, error 23); definitions not staged |
| INVCAL | Read (chain by century + YYMMDD) | Calendar existence check and day-code resolution (BR-007/BR-009); definition not staged |
| MENUCTL | Read | Screen header/footer |
| WRKLBL / WRKLBLL1 / WRKFIL | Update (multi-member) | Session work files; definitions not staged |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SST876CL with program type 'SCH', minimum level 1, program name 'SST876' (the program's own name) |
| Access level | Hardcoded as 1 in SST876CL; requires a source change to modify |
| Per-school authority | SGM527 checked when the selected class belongs to a school other than the user's default school (error 1) |
| Internal user number and default school | Resolved by SGM580 in the controller and passed into SST876 as parameters |
| Write authority | SST876 writes only to the per-session work files (WRKLBL/WRKFIL members); the controller creates and zeroes those members |
| SMS balance control | Remaining SMS balance from the options master limits the selectable students (error 8) |
| Audit | The screen notice states all SMS sent will be logged; the logging itself is done by SST895 (Unable to determine from source code) |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 23 elements, 60 characters
each). Messages used by the active code:

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "You are not authorised to send sms for this class." | Cross-school class not authorised (SGM527), or SMS template 7 missing |
| ERR,2 | "Please enter a valid class number." | Class # blank when the screen is processed |
| ERR,3 | "Class #       does not exist !" (class number inserted in the slot) | Entered class not found in the class master |
| ERR,4 | "There is no record in the browse list. Please check." | Subfile has no rows on the student screen |
| ERR,6 | "Commencement Date must be in DDMMYYYY format." | Entered date is not a valid calendar date (SGM525) |
| ERR,7 | "Class commencement Date must be >= System Date." | Class actual commencement date is before today ("new classes only"), or the entered commencement date is before today |
| ERR,8 | "SMS bal qty is not sufficient for this class to send message." | Selectable student count exceeds the remaining SMS balance |
| ERR,9 | "There is no student record selected for SMS to be sent." | No selectable students (screen 1), or no 'X' rows on Accept (screen 2) |
| ERR,10 | "Contact phone number not found.Pls check SMS school contact file." | School contact phone still blank after GETPHN auto-fill / SST862 |
| ERR,12 | " Class Commencement Time is not found, please check the class !" | Class has no schedule row |
| ERR,13 | "Time must be > system time, if is commencement date is today." | Commencement date is today but the time is not after the current system time |
| ERR,14 | "Valid commencement time entered." | Time outside 0000-2359 or the minute part exceeds 59 |
| ERR,15 | "Pls use 'X' to select student." | Sel column holds a value other than 'X' or blank |
| ERR,16 | "Class commencement date not found in inventory calendar." | Entered date does not exist in INVCAL |
| ERR,18 | "Template Message is not active, not allow to send." | SMS template 7 status not 'A' |
| ERR,20 | "Store Name is blank, check School Contac# !" | School contact name still blank after GETPHN auto-fill / SST862 |
| ERR,22 | "Comme cement lesson time must not be blank." | Commencement time blank when the screen is processed |
| ERR,23 | "Comme cement lesson time not within operation hour." | Time not inside a school operation-hours slot (CHKOPN) |

> **Note:** ERR,5 (date not blank), ERR,11 (date between actual start and end), ERR,17
> ("This SMS is only for New Classes"), ERR,19 (date >= class actual start date), and
> ERR,21 (duplicate of ERR,23) are declared but not referenced by the active code;
> their checks are superseded by the rules in BR-007. The year-range message shown by
> the DAT506 check (V-016) is supplied by the options file, not the ERR array.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| SMS sending program not staged | SST895 (the actual SMS sender/logger), SST862 (contact selection), and CHKMBL (phone format check) are called but not in staging. What the SMS physically contains at dispatch, how it is logged, and the exact phone-format rules cannot be documented. | BR-008, BR-012, BR-017 |
| Validation depends on reference data | The date/time validation relies on maintained reference data: the inventory calendar (INVCAL), the operation-hours tables (SGMOPN/SGMOPD), and the options year range (DAT506). A missing calendar row, an unmaintained operation-hours slot, or a narrow year range blocks reminders for that date. | BR-007 |
| Day-of-week slot depends on calendar data | The day-of-week position in the message is filled from the inventory calendar row's day code via the day-code table; if the row exists but its day code is not in the table, the slot stays blank. | BR-009 |
| Hard-coded template | Template number 7 is hard-coded; a missing or deactivated template 7 blocks the whole module with a confusing error (error 1 text is reused for a missing template). | BR-004 |
| Age routing depends on the OPTIONS age limit | The age (SST509, 0 without a birth date) is compared with the age limit in OPTIONS; when the file has no row the limit is 0 and every student whose age is 0 or above uses the own-number path first. The intended limit must therefore be maintained in OPTIONS. | BR-012 |
| Old household master file retired | The *STHHD file specification is commented out and replaced by the household phone list (SSTHHYL1, 25/11/2022). Migration must not resurrect the old file. | BR-012 |
| Work-file based handover | The per-student messages exist only in session work-file members until SST895 processes them; a crash between write and send loses the selection silently (the members are zeroed on exit). | BR-016, BR-017 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in SST876CL. Changing the security threshold requires a programmer to edit and recompile. | BR-002 |
| Database layouts not staged | Only the fields this module touches are known for SGMCLS, SGMCLJ, SSTMTML2, SSTMST, SSTHHYL1, MKTSMT, and the work files. | All |

---

## 12. Considerations for Modernisation

1. **Modernise the date/time validation.** The checks (BR-007) are active but driven by
   legacy helpers and hard-coded reference data (INVCAL, SGMOPN/SGMOPD, the options
   year range); the legacy error texts (ERR,7/13/14/22/23) are awkward (for example
   "Comme cement lesson time must not be blank."). Rebuild the checks on native date
   types with clearer messages.

2. **Keep the day-of-week slot consistent with the calendar.** The slot is filled from
   the inventory calendar row's day code via the day-code table; either keep that data
   path (and its maintenance) documented or derive the day name directly from the date.

3. **Recover or rebuild the SMS chain.** SST895, SST862, and CHKMBL must be located or
   rewritten before any migration can guarantee identical sending and logging behaviour.

4. **Make the template number configurable.** Replacing the hard-coded 7 with a
   configuration value (per school or per module) removes the single point of failure
   in BR-004 and the confusing error reuse.

5. **Replace the work-file handover with a proper transaction.** Storing the selected
   students and texts in a database queue (with status) instead of zeroed-on-exit work
   members would make the send auditable and recoverable.

6. **Document and configure the age-based phone routing.** The age (SST509) and the
   age-limit option (OPTIONS, chain key 8220) drive the household fallback in BR-012;
   the current behaviour (own number bypassed when age < limit, limit 0 when the
   OPTIONS row is missing) should be documented for operations or made configurable.

7. **Replace shared date utilities with built-in date handling.** DATE10, DAT507, and
   the numeric DDMMYYYY/YMD date formats can be replaced by native IBM i RPG IV date
   types.

---

*End of SST876 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SST876CL_To_Remind_New_Class_Commence\SST876FM.DSPF*
*Business rules traced to local staged source: SST876.RPG, SST876CL.CLP, SST876FM.DSPF*
*Document standard: Business View v2 | December 2026*
