# GIRO Student On Urgent Matters -Sch
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the GIRO
Student On Urgent Matters -Sch module (SST576) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised school user compose an urgent-matters SMS (a fixed template
with an editable text portion, e.g. a road name and period of road closure), pick the
school base and the SMS school contact, enter the Active GIRO month, review the list of
active GIRO students (with household-phone fallback) for that month, select the students,
and hand the selected recipients to the shared SMS sending chain.

**DDS screen references:** SCRN0 (message text entry), SCRN1 (school / contact / month /
preview), SCRN2 (subfile control), SCRN3 (subfile row), SCRN4 (overlay: error line,
command keys, Sel help) -- confirmed from local read of
01_SOURCE_FILE\SST576CL_GIRO_Student_On_Urgent_MattersSch\SST576FM.DSPF.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entity)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The GIRO Student On Urgent Matters -Sch module (screen shows "SST576-2" top right) is a
three-stage screen flow:

1. **Stage 1 (SCRN0):** the message frame is pre-filled from a fixed SMS template
   (template number 33, hardcoded); the user enters the editable text portion (the error
   message for a blank entry is "Please enter road name & period of road closure.", which
   indicates the intended content of this portion).
2. **Stage 2 (SCRN1):** the user confirms the School Base (the user's default school is
   pre-filled), the SMS school contact (phone + the name that appears in the SMS), and the
   Active GIRO month (YYYYMM). The full message preview is shown.
3. **Stage 3 (SCRN2/SCRN3):** the subfile lists the active GIRO students for that month
   (with household-phone fallback for students without a valid personal handphone); the
   user adjusts the Sel marks (X = select, I = view) and presses Cmd07 (Accept).

The screen carries the notice: "Please be reminded that all SMS sent will be logged. You
are responsible for the message contents sent."

| Property | Value |
|---|---|
| Module Name | GIRO Student On Urgent Matters -Sch |
| Primary Program | SST576 |
| Controller | SST576CL |
| Screen File | SST576FM (record formats SCRN0, SCRN1, SCRN2, SCRN3, SCRN4) |
| Primary Database Files | SGMCLSL2 (class list), SSTMTML2 (student-class registration), SSTPYM (payment check), SSTMSX (student name), SSTMST (student phone), SSTHHYL1 (household contacts), MKTSMT (SMS template), MKTSTE (SMS school contact) |
| Related Files | MENUCTL, TBLSTR, OPTIONE, WRKLBL/WRKLBLL1, WRKFIL |
| Business Area | Music School Administration -- Student / SMS |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu. The exact menu option
number was not confirmed from source code. Access requires a registered School User account
with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers GIRO Student On Urgent Matters -Sch |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, program type 'SCH', minimum level 1, program name 'SST576') |
| 5 | The controller prepares three per-session work-file members (WRKLBL, WRKLBLL1, WRKFIL) and the message text entry screen (SCRN0) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SST576-User-Stories.md.

- **US-001:** Secure access to the GIRO-student urgent-matters SMS
- **US-002:** Compose the urgent message text from the fixed template
- **US-003:** Choose the school base and the SMS school contact
- **US-004:** Set and validate the Active GIRO month
- **US-005:** Review and select the active GIRO students to receive the SMS
- **US-006:** Accept and hand the selected students to the SMS sending chain
- **US-007:** Return without sending

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module. The CL
controller retrieves the IBM i user profile and calls SGM580 (program type 'SCH', minimum
access level 1, program name 'SST576') before preparing the work files and launching
SST576. If the check fails, the program ends silently with no message. The resolved school
user number, default school number, and access level are passed into the screen program.

Source: SST576CL.CLP lines 28-32 (RTVUSRPRF, CALL SGM580 PARM 'SCH' ... 'SST576', IF
&CANCOD *NE 'OK' GOTO ENDALL) and lines 42-44 (parameters into SST576).

---

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1, fixed in the
controller program. It cannot be changed without a source code change and recompile.

