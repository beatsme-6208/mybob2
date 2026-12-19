# To Inform Urgent Matters By Sch
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the To Inform
Urgent Matters By Sch module (SST571) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised school user compose an urgent-matters SMS (the standard
template text, pre-filled and editable in a single field), pick the school base and the
SMS school contact, enter a Date From and Date To period (the Date From must be on or
after the system date -- no backdating), review the list of students of the school's
classes (normal and on-demand) whose enrolment overlaps the period, select the students,
and hand the selected recipients to the shared SMS sending chain. A household age limit
option decides whether a student's own phone or the household phone is used.

**DDS screen references:** SCRN0 (message text entry), SCRN1 (school / contact / dates /
preview), SCRN2 (subfile control), SCRN3 (subfile row), SCRN4 (overlay: error line,
command keys, Sel help) -- confirmed from local read of
01_SOURCE_FILE\SST571CL_To_Inform_Urgent_Matters_By_Sch\SST571FM.DSPF.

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

The To Inform Urgent Matters By Sch module (screen shows "SST571-1" on the text screen,
"SST571-2" on the setup screen, and "SST571-3" on the selection screen) is a three-stage
screen flow:

1. **Stage 1 (SCRN0):** the message field (255 characters, labelled "Location, Date and
   Time:") is pre-filled with the full text of the fixed SMS template (template number
   57, hardcoded); the user edits the text as needed.
2. **Stage 2 (SCRN1):** the user confirms the School Base (the user's default school is
   used to pre-resolve the contact), the SMS school contact (phone + the name that
   appears in the SMS), and a Date From / Date To pair (day-month-year, both on/after
   the system date).
3. **Stage 3 (SCRN2/SCRN3):** the subfile lists the students of the school's classes
   (normal classes whose scheduled meeting day falls within the period, and active
   on-demand classes with eligible sessions) whose enrolment overlaps the period, with
   age-based phone resolution (own phone for adults, household fallback for younger
   students); the user adjusts the Sel marks (X = select, I = view) and presses Cmd07
   (Accept).

The screen carries the notice: "Please be reminded that all SMS sent will be logged. You
are responsible for the message contents sent."

| Property | Value |
|---|---|
| Module Name | To Inform Urgent Matters By Sch |
| Primary Program | SST571 |
| Controller | SST571CL |
| Screen File | SST571FM (record formats SCRN0, SCRN1, SCRN2, SCRN3, SCRN4) |
| Primary Database Files | OPTIONS (household age limit), SGMCLSL2 (class list), SGMCLJL1 (class schedules), SGMCLML1 (on-demand classes), SSTMTFL1 (on-demand sessions), SSTMTML2 (student-class registration), INVCAL (calendar), SSTMSX (student name), SSTMST (student phone/birthdate), SSTHHYL1 (household contacts), MKTSMT (SMS template), MKTSTE (SMS school contact) |
| Related Files | MENUCTL, TBLSTR, OPTIONE, WRKLBL/WRKLBLL1, WRKFIL, WRKAUD |
| Business Area | Music School Administration -- Student / SMS |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu. The exact menu option
number was not confirmed from source code. Access requires a registered School User account
with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers To Inform Urgent Matters By Sch |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, program type 'SCH', minimum level 1, program name 'SST571') |
| 5 | The controller prepares four per-session work-file members (WRKLBL, WRKLBLL1, WRKFIL, WRKAUD) and the message text entry screen (SCRN0) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SST571-User-Stories.md.

- **US-001:** Secure access to the urgent-matters SMS
- **US-002:** Compose the urgent message from the fixed template (single editable field)
- **US-003:** Choose the school base and the SMS school contact
- **US-004:** Enter and validate the Date From / Date To period (future or present only)
- **US-005:** Review and select the students of the period (normal + on-demand, age-based phone)
- **US-006:** Accept and hand the selected students to the SMS sending chain
- **US-007:** Return without sending

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module. The CL
controller retrieves the IBM i user profile and calls SGM580 (program type 'SCH', minimum
access level 1, program name 'SST571') before preparing the work files and launching
SST571. If the check fails, the program ends silently with no message. The resolved school
user number, default school number, and access level are passed into the screen program.

Source: SST571CL.CLP lines 28-32 (RTVUSRPRF, CALL SGM580 PARM 'SCH' ... 'SST571', IF
&CANCOD *NE 'OK' GOTO ENDALL) and lines 47-49 (parameters into SST571).

---

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1, fixed in the
controller program. It cannot be changed without a source code change and recompile.

Source: SST571CL.CLP line 15 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

---

### BR-003: The Message Uses a Hardcoded SMS Template (Number 57)

**Rule:** The module is locked to SMS template number 57 (hardcoded). At startup the full
template text is loaded silently into the editable message field; on the text screen pass
and again just before the preview assembly, the template must exist and must be active
(status 'A'), otherwise no message can be composed or sent.

**Business Impact:**
- Missing template: "Template Message does not exist."
- Inactive template: "Template Message is not active, not allow to send."

