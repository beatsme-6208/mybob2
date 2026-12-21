# To Inform Teacher On MC
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
To Inform Teacher On MC module (SST861) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration
or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable
to determine from source code" indicate areas where the source does not provide
sufficient evidence to make a definitive claim.

The module lets an authorised school user inform the teacher's students (by SMS) that
a class has been cancelled (MC) and when the class will resume. The user selects the
class, states the class cancel date and time and the class resume date and time
(both defaulted from the class schedule, both editable), resolves the school SMS
contact (the "name appeared in SMS" and the phone shown to students), reviews the
list of students of the class whose enrolment covers the cancel date, adjusts the
selection, and on Accept the selected students and the fully assembled message are
handed to the shared SMS sending program (SST895, called by the CL controller). A
hardcoded SMS template (template number 2) carries the message wording; the program
substitutes the teacher name, cancel date/day/time, resume date/time, school contact
name, and contact phone into the template text.

**DDS screen references:** SCRN1 (class / cancel / resume / contact entry, message
preview), SCRN3 (student subfile row), SCRN2 (subfile control with class header),
SCRN4 (overlay: error line, command keys) -- confirmed from local read of
01_SOURCE_FILE\SST861CL_To_Inform_Teacher_On_MC\SST861FM.DSPF. The RPG opens the
display file under the name SST861FMCF.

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

The To Inform Teacher On MC module (screen shows "SST861" on the entry screen and
"SST861-2" on the selection screen) is a two-stage screen flow:

1. **Stage 1 (SCRN1):** the user enters the Class # (Cmd02 searches the class master),
   the Class Cancel Date and Class Cancel Time (defaulted to the next occurrence of
   the class meeting day at the class start time), the Class Resume Date and Class
   Resume Time (defaulted to the following occurrence of the class meeting day at the
   class start time, unless the user has already entered a resume date), and resolves
   the School Contact # (Cmd03) whose name and phone appear in the SMS. The full
   message preview (assembled from SMS template number 2) is displayed once all
   validation passes.
2. **Stage 2 (SCRN2/SCRN3 with overlay SCRN4):** the subfile lists the students of
   the class whose enrolment covers the cancel date, with a resolved mobile phone per
   student (the student's own mobile, or a household contact's mobile as fallback) and
   the source of the phone. The user marks rows with "X" and presses Cmd07 (Accept).

On Accept, one work-file row per selected student (student number, name, phone,
class, school, teacher, lesson times) plus one message work-file row (filled message
text) are written, and the CL controller calls SST895 to perform the actual SMS send.

The screen carries the notice: "Please be reminded that all SMS sent will be logged.
You are responsible for the message contents sent."

| Property | Value |
|---|---|
| Module Name | To Inform Teacher On MC |
| Primary Program | SST861 |
| Controller | SST861CL |
| Screen File | SST861FM / opened as SST861FMCF (record formats SCRN1, SCRN2, SCRN3, SCRN4) |
| Primary Database Files | SGMCLS (class master), SGMCLJ / SGMCLJL1 (class schedule), TBLSTR (school master), SGMCCU (course unit), STCMSX (teacher), SSTMTML2 (student-class registration), SSTMSX (student name), SSTMST (student contact/birthdate), SSTHHYL1 (household contacts), MKTSMT (SMS template), MKTSTE (SMS school contact), SGMOPN / SGMOPD (school operation hours), INVCAL (calendar), OPTIONE (SMS balance) |
| Related Files | MENUCTL, OPTIONS (household age limit), *STHHD (old household file, not opened -- file spec and read both commented out), WRKLBL / WRKLBLL1, WRKFIL (per-session work files) |
| Business Area | Music School Administration -- Student / SMS |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu (menu option S610,
"To Inform Teacher On MC"). Access requires a registered School User account with
access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers To Inform Teacher On MC |
| 3 | Select the option; the CL controller SST861CL starts |
| 4 | The controller retrieves the IBM i user profile and calls SGM580 (program type 'SCH', minimum access level 1, program name 'SST861') |
| 5 | If the check fails the program ends silently (no message); otherwise the controller creates per-session work-file members (WRKLBL, WRKLBLL1, WRKFIL), overrides the work files to those members, and launches SST861 passing the user id, default school, and message-header fields |
| 6 | The selection screen (SCRN1) opens with the SMS template 2 text pre-loaded into the preview field |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SST861-User-Stories.md.

- **US-001:** Secure access to the teacher-MC SMS module
- **US-002:** Pick the class and see its schedule-based defaults
- **US-003:** State the class cancel date and time
- **US-004:** State the class resume date and time
- **US-005:** Resolve the school SMS contact (name and phone shown in the message)
- **US-006:** Review the message preview assembled from the fixed template
- **US-007:** Review the student list with resolved mobile phones
- **US-008:** Select the students to be informed
- **US-009:** Accept and hand the message to the SMS sending chain
- **US-010:** Return without sending

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module. The
CL controller retrieves the IBM i user profile and calls SGM580 (program type 'SCH',
minimum access level 1, program name 'SST861') before preparing the work files and
launching SST861. The resolved school user number and the user's default school
number are passed into the screen program.

Source: SST861CL.CLP lines 25-27 (RTVUSRPRF, CALL SGM580 PARM 'SCH' &ASUSR &MINLVL ...
'&PRGNM' with &PRGNM = 'SST861') and lines 39-40 (parameters into SST861).