Source: SST576CL.CLP line 15 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

---

### BR-003: The Message Uses a Hardcoded SMS Template (Number 33)

**Rule:** The module is locked to SMS template number 33 (hardcoded). At startup the
template text is loaded silently; on the text screen pass and again just before the preview
assembly, the template must exist and must be active (status 'A'), otherwise no message can
be composed or sent.

**Business Impact:**
- Missing template: "Template Message does not exist."
- Inactive template: "Template Message is not active, not allow to send."

Source: SST576.RPG lines 137-156 (Z-ADD 33 WMTNUM; CHAIN MKTSMT; load MSG00/MSG10 and
YTXT2H), lines 178-192 (existence/active checks on the text pass, ERR,5 / ERR,6), and
lines 224-230 (re-check in preview assembly).

---

### BR-004: The User Enters the Editable Text Portion of the Message

**Rule:** The fixed template provides the frame of the message; the editable portion
(template characters 28-227) is shown on the first screen (SCRN0, field YTXT2H, 227
characters). The user must enter text here; a blank text is rejected with "Please enter
road name & period of road closure." (the error text names the expected content).

Source: SST576.RPG lines 155-156 (MSG01 chars 1-27 and MSG02 chars 28-227 into YTXT2H),
line 167 (EXFMT SCRN0), and lines 196-200 (YTXT2H IFEQ *BLANK -> ERR,7).

---

### BR-005: The Full Message Is Assembled From Template Fragments and the Contact

**Rule:** The complete message is built as two segments: segment 1 = (the entered text) +
(template characters 228-246); segment 2 = (template fragment: contact-name portion) +
(name appeared in SMS) + (template fragment: "Contact phone:" style portion) + (school
contact phone) + (trailing template fragment). The preview (WMHTXT) is the two segments
concatenated and refreshes after the contact is resolved and before the send pass. The
exact wording of the fragments is held in the template record, not in this program.

Source: SST576.RPG lines 231-248 (WMHTX1 = YTXT2H + MSG03; MSGTX2 = MSG11 + TSNAM + MSG14
+ WTEPHN + MSG16; WMHTXT = WMHTX1 + WMHTX2) and lines 420-430 (re-assembly before send).

---

### BR-006: The School Base Is Pre-filled and Must Exist and Be Authorised

