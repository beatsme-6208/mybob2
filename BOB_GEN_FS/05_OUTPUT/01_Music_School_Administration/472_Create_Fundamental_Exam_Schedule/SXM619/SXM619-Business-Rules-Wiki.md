# Create Fundamental Exam Schedule
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Create
Fundamental Exam Schedule module (SXM619) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised user create a fundamental (written) exam schedule for ONE
subject of ONE exam grade at a time: exam centre, date, studio, exam code (restricted to
the fundamental exam), examination grade, subject to schedule, start/end times, and up to
two examiners. A written fundamental exam has multiple schedules created by subjects; this
module creates them one subject at a time. Cmd07 (Grouping/Accept) hands the validated
payload to SXM621CL, which performs the actual accept; the save itself is not done by this
program.

**DDS screen references:** SCRN1 (single full-screen record; title 'Create Written
Fundamental Schedule'; note at row 20: '*Written Fundamental Exam will have multiple
schedule created by Subjects') -- confirmed from local read of
01_SOURCE_FILE\SXM619CL_Create_Fundamental_Exam_Schedule\SXM619FM.DSPF.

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

The Create Fundamental Exam Schedule module ("Create Written Fundamental Schedule" on
screen) lets an authorised user key one fundamental exam schedule session per subject.

Entry fields: Examination Centre (school number), Examination Date, Examination Studio,
Examination Code (must be the fundamental exam), Examination Grade (code), Subject To
Schedule (code), Schedule Start Time, Schedule End Time, and two examiner slots (Examiner
Number, with resolved Examiner Type and Name shown for each).

Search helpers: Cmd02 opens the authorised-school search (SGM526); Cmd03 opens the studio
search (SXM533); Cmd04 opens the exam code search (SXM505); Cmd05/Cmd06 open the examiner
search (SXM546) for examiner 1/2; Cmd08 opens the grade-subject search (SXM620) for the
Subject To Schedule field (it first verifies the keyed Examination Grade).

Every Enter re-runs the validation chain: centre existence and user authority, date
validity, studio and exam-code existence (with the fundamental-exam restriction), exam
grade existence and exam match, subject validity, start/end times, examiner existence,
invigilate-grade validity, duplicate-examiner check, and examiner cross-school clash scan.
Cmd07 (Grouping/Accept) hands off to SXM621CL. Cmd01 (Return) exits.

| Property | Value |
|---|---|
| Module Name | Create Fundamental Exam Schedule |
| Primary Program | SXM619 (copy of SXM600, written 13 Oct 2009) |
| Controller | SXM619CL |
| Screen File | SXM619FM (record format SCRN1) |
| Primary Database Files | SXMSDH (schedule header, record format SDHL3), GMSTD (studio), SXMENR (examiner master), SXMSUJ (exam subjects) |
| Related Files | TBLSTR (School Master), STCMST (Teacher Master), SXMTCH (Contract Teacher Master), SGMEXML1 (Exam Code Lookup), GMBSE (Exam Base), GMGRD (Grade Master, record format GRDL1), SXMIVG (Examiner Invigilate Grade), SXMEAPL2 (dead code), WRKEXM (dead code), MENUCTL (System Control) |
| Business Area | Music School Administration -- Exam |

---

## 2. How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
exact menu option number was not confirmed from source code. Access requires a registered
School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Create Fundamental Exam Schedule |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, program type 'SCH', minimum level 1, program name 'SXM619') |
| 5 | If authorised, the Create Written Fundamental Schedule screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM619-User-Stories.md.

- **US-001:** Secure access to fundamental schedule creation
- **US-002:** Key one subject-level fundamental exam schedule
- **US-003:** Search helpers for school, studio, exam code, examiners, and subjects
- **US-004:** Examiner assignment with invigilate-grade and clash protection
- **US-005:** Fundamental-exam and grade/subject integrity rules
- **US-006:** Grouping/Accept hand-off to the schedule follow-on chain

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SXM619CL) retrieves the IBM i user profile and calls SGM580
(program type 'SCH', minimum access level 1, program name 'SXM619') before launching
SXM619. If the check fails, the program ends silently with no message.