---

### BR-002: Access Level Minimum of 1 Required; Silent Exit on Failure

**Rule:** The minimum access level required to use this module is 1, fixed in the
controller program. If SGM580 returns any code other than 'OK', the controller jumps
directly to program end -- the user sees no error message and no screen.

Source: SST861CL.CLP line 12 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)), lines
28-29 (IF &CANCOD *NE 'OK' THEN GOTO ENDALL), line 50 (ENDALL: ENDPGM).

---

### BR-003: Per-Session Work Files Are Created and Cleaned Up

**Rule:** Before starting the screen, the controller asks MBRGET for a free member
name, adds that member to the work files WRKLBL and WRKFIL and to the logical
WRKLBLL1 (ADDMBR / ADDLFMBR), and overrides all three files to the member for the
duration of the session (shared). After the screen program returns, all file
overrides are released and the members are deleted (ZAPMBR). The screen program also
deletes any residual records from its own work-file members before the first screen
display.

Source: SST861CL.CLP lines 32-38 (MBRGET, ADDMBR x2, ADDLFMBR, OVRDBF x3 SHARE(*YES))
and lines 45-48 (DLTOVR *ALL, ZAPMBR x3); SST861.RPG lines 183-195 (SETLL *LOVAL /
READ / DELETR loops on WRKLBLL1 and WRKFIL).

---

### BR-004: The Message Uses a Hardcoded SMS Template (Number 2)

**Rule:** The module is locked to SMS template number 2 (hardcoded at two points,
with the source header note "Hard code message template number 2"). At startup the
full template text is loaded into the message buffer; on every screen pass and again
just before the preview assembly, the template must exist, otherwise the pass is
aborted; and the template must be active (status 'A'), otherwise no message can be
sent.

**Business Impact:**
- Missing template: the pass aborts and the error line shows "You are not authorised
  to send sms for this class." (message number 1 is reused for the missing-template
  condition -- see Known Gaps).
- Inactive template: "Template Message is not active, not allow to send."

Source: SST861.RPG lines 203-215 (Z-ADD 2 WMTNUM; CHAIN MKTSMT; load SMTTXT into
WMHTXT / MSG00 / MSGTX4), lines 229-242 (existence check with ERR,1 and active check
with ERR,14), and lines 695-707 (re-check before preview assembly).

---

### BR-005: The Message Is Assembled From Three Template Fragments With Substitutions

**Rule:** The 256-character template text is split into three fragments: characters
1-49, 50-106, and 107-256. The program substitutes into the fragments: the teacher
name (into fragment 1 and fragment 3), the class cancel date (DD/MM/YY) with its
weekday name, the class cancel time (HH:MM), the class resume date (DD/MM/YY) and
resume time (HH:MM), the school contact name, and the school contact phone. The
assembled message (fragment 1 + fragment 3 + fragment 2, up to 256 characters) is
what the student receives; the preview on screen is this assembled text followed by
the raw template text. On Accept, the assembled message is written to the message
work file (WRKFIL) and the raw template text is written to the second text field of
the same work-file row. How SST895 uses that second field is unable to determine
from source code (SST895 source not staged).

Source: SST861.RPG lines 89-131 (fragment and substitution-field layout in the
message text data areas), lines 701-753 (substitution and concatenation: MSGTX1 =
MSG01 with MSGNM, MSGTX2 = MSG02 with date/time/phone/name substitutions, MSGTX3 =
MSG03 with MSGTNM; WMHTX1 = MSGTX1 + MSGTX3 + MSGTX2; WMHTXT = WMHTX1 + MSGTX4),
and lines 886-893 (WTXT = MSGTX1 + MSGTX3 + MSGTX2 to WRKFIL WFDAF1; MSGTX4 to
WFDAF2).

---

### BR-006: The Class Must Be Entered, Must Exist, and Must Be Active