**Rule:** The user's default school (from the SGM580 result) is pre-filled on the school
screen. The School Base number (3 digits) must not be zero, must exist in the School Master
(TBLSTR), and the signed-in user must be authorised for it (SGM527). Any failure is shown
on the error line. Once a school passes validation, the Cmd03 (School Contact#) label is
enabled.

**Business Impact:**
- Zero: "Please enter a valid school code."
- Not in School Master: "School code does not exist."
- Not authorised: "You are not authorised to send sms for this store."

Source: SST576.RPG lines 133 (YTRNUM = INSTR# at startup), lines 278-313 (YTRNUM IFEQ
*ZERO -> ERR,2; CHAIN TBLSTR not found -> ERR,3; CALL SGM527, OUTCD1 not 'Y' -> ERR,1;
on pass SETON 62).

---

### BR-007: Cmd02 Opens the Authorised School Search

**Rule:** Cmd02 (Search School) opens the authorised-school search program (SGM526) with
the signed-in user's internal user number. If a school is returned, it is loaded as the
School Base and the School Master name is displayed; the screen then refreshes (running the
full school validation).

Source: SST576.RPG lines 262-274 (KB -> CALL SGM526 PARM INUSR#, ZTRNUM; found -> YTRNUM;
CHAIN TBLSTR -> YTRNAM; GOTO SCR01).

---

### BR-008: The SMS School Contact Is Resolved Automatically or by Search

**Rule:** For the School Base, the module reads the SMS school contact file (MKTSTE) and
counts only contact rows of type 'S' (school contact). If the school has exactly one such
contact, the phone and name are filled automatically. If there are zero or several, the
school-contact search program (SST862) is opened and the user's choice is loaded. At
startup, if the auto-fill did not produce a phone or a name, SST862 is opened before the
first display. The contact phone and the "Name Appeared in SMS" must both be present
before the student list loads:

- No phone: "Contact phone number not found.Pls check SMS school contact file."
- No name: "Store Name is blank, check School Contac# !"

Cmd03 (School Contact#), shown once a valid school is entered, opens the same search again.

Source: SST576.RPG lines 211-221 (startup prompt when WTEPHN or TSNAM blank), lines 315-331
(WFIRST -> GETPHN; YPHCNT IFNE 1 -> CALL SST862; WTEPHN blank -> ERR,10; TSNAM blank ->
ERR,14), lines 345-355 (KC indicator 62 -> CALL SST862), and GETPHN subroutine lines 643-661
(STETYP 'S' count; exactly one -> auto-fill).

---

### BR-009: The Active GIRO Month Must Be Entered, Valid, and In Range

**Rule:** The Active GIRO month (6 digits, YYYYMM) must not be zero, must be a valid
month (checked by the shared date validator SGM525), and must be within the allowed year
range (checked by DAT506, which also supplies the specific range error message). From the
month, the processing window is computed: Date From = Date To = the first day of that
month (year-month-day), then Date To is advanced by 30 days.

**Business Impact:**
- Blank month: "Active month not be blank."
- Invalid month: "Active month must be YYYYMM format."
- Out-of-year-range: the message returned by DAT506 is shown.

Source: SST576.RPG lines 359-402 (WFMTH IFEQ *ZERO -> ERR,12; build XYMD = WFMTH + 01;
DAT507 YMD->DMY; SGM525 -> ERR,13; DAT506 -> SETON 29; WFRDT = WTODT = XYMD; WTODT += 30).

---

### BR-010: The Subfile Is Built From the School's Classes

**Rule:** The class list for the school (SGMCLSL2, positioned by school number) drives the
subfile. A class is processed only if its class start date is not equal to its class end
date and its class start date is not after the window end date. Students are then read per
class from the student-class registration file (SSTMTML2).

Source: SST576.RPG lines 562-573 (SETLL/READE SGMCLSL2 by YTRNUM; SCLASD IFEQ SCLAED or
SCLASD ORGT WTODT -> skip class) and GETNSL lines 588-590 (SETLL/READE SSTMTML2 by class).

---

### BR-011: Only Currently Active Student Enrolments Are Listed

**Rule:** For each class, a student-class record is listed only if: the enrolment sequence
is not zero, the enrolment start date is not equal to the enrolment end date, the enrolment
start date is not after the window end date, and the enrolment end date is either zero or
not before the window start date. The enrolment start/end dates are shown on the subfile
row (converted to day-month-year for display).

Source: SST576.RPG lines 591-609 (SSPSEQ IFEQ 0 / SSMCSD OREQ SSMCED / SSMCSD ORGT WTODT /
SSMCED ORNE 0 ANDLT WFRDT -> skip) and lines 611-622 (YSMCSD/YSMCED display conversion via
DAT507).

---

### BR-012: The GIRO / Payment Filter Decides Which Students Are In Scope

**Rule:** For each active enrolment, the module chains the payment file (SSTPYM) by student
number and sequence. If a payment record IS found, the student is skipped. If no payment
record is found, the student is included only when the Active GIRO month falls within the
enrolment's payment period (payment start date not after the month, and payment end date
either zero or not before the month); otherwise the student is skipped. The staged source
does not define the business meaning of the SSTPYM file; the reading "students with a
payment record for the month are already paid and are excluded" is the most consistent
interpretation, but the exact business meaning is Unable to determine from source code
(SSTPYM not staged).

Source: SST576.RPG lines 599-609 (KPYM = SSNUMB + SSPSEQ; CHAIN SSTPYM; found (ind 64 = '1')
-> skip; not found (ind 64 = '0') -> SSPSDT IFGT WFMTH or SSPEDT ORLT WFMTH ANDNE 0 ->
skip).

---

### BR-013: A Valid Student Handphone Is Required for Selection

**Rule:** Each student's handphone (from the student contact record) is checked: it must
not be blank, must start with '+' immediately followed by '+65' (the '+65' prefix is
stripped before the format check), and must pass the shared mobile-format program CHKMBL.
Students that pass are pre-marked 'X', counted, and shown with phone-type label "Student";
students that fail are shown but not selectable (blank Sel, row highlighted).

Source: SST576.RPG GETMST subroutine lines 680-716 (SSPAGR blank -> indicator 61; FIRST#
'+' and INI# '+65' -> strip -> CHKMBL; ERRHP# 'Y' -> indicator 61; else SEL = 'X', YHPTYP
= SRC,1 "Student", WCNT +1). CHKMBL internals: Unable to determine from source code (not
staged).

---

### BR-014: Household Handphone Fallback for Students Without a Valid Phone

**Rule:** If a student has no valid personal handphone, the module reads the household
contact logical file (SSTHHYL1) by the student's household number. For each household
contact it applies the same '+65' prefix and format validation; the first household contact
with a valid phone is used: the student becomes selectable ('X'), is counted, and the
phone-type label shows the contact's role (Father, Mother, or Guardian). If no household
contact is valid, the student remains not selectable.

**Technical note:** an earlier version read the household master (*STHHD) directly; that
chain is commented out (15122) and the household logical (SSTHHYL1) read replaced it.

Source: SST576.RPG lines 718-724 (indicator 61 -> EXSR GETHHY), GETHHY lines 744-784
(SETLL/READE SSTHHYL1 by SSHHDN; prefix/format validation; first valid -> YSPAGR, GETTYP,
SEL 'X', WCNT +1), GETTYP lines 788-800 (SHYTYP F -> SRC,2 Father, M -> SRC,3 Mother,
G -> SRC,4 Guardian), and F-spec line 21 (15122F*STHHD disabled).

---

### BR-015: The SMS Balance Must Cover the Selectable Students

**Rule:** After the subfile is loaded, if the number of selectable (valid-handphone)
students exceeds the school's remaining SMS balance, "SMS bal qty is not sufficient for
this school to send message." is shown. If there are no selectable students at all, "There
is no record selected for SMS to be sent." is shown and the user stays on the school
screen.

Source: SST576.RPG lines 96-98 (balance from OPTIONE 0183 field 103; 0 if the record is
missing), lines 407-418 (WCNT IFGT WBALN -> ERR,8; WCNT IFEQ 0 -> ERR,9).

---

### BR-016: Sel Accepts X (Select) or I (View) Only

**Rule:** In the Sel column the user may key 'X' (select this student) or 'I' (view).
'I' opens the class-information program (SGM601) for normal-class rows (by class number),
or the student-detail program (SGM663) for other rows (by student number and class number);
a viewed row is not counted as selected. Any other non-blank value is cleared on the row
(the row is updated) and "Pls use 'X' to select student." is shown on the next pass.

Source: SST576.RPG lines 464-487 (SEL 'X' -> count; SEL 'I' with YCMTYP 'N' -> CALL SGM601
PARM YCLNUM; SEL 'I' otherwise -> CALL SGM663 PARM YSNUMB, YCLNUM; SEL IFNE ' ' -> ERR,11,
clear, UPDAT).

---

### BR-017: Cmd07 (Accept) Writes the Selected Students to the Work Files

**Rule:** Pressing Cmd07 (Accept) after a clean Sel validation scans all subfile rows. For
each 'X'-marked row not already present in the session log (checked by student number
against the work-file logical WRKLBLL1), the module writes: (a) a send-log record with the
student name, handphone, and school (WRKLBL); and (b) a message record with the student
number, the first message segment, and the contact segment (WRKFIL). If no 'X' rows
remain, "There is no record selected for SMS to be sent." is shown. On success the entered
text is returned as the message header and the status is set to 'OK'.

Source: SST576.RPG lines 505-541 (second loop: SEL 'X' -> WSNUMB CHAIN WRKLBLL1; not found
-> WRITER WRKLBL + WRITER WRKFIL + ZCNT; ZCNT IFEQ 0 -> ERR,9; MOVEL YTXT2H WTXT2H;
CANCOD = 'OK').

---

### BR-018: The Controller Sends Via the Shared SMS Sender on Status OK

**Rule:** After SST576 returns, the controller continues only when the status is 'OK'. It
then calls the shared SMS sending program SST951 with the message source ('By Others'),
message type ('From School'), the school number (returned by the program), the reference
source type 'C' (initialised in the screen program, "C=Student"), and the two message
segments. On exit, all overrides are removed and the
three work members (WRKLBLL1, WRKLBL, WRKFIL) are zeroed. The internal behaviour of SST951
is Unable to determine from source code (not staged).

Source: SST576CL.CLP lines 42-52 (CALL SST576; IF &CANCOD *NE 'OK' GOTO END; CALL SST951
PARM(&MSGSRC &MSGTYP &SCH &REFSRC &MSGTX1 &MSGTX2); END: DLTOVR *ALL, ZAPMBR x3).

---

### BR-019: Cmd01 (Return) Exits Without Sending

**Rule:** Pressing Cmd01 (Return) on the text screen sets the status to 'NK' and ends the
program; pressing Cmd01 on the school or selection screens returns to the previous screen.
The controller sees a status other than 'OK' and skips the SMS sending call entirely.

Source: SST576.RPG lines 173-176 (KA on SCRN0 -> CANCOD 'NK', GOTO END), lines 258 and 448
(KA -> GOTO SCR00 / SCR01), and SST576CL.CLP line 45.

---

### BR-020: Leftover Work-File Records From a Previous Session Are Deleted

**Rule:** At startup the module positions at the first record of the session work files and
deletes any existing records in the WRKLBL (via its logical WRKLBLL1) and WRKFIL members,
so each session starts with an empty log even if the same member was reused.

Source: SST576.RPG lines 117-129 (SETLL *LOVAL + READ + DELETE loops on WRKLBLL1 and
WRKFIL).

---

### BR-021: A Pre-filled Text Header Skips the Text Screen

**Rule:** The controller declares a pre-fill header variable (&TXT2H, 230 characters,
default blank). If a non-blank value is passed in, the program loads it as the entered text
and jumps straight to the preview-assembly/school stage, skipping the text entry screen
(and its template-existence and blank-text checks). With the default blank value the normal
text screen flow applies.

Source: SST576CL.CLP line 13 (DCL &TXT2H ... VALUE(' ')) and SST576.RPG lines 158-161
(WTXT2H IFNE *BLANK -> MOVEL into YTXT2H, GOTO SKSCR0).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: GIRO Student On Urgent Matters -Sch] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Controller: create work members WRKLBL, WRKLBLL1, WRKFIL, override files]
    D --> E[SST576: clear old work-file records, load template 33, default school pre-filled, set screen date]
    E --> F[SCRN0: enter text, e.g. road name and period of road closure]
    F --> G{Cmd01}
    G -- yes --> H[Status NK, end, controller skips send]
    G -- no --> I{Template exists and active, text present}
    I -- no --> J[Error, redisplay SCRN0] --> F
    I -- yes --> K[SCRN1: School Base, contact, Active GIRO month, preview]
    K --> L{Cmd02 Search School}
    L -- yes --> M[Open authorised school search SGM526, load school] --> N
    K --> N{School entered, exists, authorised}
    N -- no --> O[Error: school invalid or not authorised] --> K
    N -- yes --> P[Resolve school contact: auto if one, else SST862 search; Cmd03 re-searches]
    P --> Q{Contact phone and name present}
    Q -- no --> R[Error: contact missing] --> K
    Q -- yes --> S{Active GIRO month entered, valid format, in year range}
    S -- no --> T[Error: month blank or invalid] --> K
    S -- yes --> U[Compute window: month 1st to month 1st plus 30 days]
    U --> V[Load subfile: classes at school, active enrolments, GIRO/payment filter, valid handphone or household fallback pre-selected X]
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

