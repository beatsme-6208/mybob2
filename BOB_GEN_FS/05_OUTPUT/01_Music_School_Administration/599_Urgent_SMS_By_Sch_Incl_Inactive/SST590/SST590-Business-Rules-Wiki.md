# Urgent SMS By Sch - Incl Inactive
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Urgent SMS
By Sch - Incl Inactive module (SST590) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised school user compose an urgent-matters SMS (a fixed template
with two editable text portions), pick the school base and the SMS school contact, enter a
Date From and Date To (backdating is allowed, so students who are currently inactive but
were enrolled in the period are included), review the list of students of the school's
classes (normal and on-demand) who were enrolled in that period, select the students, and
hand the selected recipients to the shared SMS sending chain.

**DDS screen references:** SCRN0 (two message text portions), SCRN1 (school / contact /
dates / preview), SCRN2 (subfile control), SCRN3 (subfile row), SCRN4 (overlay: error line,
command keys, Sel help) -- confirmed from local read of
01_SOURCE_FILE\SST590CL_Urgent_SMSBy_Sch_Incl_Inactive\SST590FM.DSPF.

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

The Urgent SMS By Sch - Incl Inactive module (screen shows "SST590-1" on the text screen
and "SST590-2" on the setup screen) is a three-stage screen flow:

1. **Stage 1 (SCRN0):** the message frame is pre-filled from a fixed SMS template
   (template number 50, hardcoded) into two editable portions (a first portion of up to 256
   characters and a second portion of up to 120 characters on screen).
2. **Stage 2 (SCRN1):** the user confirms the School Base (the user's default school is
   loaded on the first pass), the SMS school contact (phone + the name that appears in the
   SMS), and a Date From / Date To pair (day-month-year). Because the dates may be in the
   past, currently inactive students who were enrolled in the period are included.
3. **Stage 3 (SCRN2/SCRN3):** the subfile lists the students of the school's classes
   (normal classes whose scheduled meeting day falls within the period, and active
   on-demand classes with eligible sessions) whose enrolment overlaps the period, with
   household-phone fallback; the user adjusts the Sel marks (X = select, I = view) and
   presses Cmd07 (Accept).

The screen carries the notice: "Please be reminded that all SMS sent will be logged. You
are responsible for the message contents sent."

| Property | Value |
|---|---|
| Module Name | Urgent SMS By Sch - Incl Inactive |
| Primary Program | SST590 |
| Controller | SST590CL |
| Screen File | SST590FM (record formats SCRN0, SCRN1, SCRN2, SCRN3, SCRN4) |
| Primary Database Files | SGMCLSL2 (class list), SGMCLJL1 (class schedules), SGMCLML1 (on-demand classes), SSTMTFL1 (on-demand sessions), SSTMTML2 (student-class registration), INVCAL (calendar), SSTMSX (student name), SSTMST (student phone), SSTHHYL1 (household contacts), MKTSMT (SMS template), MKTSTE (SMS school contact) |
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
| 2 | Navigate to the menu that offers Urgent SMS By Sch - Incl Inactive |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, program type 'SCH', minimum level 1, program name 'SST590') |
| 5 | The controller prepares four per-session work-file members (WRKLBL, WRKLBLL1, WRKFIL, WRKAUD) and the message text entry screen (SCRN0) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SST590-User-Stories.md.

- **US-001:** Secure access to the backdatable urgent-matters SMS
- **US-002:** Compose the urgent message from the fixed template (two text portions)
- **US-003:** Choose the school base and the SMS school contact
- **US-004:** Enter and validate the Date From / Date To period (backdating allowed)
- **US-005:** Review and select the enrolled students of the period (normal + on-demand)
- **US-006:** Accept and hand the selected students to the SMS sending chain
- **US-007:** Return without sending

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module. The CL
controller retrieves the IBM i user profile and calls SGM580 (program type 'SCH', minimum
access level 1, program name 'SST590') before preparing the work files and launching
SST590. If the check fails, the program ends silently with no message. The resolved school
user number, default school number, and access level are passed into the screen program.

Source: SST590CL.CLP lines 28-32 (RTVUSRPRF, CALL SGM580 PARM 'SCH' ... 'SST590', IF
&CANCOD *NE 'OK' GOTO ENDALL) and lines 44-46 (parameters into SST590).

---

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1, fixed in the
controller program. It cannot be changed without a source code change and recompile.

Source: SST590CL.CLP line 15 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

---

### BR-003: The Message Uses a Hardcoded SMS Template (Number 50)