Source: SXM619CL.CLP lines 21-24 (RTVUSRPRF, CALL SGM580 PARM 'SCH' ... 'SXM619', IF &CANCOD *NE 'OK' GOTO END).

---

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1, fixed in the
controller program. It cannot be changed without a source code change and recompile.

Source: SXM619CL.CLP line 6 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

---

### BR-003: User Number Passed to the Screen Program

**Rule:** The controller passes the internal user number resolved by SGM580 to SXM619 as
its only parameter; the screen program uses it for the school-authority check.

Source: SXM619CL.CLP line 30 (CALL PGM(SXM619) PARM &INNBR) and SXM619.RPG lines 49-50
(*ENTRY PLIST PARM INNUMB).

---

### BR-004: Examination Centre Is Required and Must Exist

**Rule:** On every Enter the Examination Centre (school number) must be keyed and must
exist in the School Master. When found, the centre short name is displayed beside the
field.

**Business Impact:**
- Fail (blank): "Examination Centre cannot be blank !"
- Fail (not found): "Examination Centre not found, please check !"

Source: SXM619.RPG lines 337-349 (STRNO IFEQ 0 -> ERR,1; CHAIN TBLSTR not found -> ERR,2; found -> CTRNAM = STSHRT).

---

### BR-005: User Must Be Authorised for the Examined Centre

**Rule:** The shared authority program SGM527 checks whether the signed-in user's internal
user number is authorised for the entered school. If SGM527 does not return 'Y', the
entry is rejected. (The older per-store user-access file check SCHUAL was commented out in
March 2009 in this copy.)

**Business Impact:**
- Fail: "You are not authorised to access this school."

Source: SXM619.RPG lines 351-364 (CALL SGM527 with INNUMB, STRNO, OUTCDA; OUTCDA *NE 'Y' -> ERR,27; lines 352-364 SCHUAL chain commented out with 09032C*** markers).

---

### BR-006: Examination Date Is Required and Must Be a Valid Calendar Date