1. The user selects the module. SST576CL performs the SGM580 School User check (type 'SCH',
   minimum level 1). On failure the program ends silently.
2. The controller prepares the three per-session work-file members. SST576 clears any
   leftover work-file records, loads the fixed template 33, pre-fills the default school,
   and opens the text screen.
3. The user enters the editable text (Cmd01 returns without sending).
4. On the school screen the school base is confirmed or searched (Cmd02/SGM526), the
   contact is resolved (auto or via SST862/Cmd03), and the Active GIRO month is entered and
   validated. The student subfile loads with valid phones (personal or household)
   pre-selected.
5. The user adjusts the 'X' marks (or views with 'I') and presses Cmd07; the selected
   students are written to the work files and the status 'OK' is returned.
6. The controller calls SST951 to dispatch the SMS and then cleans up the work members.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1, program 'SST576' | Program ends silently, no screen |
| V-002 | SCRN0 | SMS template 33 | Must exist in the template master | "Template Message does not exist." |
| V-003 | SCRN0 | SMS template 33 | Must have status 'A' (active) | "Template Message is not active, not allow to send." |
| V-004 | SCRN0 | Editable text | Must not be blank | "Please enter road name & period of road closure." |
| V-005 | SCRN1 | School Base | Must not be zero | "Please enter a valid school code." |
| V-006 | SCRN1 | School Base | Must exist in the School Master | "School code does not exist." |
| V-007 | SCRN1 | School Base | User must be authorised (SGM527) | "You are not authorised to send sms for this store." |
| V-008 | SCRN1 | School contact phone | Must be present (auto or SST862) | "Contact phone number not found.Pls check SMS school contact file." |
| V-009 | SCRN1 | Name Appeared in SMS | Must be present | "Store Name is blank, check School Contac# !" |
| V-010 | SCRN1 | Active GIRO month | Must not be blank | "Active month not be blank." |
| V-011 | SCRN1 | Active GIRO month | Must be a valid YYYYMM month (SGM525) | "Active month must be YYYYMM format." |
| V-012 | SCRN1 | Active GIRO month | Must be in the allowed year range (DAT506) | Message returned by DAT506 |
| V-013 | SCRN1 | Selectable students vs balance | Count must be within the SMS balance and greater than 0 | "SMS bal qty is not sufficient..." or "There is no record selected for SMS to be sent." |
| V-014 | SCRN2 | Subfile rows | Must not be empty | "There is no record in the browse list. Please check." |
| V-015 | SCRN2 | Sel column | Only 'X', 'I', or blank allowed | Row cleared, "Pls use 'X' to select student." |
| V-016 | SCRN2 | Accept result | At least one 'X' row required | "There is no record selected for SMS to be sent." |