**Rule:** The module is locked to SMS template number 50 (hardcoded). At startup the
template text is loaded silently into both editable text portions; on the text screen pass
and again just before the preview assembly, the template must exist and must be active
(status 'A'), otherwise no message can be composed or sent.

**Business Impact:**
- Missing template: "Template Message does not exist."
- Inactive template: "Template Message is not active, not allow to send."

> **Note:** an inline comment in the code still reads "Hard Code Message #22"; the program
> header and the actual code use 50. The header/50 value is the effective one.

Source: SST590.RPG lines 144-168 (Z-ADD 50 WMTNUM; CHAIN MKTSMT; SMTTXT into YTXT1H and
YTXT2H), lines 190-204 (existence/active checks, ERR,5 / ERR,6), and lines 243-249
(re-check in preview assembly).

---

### BR-004: Both Text Portions Are Pre-filled; the First Portion Is Required

**Rule:** The fixed template pre-fills both editable portions: the first portion (YTXT1H,
256 characters) and the second portion (YTXT2H, shown as 120 characters on screen). On the
text screen pass the first portion must not be blank ("Please enter message in the 1st
portion of the msg text."). A second check exists in the code that fires when the first
portion is blank and the second is not -- which is already covered by the first check -- so
in effect a blank second portion does NOT raise an error; the second portion is optional in
the actual code. The apparent intent (both portions required) is Unable to determine from
source code; see Technical Observations.

Source: SST590.RPG lines 166-168 (pre-fill), lines 208-212 (YTXT1H IFEQ *BLANK -> ERR,7),
and lines 214-219 (redundant second check: YTXT1H IFEQ *BLANK AND YTXT2H ANDNE *BLANK ->
ERR,7).

---

### BR-005: The Full Message Is Assembled From the Two Portions and the Contact

**Rule:** The complete message is built as two segments: segment 1 = the first text
portion (YTXT1H); segment 2 = the second text portion (YTXT2H) + (template fragment:
contact-name portion) + (name appeared in SMS) + (template fragment: contact-phone portion)
+ (school contact phone) + (trailing template fragment). The preview (WMHTXT) is the two
segments concatenated and refreshes after the contact is resolved and before the send pass.
The exact wording of the fragments is held in the template record, not in this program.

Source: SST590.RPG lines 250-269 (WMHTX1 = YTXT1H; MSG11 = YTXT2H; MSGTX2 = MSG11 + MSG12
+ TSNAM + MSG14 + WTEPHN + MSG16; WMHTXT = WMHTX1 + WMHTX2) and lines 524-535 (re-assembly
before send).

---

### BR-006: The School Base Loads the Default School and Must Exist and Be Authorised

**Rule:** On the first pass the user's default school (from the SGM580 result) is loaded as
the School Base. The School Base number (3 digits) must not be zero, must exist in the
School Master (TBLSTR), and the signed-in user must be authorised for it (SGM527). Any
failure is shown on the error line. Once a school passes validation, the Cmd03 (School
Contact#) label is enabled.

**Business Impact:**
- Zero: "Please enter a valid school code."
- Not in School Master: "School code does not exist."
- Not authorised: "You are not authorised to send sms for this store."

Source: SST590.RPG lines 142, 222-223 (YTRNUM = 0 at startup; YTRNUM = INSTR# on first
pass) and lines 303-338 (validation chain, SETON 62).

---

### BR-007: Cmd02 Opens the Authorised School Search

**Rule:** Cmd02 (Search School) opens the authorised-school search program (SGM526) with
the signed-in user's internal user number. If a school is returned, it is loaded as the
School Base and the School Master name is displayed; the screen then refreshes (running the
full school validation).

Source: SST590.RPG lines 287-299 (KB -> CALL SGM526 PARM INUSR#, ZTRNUM; found -> YTRNUM;
CHAIN TBLSTR -> YTRNAM; GOTO SCR01).

---

### BR-008: The SMS School Contact Is Resolved Automatically or by Search

**Rule:** For the School Base, the module reads the SMS school contact file (MKTSTE) and
counts only contact rows of type 'S' (school contact). If the school has exactly one such
contact, the phone and name are filled automatically. If there are zero or several, the
school-contact search program (SST862) is opened and the user's choice is loaded. At
startup, if the auto-fill did not produce a phone or a name, SST862 is opened before the
first setup display. The contact phone and the "Name Appeared in SMS" must both be present
before the date validation runs:

- No phone: "Contact phone number not found.Pls check SMS school contact file."
- No name: "Store Name is blank, check School Contac# !"

Cmd03 (School Contact#), shown once a valid school is entered, opens the same search again.

Source: SST590.RPG lines 222-240 (startup prompt when WTEPHN or TSNAM blank), lines 341-368
(WFIRST -> GETPHN; YPHCNT IFNE 1 -> CALL SST862; WTEPHN blank -> ERR,10; TSNAM blank ->
ERR,18), lines 370-380 (KC indicator 62 -> CALL SST862), and GETPHN subroutine lines 808-826
(STETYP 'S' count; exactly one -> auto-fill).

---

### BR-009: Date From Must Be Entered, Valid, and In Range

**Rule:** The Date From (8 digits, day-month-year) must not be zero, must be a valid date
(checked by the shared date validator SGM525), and must be within the allowed year range
(checked by DAT506, which also supplies the specific range error message). The day-of-week
literal for the date is then read from the calendar file (INVCAL) for display.

**Business Impact:**
- Blank date: "Date from must not be blank !"
- Invalid date: "Date from must be in YYYYMM format." (wording says YYYYMM; the check is a
  day-month-year format check -- a wording quirk in the source)
- Out-of-year-range: the message returned by DAT506 is shown.

Source: SST590.RPG lines 385-430 (VFRDT IFEQ *ZERO -> ERR,12; DAT507 DMY -> YMD into WFRDT;
SGM525 -> ERR,13; DAT506 -> SETON 22; DAT512 -> century + YMD; CHAIN INVCAL -> YDYFR =
DATLIT).

---

### BR-010: Date To Must Be Entered, Valid, In Range, and Not Before Date From

**Rule:** The Date To (8 digits, day-month-year) is validated the same way as Date From
(non-zero, valid date, year range) and must not be before Date From. The day-of-week
literal for the date is read from the calendar file for display. Note: there is NO check
that the period is on or after the system date -- backdating is allowed by design (the
module's purpose is to include currently inactive students). A declared error text "Date
from must be >= system date." (ERR,16) is never used in the code.

**Business Impact:**
- Blank date: "Date to must not be blank !"
- Invalid date: "Date to must be in YYYYMM format."
- Out-of-year-range: the message returned by DAT506 is shown.
- Date To before Date From: "Date to must be >= date from."

Source: SST590.RPG lines 434-484 (VTODT IFEQ *ZERO -> ERR,14; SGM525 -> ERR,15; DAT506 ->
SETON 23; WTODT IFLT WFRDT -> ERR,17; DAT512 -> century + YMD; CHAIN INVCAL -> YDYTO =
DATLIT). ERR,16 is declared (line 988) but never assigned.

---

### BR-011: The Distinct Weekdays of the Period Are Pre-loaded

**Rule:** After both dates validate, the module clears the session audit file (WRKAUD) and
scans the calendar file (INVCAL) from Date From through Date To, recording the set of
distinct weekday names (e.g. Monday, Tuesday...) that occur in the period. This set is used
to decide which normal-class schedules are active in the period.

Source: SST590.RPG lines 486-506 (WRKAUD delete loop; SETLL INVCAL at Date From; read
forward to Date To; CHAIN WRKAUD by weekday; not found -> WRITER WRKAUD).

---

### BR-012: Normal Classes Are Included When Their Scheduled Day Falls in the Period

**Rule:** For the school, each class (SGMCLSL2) has its meeting schedules read (SGMCLJL1,
one or more per class). A schedule is eligible only if its schedule start date is not
before Date From, its schedule end date is not after Date To, and its start date is not
equal to its end date. The class contributes students only if the schedule's meeting day of
the week is one of the weekdays that occur in the period (from BR-011). When a matching
schedule is found, the class's students are listed once (the first matching schedule
triggers the listing).

Source: SST590.RPG lines 668-709 (SETLL/READE SGMCLSL2 by YTRNUM; per class SETLL/READE
SGMCLJL1; SCJEDT IFLT WFRDT / SCJSDT ORGT WTODT / SCJSDT OREQ SCJEDT -> skip; MOVE SCJDAY
WDAYN; CHAIN WRKAUD not found -> skip; found -> SETON 68, EXSR GETNSL, GOTO NXTCLS; plus
the N68/CHAIN fallback for a single-schedule class).

---

### BR-013: On-Demand Classes Contribute Eligible Sessions

**Rule:** On-demand classes for the school (SGMCLML1, keyed by class type 'D' and school)
are included when the class is active (status 'A'). For each active on-demand class, the
session records (SSTMTFL1) with status 'W' or 'B' are listed as students/sessions of that
class. A session start-date window check against Date From/Date To exists in the code but
is disabled (commented out, 20072), so eligible sessions are listed regardless of their
start date. The session start/end dates are shown on the subfile row, and the row is marked
as an on-demand row (class type 'D').

Source: SST590.RPG lines 712-755 (CLMKEY SETLL/READE SGMCLML1; SCMSTS IFEQ 'A'; SETLL/READE
SSTMTFL1 by SCMCLN; SFLSTS IFEQ 'W' OR 'B'; lines 721-722 disabled; SCMSSD/SCMAED display
conversion; YCMTYP 'D').

---

### BR-014: Enrolments Are Listed When They Overlap the Period (Inactive Included)

**Rule:** For a contributing normal class, each student-class record (SSTMTML2) is listed
only if: the enrolment start date is not equal to the enrolment end date, the enrolment
start date is not after Date To, and the enrolment end date is either zero or not before
Date From. Because the period may be in the past, a student who is currently inactive (quit
or enrolment ended) is still listed when the enrolment overlaps the chosen period. There is
no GIRO/payment filter in this module (unlike the GIRO sibling).

Source: SST590.RPG GETNSL lines 763-804 (SSMCSD IFEQ SSMCED / ORGT WTODT / SSMCED ORNE 0
ANDLT WFRDT -> skip).

---

### BR-015: A Valid Student Handphone Is Required for Selection

**Rule:** Each student's handphone (from the student contact record) is checked: it must not
be blank, must start with '+' immediately followed by '+65' (the '+65' prefix is stripped
before the format check), and must pass the shared mobile-format program CHKMBL. Students
that pass are pre-marked 'X', counted, and shown with phone-type label "Student"; students
that fail are shown but not selectable (blank Sel, row highlighted).

Source: SST590.RPG GETMST subroutine lines 844-881 (SSPAGR blank -> indicator 61; FIRST#
'+' and INI# '+65' -> strip -> CHKMBL; ERRHP# 'Y' -> indicator 61; else SEL = 'X', YHPTYP
= SRC,1 "Student", WCNT +1). CHKMBL internals: Unable to determine from source code (not
staged).

---

### BR-016: Household Handphone Fallback for Students Without a Valid Phone

**Rule:** If a student has no valid personal handphone, the module reads the household
contact logical file (SSTHHYL1) by the student's household number. For each household
contact it applies the same '+65' prefix and format validation; the first household contact
with a valid phone is used: the student becomes selectable ('X'), is counted, and the
phone-type label shows the contact's role (Father, Mother, or Guardian). If no household
contact is valid, the student remains not selectable.

**Technical note:** an earlier version read the household master (*STHHD) directly; that
chain is commented out (15122) and the household logical (SSTHHYL1) read replaced it.

Source: SST590.RPG lines 883-890 (indicator 61 -> EXSR GETHHY), GETHHY lines 909-949
(SETLL/READE SSTHHYL1 by SSHHDN; prefix/format validation; first valid -> YSPAGR, GETTYP,
SEL 'X', WCNT +1), GETTYP lines 953-965 (SHYTYP F -> SRC,2 Father, M -> SRC,3 Mother,
G -> SRC,4 Guardian), and F-spec line 25 (15122F*STHHD disabled).

---

### BR-017: The SMS Balance Must Cover the Selectable Students

**Rule:** After the subfile is loaded, if the number of selectable (valid-handphone)
students exceeds the school's remaining SMS balance, "SMS bal qty is not sufficient for
this school to send message." is shown. If there are no selectable students at all, "There
is no record selected for SMS to be sent." is shown and the user stays on the school
screen.

Source: SST590.RPG lines 105-107 (balance from OPTIONE 0183 field 103; 0 if the record is
missing), lines 511-522 (WCNT IFGT WBALN -> ERR,8; WCNT IFEQ 0 -> ERR,9).

---

### BR-018: Sel Accepts X (Select) or I (View) Only

**Rule:** In the Sel column the user may key 'X' (select this student) or 'I' (view). 'I'
opens the class-information program (SGM601) for normal-class rows (by class number), or
the student-detail program (SGM663) for on-demand and other rows (by student number and
class number); a viewed row is not counted as selected. Any other non-blank value is
cleared on the row (the row is updated) and "Pls use 'X' to select student." is shown on
the next pass.

Source: SST590.RPG lines 569-592 (SEL 'X' -> count; SEL 'I' with YCMTYP 'N' -> CALL SGM601
PARM YCLNUM; SEL 'I' otherwise -> CALL SGM663 PARM YSNUMB, YCLNUM; SEL IFNE ' ' -> ERR,11,
clear, UPDAT).

---

### BR-019: Cmd07 (Accept) Writes the Selected Students to the Work Files

**Rule:** Pressing Cmd07 (Accept) after a clean Sel validation scans all subfile rows. For
each 'X'-marked row not already present in the session log (checked by student number
against the work-file logical WRKLBLL1), the module writes: (a) a send-log record with the
student name, handphone, and school (WRKLBL); and (b) a message record with the student
number, the first message segment, and the second message segment (WRKFIL). If no 'X' rows
remain, "There is no record selected for SMS to be sent." is shown. On success the status
is set to 'OK'.

Source: SST590.RPG lines 610-646 (second loop: SEL 'X' -> WSNUMB CHAIN WRKLBLL1; not found
-> WRITER WRKLBL + WRITER WRKFIL (WFDAF1 = WMHTX1, WFDAF2 = WMHTX2) + ZCNT; ZCNT IFEQ 0 ->
ERR,9; CANCOD = 'OK'). The line that would return the entered text as the message header
is commented out (***).

---

### BR-020: The Controller Sends Via the Shared SMS Sender on Status OK

**Rule:** After SST590 returns, the controller continues only when the status is 'OK'. It
then calls the shared SMS sending program SST951 with the message source ('By Others'),
message type ('From School'), the school number (returned by the program), the reference
source (' '), and the two message segments. On exit, all overrides are removed and the four
work members (WRKLBLL1, WRKLBL, WRKFIL, WRKAUD) are zeroed. The internal behaviour of
SST951 is Unable to determine from source code (not staged).

Source: SST590CL.CLP lines 44-55 (CALL SST590; IF &CANCOD *NE 'OK' GOTO END; CALL SST951
PARM(&MSGSRC &MSGTYP &SCH &REFSRC &MSGTX1 &MSGTX2); END: DLTOVR *ALL, ZAPMBR x4).

---

### BR-021: Cmd01 (Return) Exits Without Sending

**Rule:** Pressing Cmd01 (Return) on the text screen sets the status to 'NK' and ends the
program; pressing Cmd01 on the school screen clears the contact fields and steps back to
the text screen; pressing Cmd01 on the selection screen returns to the school screen. The
controller sees a status other than 'OK' and skips the SMS sending call entirely.

Source: SST590.RPG lines 185-188 (KA on SCRN0 -> CANCOD 'NK', GOTO END), lines 279-283 (KA
on SCRN1 -> blank WTEPHN/TSNAM, GOTO SCR00), line 553 (KA on SCRN2 -> GOTO SCR01), and
SST590CL.CLP line 47.

---

### BR-022: Leftover Work-File Records From a Previous Session Are Deleted

**Rule:** At startup the module positions at the first record of the session work files and
deletes any existing records in the WRKLBL (via its logical WRKLBLL1) and WRKFIL members.
The WRKAUD (weekday) member is cleared again, and re-loaded, each time the date pair passes
validation. So each session starts with an empty log even if the same member was reused.

Source: SST590.RPG lines 125-138 (startup delete loops on WRKLBLL1 and WRKFIL) and
lines 486-491 (WRKAUD delete loop before the calendar scan).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Urgent SMS By Sch - Incl Inactive] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Controller: create work members WRKLBL, WRKLBLL1, WRKFIL, WRKAUD, override files]
    D --> E[SST590: clear old work-file records, load template 50 into both text portions, set screen date]
    E --> F[SCRN0: edit the two message text portions]
    F --> G{Cmd01}
    G -- yes --> H[Status NK, end, controller skips send]
    G -- no --> I{Template exists and active, first portion present}
    I -- no --> J[Error, redisplay SCRN0] --> F
    I -- yes --> K[SCRN1: School Base, contact, Date From and Date To, preview]
    K --> L{Cmd02 Search School}
    L -- yes --> M[Open authorised school search SGM526, load school] --> N
    K --> N{School entered, exists, authorised}
    N -- no --> O[Error: school invalid or not authorised] --> K
    N -- yes --> P[Resolve school contact: auto if one, else SST862 search; Cmd03 re-searches]
    P --> Q{Contact phone and name present}
    Q -- no --> R[Error: contact missing] --> K
    Q -- yes --> S{Date From and Date To entered, valid dates, in range, Date To not before Date From}
    S -- no --> T[Error: date blank, invalid, out of range, or inverted] --> K
    S -- yes --> U[Collect the distinct weekdays of the period from the calendar into WRKAUD]
    U --> V[Load subfile: normal classes whose scheduled day is in the period, active on-demand classes with eligible sessions, enrolments overlapping the period, valid handphone or household fallback pre-selected X]
    V --> W{Selectable count fits SMS balance and greater than 0}
    W -- no --> X[Error: balance insufficient or no selectable student] --> K
    W -- yes --> Y[SCRN2/SCRN3: adjust Sel marks, I views class or student detail]
    Y --> Z{Sel values valid X, I or blank}
    Z -- no --> AA[Clear invalid Sel, show use X message] --> Y
    Z -- yes --> AB{Cmd07 Accept}
    AB -- no, Enter --> Y
    AB -- yes --> AC{Any X row}
    AC -- no --> Y
    AC -- yes --> AD[Write selected students to WRKLBL and WRKFIL, status OK]
    AD --> AE[Controller: call SST951 with message headers and segments, then cleanup and zero members]
```

Narrative:

1. The user selects the module. SST590CL performs the SGM580 School User check (type 'SCH',
   minimum level 1). On failure the program ends silently.
2. The controller prepares the four per-session work-file members. SST590 clears the work
   files, loads the fixed template 50 into both text portions, and opens the text screen.
3. The user edits the two message portions (Cmd01 returns without sending).
4. On the school screen the school base is confirmed or searched (Cmd02/SGM526), the
   contact is resolved (auto or via SST862/Cmd03), and the Date From/Date To pair is
   validated; the distinct weekdays of the period are collected and the student subfile
   loads with valid phones (personal or household) pre-selected.
5. The user adjusts the 'X' marks (or views with 'I') and presses Cmd07; the selected
   students are written to the work files and the status 'OK' is returned.
6. The controller calls SST951 to dispatch the SMS and then cleans up the work members.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1, program 'SST590' | Program ends silently, no screen |
| V-002 | SCRN0 | SMS template 50 | Must exist in the template master | "Template Message does not exist." |
| V-003 | SCRN0 | SMS template 50 | Must have status 'A' (active) | "Template Message is not active, not allow to send." |
| V-004 | SCRN0 | First text portion | Must not be blank | "Please enter message in the 1st portion of the msg text." |
| V-005 | SCRN1 | School Base | Must not be zero | "Please enter a valid school code." |
| V-006 | SCRN1 | School Base | Must exist in the School Master | "School code does not exist." |
| V-007 | SCRN1 | School Base | User must be authorised (SGM527) | "You are not authorised to send sms for this store." |
| V-008 | SCRN1 | School contact phone | Must be present (auto or SST862) | "Contact phone number not found.Pls check SMS school contact file." |
| V-009 | SCRN1 | Name Appeared in SMS | Must be present | "Store Name is blank, check School Contac# !" |
| V-010 | SCRN1 | Date From | Must not be blank | "Date from must not be blank !" |
| V-011 | SCRN1 | Date From | Must be a valid date (SGM525) | "Date from must be in YYYYMM format." |
| V-012 | SCRN1 | Date From | Must be in the allowed year range (DAT506) | Message returned by DAT506 |
| V-013 | SCRN1 | Date To | Must not be blank | "Date to must not be blank !" |
| V-014 | SCRN1 | Date To | Must be a valid date (SGM525) | "Date to must be in YYYYMM format." |
| V-015 | SCRN1 | Date To | Must be in the allowed year range (DAT506) | Message returned by DAT506 |
| V-016 | SCRN1 | Date pair | Date To must be on/after Date From | "Date to must be >= date from." |
| V-017 | SCRN1 | Selectable students vs balance | Count must be within the SMS balance and greater than 0 | "SMS bal qty is not sufficient..." or "There is no record selected for SMS to be sent." |
| V-018 | SCRN2 | Subfile rows | Must not be empty | "There is no record in the browse list. Please check." |
| V-019 | SCRN2 | Sel column | Only 'X', 'I', or blank allowed | Row cleared, "Pls use 'X' to select student." |
| V-020 | SCRN2 | Accept result | At least one 'X' row required | "There is no record selected for SMS to be sent." |

> **Note:** there is deliberately no "Date from must be >= system date" check; backdating
> is a feature of this module. The ERR,16 text with that wording is declared but unused.

---

## 7. Data Entities

### Class List (SGMCLSL2) / Class Schedule (SGMCLJL1)

**Purpose:** Classes by school; each class has one or more meeting schedules. Provable
fields: class number (SCLNUM), schedule start date (SCJSDT), schedule end date (SCJEDT),
meeting day of week (SCJDAY). Full layouts: Unable to determine from source code.

### On-Demand Class List (SGMCLML1) / On-Demand Session (SSTMTFL1)

**Purpose:** On-demand classes (keyed by class type 'D' + school) with status (SCMSTS), and
their session records with status (SFLSTS), session start (SCMSSD) and end (SCMAED) dates,
and session number (SFNUMB). Full layouts: Unable to determine from source code.

### Student-Class Registration (SSTMTML2)

**Purpose:** Per-class student enrolment records. Provable fields: student number (SSNUMB),
class (SCLNUM), enrolment start (SSMCSD), enrolment end (SSMCED), household number
(SSHHDN). Full layout: Unable to determine from source code.

### Calendar (INVCAL)

**Purpose:** Calendar file keyed by century + year-month-day. Supplies the day-of-week
literal (DATLIT) for the entered dates and is scanned to collect the distinct weekdays of
the period (DATDAY). Full layout: Unable to determine from source code.

### Student Master (SSTMSX) / Student Contact (SSTMST) / Household Contact (SSTHHYL1)

Student name lookup (SSNAME) by student number; the personal handphone (SSPAGR); household
contact logical by household number (SSHHDN) with contact phone (SHYHPN) and type (SHYTYP:
F/M/G -> Father/Mother/Guardian). Full layouts: Unable to determine from source code.

### SMS Template Master (MKTSMT) / SMS School Contact (MKTSTE)

Template number 50 (status SMTSTS -- must be 'A'; text SMTTXT from which the fragments are
cut). School-type ('S') contacts with phone (STEPHN) and name (STENAM). Full layouts:
Unable to determine from source code.

### School Master (TBLSTR) / System Control (MENUCTL) / System Options (OPTIONE)

TBLSTR validates the school and supplies the name (STRNAM). MENUCTL supplies the
header/footer. OPTIONE (option 0183, field 103) supplies the SMS balance (missing record
treated as 0). Definitions: Unable to determine from source code.

### Work Files (WRKLBL/WRKLBLL1, WRKFIL, WRKAUD)

Multi-member session files prepared by the controller. WRKLBL holds the per-recipient
send-log records; WRKFIL holds the per-recipient message records (student number + the two
message segments); WRKAUD holds the set of distinct weekday names occurring in the chosen
period (cleared and re-loaded on each valid date pair). Definitions: Unable to determine
from source code.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (type 'SCH', MINLVL=1, program 'SST590'), called by SST590CL | Available (SCSRC) |
| SST590 | Main screen program | This module |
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
| CHKMBL | Mobile number format check | Not found |
| MBRGET | Obtain work-file member name (controller) | Available (staged in _SUBPROGRAMS per README) |
| ADDMBR | Add member to work file (controller) | Available (staged in _SUBPROGRAMS per README) |
| ADDLFMBR | Add member to logical work file (controller) | Available (staged in _SUBPROGRAMS per README) |
| ZAPMBR | Zero a work-file member (controller cleanup) | Available (staged in _SUBPROGRAMS per README) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMCLSL2 | Read (positioned by school) | Class list; definition not staged |
| SGMCLJL1 | Read (positioned/chain by class) | Meeting schedules (renamed SGMCLJ in the F-spec); definition not staged |
| SGMCLML1 | Read (positioned by type 'D' + school) | On-demand classes; definition not staged |
| SSTMTFL1 | Read (positioned by on-demand class) | On-demand sessions; definition not staged |
| SSTMTML2 | Read (positioned by class) | Student-class enrolments; definition not staged |
| INVCAL | Read (chain + positioned scan) | Calendar: weekday literals and period weekday set; definition not staged |
| SSTMSX | Read (chain by student) | Student name; definition not staged |
| SSTMST | Read (chain by student) | Student handphone; definition not staged |
| SSTHHYL1 | Read (positioned by household) | Household contact fallback; definition not staged |
| MKTSMT | Read (chain by template number 50) | Template text and status; definition not staged |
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
| Entry gate | SGM580 called from SST590CL with program type 'SCH' and MINLVL=1, program name 'SST590' |
| Access level | Hardcoded as 1 in SST590CL; requires a source change to modify |
| Per-school authority | SGM527 checked for the entered School Base (error 1); the Cmd02 search is restricted to schools the user is authorised for (SGM526 with the internal user number) |
| Internal user number | Resolved by SGM580 in the controller and passed into the screen program |
| Write authority | The screen program writes only to the per-session WRKLBL/WRKFIL/WRKAUD work files |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 21 elements, 68 characters
each). The 17 messages used by this program:

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "You are not authorised to send sms for this store." | SGM527 rejects the entered school |
| ERR,2 | "Please enter a valid school code." | School Base is zero |
| ERR,3 | "School code does not exist." | School not found in the School Master |
| ERR,4 | "There is no record in the browse list. Please check." | Subfile has no rows on the selection screen |
| ERR,5 | "Template Message does not exist." | Template 50 missing |
| ERR,6 | "Template Message is not active, not allow to send." | Template 50 status not 'A' |
| ERR,7 | "Please enter message in the 1st portion of the msg text." | First text portion blank |
| ERR,8 | "SMS bal qty is not sufficient for this school to send message." | Selectable student count exceeds the balance |
| ERR,9 | "There is no record selected for SMS to be sent." | No selectable/select 'X' student |
| ERR,10 | "Contact phone number not found.Pls check SMS school contact file." | School contact phone missing |
| ERR,11 | "Pls use 'X' to select student." | Sel holds a value other than X, I, or blank |
| ERR,12 | "Date from must not be blank !" | Date From zero |
| ERR,13 | "Date from must be in YYYYMM format." | Date From fails the SGM525 format check (wording quirk) |
| ERR,14 | "Date to must not be blank !" | Date To zero |
| ERR,15 | "Date to must be in YYYYMM format." | Date To fails the SGM525 format check (wording quirk) |
| ERR,17 | "Date to must be >= date from." | Date To before Date From |
| ERR,18 | "Store Name is blank, check School Contac# !" | Name Appeared in SMS blank |

> **Note:** ERR,16 ("Date from must be >= system date.") is declared in the array but never
> assigned -- backdating is allowed by design. ERR,19 to ERR,21 are declared (blank) and
> never assigned. The year-range checks (V-012, V-015) use the message returned by DAT506
> itself, not an ERR entry.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| SMS sender not staged | SST951 (the actual dispatcher), SST862 (contact search), and CHKMBL are not in staging. Delivery mechanics and balance decrement cannot be documented. | BR-020, BR-008, BR-015 |
| Template locked to number 50 | The template number is hardcoded; changing the message wording requires a change to template 50 itself (or a source change). An inline comment still references an older template number (22). | BR-003 |
| Second text portion not enforced | The code's second text check is redundant, so a blank second portion sends without error (the segment then carries only the contact block). The intent is Unable to determine from source code. | BR-004 |
| On-demand session window check disabled | The session start-date window check (20072) is commented out, so eligible on-demand sessions are listed regardless of their start date. | BR-013 |
| Work-file definitions not staged | WRKLBL/WRKLBLL1/WRKFIL/WRKAUD layouts are absent; the send-log consumer is not staged either. | BR-019, BR-022 |
| Balance treated as 0 when the option record is missing | A missing balance record silently becomes 0 (no dedicated "record does not exist" error here). | BR-017 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in the controller. | BR-002 |
| Unused error text | ERR,16 (system-date check) is declared but never used; a system-date guard may have been considered and dropped (backdating is intended). | BR-010 |

---

## 12. Considerations for Modernisation

1. **Make the template selectable** (or configurable per school) instead of hardcoding
   number 50.
2. **Recover or rebuild the SMS chain** (SST951, SST862, CHKMBL) and the work-file
   definitions before migration.
3. **Decide the intent for the second text portion** (enforce or drop the redundant check)
   and correct the date-format error wording ("YYYYMM" -> day/month/year).
4. **Re-enable or consciously remove the on-demand session window check** (currently
   disabled, 20072).
5. **Keep or retire the household-phone fallback** consciously; it broadens the recipient
   set to family members.
6. **Replace shared date utilities** (DATE10, DAT507, DAT512, SGM525, DAT506, INVCAL scan)
   with native date handling.

---

*End of SST590 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SST590CL_Urgent_SMSBy_Sch_Incl_Inactive\SST590FM.DSPF*
*Business rules traced to local staged source: SST590.RPG, SST590CL.CLP, SST590FM.DSPF*
*Document standard: Business View v2 | December 2026*

*Provenance: S599 -- copied+adapted from S589 set (same program SST590 under two S Nos); S-No metadata updated*