**Rule:** The Examination Date must be keyed, must pass the shared calendar-date check
(SGM525), and must pass a second shared date check (SST510) that supplies its own message
text on rejection. Scheduling on past dates is allowed (the past-date check is commented
out, inherited from SXM544's 2003 change).

**Business Impact:**
- Fail (blank): "Schedule Date cannot be blank !"
- Fail (SGM525): "Invalid Date keyed in !"
- Fail (SST510): the message supplied by SST510 is shown.

Source: SXM619.RPG lines 368-393 (date checks) and lines 404-411 (commented-out past-date block).

---

### BR-007: Examination Studio Is Required and Must Exist

**Rule:** The Examination Studio number must be keyed and must exist in the Studio Master
(the validation chain chains GMSTD; the Cmd03 search helper checks XMSTD). When found, the
exam type / base name is resolved through the Exam Base file.

**Business Impact:**
- Fail (blank): "Examination Studio must not be blank !"
- Fail (not found): "Examination Studio not found, please check !"

Source: SXM619.RPG lines 413-435 (STDNO IFEQ 0 -> ERR,5; CHAIN GMSTD via RTRSTD; not found -> ERR,6; found -> CHAIN GMBSE via RTRBSE, ITYPE = SGBSNM) and lines 146-171 (Cmd03: SXM533 search, CHAIN XMSTD; not found -> ERR,24 shown).

---

### BR-008: Examination Code Must Exist and Must Be the Fundamental Exam

**Rule:** The Examination Code must be keyed and must exist in the Exam Code Lookup
(SGMEXML1). In addition, its course base number must equal 104 -- only the fundamental
(written) exam may be scheduled here.

**Business Impact:**
- Fail (blank): "Examination Code must not be blank !"
- Fail (not found): "Examination Code not found, please check !"
- Fail (not fundamental): "Only Fundamental Exam is allowed for SCHEDULE !"

Source: SXM619.RPG lines 437-457 (EXAM IFEQ *BLANKS -> ERR,7; CHAIN SGMEXML1; SGBNUM IFNE 104 -> ERR,29; not found -> ERR,8; found -> EXMNUM = SXMNUM, EXMDSC = SXMNAM).

---

### BR-009: Examination Grade Is Required, Must Exist, and Must Match the Exam

**Rule:** The Examination Grade code must be keyed, must exist in the Grade Master lookup
(record format GRDL1), and the grade's exam number must equal the scheduled exam number.
The grade number and grade description are resolved for the schedule.

**Business Impact:**
- Fail (blank): "Examination Grade must not be blanks !"
- Fail (not found): "Examination Grade not exist, please check !"
- Fail (exam mismatch): "Examination Grade and Exam Code not match, please check !"

Source: SXM619.RPG lines 461-481 (GCODE IFEQ *BLANKS -> ERR,30; CHAIN GRDL1 -> ERR,31 if absent; SXMNUM IFNE EXMNUM -> ERR,32; found -> GRDNO = SXMGNU, GRDDSC = SXMGDS).

---

### BR-010: Subject To Schedule Is Required and Must Be a Valid Subject for the Grade

**Rule:** The Subject To Schedule code must be keyed and must exist in the Exam Subject
file (SXMSUJ) keyed by grade number + subject code. The subject description is displayed
when found. The same check runs inside the Cmd08 subject search (after the grade
verification) so the picked subject is always consistent with the keyed grade.

**Business Impact:**
- Fail (blank): "Subject To Schedule must not be blank !"
- Fail (invalid): "Subject To Schedule is inCorrect, please check !"

Source: SXM619.RPG CHKSUJ subroutine lines 899-917 (SUBJET IFEQ *BLANKS -> ERR,33; KEYSUB = GRDNO+SUBJET CHAIN SXMSUJ; not found -> ERR,34; found -> SUBDSC = SXSDSC) and lines 290-331 (Cmd08 handler).

---

### BR-011: Schedule Start and End Times Are Required and Ordered

**Rule:** Both times must be keyed. Each must be a valid time (0 to 2359 with minutes
00-59). The end time must be later than the start time. This module has NO break-window
fields (unlike the general Create New Exam Schedule module).

**Business Impact:**
- Fail (start blank): "Schedule Start Time must not be blank !"
- Fail (end blank): "Schedule End Time must not be blank !"
- Fail (invalid): "Invalid Time entered !"
- Fail (order): "Schedule End Time must be later than Start Time !"

Source: SXM619.RPG lines 485-535 (SSTIME zero -> ERR,9; out of range/minutes -> ERR,18; SETIME zero -> ERR,10; SSTIME GE SETIME -> ERR,11).

---

### BR-012: Examiner 1 Is Required; Examiner 2 Is Optional but Must Exist

**Rule:** Examiner slot 1 must be filled; slot 2 may be blank. Each keyed examiner number
must exist in the Examiner Master (SXMENR). There is no third examiner slot in this
module.

**Business Impact:**
- Fail (examiner 1 blank): "Examiner Number must not be blank !"
- Fail (examiner not found): "Examiner not exist, please check !"

Source: SXM619.RPG lines 539-557 (EN1 zero -> ERR,19; CHAIN SXMENR not found -> ERR,21) and lines 598-614 (EN2 optional; ERR,21 when keyed and not found).

---

### BR-013: Examiner Name and Type Are Resolved from Teacher or Contract-Teacher Master

**Rule:** Each existing examiner is classified by type from the Examiner Master. Type '1'
means a teacher: the name is resolved from the Teacher Master (STCMST) through SST508.
Any other type means a contract teacher: the name is resolved from the Contract Teacher
Master (SXMTCH) through SST508. If the underlying master record is missing, the name is
left blank (no error). NOTE: unlike the general module, this program does NOT check the
teacher quit date (the 2016 quit-date change is not present in this copy).

Source: SXM619.RPG lines 560-590 (EXMNT1 = SXETTY; '1' -> CHAIN STCMST -> CALL SST508 -> EXNER1; ELSE -> CHAIN SXMTCH -> CALL SST508; chain failures blank the name).

---

### BR-014: Examiner Must Hold a Valid Invigilate Grade for This Exam

**Rule:** Each keyed examiner must have an invigilate-grade record (SXMIVG) whose valid
window covers the examination date and whose grade entry (via the Grade Master, GMGRD)
matches the exam being scheduled. Expiry date zero means "no expiry" (treated as
99999999).

**Business Impact:**
- Fail: "Examiner not allow to invigilate this exam, please check!"

Source: SXM619.RPG CHKNER subroutine lines 810-860 (SETLL/READE SXMIVG by examiner number; SXIEDT zero -> 99999999; SCHYMD must be >= SXISDT and <= SXIEDT; CHAIN GMGRD by SXIGNU; grade's exam number must equal the scheduled exam; no match -> ERR,20 for slot 1/2).

---

### BR-015: No Duplicate Examiner Within the Schedule

**Rule:** The same examiner number may not be keyed in both examiner slots.

**Business Impact:**
- Fail: "Duplicate Examiner, please check !"

Source: SXM619.RPG lines 656-661 (EN1 IFEQ EN2 -> ERR,23).

---

### BR-016: Examiner Cross-School Clash Check (Date-Based, No Time Test)

**Rule:** The program scans the schedule file (SXMSDH, record format SDHL3) for all
non-void rows on the SAME examination date. Rows for the SAME school are skipped. For rows
at OTHER schools, if either of the new schedule's examiners appears in any of the row's
three examiner slots, the entry is rejected. IMPORTANT: this module performs NO time-overlap
test -- any other-school schedule for the same date with the same examiner in any slot
blocks the entry, even if the times do not overlap.

**Business Impact:**
- Fail: "Examiner schedule clashes with other school,please check !"

Source: SXM619.RPG lines 665-713 (RTRENR = SCHYMD; SETLL/READE SDHL3; SXSSTS 'V' skip; SXSSTR = STRNO skip; EN1/EN2 vs SXEEM1/2/3 -> ERR,28; no SSTIME/SXSETI comparison present).

---

### BR-017: Cmd02 Search for Authorised Exam School/Store

**Rule:** Pressing Cmd02 opens the shared school search (SGM526) for the signed-in user.
If a school number is returned, it is copied into the Examination Centre field and the
screen refreshes (the centre short name is resolved from the School Master).

Source: SXM619.RPG lines 130-142 (CALL SGM526 with INNUMB and STRNO; ZTRNUM non-zero -> STRNO = ZTRNUM; CHAIN TBLSTR for CTRNAM).

---

### BR-018: Cmd03/Cmd04/Cmd05/Cmd06/Cmd08 Search Helpers

**Rule:** Cmd03 opens the studio search (SXM533) for the entered school and fills the
studio number plus exam type/model; Cmd04 opens the exam code search (SXM505) and fills
the exam code with its name resolved from the exam lookup; Cmd05/Cmd06 open the examiner
search (SXM546) for examiner 1/2; Cmd08 opens the grade-subject search (SXM620): it first
re-verifies the keyed Examination Grade (existence and exam match, errors 30/32/31), then
calls SXM620 with the grade code and grade number, and fills the Subject To Schedule code
with its description resolved from the Exam Subject file. The layouts of SXM533, SXM505,
SXM620 cannot be documented here beyond their call interfaces (SXM546 is staged in its own
module folder; the others are not staged).

Source: SXM619.RPG lines 146-171 (Cmd03), 175-192 (Cmd04), 196-238 (Cmd05), 242-286
(Cmd06), 290-331 (Cmd08: grade re-check, CALL SXM620 GCODE/GRDNO/SUBJET, KEYSUB chain
SXMSUJ for SUBDSC).

---

### BR-019: Cmd07 (Grouping/Accept) Hands the Schedule to SXM621CL

**Rule:** After validation passes, pressing Cmd07 calls SXM621CL with 11 parameters (user
number, centre, studio, exam number, grade number, date, start time, end time, examiner 1,
examiner 2, subject) plus a command-key slot. If SXM621CL returns 'KA' the screen
redisplays unchanged; otherwise all entry fields are cleared and the screen resets. The
actual grouping/accept/save behaviour is inside SXM621CL, which is NOT staged: Unable to
determine from source code.

Source: SXM619.RPG lines 721-746 (CALL 'SXM621CL' 12 PARMs; CMDKEY IFEQ 'KA' -> GOTO
START; ELSE EXSR INITV, GOTO START).

---

### BR-020: Cmd01 (Return) Exits

**Rule:** Pressing Cmd01 at any point sets the last-key indicator and ends the program;
the controller then ends.

Source: SXM619.RPG lines 126 (KA DO -> GOTO END, CMD 01) and 750-751 (END TAG, SETON LR).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Create Fundamental Exam Schedule] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM619: blank screen with system date, ready for entry]
    D --> E{User action}
    E -- Cmd01 Return --> F[End program]
    E -- Cmd02/03/04/05/06/08 search --> G[Open search helper, fill field, redisplay] --> D
    E -- Enter or Cmd07 --> H{Centre keyed and exists?}
    H -- no --> I[Centre error, redisplay] --> D
    H -- yes --> J{User authorised for school, SGM527?}
    J -- no --> K[Not authorised error] --> D
    J -- yes --> L{Date keyed, valid calendar date, SST510 ok?}
    L -- no --> M[Date error] --> D
    L -- yes --> N{Studio keyed and exists, exam type resolved?}
    N -- no --> O[Studio error] --> D
    N -- yes --> P{Exam code keyed, exists, and is the fundamental exam?}
    P -- no --> Q[Exam code error or fundamental-only error] --> D
    P -- yes --> R{Grade keyed, exists, and matches exam?}
    R -- no --> S[Grade error] --> D
    R -- yes --> T{Subject keyed and valid for grade?}
    T -- no --> U[Subject error] --> D
    T -- yes --> V{Start/end times valid and ordered?}
    V -- no --> W[Time error] --> D
    V -- yes --> X{Examiner 1 keyed and exists, 2 exists?}
    X -- no --> Y[Examiner error] --> D
    X -- yes --> Z{Invigilate grade covers exam and date?}
    Z -- no --> AA[Not allowed to invigilate error] --> D
    Z -- yes --> AB{No duplicate examiner in slots?}
    AB -- no --> AC[Duplicate examiner error] --> D
    AB -- yes --> AD{No other-school same-date schedule with same examiner?}
    AD -- no --> AE[Examiner clash error] --> D
    AD -- yes --> AF{Cmd07 pressed?}
    AF -- no --> D
    AF -- yes --> AG[Call SXM621CL with full schedule payload]
    AG --> AH{Return KA?}
    AH -- yes --> D
    AH -- no --> AI[Clear all fields, reset screen] --> D