---

## 7. Data Entities

### Class List (SGMCLSL2)

**Purpose:** Classes by school. Provable fields from this module's source: class number
(SCLNUM), class start date (SCLASD), class end date (SCLAED). Read positionally by school.
Full layout: Unable to determine from source code.

### Student-Class Registration (SSTMTML2)

**Purpose:** Per-class student enrolment records. Provable fields: student number (SSNUMB),
sequence (SSPSEQ), class (SSMCCL), enrolment start (SSMCSD), enrolment end (SSMCED),
payment period start (SSPSDT), payment period end (SSPEDT), household number (SSHHDN).
Full layout: Unable to determine from source code.

### Payment Record (SSTPYM)

**Purpose:** Chained by student number + sequence to apply the GIRO/payment filter (found
-> student skipped). Business meaning: Unable to determine from source code (not staged).

### Student Master (SSTMSX)

**Purpose:** Student name lookup (SSNAME) keyed by student number. Read-only.

### Student Contact (SSTMST)

**Purpose:** Student's personal handphone (SSPAGR) keyed by student number. If the record
is missing, the household fallback path applies. Read-only.

### Household Contact (SSTHHYL1)

**Purpose:** Logical household contact list keyed by household number (SSHHDN). Fields
provable from this module's source: contact phone (SHYHPN), contact type (SHYTYP: F/M/G ->
Father/Mother/Guardian). Full layout: Unable to determine from source code.