Source: SST571.RPG lines 163-185 (Z-ADD 57 WMTNUM; CHAIN MKTSMT; MOVEL SMTTXT YTXT2H),
lines 207-221 (existence/active checks, ERR,5 / ERR,6), and lines 253-260 (re-check in
preview assembly).

---

### BR-004: The Message Text Is Pre-filled and Must Not Be Blank

**Rule:** The message field (255 characters, SCRN0, YTXT2H, labelled "Location, Date and
Time:") is pre-filled with the complete template text, so the user only types/adjusts the
specifics (for example a road name, date and time). On the text screen pass the field must
not be blank ("Please enter your text.").

Note: the field was extended from 227 to 255 characters in 150724 (the template number was
changed from 33 to 57 in the same release).

Source: SST571.RPG lines 165-185 (pre-fill), 223-229 (YTXT2H IFEQ *BLANK -> ERR,7), and
the RPG header (150724 change note).

---

### BR-005: The Full Message Is Assembled From the User Text and the Contact

**Rule:** The complete message is built as two segments: segment 1 = the user-entered text
(YTXT2H, up to 255 characters); segment 2 = (template fragment) + (name appeared in SMS)
+ (template fragment) + (school contact phone) + (trailing template fragment). The
preview (WMHTXT) is the two segments concatenated and refreshes after the contact is
resolved and before the send pass. The exact wording of the fragments is held in the
template record, not in this program.

Source: SST571.RPG lines 261-276 (WMHTX1 = YTXT2H; MSGTX2 = MSG11 + TSNAM + MSG14 + WTEPHN
+ MSG16; WMHTXT = WMHTX1 + WMHTX2) and lines 534-544 (re-assembly before send).

---

### BR-006: The School Base Uses the Default School and Must Exist and Be Authorised

On the first pass the user's default school (from the SGM580 result) is used to pre-
resolve the contact. The School Base number (3 digits) must not be zero, must exist in the
School Master (TBLSTR), and the signed-in user must be authorised for it (SGM527). Any
failure is shown on the error line. Once a school passes validation, the Cmd03 (School
Contact#) label is enabled.

**Business Impact:**
- Zero: "Please enter a valid school code."
- Not in School Master: "School code does not exist."
- Not authorised: "You are not authorised to send sms for this store."

Source: SST571.RPG lines 232-250 (default school contact pre-resolution on the text
screen) and lines 307-342 (validation chain, SETON 62).

---

### BR-007: Cmd02 Opens the Authorised School Search

**Rule:** Cmd02 (Search School) opens the authorised-school search program (SGM526) with
the signed-in user's internal user number. If a school is returned, it is loaded as the
School Base and the School Master name is displayed; the screen then refreshes (running
the full school validation).

Source: SST571.RPG lines 291-303 (KB -> CALL SGM526 PARM INUSR#, ZTRNUM; found -> YTRNUM;
CHAIN TBLSTR -> YTRNAM; GOTO SCR01).

---

### BR-008: The SMS School Contact Is Resolved Automatically or by Search

**Rule:** For the School Base, the module reads the SMS school contact file (MKTSTE) and
counts only contact rows of type 'S' (school contact). If the school has exactly one such
contact, the phone and name are filled automatically. If there are zero or several, the
school-contact search program (SST862) is opened and the user's choice is loaded. At
startup (on the text screen pass), if the default school's auto-fill did not produce a
phone or a name, SST862 is opened. The contact phone and the "Name Appeared in SMS" must
both be present before the date validation runs:

- No phone: "Contact phone number not found.Pls check SMS school contact file."
- No name: "Store Name is blank, check School Contac# !"

Cmd03 (School Contact#), shown once a valid school is entered, opens the same search
again.

Source: SST571.RPG lines 232-250 (startup prompt), lines 345-372 (WFIRST -> GETPHN;
YPHCNT IFNE 1 -> CALL SST862; WTEPHN blank -> ERR,10; TSNAM blank -> ERR,18), lines
375-384 (KC indicator 62 -> CALL SST862), and GETPHN lines 825-843 (STETYP 'S' count;
exactly one -> auto-fill).

---

### BR-009: Date From Must Be Entered, Valid, In Range, and On/After the System Date

**Rule:** The Date From (8 digits, day-month-year) must not be zero, must be a valid date
(checked by the shared date validator SGM525), must be within the allowed year range
(checked by DAT506, which also supplies the specific range error message), and must be on
or after the system date (no backdating in this module -- the backdatable sibling module
is SST590). The day-of-week literal for the date is then read from the calendar file
(INVCAL) for display.

**Business Impact:**
- Blank date: "Date from must not be blank !"
- Invalid date: "Date from must be in YYYYMM format." (wording says YYYYMM; the check is a
  day-month-year format check -- a wording quirk in the source)
- Out-of-year-range: the message returned by DAT506 is shown.
- Before the system date: "Date from must be >= system date."

Source: SST571.RPG lines 389-441 (VFRDT IFEQ *ZERO -> ERR,12; DAT507 DMY -> YMD into
WFRDT; SGM525 -> ERR,13; DAT506 -> SETON 22; DAT512 -> century + YMD; CHAIN INVCAL ->
YDYFR = DATLIT; WFRDT IFLT WSYSD -> ERR,16).

---

### BR-010: Date To Must Be Entered, Valid, In Range, and Not Before Date From

**Rule:** The Date To (8 digits, day-month-year) is validated the same way as Date From
(non-zero, valid date, year range) and must not be before Date From. The day-of-week
literal for the date is read from the calendar file for display.

**Business Impact:**
- Blank date: "Date to must not be blank !"
- Invalid date: "Date to must be in YYYYMM format."
- Out-of-year-range: the message returned by DAT506 is shown.
- Date To before Date From: "Date to must be >= date from."

Source: SST571.RPG lines 444-494 (VTODT IFEQ *ZERO -> ERR,14; SGM525 -> ERR,15; DAT506 ->
SETON 23; WTODT IFLT WFRDT -> ERR,17; DAT512 -> century + YMD; CHAIN INVCAL -> YDYTO =
DATLIT).

---

### BR-011: The Distinct Weekdays of the Period Are Pre-loaded

**Rule:** After both dates validate, the module clears the session audit file (WRKAUD) and
scans the calendar file (INVCAL) from Date From through Date To, recording the set of
distinct weekday names (e.g. Monday, Tuesday...) that occur in the period. This set is
used to decide which normal-class schedules are active in the period. The weekday name is
stored in the WRKAUD record field WRKCEN.

Source: SST571.RPG lines 496-516 (WRKAUD delete loop; SETLL INVCAL at Date From; read
forward to Date To; CHAIN WRKAUD by weekday; not found -> WRKCEN = DATDAY, WRITER WRKAUD).

---

### BR-012: Normal Classes Are Included When Their Scheduled Day Falls in the Period

**Rule:** For the school, each class (SGMCLSL2) has its meeting schedules read (SGMCLJL1,
one or more per class). A schedule is eligible only if its schedule end date is not before
Date From, its schedule start date is not after Date To, and its start date is not equal
to its end date. The class contributes students only if the schedule's meeting day of the
week is one of the weekdays that occur in the period (from BR-011). When a matching
schedule is found, the class's students are listed once (the first matching schedule
triggers the listing). Classes whose schedules do not position (single-schedule layout)
fall back to a direct chain with the same weekday check.

Source: SST571.RPG LDSFLE lines 684-726 (SETLL/READE SGMCLSL2 by YTRNUM; per class
SETLL/READE SGMCLJL1; SCJEDT IFLT WFRDT / SCJSDT ORGT WTODT / SCJSDT OREQ SCJEDT -> skip;
MOVE SCJDAY(10) WDAYN; CHAIN WRKAUD found -> skip; not found -> SETON 68, EXSR GETNSL,
GOTO NXTCLS; N68 -> CHAIN SGMCLJL1 fallback).

---

### BR-013: On-Demand Classes Contribute Eligible Sessions

**Rule:** On-demand classes for the school (SGMCLML1, keyed by class type 'D' and school)
are included when the class is active (status 'A'). For each active on-demand class, the
session records (SSTMTFL1) with status 'W' or 'B' and a session start date within the
period (on/after Date From and on/before Date To) are listed as rows of that class. The
session start/end dates are shown on the subfile row (converted to day-month-year), the
row key holds the session number, and the row is marked as an on-demand row (class type
'D'). The phone/name resolution for the row uses the session number as the lookup key; a
row whose lookup fails is shown but not selectable.

Source: SST571.RPG LDSFLE lines 729-774 (CLMKEY SETLL/READE SGMCLML1; SCMSTS IFEQ 'A';
SETLL/READE SSTMTFL1 by SCMCLN; SFLSTS IFEQ 'W' OR 'B'; SFLSDT IFGE WFRDT ANDLE WTODT;
SCMSSD/SCMAED display conversion; Z-ADDSFNUMB YSNUMB; Z-ADDSCMCLN YCLNUM; EXSR GETMST;
MOVEL 'D' YCMTYP).

---

### BR-014: Enrolments Are Listed When They Overlap the Period

**Rule:** For a contributing normal class, each student-class record (SSTMTML2) is listed
only if: the enrolment start date is not equal to the enrolment end date, the enrolment
start date is not after Date To, and the enrolment end date is either zero or not before
Date From. A student who is currently inactive (quit or enrolment ended) is still listed
when the enrolment overlaps the chosen period. There is no GIRO/payment filter in this
module.

Source: SST571.RPG GETNSL lines 780-821 (SSMCSD IFEQ SSMCED / ORGT WTODT / SSMCED ORNE 0
ANDLT WFRDT -> skip; Z-ADDSCLNUM YCLNUM; EXSR GETMST; MOVEL 'N' YCMTYP).

---

### BR-015: The Household Age Limit Decides Between Own Phone and Household Phone

**Rule:** The module reads the household age limit from the system options file (OPTIONS,
option 8220, field 52, variable WAGEL); if the option record is missing, the limit is 0
(everyone is treated as an adult). For each student with a birth date (SSTMST), the age is
computed by the shared age program (SST509, birth date + system date). If the student's
age is on/after the household age limit, the student's OWN handphone is used and must be
valid for the row to be selectable (a blank or invalid own phone makes the row not
selectable; no household fallback applies in this branch). If the student's age is below the
limit (or the birth date is zero, giving age 0), the module skips the own-phone check and
goes directly to the household fallback (BR-017). The commented-out code around this
block shows the intent: "age >= household age limit, skip rec cos only allow parents
HP" -- in the active code the adult branch validates the own phone instead of skipping.

Source: SST571.RPG lines 17, 40-41 (OPTIONS F-spec and I-spec, 16074), lines 118-122
(OPEN OPTIONS; CHAIN 8220; N99 -> WAGEL = 0; CTLQNV(52) -> WAGEL), GETMST lines 853-868
(AGE = 0; if SSBDAT <> 0 CALL SST509), lines 871-872 (comment + AGE IFGE WAGEL active),
line 918 (ELSE -> EXSR GETHHY).

---

### BR-016: A Valid Own Handphone Is Required for Adult Selection

**Rule:** For students whose computed age is on/after the household age limit (see BR-015;
a student with no birth date has age 0, which is an "adult" only when the limit is 0),
the personal handphone (from the student contact record)
is checked: it must not be blank, must start with '+' immediately followed by '+65' (the
'+65' prefix is stripped before the format check), and must pass the shared mobile-format
program CHKMBL. Students that pass are pre-marked 'X', counted, and shown with phone-
type label "Student"; students that fail are shown but not selectable (blank Sel, row
highlighted).

Source: SST571.RPG GETMST lines 873-909 (SSPAGR blank -> indicator 61; FIRST# '+' and
INI# '+65' -> strip -> CHKMBL; ERRHP# 'Y' -> indicator 61; else SEL = 'X', YHPTYP =
SRC,1 "Student", WCNT +1). CHKMBL internals: Unable to determine from source code (not
staged).

---

### BR-017: Household Handphone Fallback for Younger Students

**Rule:** For students below the household age limit, the module reads the household
contact logical file (SSTHHYL1) by the student's household number (without using the
student's own phone). For each household contact it applies the same '+65' prefix and
format validation; the first household contact with a valid phone is used: the student
becomes selectable ('X'), is counted, and the phone-type label shows the contact's role
(Father, Mother, or Guardian). If no household contact is valid, the student remains not
selectable.

**Technical note:** an earlier version read the household master (*STHHD) directly; that
chain is commented out (15122) and the household logical (SSTHHYL1) read replaced it.

Source: SST571.RPG line 919 (EXSR GETHHY in the age-below-limit branch), GETHHY lines
940-980 (SETLL/READE SSTHHYL1 by SSHHDN; prefix/format validation; first valid -> YSPAGR,
GETTYP, SEL 'X', WCNT +1), GETTYP lines 984-996 (SHYTYP F -> SRC,2 Father, M -> SRC,3
Mother, G -> SRC,4 Guardian), and F-spec line 27 (15122F*STHHD disabled).

---

### BR-018: The SMS Balance Must Cover the Selectable Students

**Rule:** After the subfile is loaded, if the number of selectable (valid-handphone)
students exceeds the school's remaining SMS balance, "SMS bal qty is not sufficient for
this school to send message." is shown. If there are no selectable students at all, "There
is no record selected for SMS to be sent." is shown and the user stays on the school
screen.

Source: SST571.RPG lines 124-126 (balance from OPTIONE 0183 field 103; 0 if the record is
missing), lines 521-532 (WCNT IFGT WBALN -> ERR,8; WCNT IFEQ 0 -> ERR,9).

---

### BR-019: Sel Accepts X (Select) or I (View) Only

**Rule:** In the Sel column the user may key 'X' (select this student) or 'I' (view). 'I'
opens the class-information program (SGM601) for normal-class rows (by class number), or
the student-detail program (SGM663) for on-demand and other rows (by row key and class
number); a viewed row is not counted as selected. Any other non-blank value is cleared on
the row (the row is updated) and "Pls use 'X' to select student." is shown on the next
pass.

Source: SST571.RPG lines 575-601 (SEL 'X' -> count; SEL 'I' with YCMTYP 'N' -> CALL SGM601
PARM YCLNUM; SEL 'I' otherwise -> CALL SGM663 PARM YSNUMB, YCLNUM; SEL IFNE ' ' -> ERR,11,
clear, UPDAT).

---

### BR-020: Cmd07 (Accept) Writes the Selected Students to the Work Files

**Rule:** Pressing Cmd07 (Accept) after a clean Sel validation first deletes any existing
records in the session log, then scans all subfile rows. For each 'X'-marked row not
already present in the session log (checked by student number against the work-file
logical WRKLBLL1), the module writes: (a) a send-log record with the student name,
handphone, and school (WRKLBL); and (b) a message record with the row key, the first
message segment, and the second message segment (WRKFIL). Rows without 'X' are cleared
on the screen. If no 'X' rows remain, "There is no record selected for SMS to be sent."
is shown. On success the sending school number is returned to the controller and the
status is set to 'OK'.

Source: SST571.RPG lines 619-663 (WRKLBLL1 delete loop; second loop: SEL 'X' -> WSNUMB
CHAIN WRKLBLL1; not found -> WRITER WRKLBL + WRITER WRKFIL (WFDAF1 = WMHTX1, WFDAF2 =
MSGTX2) + ZCNT; ZCNT IFEQ 0 -> ERR,9; line 662 (return text as header) commented out;
CANCOD = 'OK'). Line 551 (Z-ADD YTRNUM OUTSTR) sets the sending school.

---

### BR-021: The Controller Sends Via the Shared SMS Sender on Status OK

**Rule:** After SST571 returns, the controller continues only when the status is 'OK'. It
then calls the shared SMS sending program SST951 with the message source ('By Others'),
message type ('From School'), the school number (returned by the program), the reference
source type 'C' (initialised in the screen program, "C=Student"), and the two message
segments. On exit, all overrides are removed and the four work members (WRKLBLL1, WRKLBL,
WRKFIL, WRKAUD) are zeroed. The internal behaviour of SST951 is Unable to determine from
source code (not staged).

Source: SST571CL.CLP lines 47-58 (CALL SST571; IF &CANCOD *NE 'OK' GOTO END; CALL SST951
PARM(&MSGSRC &MSGTYP &SCH &REFSRC &MSGTX1 &MSGTX2); END: DLTOVR *ALL, ZAPMBR x4).

---

### BR-022: Cmd01 (Return) Exits Without Sending

**Rule:** Pressing Cmd01 (Return) on the text screen sets the status to 'NK' and ends the
program; pressing Cmd01 on the school or selection screens returns to the previous screen
without sending. The controller sees a status other than 'OK' and skips the SMS sending
call entirely.

Source: SST571.RPG lines 202-205 (KA on SCRN0 -> CANCOD 'NK', GOTO END), lines 287 and
562 (KA -> GOTO SCR00 / GOTO SCR01) and SST571CL.CLP line 50.

---

### BR-023: Leftover Work-File Records From a Previous Session Are Deleted

**Rule:** At startup the module positions at the first record of the session work files
and deletes any existing records in the WRKLBL (via its logical WRKLBLL1) and WRKFIL
members. The WRKAUD (weekday) member is cleared again, and re-loaded, each time the date
pair passes validation, and the session log is re-deleted again on the Accept pass. So
each session starts with an empty log even if the same member was reused.

Source: SST571.RPG lines 144-157 (startup delete loops on WRKLBLL1 and WRKFIL), lines
496-501 (WRKAUD delete loop before the calendar scan), and lines 619-625 (WRKLBLL1 delete
loop on the Accept pass).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: To Inform Urgent Matters By Sch] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Controller: create work members WRKLBL, WRKLBLL1, WRKFIL, WRKAUD, override files]
    D --> E[SST571: clear old work-file records, load template 57 text into the message field, load household age limit option, set screen date]
    E --> F[SCRN0: edit the message text, pre-filled from the template]
    F --> G{Cmd01}
    G -- yes --> H[Status NK, end, controller skips send]
    G -- no --> I{Template exists and active, text present, default school contact resolved}
    I -- no --> J[Error, redisplay SCRN0] --> F
    I -- yes --> K[SCRN1: School Base, contact, Date From and Date To, preview]
    K --> L{Cmd02 Search School}
    L -- yes --> M[Open authorised school search SGM526, load school] --> N
    K --> N{School entered, exists, authorised}
    N -- no --> O[Error: school invalid or not authorised] --> K
    N -- yes --> P[Resolve school contact: auto if one, else SST862 search; Cmd03 re-searches]
    P --> Q{Contact phone and name present}
    Q -- no --> R[Error: contact missing] --> K
    Q -- yes --> S{Date From and Date To entered, valid dates, in range, Date From on/after system date, Date To not before Date From}
    S -- no --> T[Error: date blank, invalid, out of range, too early, or inverted] --> K
    S -- yes --> U[Collect the distinct weekdays of the period from the calendar into WRKAUD]
    U --> V[Load subfile: normal classes whose scheduled day is in the period, active on-demand classes with in-period sessions, enrolments overlapping the period, own phone for adults and household fallback for younger students pre-selected X]
    V --> W{Selectable count fits SMS balance and greater than 0}
    W -- no --> X[Error: balance insufficient or no selectable student] --> K
    W -- yes --> Y[SCRN2/SCRN3: adjust Sel marks, I views class or student detail]
    Y --> Z{Sel values valid X, I or blank}
    Z -- no --> AA[Clear invalid Sel, show use X message] --> Y
    Z -- yes --> AB{Cmd07 Accept}
    AB -- no, Enter --> Y
    AB -- yes --> AC{Any X row}
    AC -- no --> Y
    AC -- yes --> AD[Clear old log records, write selected students to WRKLBL and WRKFIL, return school, status OK]
    AD --> AE[Controller: call SST951 with message headers and segments, then cleanup and zero members]