**Rule:** Cmd02 (Search Class #) resolves the typed class reference through SGM602
into a numeric class number. The class number must not be zero, must exist in the
class master, and the class status must be active ('A'). Any failure is shown on the
error line and the user stays on the entry screen.

**Business Impact:**
- Zero / unresolved: "Please enter a valid class number."
- Not in class master: "Class # does not exist !" (with the class reference shown in
  alphabetic form).
- Not active: "Class is not active, not allow to send message."

Source: SST861.RPG lines 245-259 (Cmd02 SGM602 call and zero check, ERR,2), lines
261-271 (CHAIN SGMCLS, GETALP subprogram, ERR,3), and lines 274-279 (SCLSTS check,
ERR,20).

---

### BR-007: School Authorisation Check for Non-Default Schools

**Rule:** The class belongs to a school. If that school is the signed-in user's
default school, no further check is done. If it is a different school, the user must
be authorised for it (SGM527 returns 'Y'); otherwise sending is refused.

**Business Impact:** "You are not authorised to send sms for this class."

Source: SST861.RPG lines 280-293 (STRNUM IFNE INSTR# -> CALL SGM527 with user id and
school; OUTCD1 IFNE 'Y' -> ERR,1).

---

### BR-008: Cancel Date and Time Default From the Class Schedule

**Rule:** Once a class is found, the program looks for the class schedule record
whose start/end date range covers the cancel date (meeting day of the week for that
date). When the class number has changed, the Class Cancel Date is defaulted to the
next occurrence of the class meeting day on or after the system date, and the Class
Cancel Time is defaulted to the class start time. The schedule's day-of-week name,
start/end times, and teacher number/name are displayed on the screen. If no schedule
row covers the date, the teacher is resolved from the alternate schedule view
(SGMCLJL1) when possible; otherwise the teacher is left blank.

Source: SST861.RPG lines 300-362 (SETLL/READ SGMCLJ with SCJSDT/SCJEDT coverage test,
defaulting block with GETCDT, WCANCT = SCJSTI; fallback CHAIN SGMCLJL1; STCMSX
teacher name; TBLF04 weekday description) and lines 1139-1172 (GETCDT: next
occurrence of the class day on/after the system date).

---

### BR-009: Resume Date and Time Default Only If the User Has Not Entered Them

**Rule:** The Class Resume Date is defaulted to the following occurrence of the class
meeting day (the second upcoming date on which the class meets, after the cancel
date) and the Class Resume Time to the class start time -- but only if the user has
not already entered a resume date. This behaviour was introduced on 27/01/2011
("Do not default any CLASS Resume date/time if user input"); before that change the
resume time was always defaulted, and the old unconditional line is preserved in the
source as a comment.

Source: SST861.RPG lines 327-343 (IF YCLSNM IFNE XCLSNM: WCANCT default, EXSR GETCDT;
IF REDATE IFEQ 0: EXSR NXTLES, RETIME = SCJSTI), line 333 (commented-out old
"Z-ADD SCJSTI RETIME"), header change note lines 8-11 (TEECH 27/01/2011), and lines
1176-1225 (NXTLES: finds the 2nd upcoming class-meeting date).

---

### BR-010: Class Cancel Date Validation

**Rule:** The Class Cancel Date must be entered (not zero), must be a valid calendar
date in the display format, must fall within the allowed year range, must be on or
after the system date (no past cancels), must fall between the class actual start
date and actual end date, and its date must exist in the school calendar
(inventory calendar) so that a weekday can be determined.

**Business Impact:**
- Blank: "Cancel Date must not be blank !"
- Bad format: "Cancel Date must be in DDMMYYYY format."
- Year range: the range-check program supplies its own error text.
- Before today: "Class Cancel Date must be >= System Date."
- Outside class period: "Class Cancel Date must be between actual start and actual
  end Date."
- Not in calendar: "Class cancel date not found in inventory calendar."

Source: SST861.RPG lines 383-430 (WCANCD zero check ERR,5; DAT507 conversion; SGM525
format check ERR,6; DAT506 year-range check; WSYSD and SCLASD/SCLAED comparisons,
ERR,7 and ERR,11) and lines 432-468 (DAT512 century split, CHAIN INVCAL, ERR,13,
weekday via TBLF04).

---

### BR-011: Class Cancel Time Validation

**Rule:** The Class Cancel Time must be entered, must be between 0000 and 2359
(hhmm) with minutes no greater than 59, must be later than the current system time
if the cancel date is today, and must fall within the school's operation hours for
that day of the week. If the cancel day/time differs from the class master schedule
day/time, the user is prompted once to confirm (pressing Accept again suppresses the
prompt for the session).

**Business Impact:**
- Blank or out of range: "Invalid replacement time entered." (message 17 is used for
  the blank case as well; see Known Gaps)
- Not in future today: "Time must be > system time, if is replacement date is today."
- Outside operation hours: "Replacement lesson time not within operation hour."
- Differs from schedule: "Cancel day/time <> Class master schedule day/Time." (prompt
  only)

Source: SST861.RPG lines 470-495 (zero / range / minutes checks ERR,17; today check
ERR,16), lines 499-504 (EXSR CHKOPN, ERR,18) and lines 1077-1102 (CHKOPN: operation
period covering the date in SGMOPN, then a SGMOPD time window for the day), and
lines 507-515 (schedule-mismatch prompt, ERR,19, indicator 69).

---

### BR-012: Class Resume Date and Time Validation

**Rule:** The Class Resume Date must be entered, must be a valid calendar date
within the allowed year range, must be on or after the system date, must be strictly
after the Class Cancel Date, must fall between the class actual start and actual end
dates, and its date must exist in the school calendar. The Class Resume Time must be
entered, must be between 0000 and 2359 with minutes no greater than 59, must be later
than the current system time if the resume date is today, and must fall within the
school's operation hours for its weekday. If the resume time differs from the class
schedule time, the user is prompted once to confirm.

**Business Impact:**
- Blank: "Class Resume Date must not be blank !" / "Class Resume Time must not be
  blank !"
- Bad format: "Class Resume Date must be in DDMMYYYY format."
- Before today: "Class Resume Date must be >= System Date."
- Not after cancel date: "Resume Date cannot be earlier/same as Cancel Date, please
  check !"
- Outside class period: "Class Resume Date must be between actual start and actual
  end Date."
- Not in calendar: "Class Resume date not found in inventory calendar."
- Time out of range: "Invalid Class Resume time entered."
- Not in future today: "Time must be > system time, if is Class Resume date is
  today."
- Outside operation hours: "Class Resume lesson time not within operation hour."
- Differs from schedule: "Class Resume day/time <> Class master schedule day/Time."
  (prompt only)

Source: SST861.RPG lines 519-571 (resume date checks, ERR,21/22/23/31/24), lines
575-613 (resume weekday via DAT512/INVCAL/TBLF04, ERR,25), lines 615-650 (resume
time checks ERR,26/27/28 and EXSR CHKNXT, ERR,29, with CHKNXT at lines 1106-1135),
and lines 653-661 (schedule-mismatch prompt, ERR,30).

---

### BR-013: School Contact Resolution and Required Phone and Name

**Rule:** If the school has exactly one SMS contact record of type 'S', its phone and
name are used automatically on the first pass. Otherwise the user selects the contact
through SST862 (Cmd03, "School Contact#"); SST862 returns a phone and an 8-character
name, and is called again if the phone or name is still blank after the first
resolution attempt. Both a phone and a name (the "Name Appeared in SMS") must be
present before the message can be assembled.

**Business Impact:**
- No phone: "Contact phone number not found.Pls check SMS school contact file."
- No name: "Store Name is blank, check School Contac# !"

Source: SST861.RPG lines 1043-1062 (GETPHN: MKTSTE records of type 'S' for the
school; single-contact auto resolution), lines 365-374 (Cmd03 CALL SST862), lines
664-691 (re-call of SST862 when blank; ERR,10 and ERR,32).

---

### BR-014: Student Recipient Eligibility

**Rule:** The student subfile is built from the class's student registration records
(SSTMTML2). A registration is included only if it is not a zero-length period and
has not already ended before today, and only if the registration start date is on or
before the cancel date (students who start in the future relative to the cancel date
are skipped -- rule added 25/08/2015). Students without any phone, or whose phone
cannot be resolved (see BR-015/BR-016), are still listed but cannot be selected.

Source: SST861.RPG lines 924-935 (SETLL/READ SSTMTML2; skip when SSMCSD=SSMCED or
SSMCED < system date; line 933 skip when SSMCSD > cancel date, change marker 250815)
and header change note line 16; lines 972-974 and 987-990 (no phone / invalid phone
-> not selectable).

---

### BR-015: Student Phone Must Be a Valid Mobile in the Expected Format

**Rule:** The student's stored phone is used only if it starts with the Singapore
country code prefix "+65" followed by the local number; the prefix is stripped before
use. Phones in any other format make the student not selectable. The stripped number
is then validated as a mobile number by the CHKMBL program; an invalid number also
makes the student not selectable. Selectable students are pre-marked "X".

Source: SST861.RPG lines 976-1003 (+65 prefix check on the phone subfields, local
number extracted, CALL CHKMBL; ERRHP# 'Y' -> not selectable; otherwise SEL='X' and
phone source recorded).

---

### BR-016: Household Phone Fallback (Current Behaviour)

**Rule:** When the student's own phone is missing or invalid, the program walks the
student's household contact records (household file SSTHHYL1, keyed by the student's
household number) and uses the first contact whose phone is in the expected format
and passes the mobile validation. The phone source shown for such a row is the
relationship: Father, Mother, or Guardian. If no household contact qualifies, the
student is listed without a phone and remains unselectable.