### SMS Template Master (MKTSMT)

**Purpose:** Register of SMS message templates. Read-only. This module uses only template
number 33: status (SMTSTS -- must be 'A') and the template text (SMTTXT, from which the
fragments are cut). Full layout: Unable to determine from source code.

### SMS School Contact (MKTSTE)

**Purpose:** Register of school SMS contacts; rows of contact type 'S' are counted per
school. Provable fields: contact type (STETYP), contact phone (STEPHN), contact name
(STENAM). Full layout: Unable to determine from source code.

### School Master (TBLSTR) / Global Control (MENUCTL) / System Options (OPTIONE)

TBLSTR validates the school and supplies the name (STRNAM). MENUCTL supplies the
header/footer. OPTIONE (option 0183, field 103) supplies the SMS balance (missing record
treated as 0). Definitions: Unable to determine from source code.

### Work Files (WRKLBL/WRKLBLL1, WRKFIL)

Multi-member session files prepared by the controller. WRKLBL holds the per-recipient
send-log records; WRKFIL holds the per-recipient message records. Definitions: Unable to
determine from source code.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (type 'SCH', MINLVL=1, program 'SST576'), called by SST576CL | Available (SCSRC) |
| SST576 | Main screen program | This module |
| SST951 | Shared SMS sending program (controller, after status OK) | Not found |
| SGM526 | Authorised school search popup (Cmd02) | Available (staged in _SUBPROGRAMS per README) |
| SGM527 | School access authority check | Available (staged in _SUBPROGRAMS per README) |
| SST862 | SMS school contact search (auto-prompt and Cmd03) | Not found |
| SGM601 | Class information popup (Sel 'I', normal class) | Not staged in _SUBPROGRAMS as a full set (see README note) |
| SGM663 | Student detail popup (Sel 'I', other classes) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Shared date format validator (Active GIRO month) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range check for the month (also supplies the range error message) | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (YMD to DMY and DMY to YMD) | Available (staged in _SUBPROGRAMS) |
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
| SSTMTML2 | Read (positioned by class) | Student-class enrolments; definition not staged |
| SSTPYM | Read (chain by student + sequence) | GIRO/payment filter; definition not staged |
| SSTMSX | Read (chain by student) | Student name; definition not staged |
| SSTMST | Read (chain by student) | Student handphone; definition not staged |
| SSTHHYL1 | Read (positioned by household) | Household contact fallback; definition not staged |
| MKTSMT | Read (chain by template number 33) | Template text and status; definition not staged |
| MKTSTE | Read (positioned by school, type 'S') | School contact resolution; definition not staged |
| TBLSTR | Read (chain by school) | School validation and name |
| OPTIONE | Read (chain by option 0183) | SMS balance; definition not staged |
| MENUCTL | Read (chain key 1) | Screen header/footer |
| WRKLBLL1 | Read/position/delete + chain (dedupe) | Session log logical; definition not staged |
| WRKLBL | Write (send-log records) | Session log; definition not staged |
| WRKFIL | Write (message records) | Session message file; definition not staged |

