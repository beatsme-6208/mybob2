# To Remind Replacement Lesson
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the To Remind
Replacement Lesson module (SST863) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised school user send an SMS reminder to the students of a class
about a replacement (make-up) lesson: the user enters the class number and the replacement
date and time, the system validates the entry against the class master, the school
operation hours, the SMS template, the SMS balance, and lists the students of the class
with a deliverable Singapore (+65) mobile number (the student's own number, or a
household member's number for students below the system household age limit, or a
household member's number as a fallback). The user marks the students to remind and
accepts; the
controller then hands the staged messages to the shared SMS sending program.

**DDS screen references:** SCRN1 (class / replacement lesson input with message preview),
SCRN2 (subfile control: class details plus student list), SCRN3 (student subfile record),
SCRN4 (footer with command-key labels and error line) -- confirmed from local read of
01_SOURCE_FILE\SST863CL_To_Remind_Replacement_Lesson\SST863FM.DSPF.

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

The To Remind Replacement Lesson module ("Send SMS To Remind Replacement Lesson" on
screen) is used when a scheduled class lesson is to be held at a different date and/or
time, and the students of the class must be reminded by SMS.

Screen one (SCRN1) collects: the Class Number (searchable via Cmd02, detail viewable via
Cmd05), the Replacement Date (with the resolved day name shown beside it), the Replacement
Time, and the School Contact number together with the contact Name that will appear in the
SMS (searchable via Cmd03). Below the input area the fully composed SMS text is displayed
so the user can review exactly what will be sent. A note on screen states that all SMS
sent are logged and that the user is responsible for the message contents.

After the input passes validation, the screen advances to the student list (SCRN2/SCRN3):
the class details (school name, course unit, actual commencement and end dates, day and
time, teacher number and name) are shown above a subfile (page size 8 rows, 9-row
capacity) of the students of the class. Each row shows a Sel flag, the student number,
name, student start and end dates, the mobile number to be used, and the "From" source of
that number (Student, Father, Mother, or Guardian). The user keys 'X' in the Sel column to
select a student, then Cmd07 (Accept) to hand the selection to the controller, which
calls the shared SMS sending program.

| Property | Value |
|---|---|
| Module Name | To Remind Replacement Lesson |
| Primary Program | SST863 |
| Controller | SST863CL |
| Screen File | SST863FM (record formats SCRN1, SCRN2, SCRN3, SCRN4) |
| Primary Database Files | SGMCLS (class master), SSTMTML2 (student class enrolment) |
| Related Files | SGMCLJ/SGMCLJL1 (class schedule), SGMCCU (course unit), SSTMSX (student master), SSTMST (student exclusion, purpose not provable), SSTHHYL1 (household phone list), STCMSX (teacher master), MKTSMT (SMS template), MKTSTE (school SMS contact, read by the active GETPHN lookup), INVCAL (inventory calendar), SGMOPN/SGMOPD (school operation hours), TBLSTR (school master), OPTIONE/OPTIONS (SMS balance / age limit), MENUCTL (system control), WRKLBL/WRKLBLL1/WRKFIL (per-run work files) |
| Business Area | Music School Administration -- Student SMS Reminders |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu under the student SMS
reminder area. The exact menu option number was not confirmed from source code. Access
requires a registered School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers To Remind Replacement Lesson |
| 3 | Select the option (menu calls SST863CL) |
| 4 | The controller silently checks the School User registration and access level (SGM580, program type 'SCH', minimum level 1, program name 'SST863') |
| 5 | On success the controller prepares per-run work-file members and opens the input screen (SCRN1) of SST863 |
| 6 | If the check fails, the program ends silently and the user returns to the calling menu |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SST863-User-Stories.md.

- **US-001:** Secure access to the replacement-lesson SMS reminder
- **US-002:** Identify the class (search and detail view)
- **US-003:** Enter and validate the replacement date and time
- **US-004:** Select the school SMS contact
- **US-005:** Preview the composed SMS message
- **US-006:** Review the student list and select students for the reminder
- **US-007:** Accept and send the SMS reminder (controller chain)

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SST863CL) retrieves the IBM i user profile (RTVUSRPRF) and
calls SGM580 (program type 'SCH', minimum access level 1, program name 'SST863') before
launching SST863. SGM580 returns the internal user number (&INNBR) and the user's default
school number (&STRNUM), both of which are passed into the program. If the check fails
(cancel code not 'OK'), the program ends silently with no message.

**Business Impact:**
- Pass: the input screen opens; the default school from SGM580 is used for authority checks.
- Fail: the program exits silently and the user returns to the calling menu.

Source: SST863CL.CLP lines 28-32 (RTVUSRPRF, CALL SGM580 PARM 'SCH' &ASUSR &MINLVL ... 'SST863', IF &CANCOD *NE 'OK' GOTO ENDALL).

---

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1, fixed in the
controller program. It cannot be changed without a source code change and recompile.

Source: SST863CL.CLP line 15 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

---

### BR-003: Class Number Must Be Entered and Must Exist

**Rule:** The Class Number field must not be zero/blank, and the class must exist in the
class master (SGMCLS). If the class does not exist, an error is shown in the form
"Class #       does not exist !" with the entered class number substituted in.

**Business Impact:**
- Fail: the error line shows the message and the Class Number field is highlighted; the user must correct and re-enter.

Source: SST863.RPG lines 243-260 (YCLSNM IFEQ *ZERO -> ERR,2; CHAIN SGMCLS 92 -> not found -> EXSR GETALP builds "Class # nnn does not exist !", ERRMSG/ERRCLS into the error line, indicator 22).

---

### BR-004: User Must Be Authorised for the Class School