```

Narrative:

1. The user selects the module. SST571CL performs the SGM580 School User check (type
   'SCH', minimum level 1). On failure the program ends silently.
2. The controller prepares the four per-session work-file members. SST571 clears the work
   files, loads the fixed template 57 text into the message field, loads the household
   age limit option, and opens the text screen.
3. The user edits the message text (Cmd01 returns without sending).
4. On the school screen the school base is confirmed or searched (Cmd02/SGM526), the
   contact is resolved (auto or via SST862/Cmd03), and the Date From/Date To pair is
   validated (including the on/after-system-date guard); the distinct weekdays of the
   period are collected and the student subfile loads with valid phones pre-selected.
5. The user adjusts the 'X' marks (or views with 'I') and presses Cmd07; the selected
   students are written to the work files and the status 'OK' is returned.
6. The controller calls SST951 to dispatch the SMS and then cleans up the work members.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1, program 'SST571' | Program ends silently, no screen |
| V-002 | SCRN0 | SMS template 57 | Must exist in the template master | "Template Message does not exist." |
| V-003 | SCRN0 | SMS template 57 | Must have status 'A' (active) | "Template Message is not active, not allow to send." |
| V-004 | SCRN0 | Message text | Must not be blank | "Please enter your text." |
| V-005 | SCRN1 | School Base | Must not be zero | "Please enter a valid school code." |
| V-006 | SCRN1 | School Base | Must exist in the School Master | "School code does not exist." |
| V-007 | SCRN1 | School Base | User must be authorised (SGM527) | "You are not authorised to send sms for this store." |
| V-008 | SCRN1 | School contact phone | Must be present (auto or SST862) | "Contact phone number not found.Pls check SMS school contact file." |
| V-009 | SCRN1 | Name Appeared in SMS | Must be present | "Store Name is blank, check School Contac# !" |
| V-010 | SCRN1 | Date From | Must not be blank | "Date from must not be blank !" |
| V-011 | SCRN1 | Date From | Must be a valid date (SGM525) | "Date from must be in YYYYMM format." |
| V-012 | SCRN1 | Date From | Must be in the allowed year range (DAT506) | Message returned by DAT506 |
| V-013 | SCRN1 | Date From | Must be on/after the system date | "Date from must be >= system date." |
| V-014 | SCRN1 | Date To | Must not be blank | "Date to must not be blank !" |
| V-015 | SCRN1 | Date To | Must be a valid date (SGM525) | "Date to must be in YYYYMM format." |
| V-016 | SCRN1 | Date To | Must be in the allowed year range (DAT506) | Message returned by DAT506 |
| V-017 | SCRN1 | Date pair | Date To must be on/after Date From | "Date to must be >= date from." |
| V-018 | SCRN1 | Selectable students vs balance | Count must be within the SMS balance and greater than 0 | "SMS bal qty is not sufficient..." or "There is no record selected for SMS to be sent." |
| V-019 | SCRN2 | Subfile rows | Must not be empty | "There is no record in the browse list. Please check." |
| V-020 | SCRN2 | Sel column | Only 'X', 'I', or blank allowed | Row cleared, "Pls use 'X' to select student." |
| V-021 | SCRN2 | Accept result | At least one 'X' row required | "There is no record selected for SMS to be sent." |

---

## 7. Data Entities

### System Options (OPTIONS)

**Purpose:** System options file. This module chains option 8220 to obtain the household
age limit (WAGEL, field 52); if the record is missing the limit is 0. Provable fields:
CTLQNV at position 52 (age limit); the I-spec renames CTLQAL to STLQAL. Full layout:
Unable to determine from source code.

### Class List (SGMCLSL2) / Class Schedule (SGMCLJL1)

**Purpose:** Classes by school; each class has one or more meeting schedules. Provable
fields: class number (SCLNUM), schedule start date (SCJSDT), schedule end date (SCJEDT),
meeting day of week (SCJDAY). Full layouts: Unable to determine from source code.

### On-Demand Class List (SGMCLML1) / On-Demand Session (SSTMTFL1)

**Purpose:** On-demand classes (keyed by class type 'D' + school) with status (SCMSTS),
class number (SCMCLN), and their session records with status (SFLSTS), session number
(SFNUMB), session start (SCMSSD), session start key (SFLSDT) and end (SCMAED) dates.
Full layouts: Unable to determine from source code.

### Student-Class Registration (SSTMTML2)

**Purpose:** Per-class student enrolment records. Provable fields: student number
(SSNUMB), class (SCLNUM), enrolment start (SSMCSD), enrolment end (SSMCED), household
number (SSHHDN). Full layout: Unable to determine from source code.

### Calendar (INVCAL)

**Purpose:** Calendar file keyed by century + year-month-day. Supplies the day-of-week
literal (DATLIT) for the entered dates and is scanned to collect the distinct weekdays of
the period (DATDAY). Provable fields: DATCEN (century), DATBAK (date), DATDAY, DATLIT.
Full layout: Unable to determine from source code.

### Student Master (SSTMSX) / Student Contact (SSTMST) / Household Contact (SSTHHYL1)

Student name lookup (SSNAME) by student number; the personal handphone (SSPAGR) and birth
date (SSBDAT) from the student contact; household contact logical by household number
(SSHHDN) with contact phone (SHYHPN) and type (SHYTYP: F/M/G -> Father/Mother/Guardian).
Full layouts: Unable to determine from source code.

### SMS Template Master (MKTSMT) / SMS School Contact (MKTSTE)

Template number 57 (status SMTSTS -- must be 'A'; full text SMTTXT pre-fills the message
field and supplies the contact-block fragments). School-type ('S') contacts with phone
(STEPHN) and name (STENAM). Full layouts: Unable to determine from source code.

### School Master (TBLSTR) / System Control (MENUCTL) / System Options Balance (OPTIONE)

TBLSTR validates the school and supplies the name (STRNAM). MENUCTL supplies the
header/footer. OPTIONE (option 0183, field 103) supplies the SMS balance (missing record
treated as 0). Definitions: Unable to determine from source code.

### Work Files (WRKLBL/WRKLBLL1, WRKFIL, WRKAUD)

Multi-member session files prepared by the controller. WRKLBL holds the per-recipient
send-log records; WRKFIL holds the per-recipient message records (row key + the two
message segments); WRKAUD holds the set of distinct weekday names occurring in the chosen
period (weekday stored in the WRKCEN field; cleared and re-loaded on each valid date
pair). Definitions: Unable to determine from source code.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (type 'SCH', MINLVL=1, program 'SST571'), called by SST571CL | Available (SCSRC) |
| SST571 | Main screen program | This module |
| SST951 | Shared SMS sending program (controller, after status OK) | Not found |
| SGM526 | Authorised school search popup (Cmd02) | Available (staged in _SUBPROGRAMS per README) |
| SGM527 | School access authority check | Available (staged in _SUBPROGRAMS per README) |
| SST862 | SMS school contact search (auto-prompt and Cmd03) | Not found |
| SGM601 | Class information popup (Sel 'I', normal class) | Not staged |
| SGM663 | Student detail popup (Sel 'I', on-demand/other) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Shared date format validator (Date From / Date To) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range check for the dates (also supplies the range error message) | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY to YMD, YMD to DMY) | Available (staged in _SUBPROGRAMS) |
| DAT512 | Split a date into century + year-month-day (calendar key) | Available (staged in _SUBPROGRAMS) |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| SST509 | Compute age from birth date and system date | Not staged |
| CHKMBL | Mobile number format check | Not found |
| MBRGET | Obtain work-file member name (controller) | Available (staged in _SUBPROGRAMS per README) |
| ADDMBR | Add member to work file (controller) | Available (staged in _SUBPROGRAMS per README) |
| ADDLFMBR | Add member to logical work file (controller) | Available (staged in _SUBPROGRAMS per README) |
| ZAPMBR | Zero a work-file member (controller cleanup) | Available (staged in _SUBPROGRAMS per README) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| OPTIONS | Read (chain 8220) | Household age limit; definition not staged |
| SGMCLSL2 | Read (positioned by school) | Class list; definition not staged |
| SGMCLJL1 | Read (positioned/chain by class) | Meeting schedules (renamed SGMCLJ in the F-spec); definition not staged |
| SGMCLML1 | Read (positioned by type 'D' + school) | On-demand classes; definition not staged |
| SSTMTFL1 | Read (positioned by on-demand class) | On-demand sessions; definition not staged |
| SSTMTML2 | Read (positioned by class) | Student-class enrolments; definition not staged |
| INVCAL | Read (chain + positioned scan) | Calendar: weekday literals and period weekday set; definition not staged |
| SSTMSX | Read (chain by student) | Student name; definition not staged |
| SSTMST | Read (chain by student) | Student handphone + birth date; definition not staged |
| SSTHHYL1 | Read (positioned by household) | Household contact fallback; definition not staged |
| MKTSMT | Read (chain by template number 57) | Template text and status; definition not staged |
| MKTSTE | Read (positioned by school, type 'S') | School contact resolution; definition not staged |
| TBLSTR | Read (chain by school) | School validation and name |
| OPTIONE | Read (chain by option 0183) | SMS balance; definition not staged |
| MENUCTL | Read (chain key 1) | Screen header/footer |
| WRKLBLL1 | Read/position/delete + chain (dedupe) | Session log logical; definition not staged |
| WRKLBL | Write (send-log records) | Session log; definition not staged |
| WRKFIL | Write (message records) | Session message file; definition not staged |
| WRKAUD | Write/read/chain/delete (weekday set) | Session weekday audit; definition not staged |

Note: the household master *STHHD F-spec is present but disabled (commented out, 15122);
the household logical SSTHHYL1 replaced it.

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SST571CL with program type 'SCH' and MINLVL=1, program name 'SST571' |
| Access level | Hardcoded as 1 in SST571CL; requires a source change to modify |
| Per-school authority | SGM527 checked for the entered School Base (error 1); the Cmd02 search is restricted to schools the user is authorised for (SGM526 with the internal user number) |
| Internal user number | Resolved by SGM580 in the controller and passed into the screen program |
| Write authority | The screen program writes only to the per-session WRKLBL/WRKFIL/WRKAUD work files |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 21 elements, 68 characters
each). All 18 declared messages with text are used by this program:

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "You are not authorised to send sms for this store." | SGM527 rejects the entered school |
| ERR,2 | "Please enter a valid school code." | School Base is zero |
| ERR,3 | "School code does not exist." | School not found in the School Master |
| ERR,4 | "There is no record in the browse list. Please check." | Subfile has no rows on the selection screen |
| ERR,5 | "Template Message does not exist." | Template 57 missing |
| ERR,6 | "Template Message is not active, not allow to send." | Template 57 status not 'A' |
| ERR,7 | "Please enter your text." | Message text blank |
| ERR,8 | "SMS bal qty is not sufficient for this school to send message." | Selectable student count exceeds the balance |
| ERR,9 | "There is no record selected for SMS to be sent." | No selectable/select 'X' student |
| ERR,10 | "Contact phone number not found.Pls check SMS school contact file." | School contact phone missing |
| ERR,11 | "Pls use 'X' to select student." | Sel holds a value other than X, I, or blank |
| ERR,12 | "Date from must not be blank !" | Date From zero |
| ERR,13 | "Date from must be in YYYYMM format." | Date From fails the SGM525 format check (wording quirk) |
| ERR,14 | "Date to must not be blank !" | Date To zero |
| ERR,15 | "Date to must be in YYYYMM format." | Date To fails the SGM525 format check (wording quirk) |
| ERR,16 | "Date from must be >= system date." | Date From before the system date |
| ERR,17 | "Date to must be >= date from." | Date To before Date From |
| ERR,18 | "Store Name is blank, check School Contac# !" | Name Appeared in SMS blank |

ERR,19 to ERR,21 are declared (blank) and never assigned. The year-range checks (V-012,
V-016) use the message returned by DAT506 itself, not an ERR entry.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| SMS sender not staged | SST951 (the actual dispatcher), SST862 (contact search), CHKMBL, and SST509 (age computation) are not in staging. Delivery mechanics, balance decrement, and the age algorithm cannot be documented. | BR-021, BR-008, BR-016, BR-015 |
| Template locked to number 57 | The template number is hardcoded; changing the message wording requires a change to template 57 itself (or a source change). The template text is fully editable on screen, so wording changes can be done in the template without code. | BR-003 |
| Age-limit option semantics | The household age limit comes from OPTIONS 8220 field 52; the exact business meaning of the value (and its units) is Unable to determine from source code. If the option record is missing, the limit is 0 and every student is treated as an adult. | BR-015 |
| On-demand rows keyed by session number | For on-demand rows the row key is the session number (SFNUMB), which is used as the lookup key for name/phone; the business meaning is Unable to determine from source code (file definitions not staged). | BR-013 |
| Work-file definitions not staged | WRKLBL/WRKLBLL1/WRKFIL/WRKAUD layouts are absent; the send-log consumer is not staged either. | BR-020, BR-023 |
| Balance treated as 0 when the option record is missing | A missing balance record silently becomes 0 (no dedicated "record does not exist" error here). | BR-018 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in the controller. | BR-002 |
| Date wording quirk | The date-format errors say "YYYYMM" but the check is a day-month-year format check. | BR-009, BR-010 |

---

## 12. Considerations for Modernisation

1. **Make the template selectable** (or configurable per school) instead of hardcoding
   number 57.
2. **Recover or rebuild the SMS chain** (SST951, SST862, CHKMBL, SST509) and the work-
   file definitions before migration.
3. **Document the household age-limit option** (OPTIONS 8220) and its units before
   re-implementing the phone-resolution rule.
4. **Correct the date-format error wording** ("YYYYMM" -> day/month/year).
5. **Keep or retire the household-phone fallback** consciously; it broadens the recipient
   set to family members for younger students.
6. **Replace shared date utilities** (DATE10, DAT507, DAT512, SGM525, DAT506, INVCAL
   scan) with native date handling.

---

*End of SST571 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SST571CL_To_Inform_Urgent_Matters_By_Sch\SST571FM.DSPF*
*Business rules traced to local staged source: SST571.RPG, SST571CL.CLP, SST571FM.DSPF*
*Document standard: Business View v2 | December 2026*

*Provenance: S600 -- copied+adapted from S590 set (same program SST571 under two S Nos); S-No metadata updated*