Note: the household master *STHHD F-spec is present but disabled (commented out, 15122);
the household logical SSTHHYL1 replaced it.

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SST576CL with program type 'SCH' and MINLVL=1, program name 'SST576' |
| Access level | Hardcoded as 1 in SST576CL; requires a source change to modify |
| Per-school authority | SGM527 checked for the entered School Base (error 1); the Cmd02 search is restricted to schools the user is authorised for (SGM526 with the internal user number) |
| Internal user number | Resolved by SGM580 in the controller and passed into the screen program |
| Write authority | The screen program writes only to the per-session WRKLBL/WRKFIL work files |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 21 elements, 68 characters
each). The 14 messages used by this program:

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "You are not authorised to send sms for this store." | SGM527 rejects the entered school |
| ERR,2 | "Please enter a valid school code." | School Base is zero |
| ERR,3 | "School code does not exist." | School not found in the School Master |
| ERR,4 | "There is no record in the browse list. Please check." | Subfile has no rows on the selection screen |
| ERR,5 | "Template Message does not exist." | Template 33 missing |
| ERR,6 | "Template Message is not active, not allow to send." | Template 33 status not 'A' |
| ERR,7 | "Please enter road name & period of road closure." | Editable text blank |
| ERR,8 | "SMS bal qty is not sufficient for this school to send message." | Selectable student count exceeds the balance |
| ERR,9 | "There is no record selected for SMS to be sent." | No selectable/select 'X' student |
| ERR,10 | "Contact phone number not found.Pls check SMS school contact file." | School contact phone missing |
| ERR,11 | "Pls use 'X' to select student." | Sel holds a value other than X, I, or blank |
| ERR,12 | "Active month not be blank." | Active GIRO month zero |
| ERR,13 | "Active month must be YYYYMM format." | Month fails the SGM525 format check |
| ERR,14 | "Store Name is blank, check School Contac# !" | Name Appeared in SMS blank |