```

Narrative:

1. The user selects the module from the menu. SXM619CL performs the SGM580 School User
   check (type 'SCH', minimum level 1). On failure the program ends silently.
2. SXM619 displays the entry screen with the current system date. The user keys or
   searches centre, date, studio, exam code (fundamental only), grade, subject, times, and
   up to two examiners.
3. Every Enter re-runs the validation chain in fixed order; the first failure stops the
   chain and shows its message on the error line.
4. Cmd07 (Grouping/Accept) calls SXM621CL with the full validated payload; the schedule
   itself is created/handled by that follow-on program (not staged). If SXM621CL returns
   'KA' the screen redisplays; otherwise the form is cleared for a fresh entry (the next
   subject).

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1 | Program ends silently, no screen |
| V-002 | SCRN1 | Examination Centre (every Enter) | Not blank; exists in School Master | "Examination Centre cannot be blank !" / "Examination Centre not found, please check !" |
| V-003 | SCRN1 | Examination Centre (every Enter) | SGM527 authority for the user | "You are not authorised to access this school." |
| V-004 | SCRN1 | Examination Date (every Enter) | Not blank; valid calendar date (SGM525); SST510 check | "Schedule Date cannot be blank !" / "Invalid Date keyed in !" / SST510 message |
| V-005 | SCRN1 | Examination Studio (every Enter) | Not blank; exists in Studio Master | "Examination Studio must not be blank !" / "Examination Studio not found, please check !" |
| V-006 | SCRN1 | Examination Code (every Enter) | Not blank; exists in Exam Code Lookup; course base = 104 (fundamental) | "Examination Code must not be blank !" / "Examination Code not found, please check !" / "Only Fundamental Exam is allowed for SCHEDULE !" |
| V-007 | SCRN1 | Examination Grade (every Enter) | Not blank; exists in Grade Master; grade's exam matches exam code | "Examination Grade must not be blanks !" / "Examination Grade not exist, please check !" / "Examination Grade and Exam Code not match, please check !" |
| V-008 | SCRN1 | Subject To Schedule (every Enter) | Not blank; exists in Exam Subject file keyed grade+subject | "Subject To Schedule must not be blank !" / "Subject To Schedule is inCorrect, please check !" |
| V-009 | SCRN1 | Start / End Time | Not blank; valid 0-2359 with minutes 00-59; end > start | "Schedule Start/End Time must not be blank !" / "Invalid Time entered !" / "Schedule End Time must be later than Start Time !" |
| V-010 | SCRN1 | Examiner 1 | Not blank; exists in Examiner Master | "Examiner Number must not be blank !" / "Examiner not exist, please check !" |
| V-011 | SCRN1 | Examiner 2 (when keyed) | Exists in Examiner Master | "Examiner not exist, please check !" |
| V-012 | SCRN1 | Each examiner | Invigilate grade valid for exam and date | "Examiner not allow to invigilate this exam, please check!" |
| V-013 | SCRN1 | Examiner slots | Both slots do not hold the same examiner | "Duplicate Examiner, please check !" |
| V-014 | SCRN1 | Examiner clash | No other-school same-date schedule with the same examiner (no time test) | "Examiner schedule clashes with other school,please check !" |

---

## 7. Data Entities

### Exam Schedule Header (SXMSDH, record format SDHL3)

**Purpose:** The exam schedule records. SXM619 reads it for the examiner clash scan (all
non-void rows for the schedule date). Fields provable from this module's source: schedule
status (SXSSTS, 'V' = void), school number (SXSSTR), examiner slots 1-3 (SXEEM1, SXEEM2,
SXEEM3). Start/end times are NOT read by this module's clash scan. Full layout: Unable to
determine from source code (file source is not staged).

### Exam Studio Master (GMSTD; also XMSTD for the Cmd03 search check)

**Purpose:** Register of exam studios. Read-only. Full layout: Unable to determine from
source code.

### Exam Base (GMBSE)

**Purpose:** Exam base/type register; supplies the exam-type description and the course
base number used for the fundamental-exam test (must be 104).

### Exam Code Lookup (SGMEXML1)

**Purpose:** Code-keyed view over the exam master family. Fields provable from usage:
exam code, exam number (SXMNUM), exam name (SXMNAM), course base number (SGBNUM).

### Grade Master Lookup (GMGRD, record format GRDL1)

**Purpose:** Grade register accessed via a renamed record format. Fields provable from
usage: grade code (chain field), exam number of the grade (SXMNUM), grade number
(SXMGNU), grade description (SXMGDS).

### Exam Subject File (SXMSUJ)

**Purpose:** Subject register keyed by grade number + subject code. Fields provable from
usage: subject description (SXSDSC).

### School Master (TBLSTR)

**Purpose:** Register of schools/stores; centre validation and short-name display.

### Examiner Master (SXMENR)

**Purpose:** Register of examiners. Fields provable from usage: examiner real number
(SXRTNU), examiner type (SXETTY).

### Teacher Master (STCMST) and Contract Teacher Master (SXMTCH)

**Purpose:** Name sources for examiner display via SST508. No quit-date check in this
program.

### Examiner Invigilate Grade (SXMIVG)

**Purpose:** Per-examiner invigilate-grade validity window. Fields provable from usage:
examiner number, grade exam number (SXIGNU), valid-from date (SXISDT), valid-to date
(SXIEDT, zero = no expiry).

### Grade Master (GMGRD)

**Purpose:** Chained from the invigilate-grade file to resolve the grade's exam number.

### System Control (MENUCTL)

**Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text. Read-only.

### Dead-code files: SXMEAPL2, SXMECA, WRKEXM

**Purpose:** The VALID subroutine reads SXMEAPL2 (exam applications for the grade/exam,
with an SXMECA fundamental-flag branch), chains GMGRD, and writes WRKEXM -- but the only
call site ("EXSR VALID") is commented out at line 723. No live behaviour involves these
files.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (type 'SCH', MINLVL=1), called by SXM619CL | Available (SCSRC) |
| SXM619 | Main screen program | This module |
| SGM526 | Authorised school/store search (Cmd02) | Available (staged in _SUBPROGRAMS) |
| SXM533 | Exam studio search (Cmd03) | Not found |
| SXM505 | Exam code search (Cmd04) | Not found |
| SXM546 | Examiner search (Cmd05/06) | Available (staged folder SXM546_Examiner_Invigilate_Grade_Enquiry) |
| SXM620 | Grade-subject search (Cmd08) | Not found |
| SST508 | Teacher/examiner name formatting | Available (staged in _SUBPROGRAMS) |
| SGM525 | Calendar date validation | Available (staged in _SUBPROGRAMS) |
| SST510 | Second date check with message | Available (staged in _SUBPROGRAMS) |
| SGM527 | School access authority check | Available (staged in _SUBPROGRAMS) |
| SXM621CL | Grouping/Accept follow-on (Cmd07) | Not found |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY<->YMD) | Available (CTLSRC, staged in _SUBPROGRAMS) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| MENUCTL | Read (chain key 1) | Screen header/footer |
| TBLSTR | Read (chain) | Centre validation and short name |
| GMSTD | Read (chain) | Studio validation |
| GMBSE | Read (chain) | Exam type/base description; SGBNUM fundamental test |
| SGMEXML1 | Read (chain) | Exam code validation, exam number/name |
| GMGRD (recfmt GRDL1) | Read (chain) | Grade code validation, grade number/description, exam match |
| SXMSUJ | Read (chain) | Subject validation and description |
| SXMSDH (recfmt SDHL3) | Read (SETLL/READE by date) | Examiner clash scan; definition not staged |
| SXMENR | Read (chain) | Examiner existence, type, real number |
| STCMST | Read (chain) | Teacher name |
| SXMTCH | Read (chain) | Contract teacher name |
| SXMIVG | Read (SETLL/READE by examiner) | Invigilate grade validity window |
| SXMEAPL2 | Read (dead code) | Only inside uncalled subroutine VALID |
| SXMECA | Read (dead code) | Only inside uncalled subroutine VALID |
| WRKEXM | Write (dead code) | Only written inside uncalled subroutine VALID |
| SCHUAL | Commented out | Per-store user-access check removed 09032F |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SXM619CL with program type 'SCH' and MINLVL=1 |
| Access level | Hardcoded as 1 in SXM619CL; requires a source change to modify |
| Per-school authority | SGM527 checked for the entered Examination Centre on every Enter (error 27) |
| Internal user number | Resolved by SGM580 and passed to SXM619 as the single parameter INNUMB |
| Write authority | SXM619 writes nothing to database files on any live code path (the WRKEXM write lives in dead code) |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 34 elements, 60 characters
each).

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Examination Centre cannot be blank !" | Centre blank on any Enter |
| ERR,2 | "Examination Centre not found, please check !" | Centre not in School Master |
| ERR,3 | "Schedule Date cannot be blank !" | Date blank |
| ERR,4 | "Invalid Date keyed in !" | SGM525 rejects the date |
| ERR,5 | "Examination Studio must not be blank !" | Studio blank |
| ERR,6 | "Examination Studio not found, please check !" | Studio not in Studio Master |
| ERR,7 | "Examination Code must not be blank !" | Exam code blank |
| ERR,8 | "Examination Code not found, please check !" | Exam code not in lookup |
| ERR,9 | "Schedule Start Time must not be blank !" | Start time blank |
| ERR,10 | "Schedule End Time must not be blank !" | End time blank |
| ERR,11 | "Schedule End Time must be later than Start Time !" | End <= start |
| ERR,12 | "Tea Break Start Time must not be blank !" | Declared; never assigned (no break fields in this module) |
| ERR,13 | "Tea Break End Time must not be blank !" | Declared; never assigned |
| ERR,14 | "Tea Break End Time must be later than Start Time !" | Declared; never assigned |
| ERR,15 | "Invalid Lunch Break Start Time !" | Declared; never assigned |
| ERR,16 | "Lunch Break End Time must not be blank !" | Declared; never assigned |
| ERR,17 | "Lunch Break End Time must be later than Start Time !" | Declared; never assigned |
| ERR,18 | "Invalid Time entered !" | Any invalid time value |
| ERR,19 | "Examiner Number must not be blank !" | Examiner 1 blank |
| ERR,20 | "Examiner not allow to invigilate this exam, please check!" | Invigilate grade check fails |
| ERR,21 | "Examiner not exist, please check !" | Keyed examiner not in Examiner Master |
| ERR,22 | "The timing keyed in is out of range, please check !" | Declared; never assigned in this program |
| ERR,23 | "Duplicate Examiner, please check !" | Same examiner in both slots |
| ERR,24 | "You are not authorised to access this school." | Also shown on Cmd03 studio-search failure (mislabelled, see Technical Observations) |
| ERR,25 | "Schedule for passed date is not allowed !" | Declared; the past-date check is commented out, so never shown |
| ERR,26 | "Duplicate Schedule for same school/studio, please check !" | Declared; this module has no duplicate-schedule scan, so never shown |
| ERR,27 | "You are not authorised to access this school." | SGM527 rejects the centre |
| ERR,28 | "Examiner schedule clashes with other school,please check !" | Cross-school same-date examiner clash |
| ERR,29 | "Only Fundamental Exam is allowed for SCHEDULE !" | Exam course base is not 104 |
| ERR,30 | "Examination Grade must not be blanks !" | Grade code blank |
| ERR,31 | "Examination Grade not exist, please check !" | Grade code not in Grade Master |
| ERR,32 | "Examination Grade and Exam Code not match, please check !" | Grade's exam differs from keyed exam |
| ERR,33 | "Subject To Schedule must not be blank !" | Subject blank |
| ERR,34 | "Subject To Schedule is inCorrect, please check !" | Subject not valid for the grade |

> **Note:** The error line (SCRN1 row 19, column 11, red) shows the current message.
> Indicators 21-37 highlight the failing field group.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Accept/save program not staged | Cmd07 delegates everything to SXM621CL, which is not in staging. What "grouping/accept" actually stores cannot be documented. | BR-019 |
| Subject search not staged | SXM620 (Cmd08 grade-subject search) is actively called but its source is unavailable. | BR-018 |
| Other search helpers not staged | SXM533 (studio search) and SXM505 (exam code search) are actively called but their source is unavailable. | BR-018 |
| No time-overlap clash test | The examiner clash check is date-based only: an examiner scheduled at another school at a completely different time still blocks the entry. Users may find this overly strict. | BR-016 |
| No duplicate-schedule scan | Unlike the general Create New module, this program does NOT check for an existing schedule at the same school/studio/date/exam. Two subject schedules can collide at the same studio/time. | BR-016 |
| No teacher quit-date check | This copy lacks the 2016 quit-date rule; a terminated teacher can still be assigned in this module. | BR-013 |
| Hardcoded fundamental base number | The fundamental-exam test is the literal 104; if the fundamental exam's base number changes, the program must be recompiled. | BR-008 |
| Dead code with SXMECA branch | The VALID subroutine (with the SXMECA fundamental-flag logic) is never called; its call site is commented out. | -- |
| Mislabelled error on studio-search failure | Cmd03's studio-search failure shows ERR,24 ("You are not authorised to access this school."). | BR-007 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in SXM619CL. | BR-002 |

---

## 12. Considerations for Modernisation

1. **Recover or rebuild SXM621CL.** Without it the create flow cannot be reproduced; the
   grouping/accept rules are entirely inside that program.

2. **Add the missing clash refinements.** Consider adding the time-overlap test and the
   duplicate-schedule scan that the general module (SXM544) has, and the quit-date rule
   from 2016, so all three create modules behave consistently.

3. **Make the fundamental base number configurable.** Replace the literal 104 with a
   configuration value or an exam-category flag.

4. **Remove dead code.** The VALID subroutine, WRKEXM/SXMEAPL2/SXMECA references, and the
   unused ERR entries (12-17, 22, 25, 26) should be deleted or re-enabled deliberately.

5. **Fix the studio-search error message.** ERR,24 should not be reused for a studio
   lookup failure.

6. **Replace shared date utilities.** DATE10, DAT507, SGM525, and SST510 can be replaced
   by native IBM i RPG IV date types and built-in functions.

---

*End of SXM619 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM619CL_Create_Fundamental_Exam_Schedule\SXM619FM.DSPF*
*Business rules traced to local staged source: SXM619.RPG, SXM619CL.CLP, SXM619FM.DSPF*
*Document standard: Business View v2 | December 2026*