**Note:** As of the 24/11/2022 change the household read moved from the old
household file (*STHHD) to the new household file (SSTHHYL1); the old read is
preserved in the source as comments (lines 1015-1017). The old household file is
not opened at all: its file spec (line 40) is also commented out (column 7 '*').

Source: SST861.RPG lines 1011-1031 (HHYHP block: EXSR GETHHY when the student phone
fails), lines 1243-1285 (GETHHY: SETLL/READ SSTHHYL1, +65 prefix handling, CHKMBL,
SEL='X', phone source), lines 1289-1301 (GETTYP: F/M/G relationship to display text),
file spec lines 40-41 (24112 change markers; line 40 *STHHD is a comment, line 41
SSTHHYL1 is active), commented lines 1015-1017 (old *STHHD chain), and header
change note line 17.

---

### BR-017: Age-Based Routing to the Household Phone (Change 131224)

**Rule:** When the student's contact record carries a birthdate, the age is
computed by SST509 from the birthdate and the system date. If the age is below
the household age limit (option record 8220, default 0 when the record is absent,
which makes the test never fire), the student's own phone is skipped and the
household phone lookup (GETHHY on SSTHHYL1) is applied directly, so the message
goes to the parent or guardian. Otherwise the own phone is attempted first and
the household fallback applies only when it is missing or invalid. This routing
is active code introduced in the 13/12/2024 change (message text change requested
by EDU/MD; header note "If age < household limit will send to Parent or
guardian"): lines 968-971 have column 7 space with change markers in columns
1-5, so they are active code, not comments (only lines 966-967 are comments).

Source: SST861.RPG lines 957-971 (SSTMST chain, SST509 age call, active "AGE IFLT
WAGEL -> SETON 61 -> GOTO HHYHP" branch with 13124 markers), lines 163-165 (WAGEL
loaded from OPTIONS record 8220), and header change notes lines 18-20 (131224
TAYLH).

---

### BR-018: SMS Balance Quantity Must Cover the Recipient Count

**Rule:** At startup the SMS balance quantity is read from the option record with
code 0183 (balance field of the record; the quantity is zero when the record does
not exist). Before the selection screen can be reached, the number of selectable
students in the list must not exceed this balance.

**Business Impact:** "SMS bal qty is not sufficient for this class to send message."

Source: SST861.RPG lines 159-161 (CHAIN OPTIONE 0183; balance loaded from the
record; zero when absent) and lines 760-770 (recipient count vs balance check,
ERR,8; no selectable students, ERR,9).

---

### BR-019: Students Must Be Selected With the Mark X

**Rule:** On the selection screen, each student row carries a Sel field. Valid marks
are blank (not selected) or "X" (selected). Any other character raises
"Pls use 'X' to select student." At least one selected row is required to proceed;
otherwise "There is no record selected for SMS to be sent." is shown. If the list is
empty entirely, "There is no record in the browse list. Please check." is shown.

Source: SST861.RPG lines 820-857 (empty-list check ERR,4; count check ERR,9; Sel
validation loop with ERR,12 and reset of the Sel mark) and lines 899-903 (final
count check before CANCOD is set to 'OK').

---

### BR-020: Accept Writes Work Files and Hands Off to the SMS Sending Chain

**Rule:** On Cmd07 (Accept) with at least one "X"-selected student, the program
writes, for each selected student, one row to the selection work file (WRKLBL:
student number, student name, phone, class number, school number, teacher name,
lesson start time, lesson end time) and one row to the message work file (WRKFIL:
student number key, student name, the fully assembled message text, and the raw
template text in the second text field). It then returns success code 'OK' to the
controller. The controller then calls SST895 with the message header fields
(source '1 ', type 'SCH', source type 'C', the school number, and the two message
text areas). What SST895 does with the work files (gateway call, logging) is unable
to determine from source code (SST895 source not staged).

Source: SST861.RPG lines 869-904 (per-student WRITER WRKLBL and WRITER WRKFIL;
CANCOD = 'OK'), lines 149-153 (message header initial values '1 ', 'SCH', 'C'),
line 778 (school number returned to the controller), and SST861CL.CLP lines 39-43
(CALL SST861 then CALL SST895 with the returned parameters).

---

### BR-021: Return Without Sending

**Rule:** Cmd01 (Return) at any stage aborts without sending. At stage 1 it returns
a non-OK code to the controller, which skips the SMS sending call and goes straight
to cleanup. At stage 2, Cmd01 returns to stage 1 without writing anything.

Source: SST861.RPG lines 223-226 (Cmd01 sets CANCOD 'NK' and leaves the program),
line 810 (stage-2 Cmd01 returns to SCR01), and SST861CL.CLP line 41 (IF &CANCOD *NE
'OK' GOTO END -- SST895 is not called).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option To Inform Teacher On MC] --> B[CL controller SST861CL starts]
    B --> C[Retrieve user profile]
    C --> D[CALL SGM580 school user check, program type SCH, min level 1]
    D --> E{Check returned OK}
    E -- no --> F[End program silently, no screen]
    E -- yes --> G[Create per-session work file members and file overrides]
    G --> H[Open entry screen, template 2 text pre-loaded]
    H --> I{User command on entry screen}
    I -- Cmd01 Return --> J[Return code NK, controller skips send, cleanup]
    I -- Cmd02 Search Class --> K[SGM602 resolves class number]
    K --> N{Class exists, active, and authorised}
    N -- no --> H
    N -- yes --> O[Load class schedule, default cancel and resume date/time]
    I -- Cmd03 School Contact --> L[SST862 selects school SMS contact]
    I -- Cmd05 View Class --> M[SGM601 class detail popup]
    O --> P{Cancel date/time valid}
    P -- no --> H
    P -- yes --> Q{Resume date/time valid}
    Q -- no --> H
    Q -- yes --> R{School contact phone and name resolved}
    R -- no --> H
    R -- yes --> S[Assemble message from template fragments, show preview]
    S --> T[Build student list, resolve phone per student]
    T --> U{Selectable count within SMS balance}
    U -- no --> H
    U -- yes --> V{At least one student selectable}
    V -- no --> H
    I -- Cmd07 Accept --> W[Open student selection screen]
    W --> X{Sel marks valid and at least one X}
    X -- no --> W
    X -- yes --> Y[Write selected students and message to work files]
    Y --> Z[Controller calls SST895 to send SMS]
    Z --> AA[Release file overrides, delete work members, end]
    L --> H
    M --> H