> **Note:** ERR,15 to ERR,21 are declared in the array (blank) and never assigned. The
> year-range check (V-012) uses the message returned by DAT506 itself, not an ERR entry.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| SSTPYM business meaning unknown | The GIRO/payment filter (skip when a payment record is found) cannot be fully explained without the SSTPYM definition; the "already paid" reading is an interpretation. | BR-012 |
| SMS sender not staged | SST951 (the actual dispatcher), SST862 (contact search), and CHKMBL are not in staging. Delivery mechanics and balance decrement cannot be documented. | BR-018, BR-008, BR-013 |
| Template locked to number 33 | The template number is hardcoded; changing the message wording requires a change to template 33 itself (or a source change). | BR-003 |
| Work-file definitions not staged | WRKLBL/WRKLBLL1/WRKFIL layouts are absent; the send-log consumer is not staged either. | BR-017, BR-020 |
| Balance treated as 0 when the option record is missing | A missing balance record silently becomes 0 (no dedicated "record does not exist" error here). | BR-015 |
| Pre-fill path skips checks | If a non-blank &TXT2H is passed in, the template-existence and blank-text checks on the text screen are bypassed. | BR-021 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in the controller. | BR-002 |

---

## 12. Considerations for Modernisation

1. **Make the template selectable** (or configurable per school) instead of hardcoding
   number 33.
2. **Recover or rebuild the SMS chain** (SST951, SST862, CHKMBL) and the work-file
   definitions before migration.
3. **Document the SSTPYM filter** (what constitutes a "payment record" for the GIRO month)
   before re-implementing the student list.
4. **Keep or retire the household-phone fallback** consciously; it broadens the recipient
   set to family members.
5. **Guard the pre-fill path** so template/text validation still runs when a header is
   pre-filled.
6. **Replace shared date utilities** (DATE10, DAT507, SGM525, DAT506) with native date
   handling.

---

*End of SST576 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SST576CL_GIRO_Student_On_Urgent_MattersSch\SST576FM.DSPF*
*Business rules traced to local staged source: SST576.RPG, SST576CL.CLP, SST576FM.DSPF*
*Document standard: Business View v2 | December 2026*

*Provenance: S598 -- copied+adapted from S588 set (same program SST576 under two S Nos); S-No metadata updated*