**Rule:** The class resolves to a school. If that school differs from the user's default
school (the one returned by SGM580), the shared authority program SGM527 is called with
the user's internal number and the class school; the entry is rejected unless the check
returns 'Y'. When the class school equals the user's default school no extra check is
made.

**Business Impact:**
- Fail: "You are not authorised to send sms for this class." is shown and the Class Number field is highlighted.

Source: SST863.RPG lines 263-283 (STRNUM IFNE INSTR# -> CALL SGM527 PARM INUSR# STRNUM -> OUTCD1; OUTCD1 IFNE 'Y' -> ERR,1, indicator 22; then YTRNUM = STRNUM).

---

### BR-005: Class Search (Cmd02) and Class Detail (Cmd05)

**Rule:** Cmd02 (Search Class #) opens the class master search program SGM602; if a class
is returned it is placed in the Class Number field and the screen revalidates. Cmd05
(View Class Detail) opens the class information popup SGM601 for the entered class and
returns to the screen.

Source: SST863.RPG lines 232-239 (Cmd02: CALL SGM602 PARM INSTR# XTRNUM XCLNUM; XCLNUM not zero -> YCLSNM) and lines 298-301 (Cmd05: CALL SGM601 PARM YCLSNM).

---

### BR-006: School SMS Contact Lookup (Cmd03)

**Rule:** Cmd03 (School Contact #) opens the school SMS contact lookup program SST862 for
the class school. If SST862 returns a contact, the contact phone number and the name that
will appear in the SMS are filled into the School Contact # and Name Appeared in SMS
fields.

Source: SST863.RPG lines 286-295 (Cmd03 when class entered: CALL SST862 PARM YTRNUM ' ' INPHN TSNAMX; INPHN not blank -> WTEPHN, TSNAM).

---

### BR-007: School Contact Lookup and Default Auto-Fill Before Validation

**Rule:** On every Enter the module first runs the school SMS contact lookup (subroutine
GETPHN): it reads the school SMS contact file (MKTSTE) by school number and, when the
school has exactly one contact of type 'S', fills the School Contact # and the Name
Appeared in SMS from it. If both fields are still blank afterwards, the module
automatically calls SST862 once to try to fill them from the school's contact records.
If nothing is returned, the missing values are raised as validation errors (see BR-009).
An older commented-out variant of the lookup (CHAIN MKTSTE by school and phone, source
lines 873-891) is no longer used.

Source: SST863.RPG line 435 (EXSR GETPHN); subroutine GETPHN lines 853-871 (SETLL/READE MKTSTE by school; count 'S' contacts; exactly one -> fill WTEPHN/TSNAM); lines 438-448 (WTEPHN IFEQ *BLANK and TSNAM OREQ *BLANK -> CALL SST862; INPHN not blank -> fill WTEPHN/TSNAM).

---

### BR-008: School Contact Number and Name Are Mandatory

**Rule:** After the auto-fill attempt, the School Contact # must not be blank, and the
Name Appeared in SMS must not be blank. The name is the name that will appear in the SMS
as the contact name of the school.

**Business Impact:**
- Fail (phone): "Contact phone number not found.Pls check SMS school contact file." with the phone field highlighted.
- Fail (name): "Store Name is blank, check School Contac# !" with the phone and name fields highlighted.

Source: SST863.RPG lines 452-462 (WTEPHN IFEQ *BLANK -> ERR,10, indicator 24; TSNAM IFEQ *BLANK -> ERR,20, indicators 24 and 26).

---

### BR-009: Replacement Date Must Be Entered and Valid

**Rule:** The Replacement Date (day/month/year) must not be blank, must be a real calendar
date (shared check SGM525), and must fall within the allowed year range (shared check
DAT506, which writes its own message text into the error line when it rejects the date).

**Business Impact:**
- Fail (blank): "Replacement Date must not be blank !" with the date field highlighted.
- Fail (not a date): "Replacement Date must be in DDMMYYYY format." with the date field highlighted.
- Fail (year range): the message supplied by DAT506 is shown, date field highlighted.

Source: SST863.RPG lines 304-335 (WCANCD IFEQ *ZERO -> ERR,5; DAT507 DMY to YMD; SGM525 -> ERR,6; DAT506 with ERROR passed as parameter -> indicator 23).

---

### BR-010: Replacement Date Must Not Be in the Past

**Rule:** The Replacement Date must be on or after the current system date. A replacement
lesson dated before today is rejected.

**Business Impact:**
- Fail: "Class Replacement Date must be >= System Date." with the date field highlighted.

Source: SST863.RPG lines 338-342 (ZCANCD IFLT WSYSD -> ERR,7, indicator 23).

---

### BR-011: Replacement Date Must Be On or After the Class Actual Start Date

**Rule:** The Replacement Date must be on or after the class actual commencement date
(SCLASD from the class master). A replacement lesson cannot be dated before the class
actually started.

**Note:** The original "between actual start and actual end date" check (error 11) is
present in the source but commented out (see Technical Observations in the Functional
Specification); the current active checks are BR-010 and BR-011 only.

**Business Impact:**
- Fail: "Class Replacement Date must be >= Class Actual Start Date." with the date field highlighted.

Source: SST863.RPG lines 343-349 (ZCANCD IFLT SCLASD -> ERR,19, indicator 23); commented block at lines 352-357 (ERR,11 check inactive).

---

### BR-012: Replacement Date Day Must Exist in the Inventory Calendar

**Rule:** The day of the Replacement Date is resolved through the inventory calendar
(INVCAL, keyed by century and year-month-day). The resulting day code must have a valid
entry in the shared day-of-week table (TBLF04, table 'SZDAYC'); if the date is not found
in the inventory calendar, the entry is rejected. The resolved day name (and code) is
shown beside the date field and later embedded in the SMS.

**Business Impact:**
- Fail: "Class replacement date not found in inventory calendar." with the date field highlighted.

Source: SST863.RPG lines 359-393 (DAT512 century split; CHAIN INVCAL by century+YYMMDD -> N92 -> ERR,16; found -> TBLF04 'SZDAYC' -> WDAYT/WDAYC).

---

### BR-013: Replacement Time Must Be Entered and Well-Formed

**Rule:** The Replacement Time (HHMM) must not be blank, must be greater than 0 and not
greater than 2359, and the minutes part must not exceed 59.

**Business Impact:**
- Fail (blank): "Replacement time must not be blank." with the time field highlighted.
- Fail (out of range or bad minutes): "Invalid replacement time entered." with the time field highlighted.

Source: SST863.RPG lines 396-414 (WCANCT IFEQ 0 -> ERR,12; WCANCT IFLT 0 or ORGT 2359 -> ERR,14; XMINUT IFGT 59 -> ERR,14, indicator 25).

---

### BR-014: Replacement Time Must Be in the Future on the Same Day

**Rule:** If the Replacement Date is today, the Replacement Time must be later than the
current time of day.

**Business Impact:**
- Fail: "Time must be > system time, if is replacement date is today." with the time field highlighted.

Source: SST863.RPG lines 417-423 (ZCANCD IFEQ WSYSD and WCANCT IFLE WTIME -> ERR,13, indicator 25).

---

### BR-015: Replacement Time Must Fall Within the School's Operation Hours

**Rule:** The replacement lesson time must lie within the school's operation hours for
that day of week. The check (subroutine CHKOPN) walks the school's operation-day records
(SGMOPN: day code plus a validity period; a blank end date is treated as open-ended) and,
for the day covering the Replacement Date, checks the day's time slots (SGMOPD keyed by
operation day and day code): the time must be at or after the slot start and before the
slot end.

**Business Impact:**
- Fail: "Replacement lesson time not within operation hour." with the time field highlighted.

Source: SST863.RPG lines 425-431 (EXSR CHKOPN; *IN86 IFEQ '0' -> ERR,17) and subroutine CHKOPN lines 906-940 (SETLL SGMOPN by school; STRNDT 0 -> 99999999; ZCANCD in range -> SETLL/READE SGMOPD by day; WCANCT >= SOPSTI and < SOPETI -> SETON 86).

---

### BR-016: SMS Template Number 3 Is Hard-Coded and Must Be Active

**Rule:** The SMS text is taken from SMS message template number 3, a number hard-coded in
the program (it was template 6 before the 110810 change). The template must exist and its
status must be 'A' (active); otherwise sending is not allowed. The template text (up to
256 characters used) is split into a fixed prefix, a name area (characters 6-49 where the
student name is substituted), and the fixed message body.

**Business Impact:**
- Fail (missing or not active): the error line is shown and the user must fix the template
  in the SMS template maintenance area. (The missing-template path loads error entry 1,
  whose text in the source table is the authorisation message -- see Error Messages and
  Technical Observations.)

Source: SST863.RPG lines 184-229 (WMTNUM = 3 hard-coded; CHAIN MKTSMT -> not found -> ERR,1; SMTSTS IFNE 'A' -> ERR,18) and template split lines 86-105 (MSG01 = 1-5, MSGNM = 6-49, MSG02 = 50-256).

---

### BR-017: The SMS Is Personalised Per Student

**Rule:** The composed message embeds, in the template's reserved positions: the
Replacement Date (DD/MM/YYYY), the day name, the Replacement Time (HH:MM), the school
contact phone number, the contact/store name (with the school name prefixed since 021213
because the sender identifier changed to the sender number), and, per student, the
student's name in the name area (characters 6-49). The full message is displayed on
screen before any student selection, and a per-student copy is written for each selected
student.

Source: SST863.RPG lines 482-508 (date/day/time/phone/store name moved into MSGTX2 subfields MSGDD..MSGTEL, TSCHM; WMHTXT assembled = MSG01 + MSGNM + MSGTX2) and lines 689-699 (per selected student: WTXT = MSG01 + student name + MSGTX2, written to WRKFIL).

---

### BR-018: Only Currently Enrolled Students of the Class Are Listed

**Rule:** The student list is built from the student class enrolment records of the
entered class (SSTMTML2, keyed by class number). A student is skipped (not listed) when:
(a) the enrolment start and end dates are equal, or (b) the enrolment end date is not zero
and is before today (the student's period in the class has ended), or (c) the enrolment
start date is after today (a future enrolment -- rule added 250815: "Skip future start
date students (> sys date)").

**Business Impact:**
- Students whose enrolment ended (or starts in the future) never appear in the list and are never reminded.

Source: SST863.RPG subroutine LDSFLE lines 720-849 (SETLL SSTMTML2 by class; skip conditions lines 735-743, including the 250815 SSMCSD IFGT WSYSD skip).

---

### BR-019: Students Found in the SSTMST File Cannot Be Selected

**Rule:** For each listed student, the module chains the file SSTMST by student number.
If a record is found, the row is shown but cannot be selected (the Sel flag is forced to
blank and the row is marked unselectable). The business purpose of SSTMST is Unable to
determine from source code (file and context give no name or description).

**Business Impact:**
- Such students appear in the list but are excluded from the SMS count and cannot receive the reminder.

Source: SST863.RPG lines 765-769 (YSNUMB CHAIN SSTMST 98; 98 DO -> SETON 61 CanNotSel, SEL = ' ').

---

### BR-020: A Student's Own Mobile Number Must Be a Valid Singapore Number

**Rule:** Students below the household age limit (system option 'CTLQAL' field 52,
compared against the age computed by SST509 from the student's birth date) skip this
check entirely and go straight to the household number fallback (see BR-021). For the
remaining students, the student's mobile number (SSPAGR from the enrolment record) is
used when it is present and starts with the Singapore country prefix '+65'; the prefix is
stripped for storage and the remainder must pass the shared mobile number validity check
(CHKMBL). A blank number, or a number with any other prefix (e.g. other '+xx'), makes the
student's own number unusable.

Source: SST863.RPG lines 771-777 (SSBDAT not zero -> CALL SST509 PARM SSBDAT/WSYSD/AGE); lines 780-783 (AGE IFLT WAGEL -> unselectable, jump to household loop); lines 785-816 (SSPAGR blank -> unselectable; MOVEL SSPAGR HPHONE; FIRST# IFEQ '+' and INI# IFEQ '+65' -> PHONE = APPHONE; else unselectable; CALL CHKMBL -> invalid -> unselectable, else SEL='X', YHPTYP = 'Student', count increased).

---

### BR-021: Household Mobile Numbers Are the Fallback (Father / Mother / Guardian)

**Rule:** When the student's own number is not usable, or the student is below the
household age limit, the module searches the household phone list (SSTHHYL1, keyed by
the student's household number) and tries each household phone entry in sequence. The
first entry that starts with '+65' and passes the CHKMBL validity check becomes the
student's number, and the row's "From" column shows the relationship: Father, Mother, or
Guardian (per the entry type F/M/G). If no household entry is valid, the student remains
unselectable.

**Note:** Since 251122 the household read uses SSTHHYL1; the earlier read of the household
master (*STHHD) is commented out in the source.

Source: SST863.RPG lines 780-783 (young student -> household loop) and lines 823-835 (unselectable row -> EXSR GETHHY) and subroutine GETHHY lines 958-998 (SETLL SSTHHYL1 by household; '+65' filter; CHKMBL; first valid -> YSPAGR, SEL='X', YHPTYP via GETTYP lines 1002-1014 F->'Father', M->'Mother', G->'Guardian', count increased).

---

### BR-022: The SMS Balance Must Cover All Selectable Students

**Rule:** After the student list is built, the number of selectable students (those with
a usable phone) is compared with the SMS balance quantity read at startup from the
options record 0183 (field 103 of OPTIONE). If the selectable count exceeds the balance,
sending is blocked and the user returns to the input screen.

**Business Impact:**
- Fail: "SMS bal qty is not sufficient for this class to send message." is shown on the error line.

Source: SST863.RPG lines 145-147 (CHAIN OPTIONE 0183 -> WBALN = field 103; not found -> 0) and lines 520-525 (WCNT IFGT WBALN -> ERR,8, GOTO SCR01).

---

### BR-023: At Least One Selectable Student Is Required

**Rule:** If the class has no selectable student at all (no valid phone found), the error
"There is no record selected for SMS to be sent." is shown and the user returns to the
input screen. On the student screen, the same error is shown when no row is marked 'X'
for Accept.

Source: SST863.RPG lines 528-531 (WCNT IFEQ 0 -> ERR,9, GOTO SCR01), lines 634-637 and 662-665 (SCR02: WCNT/ZCNT IFEQ 0 -> ERR,9, GOTO SCR02), lines 708-711 (Accept path: ZCNT IFEQ 0 -> ERR,9).

---

### BR-024: The Sel Column Accepts Only 'X' or Blank

**Rule:** In the student subfile the Sel column accepts 'X' (select this student for the
SMS) or blank. Any other value is cleared on the row and the message "Pls use 'X' to
select student." is shown on the next screen pass.

Source: SST863.RPG lines 640-655 (per-row loop: SEL IFEQ 'X' -> count; SEL IFNE ' ' -> ERR,15, SEL cleared, UPDAT SCRN3).

---

### BR-025: The Student List Is Empty-Checked and Pageable

**Rule:** If the class has no listed students at all, "There is no record in the browse
list. Please check." is shown on the student screen. The subfile pages 8 rows at a time
(page size 9) and supports roll keys; Cmd03 on the student screen opens the class detail
popup (SGM601) again.

Source: SST863.RPG lines 628-631 (*IN51 IFEQ '0' -> ERR,4, GOTO SCR02); SST863FM.DSPF SFLSIZ(0009) SFLPAG(0008), ROLLUP(03) (line 121-124); Cmd03 handler lines 622-626 (CALL SGM601).

---

### BR-026: Accept (Cmd07) Stages One Work Record per Selected Student

**Rule:** Pressing Cmd07 (Accept) after all validations pass makes the program scan the
subfile; for every row marked 'X' it writes: (a) a work record (WRKLBL) holding the
student number, student name, phone number, class number, school number, teacher name,
and the class start and end times; and (b) a message work record (WRKFIL) keyed by
student number holding the per-student composed SMS text. If, after the scan, nothing was
selected the error of BR-023 is shown. On success the program returns status 'OK' to the
controller.

Source: SST863.RPG lines 667-714 (Cmd07 path: per SEL='X' row WRITERWRKLBL fields WSNUMB/WSNAME/WSADD1 phone/WSPOST class/WTRNUM school/WSADD2 teacher/WGUNUM start/WGCNUM end; WRITERWRKFIL WFKYF1 = student no., WFDAF1 = per-student message; ZCNT IFEQ 0 -> ERR,9; else MOVEL 'OK' CANCOD).

---

### BR-027: The Controller Sends the SMS Only After a Successful Accept

**Rule:** The controller (SST863CL) calls the shared SMS sending program SST895 only when
SST863 returns status 'OK', passing the message-source, message-type, reference, school,
and the two message-text variables. When the user presses Cmd01 (Return) at the input
screen, SST863 returns a non-'OK' status and SST895 is never called. The internal
behaviour of SST895 (the actual transmission and logging) is Unable to determine from
source code (SST895 is not staged).

Source: SST863CL.CLP lines 42-46 (CALL SST863 ...; IF &CANCOD *NE 'OK' GOTO END; CALL SST895 PARM(&MSGSRC &MSGTYP &SCH &REFSRC &MSGTX1 &MSGTX2)); SST863.RPG lines 210-213 (Cmd01 -> CANCOD 'NK', GOTO END).

---

### BR-028: Per-Run Work Members Are Prepared, Cleaned, and Re-Cleared

**Rule:** Before SST863 starts, the controller obtains a unique work member name (MBRGET),
creates members in the three multi-member work files WRKLBL, WRKLBLL1 (logical over
WRKLBL) and WRKFIL (ADDMBR / ADDLFMBR), and overrides those files to the new member with
share. SST863 itself deletes any leftover records it finds in the work files at start
(protection against a previous interrupted run). On exit the controller removes all file
overrides and zeroes the three members (ZAPMBR). No permanent database file is written by
this module apart from the work-file staging used by the SMS chain.

Source: SST863CL.CLP lines 35-41 (MBRGET, ADDMBR, ADDLFMBR, ADDMBR, OVRDBF x3 SHARE(*YES)) and lines 48-51 (END: DLTOVR FILE(*ALL), ZAPMBR x3); SST863.RPG lines 166-178 (start: SETLL *LOVAL / READ / DELETR loops over WRKLBLL1 and WRKFIL).

---

### BR-029: The Screen States That All SMS Are Logged and the User Owns the Content

**Rule:** The input screen displays a fixed notice: "Note : Please be reminded that all
SMS sent will be logged. You are responsible for the message contents sent." The message
preview line is displayed before any selection so the user can review the exact text.

Source: SST863FM.DSPF lines 40-45 (note text, two lines, pink colour) and line 48 (WMHTXT 240A output at row 5); SST863.RPG lines 180/515 (message display indicator 81 switched off at start, on after the message is composed).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: To Remind Replacement Lesson] --> B{SGM580 School User check, type SCH, minimum level 1, program SST863}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Controller: create work members WRKLBL / WRKLBLL1 / WRKFIL, override files]
    D --> E[SST863: clear leftover work records, load SMS template 3, read SMS balance]
    E --> F[SCRN1: enter Class #, Replacement Date/Time, School Contact]
    F --> G{Cmd01 Return?}
    G -- yes --> H[Status NK, end, controller skips send]
    G -- no --> I{Template 3 exists and active?}
    I -- no --> J[Error line, redisplay] --> F
    I -- yes --> K{Class # entered and exists in class master?}
    K -- no --> J
    K -- yes --> L{Class school equals default school or SGM527 authorises user?}
    L -- no --> J
    L -- yes --> M{Replacement date present, valid, today or later, on/after class start, day found in inventory calendar?}
    M -- no --> J
    M -- yes --> N{Replacement time present, well formed, future if today, within school operation hours?}
    N -- no --> J
    N -- yes --> O{School contact filled via GETPHN then SST862 auto-fill, phone and name present}
    O -- no --> J
    O -- yes --> P[Compose full SMS text, display preview, load student subfile]
    P --> Q{Selectable students within SMS balance and at least one?}
    Q -- no --> J
    Q -- yes --> R[SCRN2: class details plus student list, Sel X to select]
    R --> S{Sel values valid, at least one X?}
    S -- no --> T[Clear invalid Sel / show error, redisplay] --> R
    S -- yes, Cmd07 Accept --> U[Write work records per selected student, status OK]
    S -- Cmd01 --> V[Back to SCRN1]
    U --> W[Controller calls SST895 to send SMS]
    W --> X[Cleanup: remove overrides, zero work members]
```

Narrative:

1. The user selects the module from the menu. SST863CL performs the SGM580 School User
   check (type 'SCH', minimum level 1, program name 'SST863'). On failure the program
   ends silently. On success it prepares the per-run work members and calls SST863,
   passing the internal user number, the default school, and the message-header
   variables.
2. SST863 clears any leftover work-file records, loads SMS template number 3 (hard-coded),
   reads the SMS balance quantity, and opens the input screen. The user enters (or
   searches) the class, the replacement date and time, and the school SMS contact; each
   Enter re-runs the full validation chain (BR-003 to BR-022).
3. When validation passes, the full SMS text is displayed as a preview and the student
   list is built: currently enrolled students of the class, each resolved to a usable
   +65 mobile number (own number, or the household list directly for students below the
   household age limit, or household Father/Mother/Guardian fallback), with SSTMST-listed
   students marked unselectable.
4. The user marks students with 'X' and presses Cmd07 (Accept). The program stages one
   work record and one per-student message record for each selected student and returns
   status 'OK'. The controller then calls SST895 (shared SMS sender) and cleans up the
   work members.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1, program 'SST863' | Program ends silently, no screen |
| V-002 | SCRN1 | SMS template | Template 3 exists and status 'A' | Error line (entry 1 / entry 18 text), redisplay |
| V-003 | SCRN1 | Class Number (every Enter) | Not zero, exists in class master SGMCLS | "Please enter a valid class number." / "Class # nnn does not exist !" |
| V-004 | SCRN1 | Class Number (when class school differs from default) | User authorised for the class school (SGM527) | "You are not authorised to send sms for this class." |
| V-005 | SCRN1 | Replacement Date (every Enter) | Not blank | "Replacement Date must not be blank !" |
| V-006 | SCRN1 | Replacement Date | Valid calendar date (SGM525) | "Replacement Date must be in DDMMYYYY format." |
| V-007 | SCRN1 | Replacement Date | Within allowed year range (DAT506) | Message supplied by DAT506 |
| V-008 | SCRN1 | Replacement Date | On or after system date | "Class Replacement Date must be >= System Date." |
| V-009 | SCRN1 | Replacement Date | On or after class actual start date | "Class Replacement Date must be >= Class Actual Start Date." |
| V-010 | SCRN1 | Replacement Date | Day found in inventory calendar with valid day table entry (TBLF04 'SZDAYC') | "Class replacement date not found in inventory calendar." |
| V-011 | SCRN1 | Replacement Time | Not blank | "Replacement time must not be blank." |
| V-012 | SCRN1 | Replacement Time | 0 < time < 2359 and minutes <= 59 | "Invalid replacement time entered." |
| V-013 | SCRN1 | Replacement Time | Later than current time when date is today | "Time must be > system time, if is replacement date is today." |
| V-014 | SCRN1 | Replacement Time | Within school operation hours for that day (SGMOPN/SGMOPD) | "Replacement lesson time not within operation hour." |
| V-015 | SCRN1 | School Contact # | Not blank after auto-fill attempt (SST862) | "Contact phone number not found.Pls check SMS school contact file." |
| V-016 | SCRN1 | Name Appeared in SMS | Not blank after auto-fill attempt | "Store Name is blank, check School Contac# !" |
| V-017 | SCRN1 | Selectable student count | Within SMS balance quantity (OPTIONE record 0183) | "SMS bal qty is not sufficient for this class to send message." |
| V-018 | SCRN1 | Selectable student count | At least one student with a usable phone | "There is no record selected for SMS to be sent." |
| V-019 | SCRN2 | Student subfile | At least one listed student | "There is no record in the browse list. Please check." |
| V-020 | SCRN2 | Sel column | Only 'X' or blank allowed | Row cleared, "Pls use 'X' to select student." |
| V-021 | SCRN2 | Selection on Accept | At least one row marked 'X' | "There is no record selected for SMS to be sent." |
| V-022 | Controller | Accept result | Status must be 'OK' | Controller ends without calling the SMS sender |

---

## 7. Data Entities

### Class Master (SGMCLS)

**Purpose:** Register of classes. Read-only. Used to validate the entered class and to
resolve the class school (used for authority checks, contact lookup, operation hours),
the course unit number, and the actual commencement and actual end dates. Full layout:
Unable to determine from source code (file source is not staged).

### Class Schedule (SGMCLJ, logical SGMCLJL1)

**Purpose:** Schedule rows per class. Read sequentially by class number to find a schedule
row whose period covers today; that row supplies the teacher number, day code, start and
end times shown in the student-screen header. The logical SGMCLJL1 is chained to resolve
the teacher number as well. Full layout: Unable to determine from source code.

### Student Class Enrolment (SSTMTML2)

**Purpose:** The primary listing source: enrolment of students in the class, read by class
number. Fields used: student number, student name, enrolment start and end dates, mobile
phone, birth date, household number. Full layout: Unable to determine from source code.

### Student Master (SSTMSX)

**Purpose:** Current student names; chained by student number to refresh the name shown in
the list (the enrolment name is used when no master record is found). Full layout: Unable
to determine from source code.

### Student Exclusion File (SSTMST)

**Purpose:** Chained by student number; a found record makes the student row unselectable.
Business purpose: Unable to determine from source code.

### Household Phone List (SSTHHYL1)

**Purpose:** Household phone entries keyed by household number, used as the fallback phone
source when the student's own number is unusable. Fields used: household phone number and
entry type (F/M/G -> Father/Mother/Guardian shown as the "From" source). Full layout:
Unable to determine from source code.

### SMS Template (MKTSMT)

**Purpose:** SMS message templates. Template number 3 (hard-coded in this module) is
loaded; its text (up to 256 characters used) and status ('A' = active) are required. Full
layout: Unable to determine from source code.

### School SMS Contact (MKTSTE)

**Purpose:** School SMS contacts. Read in active code: on every Enter the subroutine
GETPHN scans the file by school number and, when the school has exactly one contact of
type 'S', fills the contact fields; when both fields are still blank the external lookup
SST862 is also called. An older commented-out variant of the lookup (CHAIN by school and
phone, source lines 873-891) is no longer used. Full layout: Unable to determine from
source code.

### Inventory Calendar (INVCAL)

**Purpose:** Calendar keyed by century and year-month-day; used to confirm the replacement
date exists in the calendar and to obtain the day code for the day-name lookup. Full
layout: Unable to determine from source code.

### School Operation Days (SGMOPN) and Operation Details (SGMOPD)

**Purpose:** Per-school operation-day records (SGMOPN: day code, validity start and end
date, blank end treated as open-ended) and per-day time slots (SGMOPD: slot start and end
time). Used by the operation-hours check. Full layouts: Unable to determine from source
code.

### Teacher Master (STCMSX)

**Purpose:** Teacher names; chained by teacher number to display the teacher name in the
student-screen header. Full layout: Unable to determine from source code.

### Course Unit (SGMCCU)

**Purpose:** Course unit names and descriptions; chained by the class course unit number
to display in the student-screen header. Full layout: Unable to determine from source code.

### School Master (TBLSTR)

**Purpose:** Register of schools/stores. Read-only; the class school is chained here to
display the school name in the student-screen header.

### Options (OPTIONE, OPTIONS)

**Purpose:** OPTIONE record 0183 supplies the SMS balance quantity (field 103). OPTIONS
(key 'CTLQAL') supplies the household age-limit value (field 52) used to route students
below that age straight to the household phone list (BR-020/BR-021). Full layouts:
Unable to determine from source code.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on the
screens. Read-only.

### Work Files (WRKLBL, WRKLBLL1, WRKFIL)

**Purpose:** Per-run multi-member staging files. WRKLBL holds one metadata record per
selected student; WRKFIL holds one composed SMS text per selected student. Members are
created, overridden, and zeroed by the controller (see BR-028). Definitions: Unable to
determine from source code.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (type 'SCH', MINLVL=1, PRGNM 'SST863'), called by SST863CL | Available (SCSRC) |
| SST863 | Main screen program | This module |
| MBRGET | Obtain unique work-file member name (controller) | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Add member to the work files (controller) | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | Add member to the logical work file WRKLBLL1 (controller) | Available (staged in _SUBPROGRAMS) |
| SST895 | Shared SMS sending program (controller, only after status 'OK') | Not found |
| ZAPMBR | Zero the work-file members (controller cleanup) | Available (staged in _SUBPROGRAMS) |
| SGM602 | Class master search popup (Cmd02) | Available (staged, own folder SGM602_Class_Master_Enquiry) |
| SGM601 | Class information detail popup (Cmd05, and Cmd03 on the student screen) | Available (staged in _SUBPROGRAMS) |
| SST862 | School SMS contact lookup (Cmd03 and auto-fill) | Not found |
| SGM527 | School access authority check (class school vs user) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Calendar date validation (replacement date) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Date year-range validation (writes its own message) | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| DAT512 | Century / YYMMDD split for the calendar key | Available (staged in _SUBPROGRAMS) |
| TBLF04 | Shared table lookup (day-of-week table 'SZDAYC') | Available (staged in _SUBPROGRAMS) |
| GETALP | Numeric to alphabetic conversion (error message text) | Available (staged in _SUBPROGRAMS) |
| CHKMBL | Mobile number validity check (student and household numbers) | Not found |
| SST509 | Age calculation (active call, per listed student, for the household age-limit routing) | Available (staged in _SUBPROGRAMS) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMCLS | Read (chain by class) | Class validation, school, course unit, actual dates; definition not staged |
| SGMCLJ | Read (SETLL by class) | Schedule row covering today: teacher, day, times; definition not staged |
| SGMCLJL1 | Read (chain) | Teacher number resolution; definition not staged |
| SGMCCU | Read (chain) | Course unit name/description; definition not staged |
| SSTMTML2 | Read (SETLL by class) | Primary student listing source; definition not staged |
| SSTMSX | Read (chain) | Current student name; definition not staged |
| SSTMST | Read (chain) | Unselectable-student flag; purpose not provable; definition not staged |
| SSTHHYL1 | Read (SETLL by household) | Household phone fallback; definition not staged |
| STCMSX | Read (chain) | Teacher name; definition not staged |
| MKTSMT | Read (chain by template 3) | SMS template text and status; definition not staged |
| MKTSTE | Read (SETLL/READE by school, subroutine GETPHN, on every Enter) | School SMS contact; definition not staged |
| INVCAL | Read (chain by date) | Calendar existence check and day code; definition not staged |
| SGMOPN | Read (SETLL by school) | Operation-day validity period; definition not staged |
| SGMOPD | Read (SETLL by day + day code) | Operation time slots; definition not staged |
| TBLSTR | Read (chain by school) | School name in the screen header; definition not staged |
| OPTIONE | Read (chain key 0183) | SMS balance quantity (field 103); definition not staged |
| OPTIONS | Read (chain key 'CTLQAL') | Household age limit (field 52) -- used for the young-student routing; definition not staged |
| MENUCTL | Read (chain key 1) | Screen header/footer; definition not staged |
| WRKLBL | Write (one record per selected student) | Work staging; member per run; definition not staged |
| WRKLBLL1 | Read at start (leftover cleanup); logical over WRKLBL | Member per run; definition not staged |
| WRKFIL | Write (one message record per selected student); read at start | Member per run; definition not staged |
| SST863FM | Display file (SCRN1..SCRN4) | Screen layouts, staged |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SST863CL with program type 'SCH', MINLVL=1, PRGNM 'SST863' |
| Access level | Hardcoded as 1 in SST863CL; requires a source change to modify |
| Per-school authority | SGM527 checks the user against the class school only when the class school differs from the user's default school returned by SGM580; failure shows "You are not authorised to send sms for this class." |
| Internal user number | Resolved by SGM580 and passed in as a parameter (&INNBR -> INUSR#) |
| Default school | Resolved by SGM580 and passed in (&STRNUM -> INSTR#); used as the authority baseline and as the SGM602 search input |
| Write authority | Only the per-run work files (WRKLBL, WRKFIL) are written; no permanent master file is updated |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |
| Audit note | Screen notice states all SMS are logged (logging is performed by the SMS chain; SST895 not staged, so the logging mechanism is Unable to determine from source code) |

---

## 10. Error Messages

All error messages are held in a dedicated error table inside the source (the ERR table,
20 entries of 68 characters, maintained as the "ERR" text block at the end of the
SST863.RPG source); each "MOVEL ERR,n" loads entry n onto the error line of the current
screen. A second small table (SRC, 4 entries) holds the phone-source labels Student /
Father / Mother / Guardian shown in the "From" column.

| ID | Message Text (as in source) | When Shown |
|---|---|---|
| ERR,1 | "You are not authorised to send sms for this class." | SGM527 rejects the class school. Note: the template-not-found paths (lines 218 and 470) also load ERR,1, so a missing template currently displays this same text (see Known Gaps) |
| ERR,2 | "Please enter a valid class number." | Class Number is zero/blank |
| ERR,3 | "Class #       does not exist !" | Entered class not found in the class master (the class number is substituted into the blank by GETALP) |
| ERR,4 | "There is no record in the browse list. Please check." | The class has no listed students on the student screen |
| ERR,5 | "Replacement Date must not be blank !" | Replacement Date not entered |
| ERR,6 | "Replacement Date must be in DDMMYYYY format." | SGM525 rejects the date |
| ERR,7 | "Class Replacement Date must be >= System Date." | Replacement Date earlier than today |
| ERR,8 | "SMS bal qty is not sufficient for this class to send message." | Selectable student count exceeds the SMS balance quantity |
| ERR,9 | "There is no record selected for SMS to be sent." | No selectable student at all, or no row marked 'X' on the student screen (including Accept) |
| ERR,10 | "Contact phone number not found.Pls check SMS school contact file." | School Contact # still blank after the auto-fill attempt |
| ERR,11 | "Replacement Date must be between actual start and actual end Date." | Declared in the table but only referenced by commented-out code (lines 352-357); not shown in active code |
| ERR,12 | "Replacement time must not be blank." | Replacement Time not entered |
| ERR,13 | "Time must be > system time, if is replacement date is today." | Replacement Date is today and the time is not after the current time |
| ERR,14 | "Invalid replacement time entered." | Time out of the 1-2359 range, or minutes part greater than 59 |
| ERR,15 | "Pls use 'X' to select student." | A subfile row holds a Sel value other than 'X' or blank |
| ERR,16 | "Class replacement date not found in inventory calendar." | Replacement date not found in INVCAL (or day table lookup failed) |
| ERR,17 | "Replacement lesson time not within operation hour." | Replacement time outside the school's operation hours for that day |
| ERR,18 | "Template Message is not active, not allow to send." | Template 3 exists but its status is not 'A' |
| ERR,19 | "Class Replacement Date must be >= Class Actual Start Date." | Replacement Date earlier than the class actual commencement date |
| ERR,20 | "Store Name is blank, check School Contac# !" | Name Appeared in SMS still blank after the auto-fill attempt |

The DAT506 year-range message is written by DAT506 itself into the error line, not from
this table.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| SMS sender not staged | SST895 (the shared SMS sending/logging program called by the controller) is not in staging. Transmission, logging, and delivery-failure behaviour cannot be documented. | BR-027 |
| Contact lookup not staged | SST862 (school SMS contact lookup, Cmd03 and auto-fill) is not staged; its search criteria and layout are unknown. | BR-006, BR-007, BR-008 |
| Mobile validator not staged | CHKMBL (mobile number validity check) is not staged; the exact validation rules for a "valid" number beyond the +65 prefix filter are unknown. | BR-020, BR-021 |
| Hard-coded template number | The SMS wording comes from template 3, hard-coded in the program. Any wording change must be made in the SMS template maintenance area under number 3, or the program must be recompiled if the number changes. | BR-016 |
| Missing template shows wrong text | The template-not-found paths load error entry 1, whose text is the authorisation message; users will see "You are not authorised..." when the real problem is a missing template. The not-active case (entry 18) has the correct text. | BR-016 |
| SSTMST purpose unknown | Students found in SSTMST are silently unselectable; the business meaning of this file cannot be determined from source code. | BR-019 |
| Age-limit value drives selection | The household age limit (OPTIONS 'CTLQAL' field 52) is read at startup and used in active code: students below it skip their own number and are only selectable when a valid +65 household number is found. Business should confirm the configured value and the intended behaviour. | BR-020, BR-021 |
| Age program not staged | SST509 computes the student age for the age-limit routing but is not staged; the exact age calculation convention (date convention, rounding) is Unable to determine from source code. | BR-020 |
| Old GETPHN variant left in source | The commented-out older contact lookup (CHAIN MKTSTE by school and phone, lines 873-891) sits below the active GETPHN; safe to delete during modernisation. | BR-007 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in SST863CL. Changing the security threshold requires a programmer to edit and recompile. | BR-002 |
| Database layouts not staged | None of the physical file definitions used by this module are staged; only the fields this module touches are known. | All listing rules |

---

## 12. Considerations for Modernisation

1. **Make the template number configurable.** Replace the hard-coded template 3 (and the
   hard-coded prefix/name-area/body split of its text) with a template selection or
   template-driven placeholder model so wording changes never require recompilation.

2. **Fix the missing-template error text.** Route the template-not-found paths to a
   dedicated error entry ("template not found") instead of reusing the authorisation text.

3. **Recover or rebuild the SMS chain.** SST895, SST862, and CHKMBL must be located or
   rewritten before any migration can guarantee identical SMS behaviour, contact lookup,
   and phone validation.

4. **Clarify SSTMST.** The silent unselectable-student flag depends on a file whose
   business purpose is not documented anywhere in the staged source; confirm its intended
   use (possible SMS suppression list) and document it.

5. **Make the household age limit explicit.** The age-limit routing (OPTIONS 'CTLQAL'
   field 52, SST509 age, household-list-only for younger students) is active code;
   document the configured value and the intended business behaviour, or make the limit
   configurable per school.

6. **Replace shared date and table utilities with built-in handling.** DATE10, DAT507,
   SGM525, DAT506, DAT512, and TBLF04 can be replaced by native IBM i date types and a
   configuration table for day names and operation hours.

7. **Clean up the commented-out code blocks** (between-start/end date check, old GETPHN
   variant, old *STHHD household read, old WFIRST-gated contact structure, old
   template-6 / message-assembly lines) before using the staged copy as a rebuild
   baseline.

---

*End of SST863 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SST863CL_To_Remind_Replacement_Lesson\SST863FM.DSPF*
*Business rules traced to local staged source: SST863.RPG, SST863CL.CLP, SST863FM.DSPF*
*Document standard: Business View v2 | December 2026*