```

---

## 6. Validation Rules

| # | Field / Condition | Rule | Error shown (message no.) |
|---|---|---|---|
| 1 | School user | Registered school user, access level at least 1, SGM580 for 'SST861' | silent exit (no message) |
| 2 | Class # | Not zero after Cmd02 resolution | "Please enter a valid class number." (02) |
| 3 | Class # | Exists in class master | "Class # does not exist !" (03) |
| 4 | Class status | Active ('A') | "Class is not active, not allow to send message." (20) |
| 5 | School | User authorised for the class's school when it is not the default school | "You are not authorised to send sms for this class." (01) |
| 6 | Cancel date | Entered (not zero) | "Cancel Date must not be blank !" (05) |
| 7 | Cancel date | Valid date format | "Cancel Date must be in DDMMYYYY format." (06) |
| 8 | Cancel date | Within allowed year range | text supplied by the year-range utility |
| 9 | Cancel date | On or after system date | "Class Cancel Date must be >= System Date." (07) |
| 10 | Cancel date | Between class actual start and actual end dates | "Class Cancel Date must be between actual start and actual end Date." (11) |
| 11 | Cancel date | Exists in the school calendar (weekday determinable) | "Class cancel date not found in inventory calendar." (13) |
| 12 | Cancel time | Entered and within 0000-2359, minutes at most 59 | "Invalid replacement time entered." (17) |
| 13 | Cancel time | Later than current time when the cancel date is today | "Time must be > system time, if is replacement date is today." (16) |
| 14 | Cancel time | Within school operation hours for that weekday | "Replacement lesson time not within operation hour." (18) |
| 15 | Cancel day/time | May differ from the class schedule day/time, but the user must confirm once | "Cancel day/time <> Class master schedule day/Time." (19, prompt) |
| 16 | Resume date | Entered (not zero) | "Class Resume Date must not be blank !" (21) |
| 17 | Resume date | Valid date format | "Class Resume Date must be in DDMMYYYY format." (22) |
| 18 | Resume date | Within allowed year range | text supplied by the year-range utility |
| 19 | Resume date | On or after system date | "Class Resume Date must be >= System Date." (23) |
| 20 | Resume date | Strictly after the cancel date | "Resume Date cannot be earlier/same as Cancel Date, please check !" (31) |
| 21 | Resume date | Between class actual start and actual end dates | "Class Resume Date must be between actual start and actual end Date." (24) |
| 22 | Resume date | Exists in the school calendar | "Class Resume date not found in inventory calendar." (25) |
| 23 | Resume time | Entered and within 0000-2359, minutes at most 59 | "Invalid Class Resume time entered." (27) |
| 24 | Resume time | Later than current time when the resume date is today | "Time must be > system time, if is Class Resume date is today." (28) |
| 25 | Resume time | Within school operation hours for its weekday | "Class Resume lesson time not within operation hour." (29) |
| 26 | Resume day/time | May differ from the class schedule, but the user must confirm once | "Class Resume day/time <> Class master schedule day/Time." (30, prompt) |
| 27 | School contact phone | Must be resolved (auto single contact or SST862 selection) | "Contact phone number not found.Pls check SMS school contact file." (10) |
| 28 | School contact name | Must be resolved ("Name Appeared in SMS") | "Store Name is blank, check School Contac# !" (32) |
| 29 | SMS template | Must exist | "You are not authorised to send sms for this class." (01, reused -- see Known Gaps) |
| 30 | SMS template | Must be active ('A') | "Template Message is not active, not allow to send." (14) |
| 31 | Student list | Selectable student count must not exceed SMS balance quantity | "SMS bal qty is not sufficient for this class to send message." (08) |
| 32 | Student list | At least one student must be selectable | "There is no record selected for SMS to be sent." (09) |
| 33 | Student Sel mark | Only blank or 'X' allowed | "Pls use 'X' to select student." (12) |
| 34 | Student list | List must not be empty at selection stage | "There is no record in the browse list. Please check." (04) |

---

## 7. Data Entities

Business names with the physical file in parentheses:

| Business Entity | Physical File | Role in this module |
|---|---|---|
| Class Master | SGMCLS | Class exists / is active; school, course unit, actual start/end dates |
| Class Schedule | SGMCLJ (and view SGMCLJL1) | Meeting day, start/end times, teacher; date-range used for defaults |
| School Master | TBLSTR | School name shown on the selection screen |
| Course Unit | SGMCCU | Course unit name/description shown on the selection screen |
| Teacher Master | STCMSX | Teacher name substituted into the message |
| Student-Class Registration | SSTMTML2 | Which students belong to the class and for which dates |
| Student Master | SSTMSX | Student name |
| Student Contact | SSTMST | Student phone and birthdate (age) |
| Household Contact | SSTHHYL1 | Fallback phone (father/mother/guardian) and relationship |
| Old Household File | *STHHD | Not opened (file spec and read both commented out; superseded by SSTHHYL1, change 241122) |
| SMS Template | MKTSMT | Template number 2 text and active status |
| SMS School Contact | MKTSTE | School contact phone and the name appeared in the SMS |
| School Operation Hours | SGMOPN / SGMOPD | Operation period and daily time windows for the validity checks |
| Calendar | INVCAL | Date-to-weekday lookup for both dates |
| Option: SMS Balance | OPTIONE (record 0183) | SMS balance quantity limit |
| Option: Household Age Limit | OPTIONS (record 8220) | Used in the age-based household routing (BR-017); default 0 when absent |
| Menu Control | MENUCTL | Screen titles / menu labels |
| Selection Work File | WRKLBL (view WRKLBLL1) | One row per selected student, handed to SST895 |
| Message Work File | WRKFIL | Assembled message text per student, handed to SST895 |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose |
|---|---|---|
| SGM580 | SST861CL | School user authority check (type 'SCH', min level 1, program 'SST861'); returns school user number, default school, access level |
| MBRGET | SST861CL | Next free work-file member name |
| ADDMBR | SST861CL | Add the member to WRKLBL and WRKFIL |
| ADDLFMBR | SST861CL | Add the member to the WRKLBLL1 logical file |
| ZAPMBR | SST861CL | Delete the work-file members at the end |
| SST861 | SST861CL | The screen program (this module) |
| SST895 | SST861CL | SMS sending program -- receives the message header fields and school; work files remain in force via the overrides. Source not staged. |
| SGM602 | SST861 (Cmd02) | Resolve a typed class reference into a class number |
| SGM601 | SST861 (Cmd05 stage 1, Cmd03 stage 2) | Class detail popup |
| SGM527 | SST861 | Check the user is authorised for a non-default school |
| SST862 | SST861 (Cmd03, and auto re-call) | Select the school SMS contact; returns phone and 8-char name |
| DATE10 | SST861 | System date in day-month-year |
| DAT507 | SST861 | Date format conversion (DMY/YMD) throughout |
| SGM525 | SST861 | Date format validation (valid DDMMYYYY calendar date) |
| DAT506 | SST861 | Date year-range validation |
| DAT512 | SST861 | Split a date into century and YYMMDD (and rebuild) |
| DAT513 | SST861 | Find the next occurrence of a weekday on/after a date (used by GETCDT) |
| SST509 | SST861 | Compute a student's age from birthdate |
| TBLF04 | SST861 | Table lookup (day-of-week name from code, table SZDAYC) |
| GETALP | SST861 (subprogram GETALP) | Numeric class number to alphabetic form for the error message |
| CHKMBL | SST861 | Validate a mobile phone number |

### Database Files Used

| File | Access | Use |
|---|---|---|
| SST861FMCF (display, member SST861FM) | work station | Screens SCRN1-SCRN4 |
| MENUCTL | K | Screen titles / control text |
| OPTIONE | K | Record 0183: SMS balance quantity |
| OPTIONS | K | Record 8220: household age limit (used in age-based household routing, BR-017) |
| TBLSTR | K | School name |
| INVCAL | K | Date-to-weekday lookup |
| SGMOPN | K | Operation period (start/end dates) per school |
| SGMOPD | K | Operation time windows per weekday |
| SGMCLS | K | Class master (status, school, course unit, actual dates) |
| SGMCLJ / SGMCLJL1 | K | Class schedule (day, times, teacher; date coverage) |
| SGMCCU | K | Course unit name/description |
| STCMSX | K | Teacher name |
| SSTMTML2 | K | Student-class registrations for the class |
| SSTMSX | K | Student name |
| SSTMST | K | Student phone, birthdate |
| *STHHD | -- | Old household file (file spec and read both commented out; not opened) |
| SSTHHYL1 | K | Household contact phone and relationship |
| MKTSMT | K | SMS template 2 text and status |
| MKTSTE | K | School SMS contacts |
| WRKLBLL1 (view) / WRKLBL | U/F | Selected-student rows (override to per-session member) |
| WRKFIL | U/F | Message rows (override to per-session member) |

---

## 9. Security and Authorization

- **Entry gate:** the CL controller calls SGM580 with program type 'SCH', minimum
  access level 1, and program name 'SST861' (the controller's own name). The call
  passes the signed-in IBM i user id. Failure ends the program silently -- there is
  no error message to the user. The resolved school user number, default school
  number, and access level are passed to the screen program.
- **Per-school gate:** when the selected class belongs to a school other than the
  user's default school, SGM527 checks the user's authority for that school; the
  user must be authorised ("You are not authorised to send sms for this class."
  otherwise).
- **Audit awareness:** the entry screen warns that all SMS sent will be logged and
  that the user is responsible for the message contents. The actual logging happens
  in the sending chain (SST895), whose source is not staged; the logging mechanism
  itself is unable to determine from source code.
- **Data protection:** per-session work-file members (MBRGET/ADDMBR/ZAPMBR pattern)
  ensure each user's selection and message rows are isolated and removed after the
  session.
- No group-profile check (GETUSR) is used by this module; authorisation is
  school-user-based via SGM580/SGM527 only.

---

## 10. Error Messages

The screen program keeps a 32-entry error message table (source lines 1302-1340 of
SST861.RPG). Messages shown on the error line during normal operation:

| No. | Message | Raised when |
|---|---|---|
| 01 | You are not authorised to send sms for this class. | Not authorised for the class's school (SGM527); also reused for the missing-template condition |
| 02 | Please enter a valid class number. | Class number zero after resolution |
| 03 | Class # does not exist ! | Class not in class master |
| 04 | There is no record in the browse list. Please check. | Student list empty at selection stage |
| 05 | Cancel Date must not be blank ! | Cancel date zero |
| 06 | Cancel Date must be in DDMMYYYY format. | Cancel date not a valid calendar date |
| 07 | Class Cancel Date must be >= System Date. | Cancel date in the past |
| 08 | SMS bal qty is not sufficient for this class to send message. | Selectable student count exceeds the SMS balance |
| 09 | There is no record selected for SMS to be sent. | No selectable students, or no 'X' marks |
| 10 | Contact phone number not found.Pls check SMS school contact file. | School contact phone unresolved |
| 11 | Class Cancel Date must be between actual start and actual end Date. | Cancel date outside the class period |
| 12 | Pls use 'X' to select student. | Invalid Sel mark on a student row |
| 13 | Class cancel date not found in inventory calendar. | Cancel date not in the calendar |
| 14 | Template Message is not active, not allow to send. | Template 2 status not 'A' |
| 15 | Replacement time must not be blank. | Defined in the table but not referenced by the current code (the blank cancel-time check raises message 17 instead) |
| 16 | Time must be > system time, if is replacement date is today. | Cancel time not in the future when the cancel date is today |
| 17 | Invalid replacement time entered. | Cancel time blank or outside 0000-2359 / minutes over 59 |
| 18 | Replacement lesson time not within operation hour. | Cancel time outside the school operation hours |
| 19 | Cancel day/time <> Class master schedule day/Time. | Cancel day/time differs from schedule (one-time confirmation prompt) |
| 20 | Class is not active, not allow to send message. | Class status not 'A' |
| 21 | Class Resume Date must not be blank ! | Resume date zero |
| 22 | Class Resume Date must be in DDMMYYYY format. | Resume date not a valid calendar date |
| 23 | Class Resume Date must be >= System Date. | Resume date in the past |
| 24 | Class Resume Date must be between actual start and actual end Date. | Resume date outside the class period |
| 25 | Class Resume date not found in inventory calendar. | Resume date not in the calendar |
| 26 | Class Resume Time must not be blank ! | Resume time zero |
| 27 | Invalid Class Resume time entered. | Resume time outside 0000-2359 / minutes over 59 |
| 28 | Time must be > system time, if is Class Resume date is today. | Resume time not in the future when the resume date is today |
| 29 | Class Resume lesson time not within operation hour. | Resume time outside the school operation hours |
| 30 | Class Resume day/time <> Class master schedule day/Time. | Resume day/time differs from schedule (one-time confirmation prompt) |
| 31 | Resume Date cannot be earlier/same as Cancel Date, please check ! | Resume date not strictly after the cancel date |
| 32 | Store Name is blank, check School Contac# ! | School contact name unresolved |

---

## 11. Known Gaps and Business Risks

- **SST895 (SMS sending program) is not staged.** The final step -- how the work
  files are consumed, how the SMS gateway is called, and how messages are logged --
  is unable to determine from source code.
- **SST862 (school SMS contact selection) is not staged.** Its screen flow and
  selection rules are unable to determine from source code; the interface is known
  from the call (in: school number, out: 20-char phone, out: 8-char name).
- **CHKMBL (mobile validation) is not staged.** The exact accepted formats are
  unable to determine from source code; the program returns a single Y/N-style flag.
- **DAT513 (next weekday occurrence) is not staged.** Its behaviour is inferred from
  its use in GETCDT (finds the next date on/after the system date that falls on the
  given weekday); the internal algorithm is unable to determine from source code.
- **Missing-template error reuse:** the missing-template condition raises message
  number 1 ("You are not authorised to send sms for this class."), which is
  misleading; only the inactive-template condition has a proper message. This is a
  copy-adapt artifact (the program was copied from SST875, per the header).
- **Blank cancel time uses message 17** ("Invalid replacement time entered.") while
  message 15 ("Replacement time must not be blank.") exists in the table but is not
  referenced by the current code.
- **Second message text field:** the raw (unsubstituted) template text is written to
  the second text field of the message work file for every selected student; the
  effect this has on the sent SMS is unable to determine from source code (SST895
  not staged).
- **Household age limit (option 8220) is read and used** by the current routing
  logic (BR-017: the age-based household routing was added in change 131224). If
  the option record is missing, the limit defaults to 0, which makes the age test
  never fire.
- **Dead code preserved:** the old *STHHD household read is preserved as comments
  (lines 1015-1017) and the *STHHD file spec (line 40) is commented out as well,
  so the file is not opened at all. (Audit correction: lines 1023-1026 are active
  code -- the no-phone -> unselectable check -- and the 131224 age-based routing
  at lines 968-971 is active too.)
- **Schedule-mismatch prompt compares the cancel weekday** for both the cancel and
  the resume confirmation checks (the resume check compares the cancel-day weekday
  code rather than the resume-day weekday code); the practical effect is a
  one-time confirmation prompt, not a hard block.
- **SMS balance semantics:** the balance field is taken from option record 0183 and
  is compared against the selectable student count, but whether the balance is
  decremented after sending is unable to determine from source code (that would
  happen in the sending chain).
- **Option record field names** (the balance field and the age-limit field are read
  under the name CTLQNV in both records) are inferred from program usage; the
  physical DDS for OPTIONE/OPTIONS is not staged.

---

## 12. Considerations for Modernisation

- **Separate the message template from the program.** Template number 2 is hardcoded
  at two points; a configuration-driven template (per message type) would remove
  the copy-adapt fragility that already caused the message-1 reuse.
- **Consolidate the date/time validation.** The cancel-date and resume-date blocks
  are near-duplicate code with parallel error numbers; a shared validated
  "date + time within school hours" component would halve the maintenance surface
  and fix the blank-time message mismatch.
- **Model the SMS send explicitly.** The hand-off to SST895 via shared work files is
  implicit; an explicit interface (or service) with a documented payload would make
  the logging and balance-decrement behaviour testable.
- **Document the recipient rules.** Eligibility (enrolment covers the cancel date,
  future start dates skipped, phone format rules, household fallback) is business
  policy embedded in code; these belong in a referenceable policy set.
- **Replace the work-file pattern** (MBRGET/ADDMBR/OVRDBF/ZAPMBR) with a
  transactional or message-queue hand-off; the current pattern depends on
  cleanup running even on abnormal exits.
- **Make the age-based routing explicit configuration.** The household age limit
  read (8220) is used by BR-017; if this policy should be configurable or retired,
  do so explicitly with tests. The obsolete *STHHD file spec (line 40) and old
  chain (lines 1015-1017) are already commented out and can be physically removed.
- **Unify the error catalogue:** 32 hand-maintained message lines with two
  mis-assigned entries should become a proper message table (or use standard
  message files).
- **Household phone fallback** applies both when the own phone is missing or
  invalid and (per BR-017) when the student's age is below the household age
  limit; if this consent rule should be configurable, it should be explicit
  configuration with audit.
